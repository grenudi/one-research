# land, branch protection and production on GitHub, as they stand - read 2026-12-08

How a change lands today, what GitHub requires of it, which CI jobs make things rather than check them, and how many
worktrees share our clones. Read from local clones at origin/main and the gh API by a read-only researcher, and one
count by the research lead; nothing changed.

## land today (grenudi/lab-machine bin/land, pinned at c58344e in lab.toml:52-55, pin landed by #249)
1. Refuses tracing (the token never echoed, :16); reads GH_TOKEN from ~/.config/ideal-agent/token - the author's gh login (:34).
2. Refuses main; `git fetch origin main` (:241-243).
3. regen_rebase (:212-239) only where the Makefile has land-regen (docs): rebase on origin/main, settle data/*.json and docs/*.md conflicts. Other repos are not rebased.
4. --manual records and glimpses checked (:245-255).
5. Guards: a change that puts back lines main changed since the branch was cut (:260-271); a branch on a stale tree against main's last 20 commits, Cargo.lock removals beside a Cargo.toml change allowed (#247) (:278-309).
6. `make land-check` where the Makefile declares it (:317-320) - on the branch HEAD, in the session's own worktree; a merge with main only where step 3 rebased; not clean, no toolchain pinned, no --locked from land.
   **Counted 2026-12-08 (git show origin/main:Makefile over every clone under ~/Projects): only docs (rhizoid check --graph) and google-walleye-lab (image SHA256SUMS) declare land-check.** Everywhere else the only check before main moves is GitHub's.
7. actionlint on changed workflows; conventional titles <= 100 chars (:321-338).
8. Push (force-with-lease only after its own rebase), open or reuse the PR (:342-348).
9. Wait up to 5 min for checks to register, then `gh pr checks --watch` (:119-155): land gates the merge itself, no GitHub auto-merge.
10. Stall handling (:74-93): past 3 x median of the last 20 good runs + 120 s, a check in_progress whose log ended is re-run once; a second stall refuses. Problem land-waits-on-a-completed-runs-stale-job (conveyor PR #38, 2026-12-07, ~23 min lost); item land-sees-a-completed-run-at-once open.
11. Merge: `gh pr merge --squash --delete-branch`, conventional subject (#246), trailer `Landed-by: $AGENT_NAME`; refused -> retried with --admin (:192-203).
12. Worktree detached at origin/main after; --tag/--move force-moves a tag (:357-361).
13. Release PRs (:368-385): waits for the release-plz PR; #248 approves runs held action_required via POST /actions/runs/ID/approve (:102-116), then squash-merges. lab-tools' and docs' release PRs are landed by a 5-minute user timer `lpoco host releases` (lab.toml:31-36).
14. **No lock, no queue** in land. Collisions are met by separate worktrees, the stale-tree guards and the regen rebase.

## Branch protection (gh api, 2026-12-08)
- Only argenv-opencommons/argenv is protected: 1 review, strict checks, no admin enforcement; required "build, test, lint", "minimum supported Rust version", "independent schema conformance", "conventional commit format", all from app 15368 (GitHub Actions) - so a status we post ourselves would not satisfy them as set. land's --admin retry passes the review rule.
- No protection, no rulesets: grenudi/one-research, git-rhizoid/rhizoid, git-rhizoid/git-rhizoid.github.io, grenudi/rust-ide-one, grenudi/arch-repository, linux-phone-oco/docs, linux-package-distribution-oco/conveyor. grenudi/lab-machine is private (403: needs Pro).
- Every repo checked: Actions approval_policy first_time_contributors.

## Production on GitHub, and a local route for each
1. **Arch packages.** conveyor arch-release.yml (workflow_call): ubuntu-latest, `docker run archlinux:latest`, pacman -Syu base-devel, makepkg -s as user builder (:57-92), sha256sum (:97), gh release upload --clobber (:129). Unsigned; no secret.
   grenudi/arch-repository repos.yml: cron `17 */6 * * *`, push, dispatch, concurrency 1 (:12-26); calls arch-repository.yml@v1 with REPO_SIGNING_KEY, its only secret; checks each package's sha256 (:113-132); signs in a --network none container, gpg --detach-sign and repo-add --sign (:237-261); verifies; deploys to Pages https://grenudi.github.io/arch-repository/ (:323-380). The cron wait: item arch-repository-takes-a-release-at-once (docs PR #1295).
   Local route: the same container or devtools extra-x86_64-build in a clean chroot; sha256sum; gpg --detach-sign and repo-add --sign with the key in the lab machine's gpg; serving stays on Pages (a push of the repo files) or moves to another host.
2. **release-plz** (argenv, rhizoid: release-plz-action@v0.5 on push to main). argenv has CARGO_REGISTRY_TOKEN and publishes to crates.io; rhizoid has no secret, publish = false, git_only = true (tags and GitHub releases only). Local route: `release-plz release-pr` and `release-plz release` run from the lab machine with the author's gh token and a crates.io token in a 600 file (not run today).
3. **Pages**: git-rhizoid.github.io (branch build); argenv-opencommons.github.io/argenv, linux-phone-oco.github.io/docs, grenudi.github.io/arch-repository (deployed by workflow).
4. **rust-ide-one arch-zed.yml** (branch builder/zed-package only): run 48151762910 ran ~76 min and failed at zed's final rustc link, no "killed" line (OOM likely, not confirmed); the branch now has timeout 350 min and a 16 GB swapfile; run 48167542242 built in ~58 min then failed running zed as root in the test step.

## Worktrees (ideal-agent 0.3.108)
- Home ${AGENT_WORKTREES:-~/.local/share/agent-worktrees}/REPO/ROLE/WHAT (scripts/agent-env:15,72); the guard refuses git-changing commands in a shared clone and reads where it is behind (src/guard.rs:12-14,187,662).
- Practice 18: never two jobs in one clone at once. Practice 44: a resource one may change at a time has one keeper serving a queue, its tool holding the lock - no such lock exists for main.
- **135 worktrees today**: one-research 18, docs 17, linux 13, google-walleye-lab 13, osctrl-arch 8, lab-tools 8, ideal-agent 6, surya-lab / rust-lowering-chains-lensed / device-template 5 each, rhizoid 4, rust-ide-one / lab-machine / conveyor / argenv 3 each, others 1-2.
- lab-machine's clone is still at ~/Projects/lab-machine (the Top's item: move it to ~/Projects/grenudi/lab-machine).
