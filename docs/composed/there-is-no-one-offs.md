# There are no one-offs

**The question.** Someone does a thing just once - restarts a service by hand, leaves a test running, types a version number into a file, makes a working copy of a repository and walks away - and the effect stays after they have gone. Nobody owns it, nothing says when it ends, nothing records it. Days later someone else pays: a disk fills, a build fails on the stale number, a check waits two hours, the author's own words sit uncommitted for four days. The author's claim: these one-offs are a destructive habit that shoots yourself and others in the foot. Is that right, and what should be done?

**The answer.** Mostly right, with a sharper edge. Of 27 one-offs counted in our own records, 22 had a measured cost, and of the 22 whose payer is known, 17 were paid for by someone other than the one who made them. Every costly one touched something others can reach. Hundreds of private scratch scripts that died with their session cost nothing. And writing a rule against one-offs did not stop them: they came back after each such rule, and stopped only where a tool refused the act. So the answer is not discipline but tools: whatever a run makes that outlives it names its owner and its end at the moment it is made, by the tool that makes it, and a check counts what names nobody. Private scratch stays free.

**What comes next.** First, ideal-agent's tools record an owner and an end for each working copy they make, and the daily clean-up reads them back, so a working copy kept for unfinished work is kept for someone named; its failing test is written. Second, the 13 working copies with unfinished changes and one failed timer found left today go to their owners to look at before anything is removed.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q there-is-no-one-offs`, 2026-12-07) - 27 one-offs read off our own records, 21 sources each read on the day it names. It leans on [what a script needs](needs.md): a program that declares its needs leaves no setup script behind.*

## 1. A one-off, from "just this once" to its cost

A one-off is an act whose effect outlives it with no owner, no end and no record. A legitimate try is the same act with all three declared when it is made - like a test kernel that falls back by itself, or a feature flag with an expiry date and a named author.

```mermaid
flowchart LR
    act["just this once<br/>a hand fix, a try, a typed version,<br/>a copied file, a working copy"] --> outlives{{"its effect outlives the act"}}
    outlives --> none["no owner · no end · no record"]
    none --> meet["someone else meets it<br/>days later"]
    meet --> cost["the cost<br/>a full disk, a stale pin, a 2-hour stall,<br/>words stranded for 4 days"]
    cost --> hand["cleaned by hand<br/>by whoever paid"]
    hand -.->|"a rule is written; it comes back"| act
    act ==>|"the tool asks, at the moment of making"| try["a try<br/>owner · end · record"]
    try --> ends["falls back or is removed<br/>by itself, on its end"]
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#111827
    classDef good fill:#dcfce7,stroke:#15803d,color:#111827
    class none,cost,hand bad
    class try,ends good
```

*What to see: the dotted loop is what our records show - a written rule did not stop the next one. The thick arrow is the decision: the same act, with its owner and end asked for by the tool that makes it.*

### The kinds

| Kind | What it is | Met in our records |
|---|---|---|
| An experiment left | a try, a build dir, a loop, a window, a timer nobody ended | 9 |
| A manual fix | a hand change to a running machine, clone or setting | 7 |
| A value typed by hand | a pin, a version, a checksum moved by hand instead of by its mover | 4 |
| A copied snippet | code, a test or an instruction copied instead of shared | 3 |
| Work left uncommitted | work only one session can see, in a place others share | 2 |
| A script kept by chance | written for one case, then relied on | 1 |
| A temporary workaround | said to be temporary, with no end | 1 |
| A hand edit | a generated or owned file changed by hand | 0 |

## 2. Our own cases

Each one read off a record in one of our bases - what was done, what it cost later, who paid, what stands in its place now and what would stop it next time. "Not measured" is said where the record counts nothing.

```mermaid
pie showData title What stops each one-off from happening again
    "a hook refuses it before it happens" : 3
    "a check catches it after, before it lands" : 3
    "a written practice only" : 9
    "nothing yet" : 12
```

