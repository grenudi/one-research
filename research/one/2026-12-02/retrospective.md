# Retrospective: pains raised 2026-11-10 .. 2026-12-02, read off the bases

Read 2026-12-02 from origin/main of docs (22727c2), google-walleye-lab (ad5546a2, then e0fa68b6), lab-tools, ideal-agent (3569548), ideal-knowledge-base (c0ca298), tad-engine (f4f7451), rhizoid (12fac4b), rust-ide-one (59f4b58), and the notes folder. "Observed" means I saw it on main today and no record raises it. "Not verified" means I took it from a note or reflection and did not find the row.

## Pains

### R1: a model exists but cannot be asked

- `shell-tests-re-derive-osfact-model` (2026-12-02). Walleye host tests re-read osfact's parts by grep and sed. 15 host tests parse parts' TOML and 45 of 170 touch osfact's model. The Debian test (#1774) is a copy of the Alpine one (#1518).
  where: ideal-agent #136; ideal-agent research agents-route-around-the-model; docs #1200; docs research typed-system-relations-osfact-is-the-model; decision 2026-12-02-system-relations-are-osfact-s-typed-model; open items osfact-model-askable, walleye-profile-tests-ask-osfact, osfact-composition-as-data, osfact-verify-root.
- `osfact-check-blind-to-what-an-init-reads` (2026-12-02). `osfact check` said ok on Debian for a part whose file only OpenRC reads (etc/conf.d/dnsmasq); a 60-line script's grep found the gap.
  where: lab-tools #717 (the failing test, osfact/tests/init_reads.rs); open items osfact-check-sees-a-distribution-gap, osfact-check-knows-init-files, osfact-file-names-its-reader.
- `no-record-of-what-tools-model` (2026-12-02). No record said what a tool models or how to ask it, so agents read files and guessed. The tools table now has one row (osfact); ten lab-tools tools are still unrecorded.
  where: practice 46-ways-in-instructions-specifics-by-asking; ideal-agent decision 2026-12-02-ways-in-instructions-specifics-by-asking; docs #1204, #1207; items docs-tools-record (done), osfact-tools-record (done), lab-tools-tools-records (open).
- `record-tests-copied-as-shell` (2026-12-02). docs has no Rust home for record tests, so each builder copies `bin/test-*.sh` (12 today). The newest came in the PR that built the tools table.
  where: docs #1204; ideal-agent #140; ideal-agent session log 2026-12-02-first-case-after-practice-21-reworded; docs item docs-record-tests-form (open).
- `rust-edited-as-text` (2026-12-02). In 400 transcripts: 447 `sed -i` on .rs, 287 edits, 1075 cargo runs, 0 language-server calls. On an ambiguous name a text rename gave 20 hits against 4 real ones.
  where: ideal-agent research how-agents-write-rust-now; rust-ide-one research rust-ide-rename-measured; rust-ide-one decision 2026-12-02-one-rust-ide-zed-base-agents-through-its-language-server.
- `osfact-compares-paths-as-strings` (2026-12-01). `/etc//x` and `/etc/x` pass as two files.
  where: docs item osfact-repeated-paths-by-components (open), left by lab-tools #629.
- `composition-typo-drops-proven-runs-silently` (2026-12-02). A misspelt distribution drops its table and the device's proven runs vanish without a word.
  where: docs item osfact-composition-unknown-distribution-refused (open), left by lab-tools #727.
- `device-data-says-nothing-of-the-display` (2026-12-01). The panel reports 62x110 mm to DRM, but osfact's data held no display fact, and the author saw an unreadable console on runs 21 and 28. Cured by reading the size on the device at boot.
  where: docs research console-readable-inside; decision 2026-12-01-console-scale-from-the-panels-own-size-at-boot; walleye research walleye-proven-2-root-run-28-author-witness-console-font-not-activated.
