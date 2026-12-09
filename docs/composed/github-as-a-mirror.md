# GitHub as a mirror: checks and merges run here, GitHub keeps a copy

**The question.** Our work waits on GitHub. A change reaches main only after GitHub's machines re-run checks we can run ourselves, and on 2026-12-08 they held us five times: release requests left waiting for approval, schedules hours late, a build killed for memory, runs stuck after an outage. The author asked whether checks and merges can run here, with GitHub kept only as a copy and a place to share - and whether that is safe while he is the only contributor and the agents keep to one folder.

**The answer.** Mostly yes. Our checks already run here, and in 30 days every real defect GitHub caught fails the same way here; all the stalls were GitHub's. But two things do not hold as said: land runs checks here in only 2 repositories, and agents do work in parallel - 135 worktrees today, several landing one repository at once. So land takes a lock per repository, checks the merged result in a fresh worktree with a pinned toolchain, writes on the commit what it checked, and only then pushes to GitHub, which mirrors, keeps the PR as a record, serves Pages and checks others' PRs. Releases and Arch packages move here after, one stage at a time.

**What comes next.** A builder writes land in Rust, in ideal-agent's program, with lab-tools' land-moves-into-rust folded in (item land-merges-locally); its proof is the failing test landed-checked, which passes when main says it was checked on its own tree. Then each repository declares its checks once in land-check, then releases, then Arch packages move here, then GitHub's cron jobs become host timers that a pause can stop.

---

*How to read this. A design, not a build: nothing here is made yet, and nothing on the page is written by hand - it is composed from the research database (`tad q github-as-a-mirror`): 4 findings, 4 decisions, 7 steps ahead, 14 sources each read on the day it names.*

## 1. A landing, today and as decided

Today land checks the branch where it stands (in 2 repositories), then hands the change to GitHub and waits for GitHub's machines to check it again before the merge. As decided, land checks the merged result here, once, and GitHub only receives it.

```mermaid
flowchart LR
    subgraph today["Today"]
        direction TB
        t1["a session's branch"] --> t2["make land-check<br/>on the branch, in its worktree<br/>docs and walleye only"]
        t2 --> t3["push, open the PR"]
        t3 --> t4["wait on GitHub Actions<br/>held, late, killed, stuck"]
        t4 --> t5["gh pr merge --squash<br/>GitHub makes main"]
    end
    subgraph decided["As decided"]
        direction TB
        d1["a session's branch"] --> d2["the repository's lock<br/>one lander at a time"]
        d2 --> d3["squash onto origin/main"]
        d3 --> d4["fresh worktree, pinned toolchain<br/>make land-check --locked"]
        d4 -- "passed" --> d5["trailers Checked-tree, Checked-with"]
        d5 --> d6["push to the PR branch<br/>status land/check<br/>fast-forward main"]
        d4 -- "failed" --> d7["nothing moves, lock let go"]
    end
    d6 --> gh[("GitHub: mirror, PR record,<br/>Pages, others' PRs")]
    classDef wait fill:#f8d7da,stroke:#842029,color:#000
    classDef here fill:#cdeccd,stroke:#2e7d32,color:#000
    class t4,t5 wait
    class d2,d3,d4,d5 here
```

*What to see: on the left main is made by GitHub after a wait; on the right main is made here, on a tree that was checked, and GitHub gets that same commit.*

## 2. What our CI did in 30 days

Counted 2026-12-08 over 34 repositories, 2026-11-08 to 2026-12-08 (finding `gham-ci-counted`, material [ci-counts.md](../../research/github-as-a-mirror/2026-12-08/ci-counts.md)).

| What | Runs | Note |
|---|---|---|
| All runs | 25,955 | 23,445 success, 1,756 failure, 131 cancelled, 589 held for approval |
| Checks: build, test, lint, render, titles | 20,002 | the real defects read (13 of ~20) fail the same way here |
| Production: releases, packages, signing, Pages | 5,418 | crates.io, [grenudi], Pages - each needs a route here or stays |
| Cron and bots | 535 | the daily gather starts a median 524 min late |
| Bot release PRs held or jobless | 589 + 889 | merged with their checks never run; longest waits 95.6 h and 147 h |
| Killed or stuck | 2 | Zed's build killed for memory after 76 min; a one-research run queued 27 h |

