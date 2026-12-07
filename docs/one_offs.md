<!-- Generated from data/ by tad. Do not edit by hand. -->

# One Offs

<a id="shared-clone-writes"></a>
### shared-clone-writes

Kind
: manual-fix

Act
: Sessions committed, reset or switched branches inside shared clones; lab-tools #165 and #170 were committed from a tree out of step with HEAD

Seen
: 2026-11-18

Cost
: #165 and #170 reverted other landings; lab-tools 0.15 to 0.17 shipped an old share helper; seen four times in one day

Paid by
: other sessions' landings; lab-tools users

Replaced by
: ideal-agent decision 2026-11-18-sessions-write-in-their-own-worktree: the guard refuses git writes in a shared clone, branch makes a worktree

Guard
: hook

Where seen
: ideal-agent research shared-clones

Checked on
: 2026-12-07


<a id="clones-off-main"></a>
### clones-off-main

Kind
: experiment-left

Act
: Clones left detached, on a branch or behind after a session's try

Seen
: 2026-11-18

Cost
: 9 of 13 clones off main (docs 41 behind, surya-lab 34, walleye 153); launchers read stale files as main

Paid by
: launchers and coordinators

Replaced by
: ideal-agent decision 2026-11-19-roles-act-on-origin-main; the guard refuses reads behind origin/main; scripts/clones-check in the patrol

Guard
: hook

Pain
: stale-shared-clones-read-as-main

Where seen
: ideal-agent research shared-clones

Checked on
: 2026-12-07


<a id="uncommitted-work-reset-away"></a>
### uncommitted-work-reset-away

Kind
: manual-fix

Act
: fresh and git reset --hard run by hand in the shared lab-tools clone

Seen
: 2026-11-18

Cost
: a session's uncommitted edits wiped twice in one day; size not measured

Paid by
: the lab-agent-token-path session

Replaced by
: fresh and landit retired; worktrees of one's own

Guard
: hook

Where seen
: ideal-agent session log 2026-11-18-uncommitted-work-reset-away

Checked on
: 2026-12-07


<a id="turn-stranded-in-clone"></a>
### turn-stranded-in-clone

Kind
: uncommitted-work

Act
: branch X && cd ... && ikb turn: the cd did not hold, so the author's turn was written into the shared clone's main and never committed

Seen
: 2026-12-03

Cost
: the author's words uncommitted for 4 days; the clone could not be pulled; the research landed without them

Paid by
: the author's record; the Top, which recovered it (rust-ide-one #47)

Replaced by
: nothing yet: ideal-agent item ikb-in-shared-clone is open

Guard
: none

Where seen
: ideal-agent session log 2026-12-07-turn-stranded-in-clone

Checked on
: 2026-12-07


<a id="stuck-check-by-hand"></a>
### stuck-check-by-hand

Kind
: manual-fix

Act
: A check on walleye #1416 left stuck by hand; land could not re-run a completed run

Seen
: 2026-11-28