- `manifest-has-no-key-for-the-fact` (2026-11-19, again 2026-12-02). device.toml refuses unknown keys, so facts lived in WALLEYE_TRY_* variables. On 12-02 a `[proven]` table was refused by lpoco-lab 0.59.25, and the list went into a shell file.
  where: note walleye-to-orchestration-manifest-keys.md; docs decisions 2026-11-19-attended-keys-in-the-manifest, 2026-11-28-osfact-s-tables-in-device-toml-are-read-and; walleye decision 2026-12-02-walleye-one-proven-parts-list-in-the-pack-env.

### R2: one fact, several copies

- `versions-copied-into-tests` (2026-12-02). Two image tests asserted the osfact pin was exactly 0.26.4, and the tag name sat in test comments and a research README, so rhizoid's bump could not pass.
  where: google-walleye-lab #1806; item walleye-osfact-version-one-place; #1808 (0.26.4 -> 0.31.0).
- `tools-row-carries-a-version` (observed 2026-12-02). The osfact row's `about` says "tag osfact-v0.30.2" and its `ask` says what is "not yet at the tag"; the latest tag is osfact-v0.31.1.
  where: docs data/tools.json; lab-tools osfact/CHANGELOG.md.
- `proven-parts-typed-per-pack-script` (2026-12-02). proven/2's pack.sh typed its own `--with` and lacked health/awake, which cost run 28. The stopgap is one list in a shell test file.
  where: walleye decision 2026-12-02-walleye-one-proven-parts-list-in-the-pack-env; research walleye-proven-2-root-run-28-wakelock-file-exists-awake-not-in-pack.
- `device-cannot-name-the-proving-run` (2026-12-02). A device could not say which run proved a commons part (health/suite, health/awake, console/readable).
  where: google-walleye-lab #1792; walleye research walleye-osfact-cannot-name-a-commons-parts-run; lab-tools #727; osfact 0.31.0; walleye #1809.
- `root-names-another-kernel-than-the-list` (2026-12-02). proven/1's root composed topic/pmic-wdt-wake-in-suspend, not the proven list's kernel (run 26). In run 27 the check read the release string and tripped on the scm suffix.
  where: walleye item walleye-proven-1-root-names-the-wrong-kernel-topic (open); research walleye-proven-1-root-suite-reports-unhealthy-14-of-41, walleye-run-27-composed-base-reads-the-scm-suffix.
- `device-layer-pin-behind` (2026-12-01). The labs pinned docs' device layer at 0.18.0 while docs was at 0.21.0. Walleye sat blocked two turns, and the last bump was a hand run of follow.sh.
  where: docs item device-layer-pin-bumped-by-rhizoid (open); walleye item walleye-device-layer-to-docs-0-21-0.
- `docs-idealkb-pin-behind` (observed 2026-12-02). docs' idealkb.toml says 0.25.0; the others say 0.31.1. Its comment says a "weekly" pin job, while the ikb reflection says hourly. The reason is not known yet.
  where: docs idealkb.toml; ideal-agent #154.