## 3. What was found

1. **30 days of our GitHub CI: 25,955 runs; checks caught real defects that reproduce locally; the stalls were bot release PRs held, cron hours late, one build killed for memory**
2. **land checks locally in only 2 repositories, on the branch not the merge, with no lock; it waits on GitHub to merge; only argenv is protected, by checks pinned to GitHub's app**
3. **The author has the direction right - checks are ours and run here; what does not hold as said: land checks locally in 2 repos only, sessions do land in parallel, and some CI makes releases**
4. **Every real gate serialises and tests the merge result, then moves main to that same commit; GitHub accepts our own commit status as a required check; no git tool does it all in Rust**

<details><summary>30 days of our GitHub CI: 25,955 runs; checks caught real defects that reproduce locally; the stalls were bot release PRs held, cron hours late, one build killed for memory</summary>

*Asked:* What does our CI do today, repository by repository - which jobs check and which make things - and how did it fail and stall us, counted over 2026-11-08..2026-12-08?

Counted 2026-12-08 with gh and jq over 34 repositories (ci-counts.md): 25,955 runs - 23,445 success, 1,756 failure, 131 cancelled, 589 action_required, 0 timed out, 1 startup failure. Most runs: google-walleye-lab 7,760, docs 7,242, lab-tools 4,554.

Kinds: checks (build, test, lint, render, titles) 20,002 runs; production (release-please/release-plz, Arch packages, signing, Pages) 5,418; cron and bots 535. Secrets: CARGO_REGISTRY_TOKEN (argenv), REPO_SIGNING_KEY (arch-repository, osctrl-arch, snapall, lab-agent), APK_SIGNING_KEY (lab-tools), LAB_TOKEN and NTFY_* (watchers).

Stalls: (1) release PRs opened by github-actions[bot] - all 589 held runs, plus 889 jobless 'failures' with no log; of 1,501 check runs on release branches 24 succeeded, the PRs merged with checks never run, the longest waits 95.6 h and 147 h, one argenv run held 22 days. (2) cron: the daily gather starts a median 524 min late (max 1,096), docs Pages ran in ~30% of its 3-hourly slots, arch-repository's 6-hourly cron in 2 of 6 slots today. (3) one-research run 47899920401 queued 27 h with no jobs, created in the Actions incident of 2026-12-07 19:29-20:09 UTC (githubstatus lists none on 2026-12-08 UTC - the Top's 'today' is that evening, local time). (4) rust-ide-one's Zed package failed 4 of 4: one rustc SIGKILL after 76 min (memory), two a missing linker in the container, one a root smoke test. Re-runs started 1-18 h late.

Defects against infrastructure: of 554 check failures off the bot branches, ~20 read: 13 real defects (licences 4, tests 4, stale generated files 2, clippy, a toolchain bump, a title) - each fails the same way when the same command runs locally; infrastructure: 1 memory kill, 1 network error, and the bot runs, which are GitHub's guard, not defects.

*Material:* [research/github-as-a-mirror/2026-12-08/](../../research/github-as-a-mirror/2026-12-08/)

Ask: `tad q row --id gham-ci-counted`

</details>

<details><summary>land checks locally in only 2 repositories, on the branch not the merge, with no lock; it waits on GitHub to merge; only argenv is protected, by checks pinned to GitHub's app</summary>

*Asked:* How does a change land today, what does GitHub require of it, what of our CI makes things rather than checks them, and do sessions land the same repository at once?

