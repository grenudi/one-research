<!-- Generated from data/ by tad. Do not edit by hand. -->

# Pains

<a id="shell-tests-re-derive-osfact-model"></a>
### Walleye host tests re-read osfact's parts by grep and sed

What
: Walleye host tests re-read osfact's parts by grep and sed. 15 host tests parse parts' TOML and 45 of 170 touch osfact's model. The Debian test (#1774) is a copy of the Alpine one (#1518).

Where seen
: ideal-agent #136; ideal-agent research agents-route-around-the-model; docs #1200; docs research typed-system-relations-osfact-is-the-model; decision 2026-12-02-system-relations-are-osfact-s-typed-model; open items osfact-model-askable, walleye-profile-tests-ask-osfact, osfact-composition-as-data, osfact-verify-root.

Root
: model-not-askable

Seen
: 2026-12-02


<a id="osfact-check-blind-to-what-an-init-reads"></a>
### `osfact check` said ok on Debian for a part whose file only OpenRC reads (etc/conf.d/dnsmasq); a 60-line script's grep found the gap

What
: `osfact check` said ok on Debian for a part whose file only OpenRC reads (etc/conf.d/dnsmasq); a 60-line script's grep found the gap.

Where seen
: lab-tools #717 (the failing test, osfact/tests/init_reads.rs); open items osfact-check-sees-a-distribution-gap, osfact-check-knows-init-files, osfact-file-names-its-reader.

Root
: model-not-askable

Seen
: 2026-12-02


<a id="no-record-of-what-tools-model"></a>
### No record said what a tool models or how to ask it, so agents read files and guessed

What
: No record said what a tool models or how to ask it, so agents read files and guessed. The tools table now has one row (osfact); ten lab-tools tools are still unrecorded.

Where seen
: practice 46-ways-in-instructions-specifics-by-asking; ideal-agent decision 2026-12-02-ways-in-instructions-specifics-by-asking; docs #1204, #1207; items docs-tools-record (done), osfact-tools-record (done), lab-tools-tools-records (open).

Root
: model-not-askable

Seen
: 2026-12-02


<a id="record-tests-copied-as-shell"></a>
### docs has no Rust home for record tests, so each builder copies `bin/test-*.sh` (12 today)

What
: docs has no Rust home for record tests, so each builder copies `bin/test-*.sh` (12 today). The newest came in the PR that built the tools table.

Where seen
: docs #1204; ideal-agent #140; ideal-agent session log 2026-12-02-first-case-after-practice-21-reworded; docs item docs-record-tests-form (open).

Root
: model-not-askable

Seen
: 2026-12-02


<a id="rust-edited-as-text"></a>
### In 400 transcripts: 447 `sed -i` on .rs, 287 edits, 1075 cargo runs, 0 language-server calls

What
: In 400 transcripts: 447 `sed -i` on .rs, 287 edits, 1075 cargo runs, 0 language-server calls. On an ambiguous name a text rename gave 20 hits against 4 real ones.

Where seen
: ideal-agent research how-agents-write-rust-now; rust-ide-one research rust-ide-rename-measured; rust-ide-one decision 2026-12-02-one-rust-ide-zed-base-agents-through-its-language-server.

Root
: model-not-askable

Seen
: 2026-12-02


<a id="osfact-compares-paths-as-strings"></a>
### `/etc//x` and `/etc/x` pass as two files

What
: `/etc//x` and `/etc/x` pass as two files.

Where seen
: docs item osfact-repeated-paths-by-components (open), left by lab-tools #629.

Root
: model-not-askable

Seen
: 2026-12-01


<a id="composition-typo-drops-proven-runs-silently"></a>
### A misspelt distribution drops its table and the device's proven runs vanish without a word

What
: A misspelt distribution drops its table and the device's proven runs vanish without a word.

Where seen
: docs item osfact-composition-unknown-distribution-refused (open), left by lab-tools #727.

