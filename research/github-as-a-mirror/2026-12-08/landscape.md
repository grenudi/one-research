# How others gate a branch, test merges and record the result - read 2026-12-08

What the field does about the question: who serialises merges, who tests the merge result rather than the branch,
in what environment, and where the result is recorded so others read it. Gathered by a read-only researcher for
research-lead--one-research--github-as-a-mirror; every source read on 2026-12-08 unless marked "from memory".

## Merge queues
- **The not rocket science rule** (Graydon Hoare, 2014, https://graydon2.dreamwidth.org/1597.html - 403 today,
  from memory): keep a repository whose main always passes; bors (2013) merged each approved PR onto main's head in
  a scratch branch, tested it, fast-forwarded main only on pass. Serialises; tests the merge. Limit: throughput.
- **bors-ng** (https://github.com/bors-ng/bors-ng): staging/trying branches, results as commit statuses and
  comments; frozen 2023, archived 2024-04-04, users sent to GitHub's merge queue.
- **rust-lang/bors** (https://github.com/rust-lang/bors; Inside Rust 2026-01-13 infra recap): homu rewritten in
  Rust, merge queue and rollups (GSoC 2025), merges rust-lang/rust; a GitHub App plus a server, CI on Actions.
- **GitHub merge queue** (docs.github.com managing-a-merge-queue; changelog 2022-08-18 merge_group): builds
  gh-readonly-queue/BASE/pr-N-SHA branches = base + earlier queued + this PR, fires merge_group, waits on required
  checks. Tests the merge; PR-only; if nothing reports the check, it waits for ever - a self-hosted reporter works.
- **GitLab merge trains** (from memory): each MR in a train runs on the merge of all ahead; Premium only.
- **Zuul** (from memory): speculative gating over a shared queue, across repositories, fresh nodes from nodepool;
  votes Verified on Gerrit. Heavy to run.
- **Mergify, Aviator** (mergify.com blog; docs.aviator.co parallel-mode, affected-targets): hosted queues,
  batching, speculative checks, affected targets; built for large monorepos.

## Local-first CI
- **Nix** (nix flake check; Hydra; garnix docs): checks are sandboxed derivations with pinned inputs - the
  strongest clean, pinned environment here, cached by input hash. nixpkgs channels advance only when the tested job
  passes (from memory). garnix reports GitHub statuses; whether garnix still runs is not known yet.
- **Earthly** (earthly.dev blog: shutting down Earthly CI; shutting down Earthfiles cloud): Earthly CI shut first,
  cloud and Satellites ended 2025-07-16, the tool unmaintained. Stopped by: no business in selling CI.
- **Dagger** (dagger.io/changelog): pipelines as code on a container engine, same locally and in CI; active; needs
  Docker/BuildKit.
- **just / make**: the same commands everywhere; no clean environment, no queue, no record.
- **Bazel remote cache** (bazel.build/remote/caching, from memory): content-keyed cache, a passing test not re-run;
  a cache, not a gate.
- **gh-signoff** (Basecamp, 2025, MIT, https://github.com/basecamp/gh-signoff), "you're the CI now": posts a commit
  status `signoff` (or signoff/STEP) on HEAD, refuses unless HEAD is already pushed; `gh signoff install` makes a
  ruleset requiring it; Rails 8.1's bin/ci calls it. It attests what the developer ran - not the merge result, not a
  clean environment.
- **pre-push hooks**: advisory, skipped with --no-verify, test the branch, leave nothing others read.

## Review with local verification
- **Gerrit** (gerrit-review cmd-review, from memory): any script with the right may vote Verified over SSH or REST;
  votes kept on the change and in refs/notes/review. Tests the patch, not the merge, unless Zuul is in front.
- **Phabricator arc land** (we.phorge.it arcanist book): merges locally and pushes; CI ran on the diff, not the
  landed result; Phabricator unmaintained since 2021, Phorge continues.
- **builds.sr.ht** (man.sr.ht/builds.sr.ht): manifests in fresh VMs, submitted by API; no queue.
- **Forgejo/Gitea Actions, Woodpecker** (forgejo.org docs; woodpecker-ci.org docs): self-hosted runners, branch not
  merge, results as forge statuses.
- **act** (github.com/nektos/act): GitHub YAML in Docker locally; differs from real runners; records nothing.

## Recording a local result on GitHub
docs.github.com troubleshooting-required-status-checks; changelog 2021-11-30 "required status checks provided by
the intended app":
- POST /repos/O/R/statuses/SHA with a context satisfies a required check of that name.
- A requirement on "any source" accepts a status from a user token; one pinned to an app ("expected source")
  refuses it. A check added in the UI defaults to the last app that reported it - set it to any source.
- A direct push to a protected branch with required checks is allowed if the pushed commit already carries passing
  statuses (recent: seven days). A status can only be posted on a commit GitHub has - so: push the merge commit to a
  side ref, post the status, then fast-forward main.
- Whether rulesets apply the same rule to direct pushes as classic protection: not known yet (a throwaway repo
  settles it).
- Trailers (Tested-by:) travel with the commit but are words; signatures prove who, not what ran. GitHub does not
  show git notes (believed since ~2014, not confirmed).

## Rust tools
- **jjq** (Paul Smith, 2026-02, https://github.com/paulsmith/jjq and his post): a local merge queue for jj - merge
  onto trunk, run the check on that candidate, move trunk only on pass; a lock and per-run workspaces; Bash ported
  to Rust; jj only.
- **worktrunk** (https://github.com/max-sixty/worktrunk): `wt merge` commits, merges into main, fast-forwards,
  cleans up, with pre-merge hooks; whether it tests the merge or serialises is not known yet.
- No git crate found doing all of: lock, merge, clean worktree, pinned check, record, push.

## Five lessons
1. Serialise: one landing lock per repository (bors, jjq).
2. Test the merge result and push that same commit - the property every real gate shares and gh-signoff, Gerrit
   alone, Forgejo, Woodpecker, act and hooks lack.
3. Clean, pinned environment: a fresh worktree of the merge commit, a toolchain pinned by file, no shared target/
   state unless keyed by content.
4. Record the result on the commit: a status per check on the merge commit before main moves, a ruleset requiring
   those contexts from any source; and a local record, since GitHub is only the mirror.
5. Trust on one machine: a status from our token says only that its holder said so - fine for one author and his
   agents; a dedicated App token or a signed note over (commit, toolchain, checks, result) if more is needed.