land (grenudi/lab-machine bin/land, c58344e; land-today.md): guards against stale trees and lines put back, then make land-check where the Makefile declares one - counted 2026-12-08 over every clone under ~/Projects: only docs (rhizoid check --graph) and google-walleye-lab (image sums). It runs on the branch HEAD in the session's own worktree (a rebase on main only where land-regen exists), not clean, no pinned toolchain or --locked from land. Then push, PR, wait on GitHub's checks (stall: re-run once past 3x median + 120 s), gh pr merge --squash with a Landed-by trailer, --admin when refused; release-plz PRs awaited and their held runs approved (#248). No lock, no queue.

Branch protection: only argenv-opencommons/argenv - 1 review, strict, 4 checks pinned to app 15368 (GitHub Actions), so a status we post would not count as set; none on one-research, rhizoid, rust-ide-one, arch-repository, docs, conveyor; lab-machine private (403).

Production: Arch packages built in a docker archlinux container on ubuntu-latest by conveyor's arch-release.yml, unsigned, attached to the release; grenudi/arch-repository signs (REPO_SIGNING_KEY, gpg + repo-add --sign, no network) and deploys to Pages on a 6-hourly cron, push or dispatch; argenv publishes to crates.io by release-plz-action (CARGO_REGISTRY_TOKEN); rhizoid only tags (publish = false). Pages: git-rhizoid.github.io, argenv, docs, arch-repository.

Parallel: 135 agent worktrees today, one-research 18 and docs 17 among them - several sessions do land one repository at once; lab-tools' and docs' release PRs are landed by a 5-minute timer besides.

*Material:* [research/github-as-a-mirror/2026-12-08/](../../research/github-as-a-mirror/2026-12-08/)

Ask: `tad q row --id gham-land-today`

</details>

<details><summary>The author has the direction right - checks are ours and run here; what does not hold as said: land checks locally in 2 repos only, sessions do land in parallel, and some CI makes releases</summary>

*Asked:* Does the author understand it right: land merges a branch locally when a local check system in Rust passes, then syncs GitHub, whose CI is a shallow file or off - fine while he is the only contributor and agents neither work in parallel on one git structure nor scatter it across the file system?

Holds: every real defect our CI caught in the failures read (13 of ~20) fails the same way when the same command runs locally; the stalls were all GitHub's - bot release PRs held (589 runs), cron hours late, a 27 h queued run, a memory kill. GitHub accepts a status we post as a required check, and a fast-forward push of a commit that already carries it, so GitHub can be a mirror and still say what passed. A shallow workflow that calls the same check entry, or none, is enough while no one else contributes.

Does not hold as said: (1) 'we can already run all the checks locally' - we can, but land runs them before pushing in only docs and google-walleye-lab; elsewhere GitHub is the only check before main moves. (2) 'agents do not work in parallel on one git structure and keep to one folder' - not so: 135 agent worktrees today under ~/.local/share/agent-worktrees, one-research 18, docs 17, sessions landing one repository at once, a release timer besides. Worktrees are the right shape (practice 18: never two jobs in one checkout); what is missing is one merger per repository at a time - a lock - and a check on the merged tree in a fresh worktree with a pinned toolchain, or 'passed locally' means less than CI's run from scratch. (3) Not all CI is checks: crates.io publishing (argenv), Arch packages and their signing and serving ([grenudi]), Pages, release tags - production needs its own local route or stays on GitHub. (4) 'the only contributor': outside PRs (approval policy first_time_contributors) still need GitHub's CI or a person's land. (5) One machine is a single point: GitHub stays its backup, pushed after every landing.

Ask: `tad q row --id gham-premise-checked`

</details>

<details><summary>Every real gate serialises and tests the merge result, then moves main to that same commit; GitHub accepts our own commit status as a required check; no git tool does it all in Rust</summary>

*Asked:* How do others serialise merges, test the merge and record a result others read - merge queues, local-first CI, review with local verification - and what stopped them?

landscape.md. The rule (Hoare 2014, bors 2013): main only moves to a merge result that passed. bors-ng (archived 2024 for GitHub's queue), rust-lang/bors (Rust, a server and an App), GitHub merge queue (PR-only, waits for ever if no one reports), GitLab trains, Zuul (heavy) all serialise and test the merge. Local-first: Nix/Hydra give the cleanest pinned environment, cached by input; Earthly ended 2025 (no business in selling CI); Dagger needs containers; just/make give the same commands but no gate; gh-signoff (Basecamp 2025, 'you're the CI now') posts a status on HEAD - what the developer ran, not the merge, not clean. Gerrit lets any script vote Verified; arc land merged locally but CI saw the diff; Forgejo/Woodpecker/act test the branch.

GitHub as a mirror holds: POST /statuses/SHA with a context satisfies a required check from any source unless pinned to an app; a direct push to a protected branch passes if the commit already carries passing statuses - so push the commit to a side ref, post, then fast-forward main. A status from our token says only that we said so: enough for one author and his agents.

Rust: jjq (2026) is a local merge queue for jj - lock, merge, check the candidate, move trunk; worktrunk merges worktrees; no crate does lock, merge, clean worktree, pinned check, record and push for git.

Lessons: serialise per repository; test the merge and push that commit; a fresh worktree and a pinned toolchain; record on the commit and locally; trust is our token's word.

*Material:* [research/github-as-a-mirror/2026-12-08/](../../research/github-as-a-mirror/2026-12-08/)

Ask: `tad q row --id gham-the-field`

</details>

## 4. The decisions

**land merges here: one lander per repository, the squash on main checked in a fresh worktree with a pinned toolchain, the commit says so, then GitHub gets that same commit** (`2026-12-09-land-merges-locally-github-a-mirror`, 2026-12-08)

A change reaches main on the lab machine, and GitHub mirrors it. land, for a branch: (1) takes the repository's landing lock (flock on its common git dir) - one lander per repository at a time, the others wait in line, which is practice 44's lock held by the resource's own tool; (2) fetches, and squashes the branch onto origin/main as one commit with its conventional title; (3) checks that commit's tree in a fresh worktree of its own, with the toolchain the repository pins (rust-toolchain.toml) and --locked, running the repository's land-check - the one entry its checks are declared in; (4) on pass, writes trailers Checked-tree: TREE (the tree it checked, which the commit holds) and Checked-with: the check entry and toolchain, beside Landed-by; (5) pushes that commit to the PR's branch, posts commit status land/check = success on it, then fast-forwards GitHub's main to it - the PR shows merged, its record kept; (6) on fail, nothing moves and the lock is let go. GitHub's CI becomes one shallow workflow calling the same land-check, on pull requests from others; it is not required for our landings and may be off. A repository whose main must be protected requires the context land/check from any source.

*Why.* gham-ci-counted: the stalls were GitHub's (589 held runs, cron hours late, a 27 h queued run, a memory kill) and every real defect read reproduces locally. gham-land-today: land checks locally in 2 repositories only, on the branch, with no lock, while 135 worktrees land in parallel. gham-the-field: every real gate serialises and tests the merge result and pushes that same commit (Hoare's rule, bors, GitHub's queue, jjq); GitHub accepts our own status and a fast-forward of a commit already carrying it. The author's turn 2026-12-08-204001 asked for exactly this; the trailer makes 'checked' a fact git can be asked, not a word.

<details><summary>What was weighed and not chosen</summary>

GitHub's merge queue: PR-only and it waits on GitHub's runners - the thing we leave. A self-hosted Forgejo or Woodpecker as the forge: a service to run for one author, and they test the branch, not the merge. gh-signoff's model (a status on HEAD): it attests what the developer ran, not the merged tree nor a clean environment. Nix flake check as the check runner: the cleanest sandbox, but a second toolchain beside cargo and the distro - kept open as a later hardening of step 3. A pre-push hook: advisory, skipped with --no-verify, tests the branch. Checking in the session's own worktree (today's land-check): its untracked files, target/ and toolchain leak into 'passed'. A merge commit instead of a squash: keeps the PR's head but breaks the squash convention land enforces (#246); pushing the squash to the PR branch first gives both. Keeping GitHub's checks required: the stall stays ours.

</details>

*Binds:* land and every repository it lands in; the sessions that land; GitHub's role for grenudi, git-rhizoid, argenv-opencommons, linux-phone-oco, creation-guidelines.

**The local check system is land itself, moved into Rust as one program in ideal-agent's, with lab-tools' land-moves-into-rust folded in - not a second tool beside land** (`2026-12-09-land-and-its-check-are-one-rust-program`, 2026-12-08)

There is no separate 'local CI' program: the lock, the squash, the fresh worktree, the pinned check, the trailers, the status and the push are land's logic, and land moves from ~340 lines of shell into Rust once, carrying them (the author, through the Top, 2026-12-08: 'especially land into rust'). Its home is ideal-agent's program, as a verb: it already holds the worktree home (agent-env), the guard on shared clones (src/guard.rs) and is the program every agent runs; lab-machine keeps only its pin. What a repository checks stays the repository's own, declared once as land-check (item checks-declared-once). The four lab-tools items the Top named are steps of this one piece: land-moves-into-rust is land-merges-locally; arch-repository-takes-a-release-at-once is arch-packages-made-here; lpoco-host-prepare-keeps-a-paused-timer goes with host-timers-replace-cron; the clone's move is lab-machine-clone-moved.

*Why.* gham-land-today: land already does half of it (guards, land-check, waits, approvals) in shell that parses git and gh output in loops (practice 21: no parsing in shell); a second program would duplicate its guards and race it. The lock must be held by the tool that changes the resource (practice 44). ideal-agent already runs in every session and owns where worktrees live.

<details><summary>What was weighed and not chosen</summary>

A new crate 'local-ci' that land calls: two programs answering 'may this land', two places to change, the lock split from the merge. A verb of the lpoco family in lab-tools: lpoco serves the lab's hosts and devices, and land serves every repository whether or not it has a device; kept as the second choice if ideal-agent's owner refuses. Keeping land in shell and adding the merge there: the shell already outgrew practice 21, and the lock and the trailers need parsing it cannot do safely.

</details>

*Binds:* land (grenudi/lab-machine bin/land), lab-tools' item land-moves-into-rust, ideal-agent's program.

**GitHub keeps four things: the mirror pushed after every landing, PRs as the record and the door for others, Pages, and a shallow workflow that calls land-check - required by nothing of ours** (`2026-12-09-github-keeps-mirror-prs-pages`, 2026-12-08)

GitHub stays (1) the mirror and the backup of the one machine: every landing ends in a push of main, and a check of the lab machine finds a repository whose main is ahead of GitHub's; (2) the record: each landing keeps its PR, shown merged, with land/check on its commit; (3) the door for others: a PR from someone else runs the shallow workflow - checkout, the pinned toolchain, make land-check - and lands only through land, by the author's word; (4) Pages for what is served. Branch protection, where any is kept, requires land/check from any source and no GitHub Actions check. Release-plz, Arch and cron workflows go as their stages move (decision 2026-12-09-production-leaves-actions-by-stages).

*Why.* gham-premise-checked: 'the only contributor' does not hold for every repository - outside PRs need a check no one has to run by hand; one machine is a single point. gham-the-field: GitHub accepts our status as a required check and a fast-forward of a commit carrying it.

<details><summary>What was weighed and not chosen</summary>

Turning GitHub's CI off everywhere: outside PRs then carry no check at all. Leaving GitHub entirely (Forgejo, Sourcehut): the sharing surface and the backup are what we keep it for. Keeping today's required checks pinned to GitHub's app (argenv): every landing needs --admin, which hides a real refusal.

</details>

*Binds:* every repository of ours on GitHub; outside contributors.

**What CI makes - releases, crates, Arch packages - moves to the lab machine after the merge path, in that order, its secrets in 600 files there; Pages stays GitHub's to serve** (`2026-12-09-production-leaves-actions-by-stages`, 2026-12-08)

Production moves after land merges locally, one stage at a time, each proven before the next: first releases (release-plz release-pr and release run by land; no bot release PR left to hold; argenv's crates.io token in a 600 file), then Arch packages (built in a devtools clean chroot here, signed with the repository key moved into the lab machine's gpg, pushed to grenudi/arch-repository at once). GitHub Pages keeps serving what is pushed to it: docs, argenv's site, [grenudi]. Each workflow a stage replaces is removed in the same landing that replaces it.

*Why.* gham-ci-counted: every one of the 589 held runs was a bot release PR, and arch-repository's cron ran in 2 of 6 slots; the Zed build died for a runner's memory. gham-land-today: each production job has a local route with the same tools (release-plz, makepkg/devtools, gpg, repo-add). Practice 9: secrets stay on the lab machine in private files.

<details><summary>What was weighed and not chosen</summary>

Moving everything at once: one failure then blocks every release. Keeping production on Actions with a PAT or App token so bot PRs run: cures the approval hold but not the cron, the runner's memory nor the outage. Serving [grenudi] from the lab machine: one machine's uptime becomes every user's - Pages serves for free and is only a mirror of files we make. A larger paid runner for Zed: pays to keep the dependency we leave.

</details>

*Binds:* release-plz in argenv and rhizoid, conveyor's arch-release, grenudi/arch-repository, the lab machine's secrets.

## 5. Next, and what proves each done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| land in Rust merges locally: a lock per repository, the squash checked in a fresh worktree with a pinned toolchain, trailers written, then GitHub fast-forwarded (`land-merges-locally`) | done | - | research/github-as-a-mirror/2026-12-08/landed-checked: cargo test main_moved_only_to_a_checked_tree passes on one-research after a landing; every case of grenudi/lab-machine tests/land-*.sh holds against the Rust land; two sessions landing one repository at once land one after the other |
| every repository declares its checks once, in land-check, and its GitHub workflow only calls that (`checks-declared-once`) | in-progress | grenudi/ideal-agent's toolchain-fetch-command, then argenv moves make land-check-msrv into land-check | for every repository with a workflow: its Makefile has land-check, and the workflow's run steps are only make land-check (a query over the repositories, to write with the Rust land) |
| releases are made by land on the lab machine: release-plz release-pr and release run locally, no bot release PRs to hold (`releases-made-locally`) | done | land-merges-locally | an argenv release reaches crates.io and its GitHub release with no GitHub Actions run, and its release PR shows land/check |
| Arch packages for [grenudi] are built in a clean chroot here, signed here and pushed to arch-repository at once (`arch-packages-made-here`) | open | a standing owner session for conveyor and arch-repository, put up by the Top for the author to start (2026-12-09); handed to it then | rust-ide-one's next release is served by [grenudi] within 15 minutes of its tag, with no Actions run in conveyor or arch-repository |
| what runs on GitHub's cron moves to declared host timers that a pause can stop (`host-timers-replace-cron`) | open | - | lpoco host plan lists every former cron job as a timer, a paused one as 'paused, left disabled', and prepare enables none of the paused |
| lab-machine's clone moves from ~/Projects/lab-machine to ~/Projects/grenudi/lab-machine (`lab-machine-clone-moved`) | done | - | grep finds no ~/Projects/lab-machine in lab-tools, lab-machine or the user units; lpoco host plan reads lab.toml from the new path |
| argenv's protected main requires land/check from any source instead of four checks pinned to GitHub Actions (`argenv-checks-any-source`) | open | land-merges-locally | gh api repos/argenv-opencommons/argenv/branches/main/protection lists land/check with app_id -1 (any source), and a landing goes through without --admin |

The failing test is [landed-checked/](../../research/github-as-a-mirror/2026-12-08/landed-checked/): `cargo test` passes `the_reader_tells_a_checked_commit` and fails `main_moved_only_to_a_checked_tree` until land merges here. Ask: `tad q next --about github-as-a-mirror`

## 6. Where it came from

*The author, 2026-12-08T20:40:01+01:00:* "and lets que another research for one-research , detaching from github ci, using github only as a backup/sharing surface, not as a working surface that holds us when it stalls, with weak ci nodes, with docker containerisation cruft. our projects already run locally, we can already run all the checks locally, all we need is add an option to land to do a local relative merge of a branch when local "ci" system in rust passes , that runs all the same tools, cargo that we use during development, and when it passes land then runs the usual route to github where for github ci we run a shallow ci yaml end that just runs what we run locally but even then we dont need it and we have that turned off, if we already checked the merge is safe locally, the land just syncs remote to local, which is perfectly fine while we are the only contributor, and agents dont work in parallel on the same git structure, and dont scatter git structure across file system but use the same project folder. am i understanding that right ? " (`tad q row --id 2026-12-08-204001`)

*The author, 2026-12-08T23:40:45+01:00:* "* ok, lets proceed with it" (`tad q row --id 2026-12-08-234045`)

*Between his turns the Top recommended this research as the next piece; through the Top he asked that land's move into Rust and three lab-tools items be folded into the design, as they are.*

<details><summary>The 14 sources, each with what was taken and the day it was read</summary>

- [bors-ng](https://github.com/bors-ng/bors-ng) - a merge queue as a hosted bot, results as commit statuses; frozen 2023, archived 2024-04-04 for GitHub's merge queue - read 2026-12-08
- [Shutting down Earthfiles cloud](https://earthly.dev/blog/shutting-down-earthfiles-cloud/) - Earthly CI shut first, the cloud ended 2025-07-16, the tool left unmaintained: no business in selling CI - read 2026-12-08
- [gerrit review (Gerrit Code Review)](https://gerrit-review.googlesource.com/Documentation/cmd-review.html) - any script with the right sets Verified over SSH or REST; votes kept on the change and in refs/notes/review - read 2026-12-08 from memory
- [basecamp/gh-signoff](https://github.com/basecamp/gh-signoff) - you are the CI: a commit status signoff posted on a pushed HEAD, a ruleset requiring it; attests what the developer ran, not the merge nor a clean environment - read 2026-12-08
- [Our GitHub Actions runs, 34 repositories, 2026-11-08 to 2026-12-08](https://docs.github.com/en/rest/actions/workflow-runs) - 25,955 runs read with gh run list and gh run view, counted with jq: research/github-as-a-mirror/2026-12-08/ci-counts.md - read 2026-12-08
- [Ensure required status checks are provided by the intended app](https://github.blog/changelog/2021-11-30-ensure-required-status-checks-provided-by-the-intended-app/) - a required check may be pinned to an app; then a status from a user token does not count - read 2026-12-08
- [Managing a merge queue (GitHub Docs)](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/managing-a-merge-queue) - gh-readonly-queue branches hold base + queued PRs; merge_group waits on required checks, for ever if nothing reports - read 2026-12-08
- [Troubleshooting required status checks (GitHub Docs)](https://docs.github.com/en/pull-requests/how-tos/merge-and-close-pull-requests/troubleshooting-required-status-checks) - a status of the required context from any source satisfies the check unless an expected app is set; a direct push to a protected branch passes if the commit already carries passing statuses - read 2026-12-08
- [GitHub Status incidents (API)](https://www.githubstatus.com/api/v2/incidents.json) - no incident on 2026-12-08 UTC; Disruption with GitHub Actions 2026-12-07 19:29-20:09 UTC, critical; 10 Actions incidents in 30 days - read 2026-12-08
- [Introducing jjq, a local merge queue for jj](https://pauladamsmith.com/blog/2026/02/introducing-jjq-a-local-merge-queue-for-jj.html) - merge onto trunk, run the check on that candidate, move trunk only on pass; a lock and a workspace per run; ported from Bash to Rust; jj only - read 2026-12-08
- [grenudi/lab-machine bin/land at c58344e](https://github.com/grenudi/lab-machine/blob/c58344e/bin/land) - land's flow: guards, make land-check where declared, push, PR, wait on GitHub checks, squash-merge with --admin retry, release PRs approved; no lock - read 2026-12-08
- [Hydra, Nix-based continuous build system](https://github.com/NixOS/hydra) - checks as sandboxed derivations with pinned inputs, cached by input hash; channels advance only when the tested job passes - read 2026-12-08
- [The Not Rocket Science Rule Of Software Engineering](https://graydon2.dreamwidth.org/1597.html) - main only ever moves to a merge result that passed its tests; bors (2013) did it for Rust - read 2026-12-08 from memory, the page answered 403
- [rust-lang/bors](https://github.com/rust-lang/bors) - homu rewritten in Rust with a merge queue; a GitHub App plus a server, CI on Actions - read 2026-12-08

</details>