Cost
: a 122-minute stall, inside 252 of 454 idle minutes that waited on the hourly waker; seen again 2026-12-07 (conveyor #38)

Paid by
: the walleye lane

Replaced by
: docs decision 2026-11-28-land-reruns-a-completed-stuck-run; docs item land-sees-a-completed-run-at-once (open)

Guard
: check

Pain
: lanes-idle-waiting-on-the-waker

Where seen
: docs research flow-gaps-from-a-working-piece-to-the-phone; docs problem land-waits-on-a-completed-runs-stale-job

Checked on
: 2026-12-07


<a id="nix-gpu-workaround"></a>
### nix-gpu-workaround

Kind
: temporary-workaround

Act
: host-gpu.json plus LD_LIBRARY_PATH so nix's Zed found the host's Vulkan

Seen
: 2026-12-03

Cost
: shadowed host libraries for everything Zed starts; two stores, Zed and rust-analyzer installed twice; nix gc later freed 53.1 GiB; a reboot and five commands by the author

Paid by
: the lab machine; the author

Replaced by
: rust-ide-one decisions 2026-12-07-rust-ide-one-is-an-arch-package, 2026-12-07-the-flake-is-retired-the-arch-package-is-the-one

Guard
: practice

Where seen
: rust-ide-one research arch-package-how-it-stands; item rust-ide-retire-nix-install (done)

Checked on
: 2026-12-07


<a id="tmp-full-old-builds"></a>
### tmp-full-old-builds

Kind
: experiment-left

Act
: Old builders' cargo targets and images left in /tmp

Seen
: 2026-11-19

Cost
: /tmp (16 GB tmpfs) at 98%; the author freed 500+ GB

Paid by
: the author

Replaced by
: ideal-agent decision 2026-11-19-large-outputs-on-disk (AGENT_BUILD)

Guard
: practice

Where seen
: ideal-agent decision 2026-11-19-large-outputs-on-disk

Checked on
: 2026-12-07


<a id="tmp-full-scratchpads"></a>
### tmp-full-scratchpads

Kind
: experiment-left

Act
: Five ended builders' scratchpads, and CARGO_TARGET_DIR set in a scratchpad

Seen
: 2026-12-02

Cost
: /tmp 100% full, 117 MB left; 13.3 GB across 5 sessions

Paid by
: the Top; the author's yes to delete

Replaced by
: ideal-agent decision 2026-12-02-a-run-leaves-nothing-of-its-own; the patrol reads leftovers

Guard
: practice

Pain
: builds-fill-the-ram-disk

Where seen
: ideal-agent #144

Checked on
: 2026-12-07


<a id="agent-build-never-emptied"></a>
### agent-build-never-emptied

Kind
: experiment-left

Act
: Each run's build directory never emptied

Seen
: 2026-12-02

Cost
: 91 GB over 282 runs

Paid by
: the lab disk

Replaced by
: ideal-agent decision 2026-12-02-a-run-leaves-nothing-of-its-own

Guard
: practice

Where seen
: ideal-agent decision 2026-12-02-a-run-leaves-nothing-of-its-own

Checked on
: 2026-12-07


<a id="yes-loops-left-running"></a>
### yes-loops-left-running

Kind
: experiment-left

Act
: Twelve yes >/dev/null started to reproduce a flake, never killed

Seen
: 2026-11-23

Cost
: all 12 threads held for 4.5 hours; walleye's host timings from 12:09 to about 16:40 in doubt

Paid by
: the Top, who killed them; walleye's runs

Replaced by
: docs decision 2026-11-23-a-try-ends-by-itself: systemd-run --user --collect -p RuntimeMaxSec, never a bare & or nohup

Guard
: practice

Pain
: leftovers-of-ended-runs

Where seen
: docs decision 2026-11-23-a-try-ends-by-itself

Checked on
: 2026-12-07


<a id="loop-devices-left"></a>
### loop-devices-left

Kind
: experiment-left

Act
: Five loop devices left by failed alpine container runs (lab-tools #429)

Seen
: 2026-11-24

Cost
: 5 loop slots held; waits on the author's root

Paid by
: the author's hands

Replaced by
: nothing yet: docs item host-detach-stale-loop-devices open; ideal-agent decision 2026-12-03-cleanup-is-the-runs

Guard
: none

Pain
: leftovers-of-ended-runs

Where seen
: docs item host-detach-stale-loop-devices

Checked on
: 2026-12-07


<a id="watcher-unit-copy"></a>
### watcher-unit-copy

Kind
: experiment-left

Act
: An old copy of the watcher unit left on lab-machine

Seen
: 2026-11-18

Cost
: not measured

Paid by
: not known yet

Replaced by
: removed (lab-machine #127)

Guard
: none

Pain
: leftovers-of-ended-runs

Where seen
: docs session log 2026-11-24-the-old-watcher-unit-copy-leaves-lab-machine

Checked on
: 2026-12-07


<a id="stray-attended"></a>
### stray-attended

Kind
: manual-fix

Act
: A stray lpoco-attended 0.45.4 installed by hand on the host

Seen
: 2026-11-23

Cost
: not measured

Paid by
: not known yet

Replaced by
: the lpoco host's stray check (lab-tools #464)

Guard
: check

Pain
: leftovers-of-ended-runs

Where seen
: docs session log 2026-11-26-host-stray-lpoco-programs-named-and-taken-off

Checked on
: 2026-12-07


<a id="zed-windows-left"></a>
### zed-windows-left

Kind
: experiment-left

Act
: Agents opened IDE windows and left them

Seen
: 2026-12-03

Cost
: 5 zed processes from one run

Paid by
: the author, who saw them

Replaced by
: ideal-agent decision 2026-12-03-cleanup-is-the-runs; practice 48 widened

Guard
: practice

Where seen
: ideal-agent decision 2026-12-03-cleanup-is-the-runs

Checked on
: 2026-12-07


<a id="pins-moved-by-hand"></a>
### pins-moved-by-hand

Kind
: hand-moved-value

Act
: Pins moved by hand in rhizoid's followers

Seen
: 2026-11-23

Cost
: rhizoid status: 55 checks, 2 behind, 13 moved by hand

Paid by
: the followers

Replaced by
: ideal-agent decision 2026-11-23-rhizoid-plan-then-now-pins-only-by-bump

Guard
: practice

Pain
: pins-with-no-mover

Where seen
: note rhizoid-coordinator-pins-pushed-decision.md; rhizoid #39, #41, #43

Checked on
: 2026-12-07


<a id="device-layer-follow-by-hand"></a>
### device-layer-follow-by-hand

Kind
: hand-moved-value

Act
: The device layer's last bump was a hand run of follow.sh

Seen
: 2026-12-01

Cost
: labs at 0.18.0 while docs was at 0.21.0; walleye's re-judge blocked for two turns

Paid by
: the walleye lane

Replaced by
: nothing yet: docs item device-layer-pin-bumped-by-rhizoid open

Guard
: none

Pain
: device-layer-pin-behind

Where seen
: docs item device-layer-pin-bumped-by-rhizoid

Checked on
: 2026-12-07


<a id="version-typed-into-tests"></a>
### version-typed-into-tests

Kind
: hand-moved-value

Act
: The osfact version typed into two image tests, test comments and a research README

Seen
: 2026-12-02

Cost
: rhizoid's bump could not pass; 7 files refused

Paid by
: walleye; the bump

Replaced by
: google-walleye-lab #1808, item walleye-osfact-version-one-place

Guard
: none

Pain
: versions-copied-into-tests

Where seen
: google-walleye-lab #1806, #1808

Checked on
: 2026-12-07


<a id="pkgver-typed-by-hand"></a>
### pkgver-typed-by-hand

Kind
: hand-moved-value

Act
: pkgver and sha512 typed into an APKBUILD, with a hand run of the Packages job

Seen
: 2026-12-01

Cost
: every release would have needed a hand bump; the recipe lagged main

Paid by
: the builder

Replaced by
: lab-tools #697: the Packages job follows the release tag (docs item lab-tools-apks-follow-releases)

Guard
: none

Pain
: apk-version-bumped-by-hand

Where seen
: lab-tools #695, #697

Checked on
: 2026-12-07


<a id="makefile-copied"></a>
### makefile-copied

Kind
: copied-snippet

Act
: rust-ide-one's Makefile and licence check copied by hand from ideal-agent

Seen
: 2026-12-02

Cost
: not measured

Paid by
: not known yet

Replaced by
: ikb items licence-check-generic, makefile-parts-generic; ideal-agent #151

Guard
: none

Pain
: licence-check-and-makefile-copied

Where seen
: ideal-agent #151

Checked on
: 2026-12-07


<a id="record-tests-copied"></a>
### record-tests-copied

Kind
: copied-snippet

Act
: Each docs builder copies a bin/test-*.sh for its record

Seen
: 2026-12-02

Cost
: 12 copies

Paid by
: docs builders

Replaced by
: nothing yet: docs item docs-record-tests-form open

Guard
: none

Pain
: record-tests-copied-as-shell

Where seen
: docs #1204; ideal-agent #140

Checked on
: 2026-12-07


<a id="shell-tests-re-derive-the-model"></a>
### shell-tests-re-derive-the-model

Kind
: script

Act
: walleye's host tests, each written for one case, re-derived osfact's model with grep and sed

Seen
: 2026-11-19

Cost
: 109 of 125 new .sh files carry logic; later converted to Rust

Paid by
: walleye; its Rust conversion

Replaced by
: ideal-agent decision 2026-12-02-ask-the-model-raise-the-gap; practice 21 widened; the shell-logic measure each round

Guard
: practice

Pain
: shell-tests-re-derive-osfact-model

Where seen
: ideal-agent research agents-route-around-the-model

Checked on
: 2026-12-07


<a id="retired-route-in-an-item"></a>
### retired-route-in-an-item

Kind
: copied-snippet

Act
: An item told keepers to run as a lab-agent job, a route copied in when it worked

Seen
: 2026-11-18

Cost
: followed for 15 hours after its token answered 401; z3 and z5b lost

Paid by
: walleye keepers

Replaced by
: ideal-agent decision 2026-11-18-instructions-name-intents; the retired routes table; lab-agent-route-free

Guard
: check

Pain
: retired-route-followed

Where seen
: ideal-agent research instructions-drift

Checked on
: 2026-12-07


<a id="watch-restarted-by-hand"></a>
### watch-restarted-by-hand

Kind
: manual-fix

Act
: devlab-watch restarted by hand after each landing

Seen
: 2026-11-17

Cost
: 9 restarts in one day

Paid by
: the session on duty

Replaced by
: the lpoco host watcher units (docs session log 2026-11-18-lab-tools-builder-host-watchers)

Guard
: none

Where seen
: docs problems watch-restarted-by-hand

Checked on
: 2026-12-07


<a id="org-setting-nobody-owned"></a>
### org-setting-nobody-owned

Kind
: manual-fix

Act
: An organisation setting left as it was by hand: Actions could not open pull requests

Seen
: 2026-11-10

Cost
: 54 failed release runs, unheard, over two days

Paid by
: docs releases

Replaced by
: permitted for the repository (handled 2026-11-12)

Guard
: none

Where seen
: docs problem actions-could-not-open-pull-requests

Checked on
: 2026-12-07


<a id="release-merged-outside-land"></a>
### release-merged-outside-land

Kind
: manual-fix

Act
: land --release was silent, so a builder merged with gh pr merge outside land

Seen
: 2026-11-17

Cost
: not measured

Paid by
: not known yet

Replaced by
: nothing recorded

Guard
: none

Where seen
: docs problem land-release-silent

Checked on
: 2026-12-07


<a id="worktrees-left-with-changes"></a>
### worktrees-left-with-changes

Kind
: uncommitted-work

Act
: Agent worktrees left with uncommitted changes after their sessions ended

Seen
: 2026-12-07

Cost
: on 2026-12-07: 47 agent worktrees, 14 older than 3 days, 13 of those with uncommitted changes (11 kernel worktrees wt-k-* at 14 days, 2 walleye at 14 and 16); 40 of 47 have no upstream branch; what they hold is not known yet

Paid by
: not known yet: whoever needs that work, or the disk

Replaced by
: nothing yet: no owner or end is recorded for a worktree

Guard
: none

Where seen
: research/there-is-no-one-offs/2026-12-07/measure.txt

Checked on
: 2026-12-07


<a id="pin-move-timer"></a>
### pin-move-timer

Kind
: experiment-left

Act
: A weekly user timer enabled by a hand-made link in timers.target.wants, with no teardown; later removed by a few commands in rust-ide-one's README block, not by a run with an end

Seen
: 2026-12-03

Cost
: a leftover gc root removed at retirement; the README removal disabled the timer and deleted its unit files but never cleared systemd's failed record, so on 2026-12-07 rust-ide-pin-move.timer still showed not-found, failed (Result: resources) to every reader of systemctl --failed

Paid by
: the author; the next reader of systemctl --failed; the Top, who cleared it on 2026-12-07

Replaced by
: removed with the flake (rust-ide-one item rust-ide-retire-nix-install); the failed record cleared by the Top with systemctl --user reset-failed on 2026-12-07 - no rust-ide unit is listed since

Guard
: practice

Where seen
: rust-ide-one decision 2026-12-03-pin-move-weekly; research/there-is-no-one-offs/2026-12-07/measure.txt; the Top's message of 2026-12-07

Checked on
: 2026-12-07
