# The checks every change passes, declared once for land (`land --route local` runs `make land-check` on the
# merged tree in a fresh worktree before main moves; decision 2026-12-09-land-merges-locally-github-a-mirror) and
# the same steps CI's workflow runs: every row and every rule, the data canonical, the table pages render, the
# composed pages exactly what the data writes, every tracked file licensed. tad and ikb are the pinned ones -
# bin/install-tad.sh and bin/install-ikb.sh, their checksums checked - kept under the cache, one folder per pin.
TOOLS := $(or $(XDG_CACHE_HOME),$(HOME)/.cache)/one-research/tools/$(shell cat bin/install-tad.sh bin/install-ikb.sh | sha256sum | cut -c1-16)
export PATH := $(TOOLS):$(PATH)

.PHONY: land-check
land-check: $(TOOLS)/tad $(TOOLS)/ikb
	tad check
	tad engine >/dev/null
	tad canon && pages=$$(mktemp -d) && tad render --docs "$$pages" && ikb compose --check
	@test -z "$$(git status --porcelain)" || { git status --short; echo "data/ or docs/composed/ is not what the data writes: run tad canon && ikb compose, and commit"; exit 1; }
	sh bin/check-licences.sh

$(TOOLS)/tad:
	TAD_DEST=$(TOOLS) sh bin/install-tad.sh
# its completions written into the tools' folder, not the user's shells
$(TOOLS)/ikb:
	IKB_DEST=$(TOOLS) XDG_DATA_HOME=$(TOOLS)/share XDG_CONFIG_HOME=$(TOOLS)/config sh bin/install-ikb.sh
