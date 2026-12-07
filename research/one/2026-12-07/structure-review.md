# Structure review of one-research, 2026-12-07

The steward's review after the author asked that docs/ show the composed research pages and that the whole
repository stay well organised: what was measured on main e2683ad, how others keep generated pages beside
authored ones, and what changed.

## Measured on main e2683ad

- docs/ held 55 files flat: 43 pages tad renders, one per table (snake_case, `tad render`), and 12 pages each
  written whole by one query's md column (kebab-case, `tad q NAME --format json | jq -r '.[].md' > docs/NAME.md`).
  Two more of that kind sat at the top: OVERVIEW.md and WAYS.md. Nothing but the case of the name told the two
  kinds apart, and docs/index.md, which tad writes, listed only the tables.
- The README's map carried 14 hand-written rows, one per composed page, each with its command and "renew it after
  the data changes; no CI checks it". AGENTS.md carried the same pages again.
- Each composed page compared with what its query writes now: 3 of 14 were stale on main (actors: 18 diff lines,
  the-tree-of-needs: 16 - its count said 77 needs where the rows hold 81 - idea-koyaanisqatsi: 4).
- Each query run 6 times: idea-koyaanisqatsi gave 4 different pages - `string_agg(DISTINCT ...)` with no ORDER BY
  for the edges of its work-order diagram (queries/idea-koyaanisqatsi.sql). The rest were stable. A freshness check
  would have flaked on it, which is why it was fixed first.
- Links: the composed pages link each other as siblings (`needs.md`) and their material as `../research/...`,
  partly as literal text, partly built in SQL (`'](../' || r.material`). Rows naming a page path: 10 summaries,
  12 research rows, 11 session_log rows, 2 sources.
- `said` at the top: the pin job's report of ideal-knowledge-base 0.33.0, committed by #11; the pin is 0.34.0 and
  the job now writes it to a temporary file and into the commit message. Nothing reads it.
- GitHub: only main is left; no branch from the day's researches is open. Locally: 26 worktrees of this clone
  under the worktree home, every one clean and merged into origin/main - none ended when its change landed.
  Their names mix `research/X`, `research-lead/X`, `research-X` and `read-N`.

## How others keep generated pages

- Terraform providers (tfplugindocs): docs/ is generated from the schema, and CI regenerates and fails on any
  diff - the same rule tad's CI already applies to the table pages.
- Kubernetes: generated reference docs in their own folder, `hack/verify-*` scripts regenerate and diff in CI.
- Diátaxis: pages are sorted by what a reader comes for; here the two kinds differ by how they are made and what
  they are for - a table page is a lookup of one table, a composed page is an argument read once in order.
The common shape: what is generated sits apart from what is written, is listed by the generator, and a check
regenerates it and refuses a difference. Nothing hand-kept repeats the list.

## What changed

- The composed pages moved to docs/composed/ (WAYS.md as docs/composed/ways.md); OVERVIEW.md stays at the top as
  the front page. The table pages stay where tad and ikb render them, untouched.
- Each composed page is a row of a new table, composed_pages (page, query, about, brief), written by
  `ikb composed-page`. tad renders the table as docs/composed_pages.md; query composed-pages writes
  docs/composed/README.md, which GitHub shows as the folder's index.
- bin/compose-pages.sh writes every page from its row; CI runs it after tad render, and the existing diff check
  now covers both kinds.
- Links: `../research/` became `../../research/` in 12 queries; every relative link in docs/composed/ and
  OVERVIEW.md checked to resolve. The 10 summaries now name docs/composed/; dated research and log rows keep the
  paths of their day.
- README's map: one row for docs/composed/ instead of 14, and the parts it left out named (bin/, the workflow,
  idealkb.toml and REUSE.toml). `said` removed: its words are in commit 4bafd23's message.
