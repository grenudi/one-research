# github-as-a-mirror, 2026-12-08: our CI counted, land read, the world read

The material behind the research rows about `github-as-a-mirror` (`tad q about --subject github-as-a-mirror`):
GitHub Actions over 30 days counted run by run, land and the production jobs as they stand, how others gate a
merge and record it, and the crate holding the failing test. The rows are the findings; this folder is only what
they rest on.

| File | What it holds |
|---|---|
| [ci-counts.md](ci-counts.md) | 25,955 runs in 34 repositories, 2026-11-08 to 2026-12-08: per repository and workflow, checks against production, the stalls by kind, ~40 failures read and classed, with every command |
| [land-today.md](land-today.md) | land's flow line by line (grenudi/lab-machine bin/land at c58344e), which repositories declare land-check, branch protection per repository, each production job and its local route, the worktrees counted |
| [landscape.md](landscape.md) | Merge queues, local-first CI, review with local verification, recording a local result on GitHub, Rust landers - each with what stopped it - and five lessons |
| [landed-checked/](landed-checked/) | `cargo test`: `the_reader_tells_a_checked_commit` passes; `main_moved_only_to_a_checked_tree` fails until land merges locally and writes `Checked-tree` and `Checked-with` (backlog `land-merges-locally`) |