- `pins-with-no-mover` (2026-11-23). rhizoid status showed 55 checks, 2 behind and 13 moved by hand. Four pin kinds had four movers, and nothing moved Cargo tool pins (walleye's lpoco-attended at 0.41.0, latest 0.44.3).
  where: note rhizoid-coordinator-pins-pushed-decision.md, which names decision 2026-11-23-every-pin-one-pushed-mover in git-rhizoid.github.io (not verified in that base); rhizoid #39, #41, #43.
- `pin-and-fixtures-move-together` (2026-11-27). rhizoid's bump lab-tools #472 failed because attended's fixtures had to move with its manifest pin.
  where: docs item attended-pin-manifest-0-53 (dropped, carried).
- `family-list-repeated-per-member` (2026-11-28). After release #499 four family members stayed at 0.54.5 while the rest went to 0.54.6, and main was red.
  where: docs item release-family-version-group-skipped-members; lab-tools #503; decisions 2026-11-18-every-lpoco-family-member-lists-the-others-in, 2026-11-28-every-family-member-includes-osfact.
- `apk-version-bumped-by-hand` (2026-12-01). pkgver and sha512 were typed by hand before the Packages job followed the release tag.
  where: lab-tools #695, #697; docs items lpoco-console-scale-delivered, lab-tools-apks-follow-releases.
- `patches-and-claims-are-copies` (2026-11-23). docs/upstream/*.patch are copies tied to no branch tip; upstream-queue/ was byte-equal to docs upstream/; a "PMIC bite" claim copied from a PR title was really an APSS bite.
  where: note reflection-upstreams.md; docs research structure-review-what-is; decision 2026-11-23-structure-kernel-topics-and-integration.
- `same-words-in-several-records` (2026-11-23, 2026-12-02). The same facts sat in an item note, a research row and a session log. Coordinators copied the author's words and cross-lane decisions into item notes by hand, and his turns lived in an ocoeco place.
  where: notes reflection-surya.md, reflection-walleye.md; ideal-agent #147; decision 2026-12-02-the-authors-words-live-with-the-work; ikb #114 (`ikb turn`, v0.28.0).

Also in R2, with no recorded cost:
- `followers-listed-twice` (observed): ikb `consumers` holds 8, docs `rhizoid.graph.toml` [[slice]] followers holds 4.
- `licence-check-and-makefile-copied` (2026-12-02): rust-ide-one copied its Makefile by hand from ideal-agent. where: ikb items licence-check-generic, makefile-parts-generic; ideal-agent #151.
- `notify-writer-kept-as-a-copy` (2026-12-02): a chosen copy. where: docs decision 2026-12-02-devlab-keeps-its-publish-only-notify-copy; item notify-one-copy (dropped).

### R3: where a thing lives is assumed

- `tools-assume-the-base-is-the-root` (2026-12-02). follow.sh, check-own.sh, update-pins.sh, ikb and tad each assumed a base at the repository root. The key went into idealkb.toml, then moved to tad.toml the same day.
  where: ikb decisions 2026-12-02-a-base-may-live-in-a-folder, 2026-12-02-the-base-key-is-tads; ikb #121 (v0.30.0), #123 (v0.31.0), #125 (v0.31.1); tad-engine #95 (tad 0.8.0).
- `readme-still-says-data` (observed 2026-12-02). rust-ide-one's README header says "tad base (data/, through ikb)" while the base is in knowledge-base/.
- `worktrees-and-run-output-in-two-homes` (2026-11-23). 138 linked worktrees on 11-19, about 20 `wt-*` beside the clones, run logs at the top of ~/Projects. Leases stuck held three times after a keeper removed its worktree first.
  where: notes reflection-walleye.md, reflection-orchestration.md, reflection-ideal-agent.md; docs decision 2026-11-23-structure-lab-machine-homes; ideal-agent decision 2026-11-23-structure-homes-held-by-ideal-agent.
- `stale-shared-clones-read-as-main` (2026-11-18/19). 9 of 13 clones were off main, docs detached 41 behind. The figure of 200 of 333 role starts re-reading the brief from a stale clone comes from the reflection (not verified as a row).
  where: ideal-agent research shared-clones; decision 2026-11-19-roles-act-on-origin-main.
- `outgoing-series-in-three-homes` (2026-11-20). Series landed in research/ because the first one did and the record accepted any path; the author could not find walleye's patches.
  where: docs research how-outgoing-series-got-two-homes; decision 2026-11-20-outgoing-items-live-in-upstream; ikb item material-and-file-have-a-home.

### R4: state as free text or typed

- `go-erased-and-wait-misread` (2026-11-22/23). Re-entering an item with `ikb backlog` replaced the row and dropped the go; "waits on author" was read as a block. It cost an attended window.
  where: notes reflection-orchestration.md, reflection-surya.md; docs decision 2026-11-23-structure-go-is-its-own-record; ikb items go-as-a-record, go-names-its-image (#112).
- `report-written-from-memory` (2026-11-23). A coordinator told the Top "done" when a builder had only started. The structure review first counted 2,138 branches where GitHub held 68.
  where: note reflection-walleye.md; docs research structure-review-what-is; practices 25 and 39.
- `checks-expect-typed-values` (2026-11-23..25). Checks carried values typed from memory, and a self-test used typed partition rows.
  where: docs decision 2026-11-23-a-check-names-its-source-as-a-row-a-doc-or-captured-text; lab-tools #364; walleye item walleye-bootchain-selftest-real-partitions.
- `run-took-a-stale-build-file` (2026-11-24). A run could take an image from a file in walleye-build rather than by sha256. Image composition lived in script comments; the board dts had 6 lab variants and config 10 fragments.
  where: walleye item walleye-run-uses-ensured-image-not-build-file; docs research walleye-kernel-work-what-is-2026-11-29; decision 2026-11-29-walleye-kernel-work-in-topics-one-proven-list.
- `health-run-on-the-wrong-system` (2026-12-02). The proven/1 health procedure's shell was the ramdisk's telnet and the root was never entered (runs 24, 25); suite, health and watch could not name a connection.
  where: walleye research walleye-proven-1-health-shell-is-the-ramdisks-root-never-entered; lab-tools #731; docs item lpoco-lab-suite-health-watch-take-a-connection.
- `recording-fails-on-typed-values` (2026-11-17). 41 of 240 `tad r` calls failed (17%): doubled project prefix, a brief one character over, apostrophes in inline SQL.
  where: note ikb-friction-measure.md (a measure, not a base row).

### R5: once per variant

- `service-written-for-one-init` (2026-12-02). lpoco-awake existed only as a systemd unit and its check asked systemctl, so walleye's OpenRC root failed both awake checks (runs 26, 27).
  where: walleye research walleye-root-awake-has-no-openrc-form; lab-tools #715; docs item lpoco-awake-openrc.
- `packages-written-for-one-format` (2026-12-02). lpoco-health, console-scale and neard had only APKBUILDs, and lab/usb-access writes OpenRC-shaped files.
  where: docs research debian-as-walleye-base-measured; decision 2026-12-02-walleye-debian-beside-alpine-first-on-a-measure; lab-tools #719.
- `hand-glue-for-package-scripts` (2026-11-30). The profile copied what install scripts would do; an empty machine-id stopped dbus.
  where: docs decision 2026-11-30-osfact-runs-package-scripts-under-qemu-user-in-a-user-namespace; walleye research walleye-messagebus-run-reads-empty-machine-id.

### R6: limits and lifetimes nobody owns

- `builds-fill-the-ram-disk` (2026-12-02; 98% on 2026-11-19). /tmp (16 GB) was 100% full with 13.3 GB from five ended builder scratchpads. ~/.cache/agent-build holds 91 GB over 282 runs and nothing empties it.
  where: ideal-agent #144; decision 2026-12-02-a-run-leaves-nothing-of-its-own.
- `leftovers-of-ended-runs` (2026-11-23/24). Stale loop devices, an old watcher unit copy, a stray lpoco-attended 0.45.4, load nobody owned.
  where: docs items host-detach-stale-loop-devices, host-stray-attended (lab-tools #464); log 2026-11-24-the-old-watcher-unit-copy-leaves-lab-machine; decision 2026-11-23-a-try-ends-by-itself.
- `lanes-idle-waiting-on-the-waker` (2026-11-28). 515 of 1460 minutes idle (35%); 55% of the long gaps ended only when the hourly waker ran; a 122-minute stall on #1416.
  where: docs research flow-gaps-from-a-working-piece-to-the-phone; decision 2026-11-28-a-hand-off-starts-on-the-report.
- `tokens-short` (2026-11-23). One agent at a time across the project.
  where: docs decision 2026-11-24-one-agent-at-a-time.
- `land-conflicts-on-generated-files` (2026-11-22). Every PR committed rendered pages, so two landings minutes apart conflicted; walleye replayed six times by hand. This is partly R2, since a derived copy was committed.
  where: notes reflection-walleye.md, reflection-ikb.md; docs decision 2026-11-23-structure-rendered-pages-not-committed.

### R7: the nearer instruction wins

- `retired-route-followed` (2026-11-18). An item named the lab-agent job route; keepers followed it 15 hours after its token answered 401 and lost z3 and z5b.
  where: ideal-agent research instructions-drift; decision 2026-11-18-instructions-name-intents.
- `briefs-restate-and-carry-specifics` (2026-11-17, 2026-12-02). 49% of the agent folder restated ideal-agent, two briefs contradicted it, and the patrol ran an old stored copy.
  where: ideal-agent research domain-layer, stored-starts; practice 46.
- `release-timing-and-renames-ripple` (2026-11-30). A bump fetched a 404 because the release was listed before its asset served (walleye #1525). The "part" word rename reaches the labs only on their next pin.
  where: docs items release-public-once-its-assets-serve (open), part-word-renames (lab-tools #597).

## Does one nature lie behind them?

**For.** R1 to R5 share a shape: the fact existed somewhere, the next tool could not ask for it, and a string, a copy or a convention stood in. The strongest cases all sit at a join between two tools:
- osfact and the walleye tests;
- osfact and the manifest;
- the kernel proven list and the root's mark;
- releases and pins;
- rhizoid's graph and ikb's `consumers`.

**Against.**
- R6 is resources and lifetimes. No typed whole would have stopped the RAM disk filling or the tokens running short.
- R7 is about which instruction is nearest. The route-around finding says practice 21 was clear and still lost to 177 shell files to imitate.
- Some copies are chosen: the notify writer was kept as a copy, and the base key was kept out of idealkb.toml to avoid coupling.
- Churn is its own cause. Nine or more osfact releases in one day would stale any copy, whatever the model.
- The kernel and device-tree host tests (about 125) have no model to ask at all; the decision leaves them.

**Refined.** Each fact has one owner that can be asked in a typed way, the asking is the nearest thing to copy, and joins between tools are typed references rather than names. Limits and lifetimes are a second, separate nature.

## What we already have toward the cure

- **tad / ikb.** Types rows, keys and refusals; tad 0.8.0 finds a base from `tad.toml`. Still strings: `--project`, `--about`, `--material` paths, PR numbers in notes, versions in `about` text (the tools row), and free-text `note` fields carrying state.
- **osfact** (lab-tools osfact/src: part.rs, compose.rs, distro.rs, initsys.rs, pkgformat.rs, declaration.rs, relations.rs). Types parts, composition, the init adapter and, since 0.31.0, `[[composition.part]] name, run`. Still strings: no `compose --format json`, no `verify --root`, paths compared as text, lpoco-manifest keeps osfact's tables unread, and walleye's parts list sits in tests/host/osfact-pack-env.sh.
- **git-rhizoid** (v0.3.13). Types edges (slice, layer, tool, reference), `moved_by`, and one pin in one place. Still strings: followers by name in docs `rhizoid.graph.toml` beside ikb's `consumers`; the [[layer]] edge is not yet bumped.
- **The tools table** (docs tables.toml, records/tool.sql, queries/tools.sql). One row; `models` and `ask` are prose; its test is a shell script.
- **rust-ide-one.** Decided and recorded today; no build is recorded yet.
- **The patrol's drift round.** It counts landings, new logic `.sh`, new `.py`, landings by another role, and overlay-check and route-check hits. Its marker is rough by its own description ("counts, it does not prove").

## Not known yet

- Whether the drift round has run, and its per-place rows.
- Why docs stays at idealkb 0.25.0.
- The rhizoid base's own rows (git-rhizoid.github.io was not read).
- surya-lab's base, which I read only through docs items and the reflection.
- Whether the osfact row's stale tag has cost anyone yet.