Root
: model-not-askable

Seen
: 2026-12-02


<a id="device-data-says-nothing-of-the-display"></a>
### The panel reports 62x110 mm to DRM, but osfact's data held no display fact, and the author saw an unreadable console on runs 21 and 28

What
: The panel reports 62x110 mm to DRM, but osfact's data held no display fact, and the author saw an unreadable console on runs 21 and 28. Cured by reading the size on the device at boot.

Where seen
: docs research console-readable-inside; decision 2026-12-01-console-scale-from-the-panels-own-size-at-boot; walleye research walleye-proven-2-root-run-28-author-witness-console-font-not-activated.

Root
: model-not-askable

Seen
: 2026-12-01


<a id="manifest-has-no-key-for-the-fact"></a>
### device.toml refuses unknown keys, so facts lived in WALLEYE_TRY_* variables

What
: device.toml refuses unknown keys, so facts lived in WALLEYE_TRY_* variables. On 12-02 a `[proven]` table was refused by lpoco-lab 0.59.25, and the list went into a shell file.

Where seen
: note walleye-to-orchestration-manifest-keys.md; docs decisions 2026-11-19-attended-keys-in-the-manifest, 2026-11-28-osfact-s-tables-in-device-toml-are-read-and; walleye decision 2026-12-02-walleye-one-proven-parts-list-in-the-pack-env.

Root
: model-not-askable

Seen
: 2026-11-19


<a id="versions-copied-into-tests"></a>
### Two image tests asserted the osfact pin was exactly 0.26.4, and the tag name sat in test comments and a research README, so rhizoid's bump could not pass

What
: Two image tests asserted the osfact pin was exactly 0.26.4, and the tag name sat in test comments and a research README, so rhizoid's bump could not pass.

Where seen
: google-walleye-lab #1806; item walleye-osfact-version-one-place; #1808 (0.26.4 -> 0.31.0).

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="tools-row-carries-a-version"></a>
### The osfact row's `about` says "tag osfact-v0.30.2" and its `ask` says what is "not yet at the tag"; the latest tag is osfact-v0.31.1

What
: The osfact row's `about` says "tag osfact-v0.30.2" and its `ask` says what is "not yet at the tag"; the latest tag is osfact-v0.31.1.

Where seen
: docs data/tools.json; lab-tools osfact/CHANGELOG.md.

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="proven-parts-typed-per-pack-script"></a>
### proven/2's pack.sh typed its own `--with` and lacked health/awake, which cost run 28

What
: proven/2's pack.sh typed its own `--with` and lacked health/awake, which cost run 28. The stopgap is one list in a shell test file.

Where seen
: walleye decision 2026-12-02-walleye-one-proven-parts-list-in-the-pack-env; research walleye-proven-2-root-run-28-wakelock-file-exists-awake-not-in-pack.

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="device-cannot-name-the-proving-run"></a>
### A device could not say which run proved a commons part (health/suite, health/awake, console/readable)

What
: A device could not say which run proved a commons part (health/suite, health/awake, console/readable).

Where seen
: google-walleye-lab #1792; walleye research walleye-osfact-cannot-name-a-commons-parts-run; lab-tools #727; osfact 0.31.0; walleye #1809.

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="root-names-another-kernel-than-the-list"></a>
### proven/1's root composed topic/pmic-wdt-wake-in-suspend, not the proven list's kernel (run 26)

What
: proven/1's root composed topic/pmic-wdt-wake-in-suspend, not the proven list's kernel (run 26). In run 27 the check read the release string and tripped on the scm suffix.

Where seen
: walleye item walleye-proven-1-root-names-the-wrong-kernel-topic (open); research walleye-proven-1-root-suite-reports-unhealthy-14-of-41, walleye-run-27-composed-base-reads-the-scm-suffix.

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="device-layer-pin-behind"></a>
### The labs pinned docs' device layer at 0.18.0 while docs was at 0.21.0