| Seen | Kind | The one-off | What it cost later | Who paid | What replaced it | Guard now |
|---|---|---|---|---|---|---|
| 2026-11-10 | manual-fix | An organisation setting left as it was by hand: Actions could not open pull requests | 54 failed release runs, unheard, over two days | docs releases | permitted for the repository (handled 2026-11-12) | **none** |
| 2026-11-17 | manual-fix | land --release was silent, so a builder merged with gh pr merge outside land | not measured | not known yet | nothing recorded | **none** |
| 2026-11-17 | manual-fix | devlab-watch restarted by hand after each landing | 9 restarts in one day | the session on duty | the lpoco host watcher units (docs session log 2026-11-18-lab-tools-builder-host-watchers) | **none** |
| 2026-11-18 | experiment-left | Clones left detached, on a branch or behind after a session's try | 9 of 13 clones off main (docs 41 behind, surya-lab 34, walleye 153); launchers read stale files as main | launchers and coordinators | ideal-agent decision 2026-11-19-roles-act-on-origin-main; the guard refuses reads behind origin/main; scripts/clones-check in the patrol | **hook** |
| 2026-11-18 | copied-snippet | An item told keepers to run as a lab-agent job, a route copied in when it worked | followed for 15 hours after its token answered 401; z3 and z5b lost | walleye keepers | ideal-agent decision 2026-11-18-instructions-name-intents; the retired routes table; lab-agent-route-free | **check** |
| 2026-11-18 | manual-fix | Sessions committed, reset or switched branches inside shared clones; lab-tools #165 and #170 were committed from a tree out of step with HEAD | #165 and #170 reverted other landings; lab-tools 0.15 to 0.17 shipped an old share helper; seen four times in one day | other sessions' landings; lab-tools users | ideal-agent decision 2026-11-18-sessions-write-in-their-own-worktree: the guard refuses git writes in a shared clone, branch makes a worktree | **hook** |
| 2026-11-18 | manual-fix | fresh and git reset --hard run by hand in the shared lab-tools clone | a session's uncommitted edits wiped twice in one day; size not measured | the lab-agent-token-path session | fresh and landit retired; worktrees of one's own | **hook** |
| 2026-11-18 | experiment-left | An old copy of the watcher unit left on lab-machine | not measured | not known yet | removed (lab-machine #127) | **none** |
| 2026-11-19 | script | walleye's host tests, each written for one case, re-derived osfact's model with grep and sed | 109 of 125 new .sh files carry logic; later converted to Rust | walleye; its Rust conversion | ideal-agent decision 2026-12-02-ask-the-model-raise-the-gap; practice 21 widened; the shell-logic measure each round | **practice** |
| 2026-11-19 | experiment-left | Old builders' cargo targets and images left in /tmp | /tmp (16 GB tmpfs) at 98%; the author freed 500+ GB | the author | ideal-agent decision 2026-11-19-large-outputs-on-disk (AGENT_BUILD) | **practice** |
| 2026-11-23 | hand-moved-value | Pins moved by hand in rhizoid's followers | rhizoid status: 55 checks, 2 behind, 13 moved by hand | the followers | ideal-agent decision 2026-11-23-rhizoid-plan-then-now-pins-only-by-bump | **practice** |
| 2026-11-23 | manual-fix | A stray lpoco-attended 0.45.4 installed by hand on the host | not measured | not known yet | the lpoco host's stray check (lab-tools #464) | **check** |
| 2026-11-23 | experiment-left | Twelve yes >/dev/null started to reproduce a flake, never killed | all 12 threads held for 4.5 hours; walleye's host timings from 12:09 to about 16:40 in doubt | the Top, who killed them; walleye's runs | docs decision 2026-11-23-a-try-ends-by-itself: systemd-run --user --collect -p RuntimeMaxSec, never a bare & or nohup | **practice** |
| 2026-11-24 | experiment-left | Five loop devices left by failed alpine container runs (lab-tools #429) | 5 loop slots held; waits on the author's root | the author's hands | nothing yet: docs item host-detach-stale-loop-devices open; ideal-agent decision 2026-12-03-cleanup-is-the-runs | **none** |
| 2026-11-28 | manual-fix | A check on walleye #1416 left stuck by hand; land could not re-run a completed run | a 122-minute stall, inside 252 of 454 idle minutes that waited on the hourly waker; seen again 2026-12-07 (conveyor #38) | the walleye lane | docs decision 2026-11-28-land-reruns-a-completed-stuck-run; docs item land-sees-a-completed-run-at-once (open) | **check** |
| 2026-12-01 | hand-moved-value | The device layer's last bump was a hand run of follow.sh | labs at 0.18.0 while docs was at 0.21.0; walleye's re-judge blocked for two turns | the walleye lane | nothing yet: docs item device-layer-pin-bumped-by-rhizoid open | **none** |
| 2026-12-01 | hand-moved-value | pkgver and sha512 typed into an APKBUILD, with a hand run of the Packages job | every release would have needed a hand bump; the recipe lagged main | the builder | lab-tools #697: the Packages job follows the release tag (docs item lab-tools-apks-follow-releases) | **none** |
| 2026-12-02 | experiment-left | Each run's build directory never emptied | 91 GB over 282 runs | the lab disk | ideal-agent decision 2026-12-02-a-run-leaves-nothing-of-its-own | **practice** |
| 2026-12-02 | copied-snippet | rust-ide-one's Makefile and licence check copied by hand from ideal-agent | not measured | not known yet | ikb items licence-check-generic, makefile-parts-generic; ideal-agent #151 | **none** |
| 2026-12-02 | copied-snippet | Each docs builder copies a bin/test-*.sh for its record | 12 copies | docs builders | nothing yet: docs item docs-record-tests-form open | **none** |
| 2026-12-02 | experiment-left | Five ended builders' scratchpads, and CARGO_TARGET_DIR set in a scratchpad | /tmp 100% full, 117 MB left; 13.3 GB across 5 sessions | the Top; the author's yes to delete | ideal-agent decision 2026-12-02-a-run-leaves-nothing-of-its-own; the patrol reads leftovers | **practice** |
| 2026-12-02 | hand-moved-value | The osfact version typed into two image tests, test comments and a research README | rhizoid's bump could not pass; 7 files refused | walleye; the bump | google-walleye-lab #1808, item walleye-osfact-version-one-place | **none** |
| 2026-12-03 | temporary-workaround | host-gpu.json plus LD_LIBRARY_PATH so nix's Zed found the host's Vulkan | shadowed host libraries for everything Zed starts; two stores, Zed and rust-analyzer installed twice; nix gc later freed 53.1 GiB; a reboot and five commands by the author | the lab machine; the author | rust-ide-one decisions 2026-12-07-rust-ide-one-is-an-arch-package, 2026-12-07-the-flake-is-retired-the-arch-package-is-the-one | **practice** |
| 2026-12-03 | experiment-left | A weekly user timer enabled by a hand-made link in timers.target.wants, with no teardown; later removed by a few commands in rust-ide-one's README block, not by a run with an end | a leftover gc root removed at retirement; the README removal disabled the timer and deleted its unit files but never cleared systemd's failed record, so on 2026-12-07 rust-ide-pin-move.timer still showed not-found, failed (Result: resources) to every reader of systemctl --failed | the author; the next reader of systemctl --failed; the Top, who cleared it on 2026-12-07 | removed with the flake (rust-ide-one item rust-ide-retire-nix-install); the failed record cleared by the Top with systemctl --user reset-failed on 2026-12-07 - no rust-ide unit is listed since | **practice** |
| 2026-12-03 | uncommitted-work | branch X && cd ... && ikb turn: the cd did not hold, so the author's turn was written into the shared clone's main and never committed | the author's words uncommitted for 4 days; the clone could not be pulled; the research landed without them | the author's record; the Top, which recovered it (rust-ide-one #47) | nothing yet: ideal-agent item ikb-in-shared-clone is open | **none** |
| 2026-12-03 | experiment-left | Agents opened IDE windows and left them | 5 zed processes from one run | the author, who saw them | ideal-agent decision 2026-12-03-cleanup-is-the-runs; practice 48 widened | **practice** |
| 2026-12-07 | uncommitted-work | Agent worktrees left with uncommitted changes after their sessions ended | on 2026-12-07: 47 agent worktrees, 14 older than 3 days, 13 of those with uncommitted changes (11 kernel worktrees wt-k-* at 14 days, 2 walleye at 14 and 16); 40 of 47 have no upstream branch; what they hold is not known yet | not known yet: whoever needs that work, or the disk | nothing yet: no owner or end is recorded for a worktree | **none** |

Ask: `tad q one-offs` (`--kind K`, `--guard G`)

### Where only a practice stood, they came back

```mermaid
timeline
    title A rule written, and the next one-off
    2026-11-19 : /tmp at 98% : decision large outputs on disk : practice 21 widened against shell logic
    2026-11-28 : a check stuck by hand stalls walleye 122 minutes : decision land re-runs a stuck run
    2026-12-02 : /tmp 100% full again, 13.3 GB of ended scratchpads : 109 of 125 new shell files carry logic : decision a run leaves nothing of its own
    2026-12-03 : five Zed windows left the next day : practice 48 widened : the author's turn stranded in a shared clone, past the git guard
    2026-12-07 : the stuck check again (conveyor #38) : the pin-move timer still failed in systemd : 13 worktrees with uncommitted work, owner unknown
```

*What to see: each rule was right and each was written; the act came back anyway. The guard that refuses git writes in a shared clone held for what it covers - the stranded turn went through `ikb`, which it does not cover.*

## 3. What was found

1. **A one-off is an act whose effect outlives it with no owner, no end and no record; a try differs only in having all three, declared when it is made**
2. **27 one-offs read off three bases: 22 with a counted cost, 17 of 22 paid by others than their maker; 12 have no guard today, 9 only a written practice, 3 a hook**
3. **The world measured marked shortcuts, not hand acts: TODOs live a median 18-173 days, many never removed; a forgotten flag and a hand deploy cost Knight 460 million dollars**
4. **The claim holds for what others can reach and is too strong for scratch that dies with its session; and it is not a habit trained away - one-offs came back wherever only a practice stood**

<details><summary>A one-off is an act whose effect outlives it with no owner, no end and no record; a try differs only in having all three, declared when it is made</summary>

*Asked:* What is a one-off, what are its kinds, and what separates it from a legitimate try?

Defined: a change or act whose effect lasts after the act, made with no owner who answers for it, no end at which it falls back or is removed, and no record another can find. It is defined by what reaches others, not by being done once: a scratch command whose effect dies with its session is not one. Eight kinds, as the one_offs table holds them: a script kept by chance, a manual fix to a running machine or clone, a temporary workaround with no end, an experiment left running, a hand edit of a generated or owned file, a value (pin, version, sum) typed by hand, a copied snippet, work left uncommitted where only one session sees it. A legitimate try has the same act and the three things declared at the moment it is made: practice 10's test kernel falls back by boot counting; docs' 2026-11-23-a-try-ends-by-itself runs a try as systemd-run --collect -p RuntimeMaxSec; a WORKAROUND(item) marker names its way out; an expiring feature flag (Hodgson) or a break-glass account (AWS) carries owner, expiry and log. The world agrees in other words: Fowler's snowflake is state reached by unrecorded hand changes; Google's toil is manual work with no enduring value; Cunningham's debt is code that no longer matches what was learned. The three missing things are not equal: no record makes the others unknowable, no end is what accrues the cost, no owner is why nobody pays it down.

*Material:* [research/there-is-no-one-offs/2026-12-07/](../../research/there-is-no-one-offs/2026-12-07/)

Ask: `tad q row --id what-a-one-off-is`

</details>

<details><summary>27 one-offs read off three bases: 22 with a counted cost, 17 of 22 paid by others than their maker; 12 have no guard today, 9 only a written practice, 3 a hook</summary>

*Asked:* Which acts in our records were one-offs - no owner, no end, no record - what did each cost later, who paid, what replaced it, and what stops it now?

Read at origin/main of ideal-agent, linux-phone-oco/docs and rust-ide-one, plus a live measure on grig (tad q one-offs). 27 cases from 2026-11-10 to 2026-12-07, by kind: experiment-left 9, manual-fix 7, hand-moved-value 4, copied-snippet 3, uncommitted-work 2, script 1, temporary-workaround 1. 22 have a cost the record counts: walleye #1416 stalled 122 minutes; twelve yes loops held every thread 4.5 hours; /tmp filled twice (98%, then 100% with 13.3 GB of five ended scratchpads); 91 GB of build dirs over 282 runs; 9 of 13 clones off main; 54 release runs failed unheard; 15 hours on a retired route lost z3 and z5b; nix gc freed 53.1 GiB after the GPU workaround; the author's turn stranded 4 days. Who paid is known for 22; in 17 of them it was someone other than the maker - another lane, the author's hands, the lab machine, the next reader - and in 5 the maker paid too (the builder, the session on duty). 15 are pain rows already (limits-nobody-owns 6, fact-kept-as-copies 5, model-not-askable 2, place-assumed 1, nearest-instruction-wins 1): a one-off is the act that plants those roots. Guards today: hook 3 (shared-clone git writes, stale reads), check 3, practice 9, none 12. Recurrence: where only a practice stood, the one-off came back - /tmp full on 11-19 and again on 12-02, shell logic after practice 21 (109 of 125 files), Zed windows a day after practice 48, the stuck check again on 12-07, the pin-move timer still failed in systemd on 12-07 after its file went. Where a hook stood, it held for what it covers; the stranded turn slipped past because ikb writes are not git writes. Live on 2026-12-07: 47 agent worktrees, 14 older than 3 days, 13 of those with uncommitted changes, 40 with no upstream branch - nobody can say whose they are or when they end.

*Material:* [research/there-is-no-one-offs/2026-12-07/](../../research/there-is-no-one-offs/2026-12-07/)

Ask: `tad q row --id one-offs-in-our-records`

</details>

<details><summary>The world measured marked shortcuts, not hand acts: TODOs live a median 18-173 days, many never removed; a forgotten flag and a hand deploy cost Knight 460 million dollars</summary>

*Asked:* How does the world name and measure one-offs, what do they cost, when are they right, and what is the strongest counter-view?

No field names the one-off itself; its neighbours do. Technical debt (Cunningham 1992, 2009; Fowler's quadrant): the gap between code and what is understood, prudent when deliberate and cheap to carry. Snowflake servers, pets and cattle, immutable infrastructure (Fowler 2012, Bias, Chad Fowler 2013): hand changes make a machine nobody can rebuild - replace, never mutate. Toil (Google SRE, 2016): manual, tactical work with no enduring value, capped at 50%; the automation chapter's ladder starts at a failover script in someone's home directory and calls free-form scripts a cholesterol of debt. Measured, for marked shortcuts in code: self-admitted debt sits in 2.4-31% of files and only 26-64% is ever removed (Potdar and Shihab 2014); removal 40.5-90.6%, 54.4% by its own author, median lifetime 18-173 days (Maldonado et al. 2017); 20-50% of removals were accidental and 8% were said in the commit (Zampetti et al. 2018); 17% of Uber's flags were stale (Piranha 2020). Knight Capital (SEC 2013): code unused since 2003, a reused flag and a hand deploy that missed one of eight servers with no second review - 4 million executions, over 460 million dollars in 45 minutes. Broken windows has qualified support (Leven et al. 2022, 29 developers; Spinellis et al. 2024). When a one-off is right: deliberate and prudent, time-boxed with an expiry (Hodgson's time bombs), owned (Piranha mails the flag's author), recorded (postmortem triggers, logged break-glass), a rung on the way to automation (Slimmon's do-nothing script), meant to be thrown away (Brooks). The counter-view: Chesterton's fence - a one-off may hold knowledge written nowhere else, so tearing it out blind is the same error; Hyrum's law - it gains dependents whatever it was meant to be. Both argue for making it legible, not for forbidding it. Not measured anywhere found: the lifetime of operational one-offs (hand fixes, run-once scripts).

*Material:* [research/there-is-no-one-offs/2026-12-07/](../../research/there-is-no-one-offs/2026-12-07/)

Ask: `tad q row --id one-offs-in-the-world`

</details>

<details><summary>The claim holds for what others can reach and is too strong for scratch that dies with its session; and it is not a habit trained away - one-offs came back wherever only a practice stood</summary>

*Asked:* Is the author's claim - one-offs are a destructive habit that costs oneself and others soon after - right as stated, too strong, or too weak?

Right on cost, for one class: every costly case of the 27 touched something another can reach - a shared clone, the RAM disk, a unit or timer, a loop device, a pin or version others read, a route others follow, a worktree with the only copy of work. Too strong as a ban: docs' 2026-11-18 census counted 97 tracked one-off scripts and 735 loose scratch scripts in 60 scratchpads, most with no recorded cost - those died with their session or grew into tools (build-wdt.sh became the PMIC watchdog series; way-back.sh went into lpoco-health suspend); Slimmon's do-nothing script and Brooks' throw-one-away make the first rough pass a rung, not a sin; Chesterton's fence and Hyrum's law say a one-off can hold knowledge and gain dependents, so blind removal is the same error. Too weak in one word, habit: the record does not show people who would not learn - it shows one-offs recurring after the practice against them was written (/tmp twice, shell logic after practice 21, Zed windows after 48, the stuck check), and holding only where a tool refused them at the moment of the act (the guard on shared-clone git writes). The habit is the tools': nothing asks for an owner and an end when a worktree, a unit, a timer or a pinned value is made. Restated: there are no one-offs on what others can reach - what a run makes that outlives it names its owner and its end when it is made, by the tool that makes it; scratch that dies with the session stays free.

*Material:* [research/there-is-no-one-offs/2026-12-07/](../../research/there-is-no-one-offs/2026-12-07/)

Ask: `tad q row --id the-no-one-offs-claim-weighed`

</details>

## 4. The decision

**No one-offs on what others can reach: what a run makes that outlives it names its owner and its end when it is made, by the tool that makes it; scratch that dies with the session stays free** (`2026-12-07-no-one-offs-on-what-others-can-reach`, 2026-12-07)

One takes the author's claim restated by its evidence. (1) A one-off is an act whose effect outlives it with no owner, no end and no record (what-a-one-off-is). (2) Anything a run makes that another can reach - a worktree, a unit or timer, a file in a shared place, a mount or loop device, a pinned value, a route in an instruction - names its owner and its end at the moment it is made, and the tool that makes it asks for them: branch for a worktree, systemd-run --collect with RuntimeMaxSec for a try, a WORKAROUND(item) marker for a workaround, a bump job for a pin, ikb for a record. (3) A check counts what names none, or whose owner has ended, as a sign for that owner; nothing is deleted blind. (4) Scratch that dies with its session - a command, a scratchpad file, a first rough script - stays free; when it is kept, it becomes a tool with an owner (practice 21's line). (5) An emergency act is allowed and becomes a record after, like a postmortem trigger. The first step is the reading that lets the check exist: a-made-thing-names-its-owner-and-end, proved by one_off_has_an_owner.rs.

*Why.* 27 cases in our records (one-offs-in-our-records): 22 with a counted cost, paid by someone other than the maker in 17 of the 22 whose payer is known; the costly ones all touched something shared. Where only a practice stood they came back (/tmp full twice, shell logic after practice 21, Zed windows after practice 48, the stuck check); where a hook refused the act they did not. The world agrees on the conditions of a safe one-off - owned, time-boxed, recorded (Hodgson's expiring toggles, Piranha mailing the flag's author, logged break-glass, postmortem triggers) - and its costliest case, Knight Capital, was a flag nobody owned and a hand deploy nobody recorded. The author, 2026-12-07: one-offs are a destructive habit of shooting yourself and others in the foot.

<details><summary>What was weighed and not chosen</summary>

A ban on all one-offs: the 735 scratch scripts mostly cost nothing, exploration needs a rough first pass (Brooks, Slimmon), and a ban pushes the act out of sight, which is the record lost. Another written practice alone: practices 10, 21, 24 and 48 already say it, and the record shows recurrence after each. Deleting leftovers automatically: Chesterton's fence - 13 worktrees hold uncommitted work that may be the only copy; removal waits on the owner (2026-12-02-a-run-leaves-nothing-of-its-own). A one-offs register people fill in by hand: that is state kept as text, typed after the fact by the one who forgot; the owner and end are known to the tool at the moment of making, so the tool records them. Time bombs on everything: only things with an end can expire; a bomb on a value that has an owner and a mover (a pin with its bump job) is noise.

</details>

*Binds:* ideal-agent (branch, the patrol's reading, practice 48's wording), linux-phone-oco/docs (a try ends by itself, already), ikb (its open item ikb-in-shared-clone), every role that makes something another can reach.

*Not now.* No ban on one-offs, no hand-kept register of them, no automatic deletion of what was left behind (it may hold the only copy of someone's work), and no expiry timers on things that already have an owner and a mover.

## 5. Next, and what proves each done

| Step | Proof |
|---|---|
| ideal-agent: what a run makes that outlives it - a worktree, a user unit or timer - names its owner (the session) and its end when it is made, by the tool that makes it (branch, systemd-run), and the patrol counts what names none or whose owner has ended | research/there-is-no-one-offs/2026-12-07/one_off_has_an_owner.rs passes in ideal-agent's tests on grig |
| The leftovers measured 2026-12-07 raised to their owners, nothing removed: 11 kernel worktrees wt-k-* and 2 walleye builder worktrees (14-16 days, uncommitted changes), and rust-ide-pin-move.timer held failed after its file was removed | each owner's answer recorded in its base; the patrol's next round finds none of these |

The failing test: [one_off_has_an_owner.rs](../../research/there-is-no-one-offs/2026-12-07/one_off_has_an_owner.rs). Ask: `tad q next --about there-is-no-one-offs`

## 6. Where it came from

*The author, 2026-12-07T16:01:05.963Z:* "two more composed researches: there-is-no-on-offs one offs are destructive habit of shooting yourself and others in a foot in near future. i think we have inough experience of our own to build this upon, but looking around in world could be informative too." (`tad q row --id 2026-12-07-160105-there-is-no-one-offs`)

<details><summary>The 21 sources, each with what was taken and the day it was read</summary>

- [SEC03-BP03 Establish emergency access process (AWS Well-Architected)](https://docs.aws.amazon.com/wellarchitected/2023-04-10/framework/sec_permissions_emergency_process.html) - Search result only, 2026-12-07: break-glass access through a dedicated identity, logged and alerted; an undocumented emergency path is an anti-pattern.
- [The History of Pets vs Cattle and How to Use the Analogy Properly](https://cloudscaling.com/blog/cloud-computing/the-history-of-pets-vs-cattle/) - Read 2026-12-07: pets are hand-raised and indispensable; cattle are made by automation and replaced at will.
- [Chesterton's Fence: A Lesson in Second Order Thinking](https://fs.blog/chestertons-fence/) - Read 2026-12-07 (the primary text could not be fetched): do not take down a fence until you know why it was put up.
- [Ward explains the debt metaphor (transcript)](https://c2wiki.gothdyke.mom/WardExplainsDebtMetaphor.html) - Read 2026-12-07 (transcript; the video did not render): debt is the gap between the code and what you have learned since; never in favour of writing code poorly.
- [The WyCash Portfolio Management System (OOPSLA '92 experience report)](https://c2.com/doc/oopsla92.html) - Read 2026-12-07: shipping first-time code is going into debt; the danger is debt not repaid - time on not-quite-right code is the interest.
- [Technical Debt Quadrant](https://martinfowler.com/bliki/TechnicalDebtQuadrant.html) - Read 2026-12-07: debt is reckless or prudent, deliberate or inadvertent; prudent deliberate debt can be right when its interest is low.
- [Snowflake Server](https://martinfowler.com/bliki/SnowflakeServer.html) - Read 2026-12-07: hand-applied patches make a server a unique snowflake nobody can reproduce; the cure is recipes in version control and no shell, so every change is logged.
- [Feature Toggles (aka Feature Flags)](https://martinfowler.com/articles/feature-toggles.html) - Read 2026-12-07: toggles are inventory with a carrying cost; a removal task filed when one is made, expiry dates, time bombs that fail the tests, a cap on their number.
- [Hyrum's Law](https://www.hyrumslaw.com/) - read 2026-12-02: with a sufficient number of users of an interface, all observable behaviours of the system will be depended on by somebody, whatever the contract promises - an implicit interface that constrains change. Read again 2026-12-07 (there-is-no-one-offs): so a behaviour meant to be temporary gains dependents too.
- [Immutable Servers (on Chad Fowler's Trash Your Servers and Burn Your Code)](https://www.infoq.com/news/2013/08/immutable-servers) - Read 2026-12-07 (Fowler's own post answered 404): never change a running node, replace it; servers accumulate change over time.
- [The Broken Windows Theory Applies to Technical Debt](https://arxiv.org/abs/2209.01549) - Abstract read 2026-12-07: in an experiment with 29 developers, high-debt code led them to re-implement rather than reuse and to add smells.
- [An Empirical Study On the Removal of Self-Admitted Technical Debt (ICSME 2017)](https://aserebre.win.tue.nl/ICSME2017.pdf) - Read 2026-12-07: of 5,733 removals in five projects, 40.5-90.6% of SATD removed, 54.4% by its own author; median lifetime 18.2-172.8 days.
- [Piranha: Reducing Feature Flag Debt at Uber (ICSE-SEIP 2020)](https://2020.icse-conferences.org/details/icse-2020-Software-Engineering-in-Practice/16/Piranha-Reducing-Feature-Flag-Debt-at-Uber) - Search result only, 2026-12-07: cleanup diffs for 1,381 stale flags (17% of all), sent to each flag's author; 65% landed unchanged.
- [An Exploratory Study on Self-Admitted Technical Debt (ICSME 2014)](https://ieeexplore.ieee.org/document/6976075) - Search result only, 2026-12-07: SATD in 2.4-31% of files; only 26.3-63.5% of it ever removed, in four projects.
- [SEC order In the Matter of Knight Capital Americas LLC, Release 34-70694](https://www.sec.gov/litigation/admin/2013/34-70694.pdf) - Read 2026-12-07: Power Peg code left unused since 2003; a reused flag and a hand deploy that missed one of eight servers, with no second review: 4 million executions in 45 minutes, over 460 million dollars lost.
- [Do-nothing scripting: the key to gradual automation](https://blog.danslimmon.com/2019/07/15/do-nothing-scripting-the-key-to-gradual-automation/) - Read 2026-12-07: a runbook becomes a script that prompts each step; each step is later replaced by code, lowering the activation energy for automating.
- [Broken Windows: Exploring the Applicability of a Controversial Theory on Code Quality](https://arxiv.org/abs/2410.13480) - Abstract read 2026-12-07: mining histories gives qualified support - developers match the quality of the file they change.
- [Eliminating Toil (Site Reliability Engineering, ch. 5)](https://sre.google/sre-book/eliminating-toil/) - Read 2026-12-07: toil is manual, repetitive, automatable, tactical, of no enduring value and growing linearly with the service; kept under 50% of an SRE's time.
- [The Evolution of Automation at Google (SRE book, ch. 7)](https://sre.google/sre-book/automation-at-google/) - Read 2026-12-07: the ladder from a failover script in an SRE's home directory to systems that need none; free-form turnup scripts became a cholesterol of technical debt.
- [Postmortem Culture: Learning from Failure (SRE book, ch. 15)](https://sre.google/sre-book/postmortem-culture/) - Read 2026-12-07: any on-call intervention - a rollback, a reroute - triggers a written, blameless postmortem with actions: the emergency act becomes a record.
- [Was Self-Admitted Technical Debt Removal a real Removal? (MSR 2018)](https://aserebre.win.tue.nl/MSR2018-Fiorella.pdf) - Read 2026-12-07: 20-50% of removed SATD vanished by accident with whole methods; only 8% of removals are acknowledged in the commit message.

</details>