What
: The labs pinned docs' device layer at 0.18.0 while docs was at 0.21.0. Walleye sat blocked two turns, and the last bump was a hand run of follow.sh.

Where seen
: docs item device-layer-pin-bumped-by-rhizoid (open); walleye item walleye-device-layer-to-docs-0-21-0.

Root
: fact-kept-as-copies

Seen
: 2026-12-01


<a id="docs-idealkb-pin-behind"></a>
### docs' idealkb.toml says 0.25.0; the others say 0.31.1

What
: docs' idealkb.toml says 0.25.0; the others say 0.31.1. Its comment says a "weekly" pin job, while the ikb reflection says hourly. The reason is not known yet.

Where seen
: docs idealkb.toml; ideal-agent #154.

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="pins-with-no-mover"></a>
### rhizoid status showed 55 checks, 2 behind and 13 moved by hand

What
: rhizoid status showed 55 checks, 2 behind and 13 moved by hand. Four pin kinds had four movers, and nothing moved Cargo tool pins (walleye's lpoco-attended at 0.41.0, latest 0.44.3).

Where seen
: note rhizoid-coordinator-pins-pushed-decision.md, which names decision 2026-11-23-every-pin-one-pushed-mover in git-rhizoid.github.io (not verified in that base); rhizoid #39, #41, #43.

Root
: fact-kept-as-copies

Seen
: 2026-11-23


<a id="pin-and-fixtures-move-together"></a>
### rhizoid's bump lab-tools #472 failed because attended's fixtures had to move with its manifest pin

What
: rhizoid's bump lab-tools #472 failed because attended's fixtures had to move with its manifest pin.

Where seen
: docs item attended-pin-manifest-0-53 (dropped, carried).

Root
: fact-kept-as-copies

Seen
: 2026-11-27


<a id="family-list-repeated-per-member"></a>
### After release #499 four family members stayed at 0.54.5 while the rest went to 0.54.6, and main was red

What
: After release #499 four family members stayed at 0.54.5 while the rest went to 0.54.6, and main was red.

Where seen
: docs item release-family-version-group-skipped-members; lab-tools #503; decisions 2026-11-18-every-lpoco-family-member-lists-the-others-in, 2026-11-28-every-family-member-includes-osfact.

Root
: fact-kept-as-copies

Seen
: 2026-11-28


<a id="apk-version-bumped-by-hand"></a>
### pkgver and sha512 were typed by hand before the Packages job followed the release tag

What
: pkgver and sha512 were typed by hand before the Packages job followed the release tag.

Where seen
: lab-tools #695, #697; docs items lpoco-console-scale-delivered, lab-tools-apks-follow-releases.

Root
: fact-kept-as-copies

Seen
: 2026-12-01


<a id="patches-and-claims-are-copies"></a>
### docs/upstream/*.patch are copies tied to no branch tip; upstream-queue/ was byte-equal to docs upstream/; a "PMIC bite" claim copied from a PR title was really 

What
: docs/upstream/*.patch are copies tied to no branch tip; upstream-queue/ was byte-equal to docs upstream/; a "PMIC bite" claim copied from a PR title was really an APSS bite.

Where seen
: note reflection-upstreams.md; docs research structure-review-what-is; decision 2026-11-23-structure-kernel-topics-and-integration.

Root
: fact-kept-as-copies

Seen
: 2026-11-23


<a id="same-words-in-several-records"></a>
### The same facts sat in an item note, a research row and a session log

What
: The same facts sat in an item note, a research row and a session log. Coordinators copied the author's words and cross-lane decisions into item notes by hand, and his turns lived in an ocoeco place.

Where seen
: notes reflection-surya.md, reflection-walleye.md; ideal-agent #147; decision 2026-12-02-the-authors-words-live-with-the-work; ikb #114 (`ikb turn`, v0.28.0).

Root
: fact-kept-as-copies

Seen
: 2026-11-23


<a id="followers-listed-twice"></a>
### ikb `consumers` holds 8, docs `rhizoid.graph.toml` [[slice]] followers holds 4

What
: ikb `consumers` holds 8, docs `rhizoid.graph.toml` [[slice]] followers holds 4.

Where seen
: observed on main 2026-12-02, no record raises it (research/one/2026-12-02/retrospective.md)

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="licence-check-and-makefile-copied"></a>
### rust-ide-one copied its Makefile by hand from ideal-agent

What
: rust-ide-one copied its Makefile by hand from ideal-agent.

Where seen
: ikb items licence-check-generic, makefile-parts-generic; ideal-agent #151.

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="notify-writer-kept-as-a-copy"></a>
### a chosen copy

What
: a chosen copy.

Where seen
: docs decision 2026-12-02-devlab-keeps-its-publish-only-notify-copy; item notify-one-copy (dropped).

Root
: fact-kept-as-copies

Seen
: 2026-12-02


<a id="tools-assume-the-base-is-the-root"></a>
### follow.sh, check-own.sh, update-pins.sh, ikb and tad each assumed a base at the repository root

What
: follow.sh, check-own.sh, update-pins.sh, ikb and tad each assumed a base at the repository root. The key went into idealkb.toml, then moved to tad.toml the same day.

Where seen
: ikb decisions 2026-12-02-a-base-may-live-in-a-folder, 2026-12-02-the-base-key-is-tads; ikb #121 (v0.30.0), #123 (v0.31.0), #125 (v0.31.1); tad-engine #95 (tad 0.8.0).

Root
: place-assumed

Seen
: 2026-12-02


<a id="readme-still-says-data"></a>
### rust-ide-one's README header says "tad base (data/, through ikb)" while the base is in knowledge-base/

What
: rust-ide-one's README header says "tad base (data/, through ikb)" while the base is in knowledge-base/.

Where seen
: observed on main 2026-12-02, no record raises it (research/one/2026-12-02/retrospective.md)

Root
: place-assumed

Seen
: 2026-12-02


<a id="worktrees-and-run-output-in-two-homes"></a>
### 138 linked worktrees on 11-19, about 20 `wt-*` beside the clones, run logs at the top of ~/Projects

What
: 138 linked worktrees on 11-19, about 20 `wt-*` beside the clones, run logs at the top of ~/Projects. Leases stuck held three times after a keeper removed its worktree first.

Where seen
: notes reflection-walleye.md, reflection-orchestration.md, reflection-ideal-agent.md; docs decision 2026-11-23-structure-lab-machine-homes; ideal-agent decision 2026-11-23-structure-homes-held-by-ideal-agent.

Root
: place-assumed

Seen
: 2026-11-23


<a id="stale-shared-clones-read-as-main"></a>
### 9 of 13 clones were off main, docs detached 41 behind

What
: 9 of 13 clones were off main, docs detached 41 behind. The figure of 200 of 333 role starts re-reading the brief from a stale clone comes from the reflection (not verified as a row).

Where seen
: ideal-agent research shared-clones; decision 2026-11-19-roles-act-on-origin-main.

Root
: place-assumed

Seen
: 2026-11-18


<a id="outgoing-series-in-three-homes"></a>
### Series landed in research/ because the first one did and the record accepted any path; the author could not find walleye's patches

What
: Series landed in research/ because the first one did and the record accepted any path; the author could not find walleye's patches.

Where seen
: docs research how-outgoing-series-got-two-homes; decision 2026-11-20-outgoing-items-live-in-upstream; ikb item material-and-file-have-a-home.

Root
: place-assumed

Seen
: 2026-11-20


<a id="go-erased-and-wait-misread"></a>
### Re-entering an item with `ikb backlog` replaced the row and dropped the go; "waits on author" was read as a block

What
: Re-entering an item with `ikb backlog` replaced the row and dropped the go; "waits on author" was read as a block. It cost an attended window.

Where seen
: notes reflection-orchestration.md, reflection-surya.md; docs decision 2026-11-23-structure-go-is-its-own-record; ikb items go-as-a-record, go-names-its-image (#112).

Root
: state-as-text

Seen
: 2026-11-22


<a id="report-written-from-memory"></a>
### A coordinator told the Top "done" when a builder had only started

What
: A coordinator told the Top "done" when a builder had only started. The structure review first counted 2,138 branches where GitHub held 68.

Where seen
: note reflection-walleye.md; docs research structure-review-what-is; practices 25 and 39.

Root
: state-as-text

Seen
: 2026-11-23


<a id="checks-expect-typed-values"></a>
### Checks carried values typed from memory, and a self-test used typed partition rows

What
: Checks carried values typed from memory, and a self-test used typed partition rows.

Where seen
: docs decision 2026-11-23-a-check-names-its-source-as-a-row-a-doc-or-captured-text; lab-tools #364; walleye item walleye-bootchain-selftest-real-partitions.

Root
: state-as-text

Seen
: 2026-11-23


<a id="run-took-a-stale-build-file"></a>
### A run could take an image from a file in walleye-build rather than by sha256

What
: A run could take an image from a file in walleye-build rather than by sha256. Image composition lived in script comments; the board dts had 6 lab variants and config 10 fragments.

Where seen
: walleye item walleye-run-uses-ensured-image-not-build-file; docs research walleye-kernel-work-what-is-2026-11-29; decision 2026-11-29-walleye-kernel-work-in-topics-one-proven-list.

Root
: state-as-text

Seen
: 2026-11-24


<a id="health-run-on-the-wrong-system"></a>
### The proven/1 health procedure's shell was the ramdisk's telnet and the root was never entered (runs 24, 25); suite, health and watch could not name a connection

What
: The proven/1 health procedure's shell was the ramdisk's telnet and the root was never entered (runs 24, 25); suite, health and watch could not name a connection.

Where seen
: walleye research walleye-proven-1-health-shell-is-the-ramdisks-root-never-entered; lab-tools #731; docs item lpoco-lab-suite-health-watch-take-a-connection.

Root
: state-as-text

Seen
: 2026-12-02


<a id="recording-fails-on-typed-values"></a>
### 41 of 240 `tad r` calls failed (17%): doubled project prefix, a brief one character over, apostrophes in inline SQL

What
: 41 of 240 `tad r` calls failed (17%): doubled project prefix, a brief one character over, apostrophes in inline SQL.

Where seen
: note ikb-friction-measure.md (a measure, not a base row).

Root
: state-as-text

Seen
: 2026-11-17


<a id="service-written-for-one-init"></a>
### lpoco-awake existed only as a systemd unit and its check asked systemctl, so walleye's OpenRC root failed both awake checks (runs 26, 27)

What
: lpoco-awake existed only as a systemd unit and its check asked systemctl, so walleye's OpenRC root failed both awake checks (runs 26, 27).

Where seen
: walleye research walleye-root-awake-has-no-openrc-form; lab-tools #715; docs item lpoco-awake-openrc.

Root
: once-per-variant

Seen
: 2026-12-02


<a id="packages-written-for-one-format"></a>
### lpoco-health, console-scale and neard had only APKBUILDs, and lab/usb-access writes OpenRC-shaped files

What
: lpoco-health, console-scale and neard had only APKBUILDs, and lab/usb-access writes OpenRC-shaped files.

Where seen
: docs research debian-as-walleye-base-measured; decision 2026-12-02-walleye-debian-beside-alpine-first-on-a-measure; lab-tools #719.

Root
: once-per-variant

Seen
: 2026-12-02


<a id="hand-glue-for-package-scripts"></a>
### The profile copied what install scripts would do; an empty machine-id stopped dbus

What
: The profile copied what install scripts would do; an empty machine-id stopped dbus.

Where seen
: docs decision 2026-11-30-osfact-runs-package-scripts-under-qemu-user-in-a-user-namespace; walleye research walleye-messagebus-run-reads-empty-machine-id.

Root
: once-per-variant

Seen
: 2026-11-30


<a id="builds-fill-the-ram-disk"></a>
### /tmp (16 GB) was 100% full with 13.3 GB from five ended builder scratchpads

What
: /tmp (16 GB) was 100% full with 13.3 GB from five ended builder scratchpads. ~/.cache/agent-build holds 91 GB over 282 runs and nothing empties it.

Where seen
: ideal-agent #144; decision 2026-12-02-a-run-leaves-nothing-of-its-own.

Root
: limits-nobody-owns

Seen
: 2026-12-02


<a id="leftovers-of-ended-runs"></a>
### Stale loop devices, an old watcher unit copy, a stray lpoco-attended 0.45.4, load nobody owned

What
: Stale loop devices, an old watcher unit copy, a stray lpoco-attended 0.45.4, load nobody owned.

Where seen
: docs items host-detach-stale-loop-devices, host-stray-attended (lab-tools #464); log 2026-11-24-the-old-watcher-unit-copy-leaves-lab-machine; decision 2026-11-23-a-try-ends-by-itself.

Root
: limits-nobody-owns

Seen
: 2026-11-23


<a id="lanes-idle-waiting-on-the-waker"></a>
### 515 of 1460 minutes idle (35%); 55% of the long gaps ended only when the hourly waker ran; a 122-minute stall on #1416

What
: 515 of 1460 minutes idle (35%); 55% of the long gaps ended only when the hourly waker ran; a 122-minute stall on #1416.

Where seen
: docs research flow-gaps-from-a-working-piece-to-the-phone; decision 2026-11-28-a-hand-off-starts-on-the-report.

Root
: limits-nobody-owns

Seen
: 2026-11-28


<a id="tokens-short"></a>
### One agent at a time across the project

What
: One agent at a time across the project.

Where seen
: docs decision 2026-11-24-one-agent-at-a-time.

Root
: limits-nobody-owns

Seen
: 2026-11-23


<a id="land-conflicts-on-generated-files"></a>
### Every PR committed rendered pages, so two landings minutes apart conflicted; walleye replayed six times by hand

What
: Every PR committed rendered pages, so two landings minutes apart conflicted; walleye replayed six times by hand. This is partly R2, since a derived copy was committed.

Where seen
: notes reflection-walleye.md, reflection-ikb.md; docs decision 2026-11-23-structure-rendered-pages-not-committed.

Root
: limits-nobody-owns

Seen
: 2026-11-22


<a id="retired-route-followed"></a>
### An item named the lab-agent job route; keepers followed it 15 hours after its token answered 401 and lost z3 and z5b

What
: An item named the lab-agent job route; keepers followed it 15 hours after its token answered 401 and lost z3 and z5b.

Where seen
: ideal-agent research instructions-drift; decision 2026-11-18-instructions-name-intents.

Root
: nearest-instruction-wins

Seen
: 2026-11-18


<a id="briefs-restate-and-carry-specifics"></a>
### 49% of the agent folder restated ideal-agent, two briefs contradicted it, and the patrol ran an old stored copy

What
: 49% of the agent folder restated ideal-agent, two briefs contradicted it, and the patrol ran an old stored copy.

Where seen
: ideal-agent research domain-layer, stored-starts; practice 46.

Root
: nearest-instruction-wins

Seen
: 2026-11-17


<a id="release-timing-and-renames-ripple"></a>
### A bump fetched a 404 because the release was listed before its asset served (walleye #1525)

What
: A bump fetched a 404 because the release was listed before its asset served (walleye #1525). The "part" word rename reaches the labs only on their next pin.

Where seen
: docs items release-public-once-its-assets-serve (open), part-word-renames (lab-tools #597).

Root
: nearest-instruction-wins

Seen
: 2026-11-30
