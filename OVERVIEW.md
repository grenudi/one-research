# Toward one

**The problem.** Every working computer system is built from parts that are each well made inside - a package manager, a service manager, a build tool, a database - and that talk to each other in plain text: file names, version numbers, lines of output that the next program cuts apart again. Each part knows things precisely; between the parts that knowledge is flattened into strings and rebuilt by guesswork. Most of the daily friction of running software comes from those seams, not from the parts: a script that breaks when some output changes its wording, a version updated in one place and forgotten in three, a setting nobody can trace to its origin. Anyone who has kept a server, a build or a phone alive has met it.

**The idea.** The idea we call one is to treat a machine as what it is: one system. Its facts - what is installed, what runs, what depends on what, what was tested and by whom - are kept as checked, connected data that can simply be asked, the way a program written in a strict language knows its own structure. Programs then become different views of that one body of knowledge. Files become something the system prints, not something it runs on.

**What we do next.** We do not begin by building a new operating system. We begin at the seams. Make each tool we already have able to answer for what it knows, in a fixed and checked form. Let one tool point at another's facts instead of copying them. And count, round after round, whether the string glue shrinks. Our own project - bringing mainline Linux to phones - is the test bed, and its troubles of the last three weeks are the evidence in this document.

---

*How to read this. Every part opens in plain words, with the world's experience first and ours as the live example. The evidence follows, folded under a line you can open: 47 troubles of our own, 433 systems of the world, 1368 sources each with the day it was read. Nothing here is written by hand: the page is printed from the research database (`tad q overview`, 2026-12-28).*

[1 The problems](#1-the-problems) - [2 What every thing needs](#2-what-every-thing-needs) - [3 The ideal](#3-the-ideal-one) - [4 A wider view](#4-a-wider-view-not-only-computers) - [5 What the world already has](#5-what-the-world-already-has) - [6 What we already have](#6-what-we-already-have) - [7 The direction](#7-the-direction-and-the-next-steps) - [8 Not now](#8-what-we-will-not-do-now) - [9 Still open](#9-what-is-still-open)

## 1. The problems

We read back three weeks of our own records and collected every place where work stalled, went wrong or needed a workaround. They are not that many different problems. Sorted by cause they fall into seven kinds, and every one of the seven is known across the software world under a name of its own - none is peculiar to us, though a few single cases are local in their details. Five of the seven are one thing seen from different sides: knowledge that existed but could not be asked for, so somebody copied it or guessed it from text. The other two looked at first like a different kind of trouble - resources nobody is responsible for, and people or agents imitating whatever is nearest; the next part shows where they belong. Each kind is described below first as the world knows it, then as it hit us.

```mermaid
pie showData title Our 47 troubles, by kind
    "One fact kept as several copies" : 16
    "A model exists but cannot be asked" : 9
    "State kept as free text, where it could be a record or read off" : 6
    "Limits and lifetimes nobody owns" : 5
    "Where a thing lives is assumed, not declared" : 5
    "The nearer instruction wins" : 3
    "Written once per variant" : 3
```

*What to see: two kinds - copies of one fact, and knowledge that cannot be asked for - make up more than half.*

### One fact kept as several copies

**In the world.** The same piece of information is written down in more than one place: a version number in a build file, a test and a README; an address in two configuration files; a list kept by two teams. Nothing connects the copies, so the day one changes the others quietly become wrong, and from then on nobody can say which is true. It keeps happening because copying is the fastest thing to do in the moment and costs nothing until later.

*For example.* A project is at version 1.4.2. That number sits in its build file, again in the README\'s install line, and again in a test. On release day someone updates two of the three. The README now tells every new user to install a version that no longer exists - and nothing fails to say so.

<details><summary>example</summary>

*The same version, written three times:*

```sh
grep -rn '1\.4\.' .
# Cargo.toml:3:      version = "1.4.2"
# README.md:12:      cargo install mytool --version 1.4.1
# tests/cli.rs:8:    assert_eq!(output, "mytool 1.4.2");
```

*Written once, asked for everywhere else:*

```sh
# one place holds it: the build file. Everything else asks.
cargo metadata --no-deps --format-version 1 | jq -r '.packages[0].version'

# in the program and its tests (Rust): the compiler hands it over
#   assert_eq!(output, concat!("mytool ", env!("CARGO_PKG_VERSION")));
```

</details>

*Commonly called:* a duplicated source of truth; breaking 'don't repeat yourself' (DRY); no single source of truth; configuration drift.

*Seen outside us:* The best-known rule of programming exists because of it - Hunt and Thomas: every piece of knowledge must have a single, unambiguous, authoritative representation. Master-data management in companies and the single patient record in health care are whole disciplines built to fight it.

**Among us.** This was our most frequent trouble. Two tests had the exact version of one of our tools written into them, so the program whose job is to move that tool to its next version could not pass them. A list we had made that very day to stop people copying details already held a stale version number within hours. A build script carried its own copy of a list of parts, missed two of them, and that cost a full test run on the phone. In none of these cases was the fact in doubt - only which of its copies to believe.

<details><summary>The 16 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-23 | docs/upstream/*.patch are copies tied to no branch tip; upstream-queue/ was byte-equal to docs upstream/; a "PMIC bite" claim copied from a PR title was really  | note reflection-upstreams.md; docs research structure-review-what-is; decision 2026-11-23-structure-kernel-topics-and-integration. |
| 2026-11-23 | rhizoid status showed 55 checks, 2 behind and 13 moved by hand | note rhizoid-coordinator-pins-pushed-decision.md, which names decision 2026-11-23-every-pin-one-pushed-mover in git-rhizoid.github.io (not verified in that base); rhizoid ... |
| 2026-11-23 | The same facts sat in an item note, a research row and a session log | notes reflection-surya.md, reflection-walleye.md; ideal-agent #147; decision 2026-12-02-the-authors-words-live-with-the-work; ikb #114 (`ikb turn`, v0.28.0). |
| 2026-11-27 | rhizoid's bump lab-tools #472 failed because attended's fixtures had to move with its manifest pin | docs item attended-pin-manifest-0-53 (dropped, carried). |
| 2026-11-28 | After release #499 four family members stayed at 0.54.5 while the rest went to 0.54.6, and main was red | docs item release-family-version-group-skipped-members; lab-tools #503; decisions 2026-11-18-every-lpoco-family-member-lists-the-others-in, 2026-11-28-every-family-member ... |
| 2026-12-01 | pkgver and sha512 were typed by hand before the Packages job followed the release tag | lab-tools #695, #697; docs items lpoco-console-scale-delivered, lab-tools-apks-follow-releases. |
| 2026-12-01 | The labs pinned docs' device layer at 0.18.0 while docs was at 0.21.0 | docs item device-layer-pin-bumped-by-rhizoid (open); walleye item walleye-device-layer-to-docs-0-21-0. |
| 2026-12-02 | A device could not say which run proved a commons part (health/suite, health/awake, console/readable) | google-walleye-lab #1792; walleye research walleye-osfact-cannot-name-a-commons-parts-run; lab-tools #727; osfact 0.31.0; walleye #1809. |
| 2026-12-02 | docs' idealkb.toml says 0.25.0; the others say 0.31.1 | docs idealkb.toml; ideal-agent #154. |
| 2026-12-02 | ikb `consumers` holds 8, docs `rhizoid.graph.toml` [[slice]] followers holds 4 | observed on main 2026-12-02, no record raises it (research/one/2026-12-02/retrospective.md) |
| 2026-12-02 | rust-ide-one copied its Makefile by hand from ideal-agent | ikb items licence-check-generic, makefile-parts-generic; ideal-agent #151. |
| 2026-12-02 | a chosen copy | docs decision 2026-12-02-devlab-keeps-its-publish-only-notify-copy; item notify-one-copy (dropped). |
| 2026-12-02 | proven/2's pack.sh typed its own `--with` and lacked health/awake, which cost run 28 | walleye decision 2026-12-02-walleye-one-proven-parts-list-in-the-pack-env; research walleye-proven-2-root-run-28-wakelock-file-exists-awake-not-in-pack. |
| 2026-12-02 | proven/1's root composed topic/pmic-wdt-wake-in-suspend, not the proven list's kernel (run 26) | walleye item walleye-proven-1-root-names-the-wrong-kernel-topic (open); research walleye-proven-1-root-suite-reports-unhealthy-14-of-41, walleye-run-27-composed-base-read ... |
| 2026-12-02 | The osfact row's `about` says "tag osfact-v0.30.2" and its `ask` says what is "not yet at the tag"; the latest tag is osfact-v0.31.1 | docs data/tools.json; lab-tools osfact/CHANGELOG.md. |
| 2026-12-02 | Two image tests asserted the osfact pin was exactly 0.26.4, and the tag name sat in test comments and a research README, so rhizoid's bump could not pass | google-walleye-lab #1806; item walleye-osfact-version-one-place; #1808 (0.26.4 -> 0.31.0). |

Read for the wider picture: [Don't repeat yourself (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself); [Single source of truth (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Single_source_of_truth).

Ask: `tad q pains --root fact-kept-as-copies`

</details>

### A model exists but cannot be asked

**In the world.** A program knows something precisely - and offers no way to ask it. So everyone who needs that knowledge reads the program's files, or cuts up the text it prints, and rebuilds for themselves what the program already had. The rebuilt copy is always a little wrong, and it breaks whenever the original changes how it writes things. It keeps happening because printing text for people is easy, every tool was written on its own, and the Unix habit of feeding one program's output to the next made plain text the common tongue.

*For example.* A script needs this machine's network address, or how much disk space is left. It runs the command a person would run and cuts the answer out of the text with grep and awk. It works for years - until the tool's output gains a column or changes a word, and the script quietly returns nonsense. The kernel knew the number exactly all along.

<details><summary>example</summary>

*Guessing from the text meant for people:*

```sh
# the address: line 3, second word, minus the part after the slash
ip addr show wlan0 | grep 'inet ' | awk '{print $2}' | cut -d/ -f1

# free space: last line, fourth column - "423G", for a person to read
df -h / | tail -1 | awk '{print $4}'
```

*Asking for the fact itself:*

```sh
# the same two facts, asked for as data
ip -j addr show wlan0 | jq -r '.[0].addr_info[] | select(.family=="inet") | .local'

findmnt -bno AVAIL /        # free bytes, a plain number
```

</details>

*Commonly called:* screen scraping; parsing command output; stringly typed interfaces; glue code; relying on behaviour nobody promised (Hyrum's law).

*Seen outside us:* Every shell script that cuts up the output of another command; monitoring that reads log lines. Hyrum's law says what follows: with enough users, every observable behaviour of a system is depended on by somebody. Projects that noticed give their tools a structured answer beside the human one - FreeBSD's libxo, systemd's JSON output, bootc's warning never to parse its human-readable form.

**Among us.** This was our costliest trouble. We have a tool that knows exactly what goes into a phone's system image - every package, service and file. It had no way to be asked. So fifteen of our tests read its input files with text-cutting commands and rebuilt, each in its own way, what the tool already knew; and a sixty-line script found a mistake the tool's own check had passed. The same with code: our AI agents rename things in programs by text search - twenty hits where four were real - while a proper language service that knows the code's structure sits one call away, unused.

<details><summary>The 9 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-19 | device.toml refuses unknown keys, so facts lived in WALLEYE_TRY_* variables | note walleye-to-orchestration-manifest-keys.md; docs decisions 2026-11-19-attended-keys-in-the-manifest, 2026-11-28-osfact-s-tables-in-device-toml-are-read-and; walleye d ... |
| 2026-12-01 | The panel reports 62x110 mm to DRM, but osfact's data held no display fact, and the author saw an unreadable console on runs 21 and 28 | docs research console-readable-inside; decision 2026-12-01-console-scale-from-the-panels-own-size-at-boot; walleye research walleye-proven-2-root-run-28-author-witness-co ... |
| 2026-12-01 | `/etc//x` and `/etc/x` pass as two files | docs item osfact-repeated-paths-by-components (open), left by lab-tools #629. |
| 2026-12-02 | A misspelt distribution drops its table and the device's proven runs vanish without a word | docs item osfact-composition-unknown-distribution-refused (open), left by lab-tools #727. |
| 2026-12-02 | No record said what a tool models or how to ask it, so agents read files and guessed | practice 46-ways-in-instructions-specifics-by-asking; ideal-agent decision 2026-12-02-ways-in-instructions-specifics-by-asking; docs #1204, #1207; items docs-tools-record ... |
| 2026-12-02 | `osfact check` said ok on Debian for a part whose file only OpenRC reads (etc/conf.d/dnsmasq); a 60-line script's grep found the gap | lab-tools #717 (the failing test, osfact/tests/init_reads.rs); open items osfact-check-sees-a-distribution-gap, osfact-check-knows-init-files, osfact-file-names-its-reade ... |
| 2026-12-02 | docs has no Rust home for record tests, so each builder copies `bin/test-*.sh` (12 today) | docs #1204; ideal-agent #140; ideal-agent session log 2026-12-02-first-case-after-practice-21-reworded; docs item docs-record-tests-form (open). |
| 2026-12-02 | In 400 transcripts: 447 `sed -i` on .rs, 287 edits, 1075 cargo runs, 0 language-server calls | ideal-agent research how-agents-write-rust-now; rust-ide-one research rust-ide-rename-measured; rust-ide-one decision 2026-12-02-one-rust-ide-zed-base-agents-through-its- ... |
| 2026-12-02 | Walleye host tests re-read osfact's parts by grep and sed | ideal-agent #136; ideal-agent research agents-route-around-the-model; docs #1200; docs research typed-system-relations-osfact-is-the-model; decision 2026-12-02-system-rel ... |

Read for the wider picture: [bootc GOVERNANCE.md, README and bootc-status(8)](https://raw.githubusercontent.com/bootc-dev/bootc/main/GOVERNANCE.md); [Hyrum's Law](https://www.hyrumslaw.com/); [libxo: Introduction](https://libxo.readthedocs.io/en/latest/intro.html); [Unix philosophy (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Unix_philosophy); [stringly typed (Wiktionary, secondary source)](https://en.wiktionary.org/wiki/stringly_typed).

Ask: `tad q pains --root model-not-askable`

</details>

### State kept as free text, where it could be a record or read off

**In the world.** What state something is in - approved or not, finished or not, which build is the current one - is written by a person into free text: a note, a comment, a status message. It is true when written and silently false soon after, and no program can check it. It keeps happening because a sentence is quicker to write than a form.

*For example.* A comment in a configuration file says the nightly backup is switched off until a disk is replaced. The disk was replaced in spring. Is the backup on? The comment cannot know; the person who wrote it has moved on; the machine has known the answer the whole time.

<details><summary>example</summary>

*State as somebody wrote it down:*

```sh
# /etc/backup.conf
# NOTE (Jan): nightly backup DISABLED until the disk in bay 2 is replaced

# wiki page "Servers": web-3 - currently on release 2.8 (I think)
```

*State as the system knows it:*

```sh
systemctl is-enabled backup.timer      # enabled
systemctl show -p ActiveState --value backup.timer

git -C /srv/app describe --tags        # the release actually deployed
```

</details>

*Commonly called:* status kept in comments; hand-maintained state; the snowflake server.

*Seen outside us:* Martin Fowler's snowflake server: a machine changed by hand until nobody can reproduce it or say what state it is in. The answer found there - describe the state as checked, versioned data and let tools apply it - is what a whole generation of infrastructure tools was built for.

**Among us.** An approval from the project's author to run a risky step was kept as a sentence in a note; when someone re-saved the note, the approval vanished and a planned session at the phone was lost. A coordinator reported a job as done when it had only been started. A review counted over two thousand branches where there were sixty-eight, because it typed a number instead of reading one. A test run picked up an old build because 'the current build' was a file lying in a folder, not a recorded fact.

<details><summary>The 6 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-17 | 41 of 240 `tad r` calls failed (17%): doubled project prefix, a brief one character over, apostrophes in inline SQL | note ikb-friction-measure.md (a measure, not a base row). |
| 2026-11-22 | Re-entering an item with `ikb backlog` replaced the row and dropped the go; "waits on author" was read as a block | notes reflection-orchestration.md, reflection-surya.md; docs decision 2026-11-23-structure-go-is-its-own-record; ikb items go-as-a-record, go-names-its-image (#112). |
| 2026-11-23 | Checks carried values typed from memory, and a self-test used typed partition rows | docs decision 2026-11-23-a-check-names-its-source-as-a-row-a-doc-or-captured-text; lab-tools #364; walleye item walleye-bootchain-selftest-real-partitions. |
| 2026-11-23 | A coordinator told the Top "done" when a builder had only started | note reflection-walleye.md; docs research structure-review-what-is; practices 25 and 39. |
| 2026-11-24 | A run could take an image from a file in walleye-build rather than by sha256 | walleye item walleye-run-uses-ensured-image-not-build-file; docs research walleye-kernel-work-what-is-2026-11-29; decision 2026-11-29-walleye-kernel-work-in-topics-one-pr ... |
| 2026-12-02 | The proven/1 health procedure's shell was the ramdisk's telnet and the root was never entered (runs 24, 25); suite, health and watch could not name a connection | walleye research walleye-proven-1-health-shell-is-the-ramdisks-root-never-entered; lab-tools #731; docs item lpoco-lab-suite-health-watch-take-a-connection. |

Read for the wider picture: [Snowflake Server](https://martinfowler.com/bliki/SnowflakeServer.html).

Ask: `tad q pains --root state-as-text`

</details>

### Limits and lifetimes nobody owns

**In the world.** Something limited - memory, disk space, a lock, people's attention - is taken and never given back, because nothing is responsible for ending what was started. Each case is small; together they fill the disk or stall the work. It keeps happening because starting a thing is somebody's job and cleaning up after it is nobody's. At first sight this is not about how knowledge is kept - yet it, too, is a question the thing could not answer: who ends you?

*For example.* A script makes itself a scratch folder, does its work and ends. The folder stays. Run it every hour for a year and the disk is full of nine thousand scratch folders nobody remembers creating - each one harmless, none of them anybody\'s.

<details><summary>example</summary>

*Taken, and never given back:*

```sh
work=$(mktemp -d)
build-something --out "$work"
cp "$work/result" .
# ...and the script ends; $work stays for ever
```

*Given back by whoever took it:*

```sh
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT      # whoever takes it, ends it
build-something --out "$work"
cp "$work/result" .
```

</details>

*Commonly called:* resource leaks; orphaned processes and files; things with no owner and no end.

*Seen outside us:* Memory and file-handle leaks in long-running programs are the textbook case: harmless under light load, fatal under heavy load.

**Among us.** Finished build jobs left their output behind until the machine's in-memory disk was completely full and new work failed. Ninety-one gigabytes of old build output sit in a folder nothing ever empties. Our work lanes stood idle about a third of the time, waiting for a timer that fires once an hour. A typed, connected system would show each of these as a thing with an owner and an age; it would not, by itself, clean any of them up.

<details><summary>The 5 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-22 | Every PR committed rendered pages, so two landings minutes apart conflicted; walleye replayed six times by hand | notes reflection-walleye.md, reflection-ikb.md; docs decision 2026-11-23-structure-rendered-pages-not-committed. |
| 2026-11-23 | Stale loop devices, an old watcher unit copy, a stray lpoco-attended 0.45.4, load nobody owned | docs items host-detach-stale-loop-devices, host-stray-attended (lab-tools #464); log 2026-11-24-the-old-watcher-unit-copy-leaves-lab-machine; decision 2026-11-23-a-try-en ... |
| 2026-11-23 | One agent at a time across the project | docs decision 2026-11-24-one-agent-at-a-time. |
| 2026-11-28 | 515 of 1460 minutes idle (35%); 55% of the long gaps ended only when the hourly waker ran; a 122-minute stall on #1416 | docs research flow-gaps-from-a-working-piece-to-the-phone; decision 2026-11-28-a-hand-off-starts-on-the-report. |
| 2026-12-02 | /tmp (16 GB) was 100% full with 13.3 GB from five ended builder scratchpads | ideal-agent #144; decision 2026-12-02-a-run-leaves-nothing-of-its-own. |

Read for the wider picture: [Resource leak (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Resource_leak).

Ask: `tad q pains --root limits-nobody-owns`

</details>

### Where a thing lives is assumed, not declared

**In the world.** A program or a person assumes where something is - a folder, a file name, a machine - instead of asking. It works until the thing moves, and then every assumption breaks at once. It keeps happening because the place is obvious on the day the code is written.

*For example.* A script works on its author\'s laptop and nowhere else, because it says where everything is instead of asking: a program in one fixed folder, the project in the author\'s home directory. On the next machine the folders differ, and the script fails at its first line - or worse, finds an old copy and uses that.

<details><summary>example</summary>

*Assuming where things are:*

```sh
/usr/local/bin/mytool --check
cd /home/alice/projects/app && make
cp report.pdf /home/alice/Downloads/
```

*Asking where things are:*

```sh
"$(command -v mytool)" --check          # wherever it is installed
cd "$(git rev-parse --show-toplevel)" && make   # the project you are in
cp report.pdf "$(xdg-user-dir DOWNLOAD)"/
```

</details>

*Commonly called:* hard-coded paths; hard coding; 'works on my machine'.

*Seen outside us:* The standard description of hard coding lists exactly this as its classic failure: fixed installation paths and folder locations that do not exist on another system.

**Among us.** Five of our tools each assumed that a project's knowledge base sits in the top folder of its repository; the day one project put it in a subfolder, all five had to change. Nine of thirteen shared working copies of our repositories were out of date and were read as if they were current. One set of patches meant for an outside project lived in three different folders, and the author could not find it.

<details><summary>The 5 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-18 | 9 of 13 clones were off main, docs detached 41 behind | ideal-agent research shared-clones; decision 2026-11-19-roles-act-on-origin-main. |
| 2026-11-20 | Series landed in research/ because the first one did and the record accepted any path; the author could not find walleye's patches | docs research how-outgoing-series-got-two-homes; decision 2026-11-20-outgoing-items-live-in-upstream; ikb item material-and-file-have-a-home. |
| 2026-11-23 | 138 linked worktrees on 11-19, about 20 `wt-*` beside the clones, run logs at the top of ~/Projects | notes reflection-walleye.md, reflection-orchestration.md, reflection-ideal-agent.md; docs decision 2026-11-23-structure-lab-machine-homes; ideal-agent decision 2026-11-23 ... |
| 2026-12-02 | rust-ide-one's README header says "tad base (data/, through ikb)" while the base is in knowledge-base/ | observed on main 2026-12-02, no record raises it (research/one/2026-12-02/retrospective.md) |
| 2026-12-02 | follow.sh, check-own.sh, update-pins.sh, ikb and tad each assumed a base at the repository root | ikb decisions 2026-12-02-a-base-may-live-in-a-folder, 2026-12-02-the-base-key-is-tads; ikb #121 (v0.30.0), #123 (v0.31.0), #125 (v0.31.1); tad-engine #95 (tad 0.8.0). |

Read for the wider picture: [Hard coding (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Hard_coding).

Ask: `tad q pains --root place-assumed`

</details>

### The nearer instruction wins

**In the world.** People, and now AI agents, do what the nearest example does, not what the rule says. If a code base is full of the old way, the old way gets copied, however clearly the new way is written down somewhere else. It keeps happening because imitating is cheap and looking up the rule is not. At first sight a different kind of trouble - yet it is the question why are you here, left unanswered. And it explains why a well-designed answer is not enough unless it is also the easiest thing to reach.

*For example.* A team decides that scripts must stop on the first error, and writes it in the guidelines. The repository holds two hundred older scripts that do not. A newcomer writing script two hundred and one opens the nearest one as a template - and copies its habits, not the guideline nobody has open.

<details><summary>example</summary>

*The rule lives in a document; the example lives next door:*

```sh
# CONTRIBUTING.md, page 4:
#   "Every script starts with: set -eu"

head -2 scripts/deploy.sh        # the neighbour everyone copies
# #!/bin/sh
# cd /srv/app
```

*The rule lives where the work is checked:*

```sh
# the rule runs on every change, so breaking it is harder than keeping it
shellcheck scripts/*.sh
grep -L '^set -eu' scripts/*.sh   # lists the scripts that lack the line
```

</details>

*Commonly called:* cargo cult programming; copy-and-paste programming; conventions that live only in examples.

*Seen outside us:* Cargo cult programming - reproducing code from one place in another without understanding its purpose - is the long-known human form of it. With AI agents writing code it becomes sharper: an agent imitates what it sees most.

**Among us.** We have a rule that logic belongs in real programs, not in shell scripts. One repository still holds some two hundred shell scripts, so every new piece of work copied their style, rule or no rule. A note mentioned an old way of starting jobs; for fifteen hours sessions kept following it after it had stopped working. This is why the cure above cannot only be correct - asking the tool has to be easier than copying the script next door.

<details><summary>The 3 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-17 | 49% of the agent folder restated ideal-agent, two briefs contradicted it, and the patrol ran an old stored copy | ideal-agent research domain-layer, stored-starts; practice 46. |
| 2026-11-18 | An item named the lab-agent job route; keepers followed it 15 hours after its token answered 401 and lost z3 and z5b | ideal-agent research instructions-drift; decision 2026-11-18-instructions-name-intents. |
| 2026-11-30 | A bump fetched a 404 because the release was listed before its asset served (walleye #1525) | docs items release-public-once-its-assets-serve (open), part-word-renames (lab-tools #597). |

Read for the wider picture: [Cargo cult programming (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Cargo_cult_programming).

Ask: `tad q pains --root nearest-instruction-wins`

</details>

### Written once per variant

**In the world.** The same thing has to be written again for every kind of system it must fit: a service once for each service manager, a package once for each package format, an editor feature once for each language. The work grows as kinds times things, and the copies drift apart. It keeps happening because each ecosystem defines its own format and nobody owns the space between them.

*For example.* One small background program must start at boot. On a Linux that uses systemd it needs a unit file; on one that uses OpenRC it needs an init script. They say the same four things in two dialects, somebody writes both, and the second one is the one that gets forgotten when the first changes.

<details><summary>example</summary>

*The same service, written out twice by hand:*

```ini
# systemd:  /usr/lib/systemd/system/mytool.service
[Unit]
After=network.target
[Service]
ExecStart=/usr/bin/mytool --serve
Restart=on-failure

# OpenRC:   /etc/init.d/mytool
#!/sbin/openrc-run
command=/usr/bin/mytool
command_args="--serve"
supervisor=supervise-daemon
depend() { need net; }
```

*Said once (a sketch, not an existing format); both files printed from it:*

```toml
[service.mytool]
run     = ["/usr/bin/mytool", "--serve"]
needs   = ["network"]
restart = "on-failure"
```

</details>

*Commonly called:* the M-times-N problem; per-platform duplication.

*Seen outside us:* Code editors had it with programming languages - every editor needed its own support for every language - until the Language Server Protocol let one server per language serve every editor. Linux distributions still have it with background services: Alpine and Nura (formerly postmarketOS) hand-write two files per service, one for each service manager, and Debian requires one form and merely allows the other.

**Among us.** A small service that keeps the phone awake during tests existed only in the form one service manager (systemd) understands. Our phone image used the other (OpenRC), so two test runs failed for that reason alone. Three of our packages existed only in the format of one Linux distribution on the day we decided to support a second.

<details><summary>The 3 cases in our records, and what was read for the wider picture</summary>

| Seen | What happened | Where our records show it |
|---|---|---|
| 2026-11-30 | The profile copied what install scripts would do; an empty machine-id stopped dbus | docs decision 2026-11-30-osfact-runs-package-scripts-under-qemu-user-in-a-user-namespace; walleye research walleye-messagebus-run-reads-empty-machine-id. |
| 2026-12-02 | lpoco-health, console-scale and neard had only APKBUILDs, and lab/usb-access writes OpenRC-shaped files | docs research debian-as-walleye-base-measured; decision 2026-12-02-walleye-debian-beside-alpine-first-on-a-measure; lab-tools #719. |
| 2026-12-02 | lpoco-awake existed only as a systemd unit and its check asked systemctl, so walleye's OpenRC root failed both awake checks (runs 26, 27) | walleye research walleye-root-awake-has-no-openrc-form; lab-tools #715; docs item lpoco-awake-openrc. |

Read for the wider picture: [Debian Policy Manual 4.7.4.1, section 9.3 Starting system services](https://www.debian.org/doc/debian-policy/ch-opersys.html); [Langserver.org](https://langserver.org/); [pmaports extra-repos/systemd/systemd-services/APKBUILD](https://gitlab.nura.eco/nura/pmaports/-/tree/main/extra-repos/systemd/systemd-services).

Ask: `tad q pains --root once-per-variant`

</details>

<details><summary>The whole finding: does one nature lie behind them? Evidence for and against</summary>

47 pains, each a row of pains with where our records show it (tad q pains), read from origin/main of docs, google-walleye-lab, lab-tools, ideal-agent, ideal-knowledge-base, tad-engine, rhizoid and rust-ide-one and the sessions' reflections. Seven roots (notions of kind root): model-not-askable 9, fact-kept-as-copies 16, place-assumed 5, state-as-text 6, once-per-variant 3, limits-nobody-owns 5, nearest-instruction-wins 3.

The hypothesis - our facts and relations exist, but not as one typed, queryable whole; each tool holds its piece and the joins are strings, copies and conventions - is confirmed for the first five roots (39 of 47), and refined in three ways. (1) The strongest cases all sit at a join between two tools, not inside one: osfact and walleye's tests, osfact and the device manifest, the kernel's proven list and the root's mark, releases and pins, rhizoid's graph and idealkb's consumers list. Inside a tool the facts are typed already. (2) A typed model alone does not cure: osfact's model was a public Rust library and agents still grepped its TOML (ideal-agent research agents-route-around-the-model). Asking must be nearer than re-deriving. (3) "One whole" need not mean one store: twice on 2026-12-02 a copy or a separate home was chosen on purpose (devlab's notify writer; the base key in tad.toml, not idealkb.toml). What is wanted is one owner per fact, askable in a typed way, and typed references between owners.

It is rejected for two roots (8 of 47): limits and lifetimes nobody owns (the RAM disk, tokens, leftovers, idle waits), and the nearer instruction winning (imitation, retired routes, stored prompts). Those are a second nature; a typed whole would make them visible, not cure them. Also against: churn (osfact released 0.28.0 to 0.31.1 in one day, so any copy stales within hours), and the kernel and device-tree host tests (about 125) have no model to ask at all.

Seen on main today and raised by no record: the tools table, made this day to end copied specifics, already carries a stale copy (its osfact row says tag osfact-v0.30.2; the latest is osfact-v0.31.1); docs pins idealkb 0.25.0 while the others are at 0.31.1; idealkb's followers are listed twice (its consumers file, and docs' rhizoid graph).

The measure we have: ideal-agent shell-logic counts .sh files whose commands open with for, while, until, a function, sed, awk or jq. Whole tree at origin/main, run 2026-12-02 by the reader (a run, not a record): google-walleye-lab 202 of 223, docs 35 of 37, surya-lab 28 of 33, lab-tools 24 of 30, ideal-knowledge-base 20 of 24, device-template 3 of 5, tad-engine 2 of 4, rhizoid 2 of 4, ideal-agent 1 of 3, rust-ide-one 1 of 3. No script carries the phone-side mark, and no drift round is recorded yet. The whole reading, pain by pain, with what we already have toward the cure and where each tool still meets the others by strings: retrospective.md in the material folder.

</details>

## 2. What every thing needs

The troubles above all come from things that could not answer a simple question about themselves. So what should any thing in a computer be able to tell you? Looked at closely, a machine holds only a few basic kinds of thing - seven, by our count - and every one of them, whatever its kind, needs to be able to answer the same short list of questions: which one are you, what are you, where are you, who answers for you, how do I ask, where did you come from, why are you here, what do you touch, are you still true, who may change you, and how do we know. A running program, a file on disk and a key press are very different things. They owe the same answers.

### The kinds of thing

Seven kinds of thing. Everything we met - in our own troubles and in a hundred other systems - is one of these.

**A thing at rest.** Something that sits somewhere and stays as it is until something changes it: a document, a photo, an installed program, a saved setting. *In a machine: something that is kept: a file, a package, a system image, a setting's value, a row, a device description.*

*For example.* You find a file in a system folder and wonder what put it there and whether you may delete it. The machine can tell you who owns it and when it last changed. It cannot tell you what program wrote it, or why - unless the file came out of a package, in which case one tool does know.

<details><summary>example</summary>

*A file made while the system ran: three facts, no origin:*

```sh
stat -c '%U %y %s' /etc/hostname
# root 2026-10-04 00:31:19 +0200 5
# ...owner, time, size. What wrote it? For what? Nothing says.
```

*A file a package shipped: its owner can be asked:*

```sh
pacman -Qo /usr/bin/git      # /usr/bin/git is owned by git 2.56.1-1.1
pacman -Qkk git              # git: 757 total files, 0 altered files
# (Debian: dpkg -S and dpkg -V; Alpine: apk info --who-owns)
```

</details>

**A thing that runs.** Something that is going on: a program that is running, a download in progress, a backup job, a login session. It starts, does things to other things, and ends. *In a machine: something that happens over time and does work: a process, a service, a job, a build, a test run, a session.*

*For example.* Something on your computer is running and you want to know what it is, who started it, and why. You can find out - by collecting the answers one at a time, from different corners of the system. And the last one, why, usually is not there at all.

<details><summary>example</summary>

*Five answers, from five places, in five forms:*

```sh
ps -o pid,ppid,lstart,user -p 857     # which, when, as whom
readlink /proc/857/exe                 # what program
cat /proc/857/cgroup                   # whose: a path that hints at a service
ss -tnp | grep pid=857                 # what it touches on the network
# why it runs: no command
```

*One owner answers in one go - but only for what the service manager itself started:*

```sh
systemctl show dbus-broker.service \
  -p Id,Description,FragmentPath,TriggeredBy,ExecMainStartTimestamp,InvocationID
# Id=dbus-broker.service
# TriggeredBy=dbus.socket
# Description=D-Bus System Message Bus
# FragmentPath=/usr/lib/systemd/system/dbus-broker.service
```

</details>

**A thing that arrives.** Something that comes in from outside, or goes out, at one moment: a key you press, a message that arrives, the temperature a sensor just read, a tap on a screen. *In a machine: something that crosses the machine's edge at a moment: a key press, a network packet, a sensor reading, a message, a log line - and what the machine sends out the same way.*

*For example.* A program wants key presses. A machine has a dozen input devices - a power button, a lid switch, a mouse, a keyboard. Which one is the keyboard, and where does one listen for it? The system knows; it can say so in a page of text, or as data.

<details><summary>example</summary>

*A page of text to read through:*

```sh
cat /proc/bus/input/devices
# I: Bus=0019 Vendor=0000 Product=0001 Version=0000
# N: Name="Power Button"
# H: Handlers=kbd event0
# ...a dozen such blocks; pick the right one by eye
```

*The device describes itself:*

```sh
udevadm info --json=short /dev/input/event0 | jq '{DEVNAME, ID_INPUT_KEY, DEVPATH}'
# {"DEVNAME":"/dev/input/event0","ID_INPUT_KEY":"1",
#  "DEVPATH":"/devices/platform/PNP0C0C:00/input/input0/event0"}
```

</details>

**Someone who acts.** A person, or something acting on a person's behalf: you, the administrator, the company that shipped the program, an automated assistant. *In a machine: whoever or whatever is responsible for doing something: a person, an account, a service's identity, an AI agent, a vendor.*

**A place.** Somewhere a thing can be: this phone, that disk, a folder, an address on the network. *In a machine: where things are and what contains what: a device, a disk, a folder, a namespace, a network address, a port, a repository.*

**A wish written down.** A statement of how things ought to be: 'start this at boot', 'keep thirty days of backups', 'this folder is private'. It may or may not be what is actually the case. *In a machine: what should be so, as distinct from what is: a configuration, a declaration, a recipe, a rule, a schedule, a decision.*

**Something observed.** A note that something was checked and found to be so: a receipt, a test that passed, a meter reading with its date. *In a machine: a record that something was seen to be so, with when and under what conditions: a test result, a measurement, a log entry, a health report, a signature.*


### The questions

Eleven questions. None is technical; you would ask the same of a parcel left at your door.

1. **Which one are you?** Being able to say 'this one, not that one' - and still mean the same one tomorrow. *(identity; an id; a key)*
2. **What are you?** Knowing what sort of thing you are looking at, and how to read what it tells you: is that number seconds or bytes? *(type; schema; format; unit)*
3. **Where are you?** Where to find it. *(location; address; path)*
4. **Who answers for you?** Whom to ask, and whose word counts when two accounts differ. *(owner; source of truth; authority; maintainer)*
5. **How do I ask you?** A way to ask that anyone can find, and an answer in a form a person and a program can both read. *(interface; API; query; introspection)*
6. **Where did you come from?** What made it, out of what, and who set that going. *(provenance; lineage; origin; history)*
7. **Why are you here?** What it is for - who wanted it, and what would be missing without it. *(purpose; rationale; intent; requirement)*
8. **What do you touch, and what touches you?** What it needs, what it changes, and what would break if it went away. *(dependencies; relationships; reach; blast radius)*
9. **Are you still true, and who ends you?** Is it still going, still valid, still needed - and whose job is it to clear it away? *(state; lifetime; freshness; garbage collection)*
10. **Who may use or change you?** Who is allowed. *(permissions; access control; capabilities)*
11. **How do we know?** Has anyone checked - when, how, and on what? *(evidence; verification; attestation; test result)*

### How they come together

And this is how they come together: the answer to a question is another thing. Ask a file where it came from, and the answer is a program that ran. Ask that program why it ran, and the answer is a wish somebody wrote down. Ask who answers for the wish, and the answer is a person. Each answer can be asked the same questions in turn. A machine understood this way is one connected body of knowledge, and a program is simply a walk through it.

```mermaid
flowchart LR
    t(["any thing"])
    t -->|"Where are you?"| n_place["A place"]
    t -->|"Who answers for you?"| n_actor["Someone who acts"]
    t -->|"Where did you come from?"| n_thing_that_runs["A thing that runs"]
    t -->|"Why are you here?"| n_intent["A wish written down"]
    t -->|"What do you touch and what touches you?"| n_thing_at_rest["A thing at rest"]
    t -->|"Who may use or change you?"| n_actor["Someone who acts"]
    t -->|"How do we know?"| n_evidence["Something observed"]
```

*What to see: seven of the eleven questions are answered by pointing at another thing, which can be asked in turn. The other four - which one, what, how to ask, still true - the thing answers about itself.*

### How Linux answers today

How well does an ordinary Linux machine answer today? We asked it - seven kinds of thing, eleven questions each. Where things are, it answers well. Where a thing came from, what it is for and what depends on it, almost nobody knows: nothing on the machine records which program wrote a file, why a setting has its value, or which program reads which file. Most of the rest is known in pieces, each piece asked for in a different way.

| | 1 which one | 2 what | 3 where | 4 who answers | 5 how to ask | 6 where from | 7 why | 8 touches | 9 still true | 10 who may | 11 how known |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| **A thing at rest** | ◔ | ○ | ● | ◔ | ◔ | ○ | ○ | ○ | ◔ | ● | ◔ |
| **A thing that runs** | ◔ | ● | ◔ | ◔ | ◔ | ◔ | ◐ | ◐ | ◔ | ◐ | ◐ |
| **A thing that arrives** | ◔ | ◔ | ● | ◔ | ◔ | ● | ○ | ◔ | ◔ | ◔ | ○ |
| **Someone who acts** | ◔ | ◔ | ● | ○ | ◔ | ○ | ○ | ◐ | ◔ | ◐ | ◐ |
| **A place** | ● | ● | ● | ◔ | ● | ○ | ○ | ◐ | ◔ | ● | ◔ |
| **A wish written down** | ◐ | ◔ | ◔ | ◔ | ◔ | ○ | ○ | ○ | ◔ | ● | ◔ |
| **Something observed** | ◔ | ◔ | ◔ | ● | ● | ● | ○ | ○ | ○ | ● | ◔ |

● can be asked, and answers as data (16) - ◐ only as text for people (9) - ◔ in pieces, each asked differently (35) - ○ nobody holds it (17)

*What to see: read down the columns, not along the rows. A full dot is rare, and some questions have none under them, whatever the kind of thing.*

```mermaid
xychart-beta horizontal
    title "Of seven kinds of thing, how many can answer each question as data"
    x-axis ["1 which one", "2 what", "3 where", "4 who answers", "5 how to ask", "6 where from", "7 why", "8 touches", "9 still true", "10 who may", "11 how known"]
    y-axis "kinds of thing" 0 --> 7
    bar [1, 2, 4, 1, 2, 2, 0, 0, 0, 4, 0]
```

*What to see: no question is answered as data for every kind of thing, and several are answered for none.*

<details><summary>A thing at rest: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which file or package this is, even after it moves | A path - a name that changes when it moves; a fingerprint of its contents only inside stores built for that (git, Nix, ostree) | scattered | standard |
| What are you? | What kind of content it holds, in what format | Guessed from the name's ending or the first bytes (the file command); nothing declares it | nobody | standard |
| Where are you? | Which folder, which filesystem, which disk | Its path, and findmnt for the filesystem under it, as numbers and JSON | asked | run |
| Who answers for you? | Which package or program is responsible for it | The package database for files a package shipped (pacman -Qo, dpkg -S, apk info --who-owns); for files made while running - /etc/hostname, caches, state - nobody | scattered | run |
| How do I ask you? | One way to ask about it and to read it | stat for size, owner and times; its contents are bytes whose form each reader must already know | scattered | run |
| Where did you come from? | What wrote it, from what, and when | Nothing records which program wrote a file: /etc/hostname gave an owner, a time and a size, no more | nobody | run |
| Why are you here? | What it is there for | A comment inside it, if its author left one | nobody | standard |
| What do you touch, and what touches you? | Which programs read it, and what would break without it | Nobody knows who reads a configuration file; who has it open this instant can be listed (lsof) | nobody | standard |
| Are you still true, and who ends you? | Whether it is current or stale, and who deletes it | A modification time; lifetimes declared for some folders only (tmpfiles.d) | scattered | standard |
| Who may use or change you? | Who may read or change it | Owner, group and mode bits from stat; access lists | asked | run |
| How do we know? | Whether it is intact and is what was shipped | The package manager can compare shipped files with their checksums (pacman -Qkk said 757 files, 0 altered); everything else is unchecked | scattered | run |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature thing-at-rest`

</details>

<details><summary>A thing that runs: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which process or service this is, in a way that survives a restart | A process id, reused after the process ends; systemd adds a unit name and an invocation id (systemctl show -p InvocationID) - only for what it started | scattered | run |
| What are you? | Which program it is and with which arguments | /proc/PID/exe names the program exactly; /proc/PID/cmdline holds the arguments | asked | run |
| Where are you? | Which machine, container, control group and namespaces it runs in | /proc/PID/cgroup and the ns links, one text file per fact | scattered | run |
| Who answers for you? | Which service manager or session is responsible for it | On systemd the control group names the unit (systemctl status PID); for anything started by a script, only the parent's process id | scattered | run |
| How do I ask you? | One way to put all these questions | A folder of text files per process in /proc; typed answers over D-Bus and varlink for systemd's units only | scattered | run |
| Where did you come from? | Who started it, from what description, on whose behalf | The parent's id; for a unit its file (FragmentPath) and what triggered it; the person behind it (loginuid) was unset on the service tried | scattered | run |
| Why are you here? | What wanted it running | A unit's one-line Description and what wants it; for a process started by hand or by a script, nothing | text | run |
| What do you touch, and what touches you? | Which files, sockets and devices it has open; what it started | /proc/PID/fd (needs privilege - an ordinary user saw none), ss -p for sockets, as text | text | run |
| Are you still true, and who ends you? | Whether it is alive and healthy, and who stops it | ActiveState for units, typed; health only if the service reports it; a process left behind by an ended script has nobody to end it | scattered | run |
| Who may use or change you? | What it is allowed to do | User id, capability bits as a hexadecimal number in /proc/PID/status, a unit's sandbox settings (systemd-analyze security) | text | standard |
| How do we know? | Whether it did its job | An exit code and lines of log text | text | standard |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature thing-that-runs`

</details>

<details><summary>A thing that arrives: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which event this is, from which source | An input event carries its device, a time and a code; a network packet its addresses and ports; no common form | scattered | standard |
| What are you? | What it means and in what unit | Input events have named codes and ranges; sensor channels carry a scale; netlink messages are described by YAML specs; much else is raw bytes | scattered | standard |
| Where are you? | Where to receive it | A device node such as /dev/input/event0, with stable names by path; the udev database as JSON | asked | run |
| Who answers for you? | Which driver or service is the source of truth for it | The driver is named in the udev database; which program interprets the events for everyone else is convention | scattered | run |
| How do I ask you? | One way to subscribe and to read | A different one for each kind: device calls for input, text files for sensors, netlink for the network, sockets for connections | scattered | standard |
| Where did you come from? | Which piece of hardware, through which driver | The device's path through the hardware tree, in the udev database | asked | run |
| Why are you here? | Why anything is listening for it | Nothing records it | nobody | standard |
| What do you touch, and what touches you? | Who receives it | For a connection, ss -p names the process as text; for a device, nobody records who holds it open | scattered | run |
| Are you still true, and who ends you? | Whether the source is still there and the reading fresh | Add and remove events from udev; a time stamp on each event | scattered | standard |
| Who may use or change you? | Who may listen or send | Permissions on the device node; seat rules for the person at the screen | scattered | standard |
| How do we know? | Whether the reading is right | Calibration files for some devices; no record that a reading was checked | nobody | standard |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature thing-that-arrives`

</details>

<details><summary>Someone who acts: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which person or service this is | A user id and name on this machine; systemd's user database answers as JSON (userdbctl); the same person on another machine is another id | scattered | run |
| What are you? | Whether it is a person, a service or an agent | Implied by the id's range and its shell; nothing says 'this is an AI agent' | scattered | run |
| Where are you? | Where they are signed in | loginctl list-sessions, as JSON | asked | run |
| Who answers for you? | Who vouches for them | Nothing on the machine records who created an account or on whose word | nobody | standard |
| How do I ask you? | One way to ask about them | getent, userdbctl, loginctl - three tools, three forms | scattered | run |
| Where did you come from? | Who created the account, and when | Not recorded | nobody | standard |
| Why are you here? | What the account is for | A free-text name field, if filled in | nobody | standard |
| What do you touch, and what touches you? | What they own and what they are running | Lists of processes and files by owner, as text | text | standard |
| Are you still true, and who ends you? | Whether the account and the session are still valid | Session state from loginctl; account expiry in a separate database | scattered | standard |
| Who may use or change you? | What they are allowed to do | Group lists, sudo rules and policy files, each in its own text form | text | standard |
| How do we know? | How they proved who they are | Lines in the log | text | standard |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature actor`

</details>

<details><summary>A place: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which disk, partition, address or machine this is | Stable identifiers - UUIDs for filesystems, addresses for the network - from lsblk and ip as JSON | asked | run |
| What are you? | What kind of place it is | Filesystem type and device kind from lsblk and findmnt | asked | run |
| Where are you? | What contains it | The tree of disks and partitions from lsblk; the hardware path from udev | asked | run |
| Who answers for you? | Who manages it | A line in fstab, a mount unit, or whatever script mounted it | scattered | standard |
| How do I ask you? | One way to ask | lsblk, findmnt and ip all answer in JSON | asked | run |
| Where did you come from? | Who created it and when | At most a creation time inside the filesystem | nobody | standard |
| Why are you here? | What it is for | A comment in fstab, if any | nobody | standard |
| What do you touch, and what touches you? | What lives there and who is using it | Listed as text (findmnt, fuser) | text | standard |
| Are you still true, and who ends you? | How full and how healthy it is | Free space from the filesystem, health from the disk itself (SMART), each asked differently | scattered | standard |
| Who may use or change you? | Who may enter and write | Mount options and permissions | asked | standard |
| How do we know? | Whether it is sound | A filesystem check, the disk's self-test, verity hashes where set up | scattered | standard |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature place`

</details>

<details><summary>A wish written down: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which setting or declaration this is | A file path and a key inside it, in that program's own notation | text | standard |
| What are you? | What values it accepts and what they mean | A manual page; a few programs can check their own configuration (nginx -t, systemd-analyze verify) | scattered | standard |
| Where are you? | Where the value in force is written | Several folders searched in an order each program defines; systemd can print the merged result (systemd-analyze cat-config) | scattered | standard |
| Who answers for you? | Who set it: the package, the administrator, a tool | Not recorded; guessed from which folder the file is in | scattered | standard |
| How do I ask you? | One way to ask what is in force | systemctl show for units, typed; every other program its own way or none | scattered | run |
| Where did you come from? | Who changed it, when, from what | Not recorded, unless the folder happens to be kept in git | nobody | standard |
| Why are you here? | Why it is set so | A comment, if any | nobody | standard |
| What do you touch, and what touches you? | Which program reads it | Nobody knows which program reads which setting | nobody | standard |
| Are you still true, and who ends you? | Whether it is in force yet or waits for a restart | systemd says whether a reload is needed (NeedDaemonReload); elsewhere unknown | scattered | run |
| Who may use or change you? | Who may change it | File permissions | asked | standard |
| How do we know? | Whether it was applied and is valid | Each program's own check, where it has one | scattered | standard |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature intent`

</details>

<details><summary>Something observed: each question, what it comes to, and who answers today</summary>

| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |
|---|---|---|---|---|
| Which one are you? | Which observation this is | The journal gives every entry a cursor; test results get whatever name their script chose | scattered | run |
| What are you? | What was observed, in what terms | The journal's fields are named and typed, but the message itself is a free sentence | scattered | run |
| Where are you? | Where it is kept | The journal, files under /var/log, a build server - each its own | scattered | standard |
| Who answers for you? | Which process and service reported it | The journal attaches trusted fields it fills in itself: process, unit, user, boot | asked | run |
| How do I ask you? | One way to ask | journalctl -o json, for what went into the journal | asked | run |
| Where did you come from? | What produced it, in which run of the machine | The same trusted fields, including the boot it happened in | asked | run |
| Why are you here? | What question it was meant to settle | Not recorded | nobody | standard |
| What do you touch, and what touches you? | What exactly it is evidence about - which version, which configuration | The boot is recorded; the version of the program and the settings in force are not | nobody | standard |
| Are you still true, and who ends you? | Whether it still holds for what is installed now | Nothing ties a result to the version it was observed on | nobody | standard |
| Who may use or change you? | Who may read it | Group membership for the journal | asked | standard |
| How do we know? | Whether the record itself can be trusted | The journal can seal its entries; test results are plain files | scattered | standard |

Checked: run = tried on our lab machine on 2026-12-02; standard = the tool's documented use, not run. Ask: `tad q answers --nature evidence`

</details>

### The troubles, read again

Read back with this list in hand, each kind of trouble in part 1 is one of the questions left unanswered - including the two we had first set aside as a different kind of trouble. Things nobody cleans up are things that cannot say who ends them; rules that lose to the nearest example are things that do not carry their own reason.

| The trouble | The question that went unanswered |
|---|---|
| Where a thing lives is assumed, not declared | **Where are you?** |
| One fact kept as several copies | **Who answers for you?** |
| A model exists but cannot be asked | **How do I ask you?** |
| Written once per variant | **Where did you come from?** |
| The nearer instruction wins | **Why are you here?** |
| Limits and lifetimes nobody owns | **Are you still true, and who ends you?** |
| State kept as free text, where it could be a record or read off | **Are you still true, and who ends you?** |

<details><summary>The whole finding, with its sources and its limits</summary>

The author's notion (turn 2026-12-02-the-natures-of-things-and-what-all-need): every thing needs to say where it is, to have a source of truth, a transparent way to ask it and an intelligible answer; a process its id, its executable, what it touches, who brought it up and why; a file what produced it, why and how; an input where to get it and what it means. Worked through against everything read in this research, that notion is two lists and one rule.

Seven natures of thing (notions of kind nature). A thing at rest (a file, a package, an image, a setting's value). A thing that runs (a process, a service, a job, a build). A thing that arrives (a key press, a packet, a sensor reading, a message - and what leaves the same way). Someone who acts (a person, an account, a service's identity, an agent). A place (a device, a disk, a folder, an address). A wish written down (a configuration, a declaration, a rule, a decision). Something observed (a test result, a measurement, a log entry). The first, second and fourth are exactly the three kinds of the W3C provenance model - entity, activity, agent; the last is what telemetry standards describe; place, arrival and intent are what operating systems add. Nothing we met in 47 pains or 106 systems fell outside the seven.

Eleven questions every one of them must be able to answer (notions of kind question). Which one are you (identity). What are you (kind, shape, units). Where are you (place). Who answers for you (the source of truth). How do I ask you (a plain way to ask, an answer that can be understood). Where did you come from (what produced it, from what, who started that). Why are you here (the wish it serves). What do you touch and what touches you (reach). Are you still true and who ends you (state and lifetime). Who may use or change you (authority). How do we know (evidence, or that nobody has looked). The author's four - where, source of truth, way to ask, intelligible answer - are the third, fourth and fifth; his examples supplied the sixth, seventh and eighth. Zachman's old grid asks six of them (what, how, where, who, when, why); provenance standards answer the sixth; the DMTF's Common Information Model tried the eighth for every managed element.

The rule that joins them: the answer to a question is another thing. Asked where it came from, a file names a thing that ran; asked why, a running service names a wish written down; asked who answers for it, anything names an actor; asked how we know, it names something observed; asked where, a place. So the seven natures are the kinds of node and the eleven questions the kinds of link, and "the machine as one typed system of related data" is nothing more exotic than this: every thing can be asked the same questions, and its answers lead to other things that can be asked in turn. A program is a walk along those links.

How Linux answers today (table answers: 7 natures by 11 questions, 77 cells, each with who answers and in what form; the cells marked run were tried on the lab machine on 2026-12-02, the rest are the tools' documented use). 16 can be asked for and come back typed; 9 exist only as text laid out for people; 35 are scattered - in pieces, each asked a different way; 17 are held by nobody. What is well answered is place (disks, mounts, addresses, devices: lsblk, findmnt, ip, udev all speak JSON) and who wrote a log entry (the journal's trusted fields). What nobody holds is origin, purpose and reach: nothing records which program wrote a file, why a setting is set, which program reads which file, or what version a test result was observed on. A file made at run time - /etc/hostname - answered with an owner, a time and a size, and no more.

This re-reads the retrospective. Each of the seven roots of our pains is one question left unanswered (notions.lacks): copies - who answers for you; a model that cannot be asked - how do I ask you; a place assumed - where are you; state as text - are you still true; written once per variant - where did you come from (the two files had no common origin); limits nobody owns - who ends you; the nearer instruction wins - why are you here (the rule was not carried with the thing). The two roots first set aside as a second nature that types do not cure are questions of this same list - lifetime and purpose. They are not cured by typing alone, but they belong to the one picture: a thing with no answer to "who ends you" is a leak waiting, and one with no answer to "why" will be copied without understanding. That corrects the earlier finding's "second nature" from outside the picture to inside it.

Limits of this finding. The seven and the eleven are a reading, checked against what we collected, not a proof that no eighth nature exists; time and change are treated as part of origin and lifetime rather than as a nature of their own, which may prove wrong. The grid describes one ordinary systemd-based Linux (the lab machine, CachyOS, systemd 262); an OpenRC or Android system answers fewer cells. Cells marked standard were not run.

Read for it: [OpenTelemetry: Resources](https://opentelemetry.io/docs/concepts/resources/); [PROV-DM: The PROV Data Model (W3C Recommendation)](https://www.w3.org/TR/prov-dm/); [PROV-Overview (W3C)](https://www.w3.org/TR/prov-overview/); [Common Information Model (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Common_Information_Model_(computing)); [Zachman Framework (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Zachman_Framework).

</details>

## 3. The ideal: one

Imagine a machine that could answer questions about itself as reliably as a well-typed program answers its compiler: what is installed and why, which service needs which file, what was tested on which build, who is responsible for this setting. Nothing on that list is exotic - each answer exists somewhere on every machine today. What is missing is that the answers are connected and can be asked for. One is the name for a system built that way. It has the seven properties below. Each is an old and well-known idea; what is new is wanting all of them at once, across a whole machine.

**Asking is nearer than re-deriving.** Asking the part that knows must be easier than guessing from its files. If guessing is easier, people will guess. *Elsewhere this is called make the right thing the easy thing.*

*For example.* Which branch am I on? Git keeps that in a file anyone can read, and scripts do read it. Git also offers a command that is shorter than reading the file. Where the short command exists, people use it, and nothing breaks when the file's layout changes. The right way wins by being the easy way.

<details><summary>example</summary>

*Possible, undocumented, and everyone does it:*

```sh
sed 's|ref: refs/heads/||' .git/HEAD
```

*One short command, so nobody bothers to guess:*

```sh
git branch --show-current
```

</details>

**crius: typed live data between running programs.** Running programs hand each other real typed in-memory data instead of text; the shell that moves and changes it is itself a Rust program, and text, files and windows are only renders at the end. Live communication, not storage: both sides agree on the type when they connect. A piece of one; succeeds argenv (one Rust declaration that is at once a program's contract and its typed accessor). The author's direction of 2026-12-03, for later: turns 2026-12-03-225521 and 2026-12-03-231118.

**One owner per fact.** Every fact is written down in exactly one place, by whoever is responsible for it. Everyone else looks it up there. *Elsewhere this is called a single source of truth.*

*For example.* The internet\'s name system is the everyday proof that this works. Nobody keeps their own list of which name has which address any more; one owner publishes it and every program looks it up. Where people still keep private copies - a hosts file on each server - they go stale exactly as you would expect.

<details><summary>example</summary>

*A copy on every machine:*

```sh
# on each of forty servers, by hand:
grep db /etc/hosts
# 10.0.3.17   db.internal     <- moved last month; six servers still say this
```

*One place answers; everyone asks it:*

```sh
getent hosts db.internal      # asks the one place that owns the answer
```

</details>

**Each step pays on day one.** Each step has to make somebody's work easier on the day it lands, without anything else having to change first. The grand attempts that skipped this are the ones that died. *Elsewhere this is called incremental adoption.*

*For example.* A code checker that can be switched on for one file today, and finds a real bug in it this afternoon, spreads through a team by itself. A new framework that pays off once the whole code base has been moved onto it usually never gets that far.

**Programs are views.** A test, a report or a dashboard is a question put to the system's knowledge, and its answer stays true when the knowledge changes. *Elsewhere this is called views, as in a database; derived data.*

*For example.* A spreadsheet cell holding a formula is a view: you never retype the total, it follows the numbers. A saved database query is the same. The alternative is the monthly report that was true on the day someone made it.

<details><summary>example</summary>

*A report somebody recomputes and pastes:*

```sql
-- run once, paste the result into the report, forget
SELECT customer_id, sum(amount) FROM invoices
 WHERE paid = false GROUP BY customer_id;
```

*A view: the question is kept, the answer is always current:*

```sql
CREATE VIEW unpaid AS
SELECT customer_id, sum(amount) AS owed FROM invoices
 WHERE paid = false GROUP BY customer_id;

SELECT * FROM unpaid;      -- true whenever it is asked
```

</details>

**Owners refer to each other by identity.** One part points at another part's fact the way a row in a database points at another row: by a key that has to exist. A broken link is refused at once instead of being discovered months later. *Elsewhere this is called foreign keys; referential integrity.*

*For example.* An order has to say which customer it belongs to. Write the customer\'s name into the order, and a renamed or misspelt customer leaves orders pointing at nobody - silently. Point at the customer\'s row instead, and the database refuses to store an order for a customer that does not exist.

<details><summary>example</summary>

*Pointing by name: nothing notices a typo or a rename:*

```sql
CREATE TABLE orders (
  id       INTEGER PRIMARY KEY,
  customer TEXT            -- "ACME Ltd", "Acme Ltd.", "ACME" ...
);
```

*Pointing by key: the database refuses a link to nothing:*

```sql
CREATE TABLE orders (
  id          INTEGER PRIMARY KEY,
  customer_id INTEGER NOT NULL REFERENCES customers(id)
);
```

</details>

**Text is a rendering.** What people read - a configuration file, a report, the output of a command - is printed from the knowledge. It is never the place the knowledge lives, and nothing reads it back to find out what is true. *Elsewhere this is called generated, not hand-edited; structured output.*

*For example.* A service manager can tell you about a service in a paragraph laid out for human eyes, or hand over one exact value. Both come from the same knowledge inside it. Trouble starts only when a program reads the paragraph.

<details><summary>example</summary>

*Text for a person to read:*

```sh
systemctl status nginx
# * nginx.service - A high performance web server
#      Active: active (running) since Tue 2026-12-01 09:14:02 CET; 1 day ago
```

*The same knowledge, as the value a program needs:*

```sh
systemctl show -p ActiveState --value nginx      # active
```

</details>

**The whole is known before it runs.** What the system consists of is written down and checked before it starts, so a mistake is refused at the desk instead of being found in the field. *Elsewhere this is called declarative configuration; infrastructure as code; parse, don't validate.*

*For example.* Edit a web server\'s configuration, restart it, and learn about the typo from the outage. Or let the server read the new configuration first and refuse it at the desk. Compilers do this for programs; the better system tools do it for configuration.

<details><summary>example</summary>

*Find out by starting it:*

```sh
vi /etc/nginx/nginx.conf
systemctl restart nginx          # ...and the site is down: unexpected "}"
```

*Have it checked before anything starts:*

```sh
vi /etc/nginx/nginx.conf
nginx -t && systemctl reload nginx    # checked whole; applied only if it holds

sshd -t                          # the same idea for the ssh server
systemd-analyze verify mytool.service
```

</details>


<details><summary>The author's words that started this, and each property in detail</summary>

The author (2026-12-02), to the Top Coordinator, asking for this research (relayed in its brief; the moment is when the brief was written); he said, in order: "basically the solution is to stop treating os as a bunch of programms and files and start treating it for what it is - one machine - one program runs on it - and it can produce files but it doesnt run on files, its cohesive typed data with real relations like it is in a proper strong programming language like rust ; it can have different "programms" but they are just different views, different states, and functions that relate in the same one os program." / "can we spawn another retrospective research that will research all this, and more, and in light of all the hurdles and pains we had to deal with and bound to deal with with current state of things ?" / "yes, so not only this but a proper scrape of the internet to find any other." / "it can place findings into a new ikb repo for now under myname something like one-research, where we dont yet have anything for the true one, but only probing researching, discovering notions, and ikb is the only simple tool we have at hand to organize the process of notioning and searching and researching itself." / "also it is related to rhizome, and its prior art, to unison programming language and so on, and again there maybe much more that we dont know about, like bits and pieces for it are scattered here and there in the world, hence the research and hard think of making sense of it all". Earlier the same day, naming rust-ide-one (kept whole in grenudi/rust-ide-one, turn 2026-12-02-rust-ide-one-fork-and-user-build): "everything that we are working on slowly crawling into one system, hence, when its time it all will become part of "one""

| Property | In our terms | Which of our tools carries it today | Read for the wider picture |
|---|---|---|---|
| **Asking is nearer than re-deriving** | The owner's answer is the easiest thing to reach and to imitate - one command, typed output - so that nobody greps its files. A model that is harder to ask than to parse is routed around. | rust-ide-one, the tools table | [Hyrum's Law](https://www.hyrumslaw.com/) |
| **crius: typed live data between running programs** | Running programs hand each other real typed in-memory data instead of text; the shell that moves and changes it is itself a Rust program, and text, files and windows are only renders at the end. Live communication, not storage: both sides agree on the type when they connect. A piece of one; succeeds argenv (one Rust declaration that is at once a program's contract and its typed accessor). The author's direction of 2026-12-03, for later: turns 2026-12-03-225521 and 2026-12-03-231118. | nothing yet |  |
| **One owner per fact** | Every fact has exactly one place that holds it and answers for it; everywhere else it is asked for or derived, never written again. One whole does not mean one store. | git-rhizoid | [Don't repeat yourself (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself); [Single source of truth (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Single_source_of_truth) |
| **Each step pays on day one** | Every step toward one must leave its first user better off at once, alone - rhizome's bar. No step asks everything to move first. | shell-logic and the drift round | [[Nepomuk] Nepomuk in 4.13 and beyond](https://mail.kde.org/pipermail/nepomuk/2013-December/004858.html); [Update to the Update (WinFS team blog)](https://learn.microsoft.com/en-us/archive/blogs/winfs/update-to-the-update) |
| **Programs are views** | A test, a report, a check, a build step is a question asked of the whole and kept true as it changes - the author's 'different views, different states, and functions that relate in the same one'. | tad and ikb |  |
| **Owners refer to each other by identity** | A fact in one owner points at a fact in another through a checked reference - an id that must exist there, or a fingerprint of the thing - not through a name, a path or a version typed as text. | rhizome |  |
| **Text is a rendering** | Unit files, images, pages, patches and command output are produced from the typed whole, from the same code path as its data form; nothing reads them back to learn what the system is. | nothing yet | [libxo: Introduction](https://libxo.readthedocs.io/en/latest/intro.html) |
| **The whole is known before it runs** | What is in the system - parts, services, who reads what, what was proven - is declared and checked in one place before anything boots, so that a gap is refused at composition, not found on the device. | osfact | [Snowflake Server](https://martinfowler.com/bliki/SnowflakeServer.html); [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/) |

Ask: `tad q notions --kind property`

</details>

## 4. A wider view: not only computers

Nothing in the last two parts is really about computers. A thing that cannot say where it came from, or what depends on it, is as familiar in a hospital, a shipyard or a library as in a machine. So we asked a wider question: who in the world has understood these things best? Not only the philosophers one would first think of - we read them too - but anyone: trades where a mistake kills, sciences that had to measure it, mathematics that proved it, peoples who navigate oceans by it or build it into their grammar. We stated each notion on its own, without its example, went looking for everyone who holds it, and ranked them on three tests: how exactly they hold it, how long it has had to work, and whether it was ever proved or measured.

### Who grasps it best

The result, notion by notion. The surprise is how rarely the best grasp belongs to a thinker, and how often to somebody whose aircraft must not fall and whose medicine must not poison.

| The notion | Grasped best by | Then by |
|---|---|---|
| A thing is where its relations meet | **The Yoneda lemma** (mathematics) | Saussure; Double-entry bookkeeping |
| What holds a thing up does not show by itself - and yet it is nowhere else | **Darwin** (a science) | Susan Leigh Star, infrastructure; Contact tracing |
| We see the web only where it tears | **Susan Leigh Star, infrastructure** (a science) | Heidegger: breakdown; Actor-network theory |
| Things are slow processes | **Life-limited aircraft parts (14 CFR 43.10)** (a working practice) | Prigogine, dissipative structures; Abhidharma |
| Every thing can answer for itself | **GS1 EPCIS** (a standard) | Rhetorical circumstances (Hermagoras to the confessors); Asset Administration Shell |
| The answers exist at birth, and are thrown away at each handover | **Drug batch records (GMP)** (a working practice) | Life-limited aircraft parts (14 CFR 43.10); Hallmarking of precious metals |
| The kind, the variant, and this one | **FRBR / IFLA Library Reference Model** (a standard) | Taxonomic type specimens; Airworthiness directives (14 CFR part 39) |
| The name is not the thing | **IFLA LRM nomen** (a standard) | Taxonomic type specimens; Confucius, rectification of names |
| There is no 'up': every answer is relative to a reference | **International Celestial Reference Frame (ICRF3)** (a working practice) | Einstein 1905; Etak navigators (Caroline Islands) |
| What is known has an age and a width | **Guide to the expression of uncertainty (GUM)** (a standard) | Kalman filter; Bayes and Laplace |
| A hidden relation is a claim until it is tested | **Metrological traceability (VIM)** (a standard) | Pearl's causal hierarchy; Evidential languages (Tuyuca, Quechua, Turkish) |
| Causes run in circles, and undoing is not doing backwards | **Hysteresis (Ewing; cell-cycle switch)** (a science) | Yellowstone: removal and restoration are not mirror images; Donella Meadows |
| Enough of a little becomes something else | **Alternative stable states (Lewontin, May, Scheffer)** (a science) | Catastrophe theory (Thom, Zeeman); Hegel: measure; the nodal line |
| The gap between what should be and what is does the work | **Cannon, Sterling: homeostasis and allostasis** (a science) | Jidoka and andon; Good regulator theorem and requisite variety |
| The model is a raft | **Hayek** (a science) | Elinor Ostrom; Coordinated Universal Time (UTC) |

*What to see: the first column is ours; the second is almost never a philosopher. It is a trade, a law, a measurement rule or a proof - something that had to work.*

```mermaid
pie showData title What kind of thing grasps a notion best (the top three of each)
    "a working practice" : 16
    "a science" : 16
    "a standard" : 6
    "philosophy" : 3
    "mathematics" : 3
    "a tradition" : 1
```

*What to see: of the top three graspers of every notion, most are practices, standards and sciences; philosophy and the old traditions state the notions early and well, but rarely hold them best.*

### The notions, one by one

#### What the world confirms

**A thing is where its relations meet.** We speak as if things came first and then happened to be connected. Look closely and it is the other way round: take away everything a thing depends on, borders on and is used for, and nothing is left to point at. A rafter is a rafter only in a building; a hammer is a hammer only among nails, boards and somebody building.

- *The Yoneda lemma.* In category theory two objects are the same, up to isomorphism, exactly when their relations to all other objects are the same: an object is told apart by its relations alone. A theorem, not a view.
- *Saussure.* A sign has its value only from all the other signs in the system: sheep and mouton mean the same but differ in value because English also has mutton. *(1916; argued; the base of structural linguistics)*
- *Double-entry bookkeeping.* Every transaction is written as a relation between at least two accounts with equal amounts, so an error shows as an imbalance. *(Known from a 1211 ledger, printed by Pacioli in 1494, universal since (secondary source))*

*Where it may be wrong:* Aristotle, primary substance - the individual thing underlies everything else said of it and stays numerically one while its qualities and relations change, so identity is prior to relation. Harman, object-oriented ontology - objects withdraw from all relations; every relation is only a partial translation of its terms. Kripke - a name picks out the same individual however its descriptions vary, so the thing is not the bundle of what is said of it. Lewis, intrinsic properties - a thing has some properties (mass, the stock example) by how it alone is, shared by any perfect duplicate. Relations-need-relata objection - a relation needs things to relate; a world of relations without relata is incoherent.

**For us.** Our first question - which one are you - is not separate from the others. A name is a label people agreed on; what makes a thing this thing is what it is made of and what it rests on. But the opponents are right that relations alone are not enough: two things can stand in the same relations and still be two. Those who handle this best all anchor a thing the same way - in its origin: the record made at its making, the specimen, the registered birth. So: identity is where a thing came from, held fast; names are labels; the rest is relations. Our earlier design, rhizome, had the first half of this for program code - a fingerprint of a thing and everything beneath it.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (34)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **The Yoneda lemma** | neighbour | tested | In category theory two objects are the same, up to isomorphism, exactly when their relations to all other objects are the same: an object is told apart by its relations alone. A theorem, not a view. |  |  | A proved theorem: an object is determined, up to sameness, by its relations to all others. Nothing states the notion more exactly. | [Yoneda lemma (nLab)](https://ncatlab.org/nlab/show/Yoneda+lemma) |
| 2 | **Saussure** | linguistics | stated | A sign has its value only from all the other signs in the system: sheep and mouton mean the same but differ in value because English also has mutton. | 1916; argued; the base of structural linguistics | About signs within one language state; read through Wikipedia. | Exact for a whole domain and built on for a century: a word's value is nothing but its difference from the other words. | [Course in General Linguistics (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Course_in_General_Linguistics) |
| 3 | **Double-entry bookkeeping** | accounting | practised | Every transaction is written as a relation between at least two accounts with equal amounts, so an error shows as an imbalance. | Known from a 1211 ledger, printed by Pacioli in 1494, universal since (secondary source) | Balancing shows arithmetic errors, not whether the transaction was real | The longest-running practice: for seven centuries every fact of commerce has been written as a relation between two accounts, and an error shows as an imbalance. | [Double-entry bookkeeping (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Double-entry_bookkeeping) |
| 4 | **The Pali suttas: dependent origination** | buddhism | stated | The short formula: when this is, that is; from the arising of this, that arises; when this is not, that is not. Twelve links run from ignorance to aging and death, and cessation runs the same chain. |  | Not-self and impermanence follow from it. | The oldest plain statement, and the most thorough when read with Nagarjuna: what arises in dependence has no being of its own. | [Bodhi Sutta: Awakening (3) (Ud 1.3)](https://www.accesstoinsight.org/tipitaka/kn/ud/ud.1.03.than.html) |
| 5 | **Darwin** | ecology | tested | Cats, mice, humble-bees and clover: the number of a flower hangs on a chain of other beings; plants and animals far apart are bound in a web of relations. | 19th century; observation and his own exclusion experiments | A chain of plausible links, each from a different observer. | Shows it in the living world from observation and his own experiments: a flower's numbers hang on cats. | [On the Origin of Species (Project Gutenberg text 1228), chapter 3 and conclusion](https://gutenberg.pglaf.org/1/2/2/1228/1228-0.txt) |
|  | **REA accounting model** | accounting | stated | Keeps only resources, events and agents and the links between them, each giving-up paired with a receiving; ledgers are derived when needed. | A theory since 1982, taught widely and reflected in an ISO standard (secondary source) | Mainstream accounting formats still mirror double entry |  | [Resources, Events, Agents (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Resources,_Events,_Agents) |
|  | **Records in Contexts (RiC-CM)** | archives | standardised | A record is described through typed relations to agents, activities, rules, dates, places and other records - has provenance, is copy of, has creator, is or was holder of. | ICA conceptual model, version 1.0, November 2023 | Dozens of relation types to maintain |  | [Records in Contexts - Conceptual Model, Version 1.0](https://www.ica.org/app/uploads/2024/01/ric-cm-1.0_0.pdf) |
|  | **Matzinger, danger model** | biology | stated | The immune system answers to signals of damage from the tissue, not to a fixed list of self and foreign; what counts as tolerated is contextual. | 1994; contested model | Burnet's fixed self/non-self remains the rival. |  | [Danger model (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Danger_model) |
|  | **Rosen, relational biology** | biology | stated | An organism is its organisation of relations, not its matter; destroy the organisation and the parts do not give it back. | 1958-1991; mathematical argument | The mathematics and the non-computability claim are disputed. |  | [Robert Rosen (biologist) (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Robert_Rosen_(biologist)) |
|  | **Wolpert, positional information** | biology | tested | A cell becomes what it is by where it sits in a gradient made by other cells, read through thresholds. | 1969; supported by Bicoid and Dpp experiments | Seven listed criticisms of gradient reading; not the only mechanism. |  | [French flag model (Wikipedia, secondary)](https://en.wikipedia.org/wiki/French_flag_model) |
|  | **Nagarjuna: emptiness of own-being; the two truths** | buddhism | stated | What arises dependently is called empty: it lacks own-being, an inherent self-sufficiency caused by nothing else. Emptiness is not non-existence; things with fixed natures could neither change nor relate, so emptiness is what makes arising possible. Names are dependent designations. The ultimate is taught only by relying on convention. (Verses read as cited in secondary sources.) |  | Emptiness is itself not a thing to hold: a corrective, put down after use. |  | [Nagarjuna (Internet Encyclopedia of Philosophy; secondary)](https://iep.utm.edu/nagarjun/); [Nagarjuna (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/nagarjuna/); [Mulamadhyamakakarika (Wikipedia; secondary, quoting Garfield 1995)](https://en.wikipedia.org/wiki/M%C5%ABlamadhyamakak%C4%81rik%C4%81) |
|  | **Bateson** | cybernetics | stated | Information is a difference that makes a difference; what survives is organism plus environment, not the organism alone. | 1972/1979; argued | The 'difference' line is often quoted without its energy requirement. |  | [Gregory Bateson (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Gregory_Bateson) |
|  | **Christopher Alexander** | design | practised | A center has its strength only from the centers around and within it; each pattern is completed by larger and smaller ones. | 1977 and 2002-2004; building practice | Not tested; the page read is flagged as fan-written. |  | [The Nature of Order (Wikipedia, secondary; flagged as fan-written)](https://en.wikipedia.org/wiki/The_Nature_of_Order); [A Pattern Language (Wikipedia, secondary)](https://en.wikipedia.org/wiki/A_Pattern_Language) |
|  | **Humboldt** | earth-science | practised | Nature is one interacting whole: plants, altitude, temperature and pressure drawn on a single sheet; forest clearing lowers a lake. | 1800-1862; measured in the field | Read through Wikipedia. |  | [Alexander von Humboldt (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Alexander_von_Humboldt) |
|  | **Tobler's first law** | earth-science | practised | Everything is related to everything else, and nearer things more so. | 1970; the working assumption of spatial statistics | Its standing as a law is disputed. |  | [Tobler's first law of geography (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Tobler%27s_first_law_of_geography) |
|  | **Hegel: something and other; limit** | hegel | stated | Something and its other are both somethings and both others. A something has its being-in-itself and its being-for-other, each containing the other; an in-itself stripped of all relation is an empty abstraction. The limit is common to both: through it the something is what it is, and there it also ends. |  | From determinate being; passes into finitude, limitation and the ought. |  | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Determinate Being: Something, Finitude, Limitation and the Ought](https://www.marxists.org/reference/archive/hegel/works/hl/hl109.htm) |
|  | **Hegel: the thing and its properties** | hegel | stated | A thing has properties; made independent they become matters, and the thing is then only their outward combination. The thing is this contradiction and so is appearance. The model fails for organisms, whose parts subsist only in their union. |  | From ground and existence, a network of existents each ground and consequence of others; passes into appearance. |  | [Hegel, Encyclopaedia Logic - Doctrine of Essence, Essence as Ground of Existence (par. 112-130)](https://www.marxists.org/reference/archive/hegel/works/sl/slessenc.htm) |
|  | **Hegel: whole and parts; force and its expression** | hegel | stated | Parts are parts only through the whole, and dividing the whole destroys it: limbs are what they are only in the living body. Force explains only by naming what it should explain, and needs something outside to call it forth. |  | Passes into inner and outer. |  | [Hegel, Encyclopaedia Logic - Appearance (par. 131-141)](https://www.marxists.org/reference/archive/hegel/works/sl/slappear.htm) |
|  | **Heidegger: equipment and the whole of involvements** | heidegger | stated | A piece of equipment is defined by its involvements: with what, in what, in order to what, toward what. A hammer is for hammering, for making fast, for shelter. These references form a whole that rests on a for-the-sake-of-which, a way for someone to be. A world is such a whole. (Read through a secondary source.) |  | Readiness-to-hand is prior; presence-at-hand is derived from it. |  | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
|  | **Kripke** | logic | stated | AGAINST: A name picks out the same individual however its descriptions vary, so the thing is not the bundle of what is said of it. | 1970s; argued | Read only as reported on the Wikipedia page. |  | [Sense and reference (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Sense_and_reference) |
|  | **Euler, Konigsberg bridges** | mathematics | tested | Only which land is joined to which matters, not shape or distance; from that alone the walk is proved impossible. | 1736; proved | Shows that connection suffices for some questions, not that things are only their connections. |  | [Seven Bridges of Konigsberg (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Seven_Bridges_of_K%C3%B6nigsberg) |
|  | **Mathematical structuralism (Dedekind, Benacerraf, Shapiro)** | mathematics | stated | A number is a position in a structure and nothing more. | 1888/1965; argued on formal ground | Indiscernible positions (i and -i) are still two; identity may have to be primitive. |  | [Structuralism in the Philosophy of Mathematics (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/structuralism-mathematics/) |
|  | **Shannon** | mathematics | tested | A message counts only as one chosen from a set of possible messages; its information is the log of the number of alternatives. | 1948; proved theory, the base of communications engineering | Sets meaning aside by design. |  | [A Mathematical Theory of Communication (reprint of Bell System Technical Journal 27)](https://people.math.harvard.edu/~ctm/home/text/others/shannon/entropy/entropy.pdf) |
|  | **Aristotle, primary substance** | philosophy | stated | AGAINST: The individual thing underlies everything else said of it and stays numerically one while its qualities and relations change, so identity is prior to relation. | 4th century BCE; argued | Does not say what makes the individual this one apart from all it is related to. |  | [Categories (trans. E. M. Edghill), MIT Internet Classics Archive](https://classics.mit.edu/Aristotle/categories.1.1.html) |
|  | **Harman, object-oriented ontology** | philosophy | stated | AGAINST: Objects withdraw from all relations; every relation is only a partial translation of its terms. | 1999; argued | Critics call it nihilist or still correlationist. |  | [Object-oriented ontology (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Object-oriented_ontology) |
|  | **Lewis, intrinsic properties** | philosophy | stated | AGAINST: A thing has some properties (mass, the stock example) by how it alone is, shared by any perfect duplicate. | 1983; argued | Whether fundamental properties are intrinsic is itself doubted. |  | [Intrinsic vs. Extrinsic Properties (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/intrinsic-extrinsic/) |
|  | **Marcus Aurelius (Stoic)** | philosophy | practised | All things are implicated with one another and form one whole; consider this connexion often. | 2nd century CE; a daily exercise | Asserted cosmology, no test. |  | [Meditations, Book 6 (trans. George Long), MIT Internet Classics Archive](https://classics.mit.edu/Antoninus/meditations.6.six.html) |
|  | **Ontic structural realism (Ladyman, French)** | philosophy | stated | Relations are basic and objects derivative, as quantum particles and entanglement suggest. | 1998; argued from physics | Relations need relata; fits biology poorly. |  | [Structural Realism (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/structural-realism/) |
|  | **Relations-need-relata objection** | philosophy | stated | AGAINST: A relation needs things to relate; a world of relations without relata is incoherent. | 1998-2001 (Chakravartty, Psillos, Dorato); argued | Moderate versions put things and relations on a par. |  | [Structural Realism (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/structural-realism/) |
|  | **Rovelli, relational quantum mechanics** | physics | stated | A physical variable has a value only at an interaction and only relative to the other system; there is no observer-independent state. | 1996; an interpretation of a tested theory | Cross-perspective consistency needed an added postulate; no-go objections; charge that it weakens intersubjective confirmation. |  | [Relational Quantum Mechanics (arXiv abstract quant-ph/9609002)](https://arxiv.org/abs/quant-ph/9609002); [Relational Quantum Mechanics (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/qm-relational/) |
|  | **Kinship terminology** | sociology | practised | Every kin term names a person only relative to an ego; societies differ in which relations share a word. | Morgan, 19th century; Murdock 1949; surveyed |  |  | [Kinship terminology (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Kinship_terminology) |
|  | **Ubuntu / hunhu** | tradition | practised | A person becomes a person through other persons; I am because we are. | southern African lived ethic; written philosophy since the 1960s | About persons only; risk of romanticising; dispute whether community is prior or co-formed. |  | [Hunhu/Ubuntu in the Traditional Thought of Southern Africa (Internet Encyclopedia of Philosophy, secondary)](https://iep.utm.edu/hunhu-ubuntu-southern-african-thought/) |
|  | **Whakapapa (Maori)** | tradition | practised | Who a person is, is stated by reciting layered descent, which ties them to land and tribe; rocks and mountains have it too. | lived practice | Read through Wikipedia. |  | [Whakapapa (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Whakapapa) |
|  | **Zen: Dogen, forgetting the self** | zen | stated | To study the way is to study oneself; to study oneself is to forget oneself; to forget oneself is to be made real by the myriad things. (One passage read, in translation.) |  | Practice and realisation are not two. |  | [Dogen (Wikiquote; Genjokoan excerpt in Paul Jaffe's 1996 translation)](https://en.wikiquote.org/wiki/D%C5%8Dgen) |

Ask: `tad q teachings --feeds relations-make-the-thing`

</details>

**What holds a thing up does not show by itself - and yet it is nowhere else.** A river's shape does not announce the wolves; a file does not announce the program that wrote it. What holds a thing up is hidden in plain sight. Yet it is not locked away in some inner room: it shows in what the thing does, to anyone who watches long enough. A person is the sum of what they do, not of what they say they intend.

- *Darwin.* We marvel at an extinction because we do not see its cause; the checks on any species are many and mostly unseen. *(19th century; observation)*
- *Susan Leigh Star, infrastructure.* What carries daily work sits on an installed base and on unseen maintenance work; it is infrastructure only relative to someone, as stairs are a barrier to a wheelchair user. *(1999; ethnographic observation)*
- *Contact tracing.* The chain of who infected whom is unseen until a case appears and is traced backward to its source and forward to its contacts. *(since the 1930s; public-health practice)*

**For us.** Two consequences. Hidden relations are the normal case, so the questions where from, why and what do you touch will never answer themselves - something has to bring them out. And the surest answer is what a thing was seen to do, not what its description claims: which files a program actually opened says more than its manual.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (10)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Darwin** | ecology | stated | We marvel at an extinction because we do not see its cause; the checks on any species are many and mostly unseen. | 19th century; observation |  | States it of nature and backs it by experiment: the checks on any species are many and mostly unseen, so we are surprised by what follows. | [On the Origin of Species (Project Gutenberg text 1228), chapter 3 and conclusion](https://gutenberg.pglaf.org/1/2/2/1228/1228-0.txt) |
| 2 | **Susan Leigh Star, infrastructure** | sociology | stated | What carries daily work sits on an installed base and on unseen maintenance work; it is infrastructure only relative to someone, as stairs are a barrier to a wheelchair user. | 1999; ethnographic observation |  | Says it of exactly our subject - infrastructure rests on an installed base and on maintenance work nobody sees. | [Notes on Susan Leigh Star's 'The Ethnography of Infrastructure' (secondary notes)](https://eve.gd/2020/04/19/notes-on-susan-leigh-stars-the-ethnography-of-infrastructure) |
| 3 | **Contact tracing** | other | practised | The chain of who infected whom is unseen until a case appears and is traced backward to its source and forward to its contacts. | since the 1930s; public-health practice | Two of three US cases were not reached or named no contacts. | A practice whose whole job is to bring a hidden chain into view, with its failure rate known. | [Contact tracing (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Contact_tracing) |
| 4 | **Yellowstone: wolves, elk, willows and river channels: the removal** | ecology | tested | After wolves were removed from the upper Gallatin in the early 1900s, elk browsed the streamsides and willow was lost; willow cover was 85 percent above the elk winter range against 26 and 5 percent within it. Channels widened or cut down and lost connection with their floodplains. The authors call it, to their knowledge, the first link from a large carnivore to a floodplain and channel. |  | A trophic cascade: an indirect effect running down a food web. | A measured case of a relation running through four kinds of thing - one valley, one study. | [River channel dynamics following extirpation of wolves in northwestern Yellowstone National Park, USA (Earth Surface Processes and Landforms)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/gallatin_river_channels_bescheta_ripple_2006.pdf) |
| 5 | **Hegel: appearance; inner and outer** | hegel | stated | Essence must appear and is not behind appearance. The outer has the same content as the inner; what is only inner is thereby only outer. A person is the series of their acts, not their professed intentions. |  | From whole and parts and force and its expression; inner and outer collapse into actuality. | The clearest statement of why the hidden ground is not behind the thing but in what it does. | [Hegel, Encyclopaedia Logic - Appearance (par. 131-141)](https://www.marxists.org/reference/archive/hegel/works/sl/slappear.htm) |
|  | **Hegel: ground; existence as a network of grounds** | hegel | stated | Ground is the unity of identity and difference; a bare sufficient ground is formal, since grounds can be found for anything. What exists is an indefinite network of existents, each both ground and consequence of others. |  | From identity, difference and contradiction; passes into the thing. |  | [Hegel, Encyclopaedia Logic - Doctrine of Essence, Essence as Ground of Existence (par. 112-130)](https://www.marxists.org/reference/archive/hegel/works/sl/slessenc.htm) |
|  | **Heidegger: truth as unconcealment** | heidegger | stated | Before a statement can be correct, a field must be open in which things show up at all. Every such opening also withholds other possibilities and conceals that it does. Heidegger later conceded that calling this 'truth' misleads. (Read through a secondary source.) |  | Propositional truth depends on it. |  | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
|  | **Polanyi** | philosophy | stated | We know more than we can tell; skill rests on knowledge that passes only by apprenticeship. | 1958/1966; argued | The tacit/explicit line is not sharp. |  | [Tacit knowledge (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Tacit_knowledge) |
|  | **Daodejing** | tradition | stated | The wheel turns by the empty hub, the vessel serves by its hollow, the room by its empty space: use comes from what is not there. | classical China; stated | Image, not argument. |  | [Tao Te Ching (trans. James Legge), MIT Internet Classics Archive](https://classics.mit.edu/Lao/taote.1.1.html) |
|  | **Vaisesika** | tradition | stated | Inherence, the tie that holds quality to substance and whole to part, is never perceived, only inferred. | classical; argued |  |  | [Vaisheshika (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Vaisheshika) |

Ask: `tad q teachings --feeds the-ground-shows-in-the-thing`

</details>

**We see the web only where it tears.** While a tool works you look through it at the job. The moment it breaks you see the tool - and, behind it, everything it silently depended on. A flat tyre shows you the whole business of roads, spares and garages. Breakdowns are how hidden connections introduce themselves.

- *Susan Leigh Star, infrastructure.* Infrastructure is transparent while it works and becomes visible upon breakdown. *(1999; ethnographic observation)*
- *Heidegger: breakdown.* In skilled use the tool is transparent. When it breaks, goes missing or is in the way it is noticed - still relative to the interrupted task - and the surrounding involvements, the world, come into view. (Read through a secondary source.)
- *Actor-network theory.* Everything exists in shifting networks of relationships, human and non-human alike. A network passes as one thing until it fails - the car and its engine - and relations must keep being performed or they dissolve. (Read through a secondary source.)

**For us.** This is why reading back our own troubles was the right way to begin: each one showed a connection that had been carrying weight unseen. It also says what a cure must feel like. A model you have to stop and consult is already a broken tool; asking must be part of the smooth doing, or people and agents will keep working around it.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (4)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Susan Leigh Star, infrastructure** | sociology | stated | Infrastructure is transparent while it works and becomes visible upon breakdown. | 1999; ethnographic observation | Read through another scholar's notes, not the paper. | States it as a property of infrastructure itself, from field study: transparent in use, visible upon breakdown. | [Notes on Susan Leigh Star's 'The Ethnography of Infrastructure' (secondary notes)](https://eve.gd/2020/04/19/notes-on-susan-leigh-stars-the-ethnography-of-infrastructure) |
| 2 | **Heidegger: breakdown** | heidegger | stated | In skilled use the tool is transparent. When it breaks, goes missing or is in the way it is noticed - still relative to the interrupted task - and the surrounding involvements, the world, come into view. (Read through a secondary source.) |  | The passage from ready-to-hand toward present-at-hand. | The original account of why: the tool in use is looked through, the broken tool is looked at. | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
| 3 | **Actor-network theory** | neighbour | stated | Everything exists in shifting networks of relationships, human and non-human alike. A network passes as one thing until it fails - the car and its engine - and relations must keep being performed or they dissolve. (Read through a secondary source.) |  |  | Adds that a whole network passes for one thing until it fails. | [Actor-network theory (Wikipedia; secondary)](https://en.wikipedia.org/wiki/Actor%E2%80%93network_theory) |
|  | **Heidegger: the they** | heidegger | stated | The anonymous norm of what one does is the source of shared intelligibility - and of doing things because that is how they are done. (Read through a secondary source.) |  | Tied to fallenness: absorption in what everyone does. |  | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |

Ask: `tad q teachings --feeds breakdown-reveals`

</details>

**Things are slow processes.** A mountain is a very slow event. Whatever looks fixed is something still happening, or the trace of something that happened. Whatever begins also ends - its end is part of what it is, not an accident that befalls it later.

- *Life-limited aircraft parts (14 CFR 43.10).* A part has a fixed life in hours or cycles, and whoever removes it must make sure it cannot be fitted again after its limit, down to destroying it. *(US federal regulation since 2002; legally enforced)*
- *Prigogine, dissipative structures.* Ordered structures (convection cells, chemical clocks, organisms) exist only as long as energy and matter flow through them far from equilibrium. *(Nobel 1977; laboratory systems)*
- *Abhidharma.* What exists are momentary events of 75 or 82 kinds, not enduring things, tied by 24 kinds of conditioning relation. *(early centuries BCE onward; argued and used in meditation training)*

**For us.** A file is what a program left behind; an installed system is a build that stopped. So when it began, what keeps it and when it ends belong to every thing, as much as its name does. Our 'thing at rest' and 'thing that runs' are one thing seen at two speeds, and a stale thing is one that kept its name after what held it up had gone.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (9)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Life-limited aircraft parts (14 CFR 43.10)** | aviation | practised | A part has a fixed life in hours or cycles, and whoever removes it must make sure it cannot be fitted again after its limit, down to destroying it. | US federal regulation since 2002; legally enforced | Seven permitted control methods of unequal strength | Lifetime as enforced practice: a part has a counted life, and someone is answerable for making sure it is not used past it, down to destroying it. | [14 CFR 43.10 Disposition of life-limited aircraft parts](https://www.law.cornell.edu/cfr/text/14/43.10) |
| 2 | **Prigogine, dissipative structures** | physics | tested | Ordered structures (convection cells, chemical clocks, organisms) exist only as long as energy and matter flow through them far from equilibrium. | Nobel 1977; laboratory systems | His near-equilibrium principle does not hold far from equilibrium. | Tested in the laboratory: some structures exist only as long as something flows through them. | [Dissipative system (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Dissipative_system) |
| 3 | **Abhidharma** | tradition | practised | What exists are momentary events of 75 or 82 kinds, not enduring things, tied by 24 kinds of conditioning relation. | early centuries BCE onward; argued and used in meditation training | Leaves no thing at rest at all. | The most thorough working-out: only momentary events and their conditions, no enduring things at all - which also shows the limit of the notion. | [Abhidharma (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/abhidharma/) |
| 4 | **Civil registration** | civil-life | practised | A person's legal identity begins with a birth registration and certificate and ends with a death certificate, each issued by a named authority. | Worldwide but incomplete: 73% of countries register at least 90% of births | A quarter of countries fall short | Beginning and end as records with a named authority, for every person - and a third of countries do not manage it for deaths. | [UN Statistics Division: Civil Registration and Vital Statistics](https://unstats.un.org/unsd/demographic-social/crvs/) |
| 5 | **Hegel: becoming; finitude** | hegel | stated | Pure being is wholly empty and so is nothing; their truth is becoming, the first concrete thought. Finite things are not merely limited: ceasing to be belongs to their nature, their beginning already contains their end. |  | Becoming settles into determinate being; finitude passes into the ought and the infinite. | The argument for it: a finite thing's end belongs to what it is. | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Determinate Being: Something, Finitude, Limitation and the Ought](https://www.marxists.org/reference/archive/hegel/works/hl/hl109.htm) |
|  | **Maturana and Varela, autopoiesis** | biology | stated | A living thing is a network of processes that keeps producing the very components that make the network. | 1972; argued | No operational test for life; little mainstream uptake. |  | [Autopoiesis (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Autopoiesis) |
|  | **The Pali suttas: not-self and impermanence** | buddhism | stated | Each of the five aggregates is declared not self: it cannot be commanded, and what is inconstant is not fit to be regarded as mine. The texts read say 'not self' of each aggregate; they do not assert 'there is no self', and reject the charge of teaching annihilation. |  | Passes into disenchantment and release through not clinging. |  | [Alagaddupama Sutta: The Water-Snake Simile (MN 22)](https://www.accesstoinsight.org/tipitaka/mn/mn.022.than.html); [Anatta-lakkhana Sutta: The Discourse on the Not-self Characteristic (SN 22.59)](https://www.accesstoinsight.org/tipitaka/sn/sn22/sn22.059.than.html) |
|  | **Whitehead: actual occasions** | neighbour | stated | Reality is made of process-like occasions, not enduring substances; each occasion is constituted by how it takes in what came before. To treat a bit of matter as simply located is to mistake an abstraction for the concrete. (Read through a secondary source.) |  |  |  | [Alfred North Whitehead (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/whitehead/) |
|  | **Herbert Simon** | other | stated | Anything can be given as a state description (blueprint) or a process description (recipe). | 1962; argued |  |  | [The Architecture of Complexity (Proceedings of the American Philosophical Society 106(6))](https://www2.econ.iastate.edu/tesfatsi/ArchitectureOfComplexity.HSimon1962.pdf) |

Ask: `tad q teachings --feeds process-before-thing`

</details>

**Every thing can answer for itself.** Pick up any object in a well-run trade - a part, a parcel, a blood bag - and it can tell you what it is, where it came from, who vouches for it and until when it is good. Nobody has to remember; nobody has to go and dig. The thing answers for itself.

- *GS1 EPCIS.* Every supply-chain event answers five fixed questions - what, when, where, why and how - and where and why are asked both backward and forward. *(GS1 standard, release 2.0 ratified June 2022)*
- *Rhetorical circumstances (Hermagoras to the confessors).* Seven questions of any act: who, what, when, where, why, in what way, by what means; later lists add how often, with whom, how much. *(about 2000 years of use in rhetoric, law, confession, journalism)*
- *Asset Administration Shell.* Every industrial asset gets a standard digital shell whose submodels each answer one aspect - nameplate, technical data, documents, carbon footprint - through a defined interface. *(Specified by the Industrial Digital Twin Association; roughly 60 submodel templates listed)*

**For us.** This is the picture of part 2, seen as other fields already live it. The question for us is not whether it can be done - whole industries run on it - but what it costs them and which of their habits carry over to software.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (12)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **GS1 EPCIS** | trade | standardised | Every supply-chain event answers five fixed questions - what, when, where, why and how - and where and why are asked both backward and forward. | GS1 standard, release 2.0 ratified June 2022 | Records only what a capturing party chooses to report | In daily use across world trade: every event answers the same five questions - what, when, where, why, in what condition. | [EPCIS Standard, Release 2.0](https://ref.gs1.org/standards/epcis/) |
| 2 | **Rhetorical circumstances (Hermagoras to the confessors)** | tradition | practised | Seven questions of any act: who, what, when, where, why, in what way, by what means; later lists add how often, with whom, how much. | about 2000 years of use in rhetoric, law, confession, journalism | Asks about acts and events, not about standing things; read only through Wikipedia. | The oldest working list - who, what, when, where, why, how, by what means - used for two thousand years in courts, confession and newspapers. | [Five Ws (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Five_Ws) |
| 3 | **Asset Administration Shell** | industry | standardised | Every industrial asset gets a standard digital shell whose submodels each answer one aspect - nameplate, technical data, documents, carbon footprint - through a defined interface. | Specified by the Industrial Digital Twin Association; roughly 60 submodel templates listed | Many templates still in development; uptake not measured here | The most literal attempt: every industrial thing gets a standard shell that answers for it; how widely it is used we did not measure. | [Asset Administration Shell specifications](https://industrialdigitaltwin.org/en/content-hub/aasspecifications); [AAS Submodel Templates](https://industrialdigitaltwin.org/en/content-hub/submodels) |
| 4 | **FAIR data principles** | science | stated | Data must carry a persistent identifier, rich description, licence and provenance, and be retrievable by a standard protocol; the description must outlive the data. | Published 2016; fifteen principles | Principles, not a test; compliance is self-declared | Science's own list for data, including that the description must outlive the thing. | [FAIR Principles](https://www.gofair.foundation/fair-principles/) |
| 5 | **Aristotle, four causes** | philosophy | stated | Four answers to why: out of what, by what form, from what source of change, for the sake of what. | 4th century BCE; argued | Final cause was dropped by much later science. | Four answers to why - out of what, in what form, by what, for what - where we have one. | [Physics, Book II (MIT Internet Classics Archive)](https://classics.mit.edu/Aristotle/physics.2.ii.html) |
|  | **Dublin Core** | libraries | standardised | Fifteen fixed elements describe any resource: who made it, what it is about, when, in what form, from what source, related to what, under what rights. | ISO 15836; version 1.1 | Coarse; no element for validity, purpose or how to ask |  | [Dublin Core Metadata Element Set, Version 1.1](https://www.dublincore.org/specifications/dublin-core/dces/) |
|  | **Thematic roles (Gruber, Fillmore)** | linguistics | stated | Every participant in an event fills a role: agent, patient, experiencer, instrument, source, goal, recipient, location, time, beneficiary, manner, purpose, cause. | since the mid-1960s; descriptive linguistics | No settled finite list; boundaries unclear. |  | [Thematic relation (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Thematic_relation) |
|  | **CIDOC CRM** | museums | standardised | Sorts everything a museum records into temporal entities, time-spans, places, dimensions, persistent items and spacetime volumes, with actors, names and types below. | ISO standard since 2006, now ISO 21127:2023; 81 classes and 160 properties | Large; needs trained modellers |  | [CIDOC CRM home page](https://cidoc-crm.org/); [CIDOC CRM version 7.1.3 class and property definitions](https://cidoc-crm.org/html/cidoc_crm_v7.1.3.html) |
|  | **Ranganathan, PMEST** | other | standardised | Any subject is analysed by five fixed facets: Personality, Matter, Energy, Space, Time. | 1933; library classification in use | A concept can fit more than one facet; notation grows complex. |  | [Faceted classification (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Faceted_classification) |
|  | **W3C PROV-O** | other | standardised | Describes where anything came from with three kinds - entity, activity, agent - and links such as generated by, derived from and attributed to. | W3C Recommendation, 2013 |  |  | [PROV-O: The PROV Ontology](https://www.w3.org/TR/prov-o/) |
|  | **Aristotle, Categories** | philosophy | stated | Ten kinds of thing one can say of a subject: substance, quantity, quality, relation, place, time, position, state, action, being acted on. | 4th century BCE; argued; the base list of Western ontology for two millennia | A list of predicates of a sentence; relation is one item among ten, not the ground. |  | [Categories (trans. E. M. Edghill), MIT Internet Classics Archive](https://classics.mit.edu/Aristotle/categories.1.1.html) |
|  | **Vaisesika** | tradition | stated | All that is falls under substance, quality, action, generality, particularity, inherence, and later absence. | founded between the 6th and 2nd century BCE per the page; argued | Absence was a later addition; read only through Wikipedia. |  | [Vaisheshika (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Vaisheshika) |

Ask: `tad q teachings --feeds every-thing-answers-for-itself`

</details>

**The answers exist at birth, and are thrown away at each handover.** The person who makes a thing knows everything about it at that moment: what went in, why, who did it. Each time the thing changes hands - maker to shipper, shipper to shop, shop to you - some of that knowledge is left behind, unless it is attached to the thing and travels with it.

- *Drug batch records (GMP).* Every batch has a record made as it is made: a signed copy of the master recipe, each step, the lots of every ingredient, and who did and who checked each step. *(US federal regulation 21 CFR 211.188; legally enforced)*
- *Life-limited aircraft parts (14 CFR 43.10).* A part's accumulated hours or cycles must be kept by record, tag or marking, and that record must go with the part when it is sold or transferred. *(US federal regulation, controls in force since 15 April 2002; legally enforced)*
- *Hallmarking of precious metals.* Who submitted the piece, what metal and purity, and which office tested it are struck into the object itself. *(UK law (Hallmarking Act 1973); four assay offices, Birmingham's since 1773)*

**For us.** This may be the most practical notion of all for us. A compiler knows exactly which sources made a program; an installer knows which package brought a file; a service manager knows why it started a process. Each then hands on the thing and throws the knowledge away. Nothing needs to be discovered later that was not known, for free, at the moment of making.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (12)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Drug batch records (GMP)** | medicine | practised | Every batch has a record made as it is made: a signed copy of the master recipe, each step, the lots of every ingredient, and who did and who checked each step. | US federal regulation 21 CFR 211.188; legally enforced | Heavy paperwork per batch | The record is made as the thing is made, step by step, with who did and who checked each - by law, for every batch. | [21 CFR 211.188 Batch production and control records](https://www.law.cornell.edu/cfr/text/21/211.188) |
| 2 | **Life-limited aircraft parts (14 CFR 43.10)** | aviation | practised | A part's accumulated hours or cycles must be kept by record, tag or marking, and that record must go with the part when it is sold or transferred. | US federal regulation, controls in force since 15 April 2002; legally enforced | Applies only to parts with a mandatory limit; a mutilated part may travel without its record | The record must go with the part when it changes hands - the handover is exactly where the law bites. | [14 CFR 43.10 Disposition of life-limited aircraft parts](https://www.law.cornell.edu/cfr/text/14/43.10) |
| 3 | **Hallmarking of precious metals** | trade | practised | Who submitted the piece, what metal and purity, and which office tested it are struck into the object itself. | UK law (Hallmarking Act 1973); four assay offices, Birmingham's since 1773 | Applies above weight thresholds; the date letter is now optional | The answers are struck into the object itself, by an independent office, and have been for centuries. | [The Assay Office Birmingham: What is a hallmark](https://www.theassayoffice.co.uk/help-with-hallmarks/what-is-a-hallmark); [Hallmarking is the law: guidance summary](https://www.gov.uk/government/publications/hallmarking-guidance-notes/hallmarking-is-the-law-guidance-summary) |
| 4 | **Dendrochronology** | earth-science | tested | Wood carries the year of each ring and the mark of where it grew; overlapping samples chain into a calendar of over 12,000 years. | Douglass, early 20th century; cross-checked against radiocarbon | Trimmed timber gives only an earliest date; needs a regional master chronology. | Nature does it unasked: wood carries the year of every ring and the mark of where it grew - readable only against outside references. | [Dendrochronology (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Dendrochronology) |
| 5 | **Kanban** | production | practised | The request card stays attached to its bin and travels with it, so the part carries the information about what it is and where it goes. | Toyota machine shop from 1953; now widespread (secondary source) | Works only under strict rules of use | The card travels with the bin, so the part says what it is and where it goes. | [Kanban (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Kanban) |
|  | **Archival principle of provenance** | archives | practised | Records made by one person or body are kept together and in their original order, so the context of their making is not lost. | The basis of current archival description per the ICA | Yields inward-looking descriptions of single fonds, which the ICA model sets out to widen |  | [Records in Contexts - Conceptual Model, Version 1.0](https://www.ica.org/app/uploads/2024/01/ric-cm-1.0_0.pdf) |
|  | **C. elegans cell lineage** | biology | tested | Each of the 959 body cells has a known, near-invariant line of descent; what a cell is follows from its lineage. | mapped in the 20th century; observed | Holds for this worm; mammals rely more on cues from the embryo. |  | [Caenorhabditis elegans (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Caenorhabditis_elegans) |
|  | **Michael Eager, DWARF** | computing | standardised | Compilation recasts source into simpler and simpler forms, discarding information at each step. DWARF is the compiler writing down what it knew so a debugger can map the result back. |  | Optimisation moves, merges and removes code, so the mapping is partial. |  | [Introduction to the DWARF Debugging Format](https://dwarfstd.org/doc/Debugging%20using%20DWARF-2012.pdf) |
|  | **Isotope provenance** | earth-science | tested | Hair, bone and metal hold isotope ratios that record the water, food and ore they came from. | late 20th century; laboratory practice | Diagenesis, mixing and overlapping signatures; thin reference data. |  | [Isotope analysis (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Isotope_analysis) |
|  | **Chain of custody for evidence** | law | practised | Each person who handles evidence, the time of each handover and its reason are logged from collection onward. | Defined in NIST forensic guidance | One unlogged handover weakens the chain |  | [NIST Glossary: chain of custody](https://csrc.nist.gov/glossary/term/chain_of_custody) |
|  | **Songlines (Aboriginal Australia)** | tradition | practised | Knowledge of a route is attached to the places themselves in ordered song; singing the verses walks the country, across language borders. | lived practice; one line given as 3,500 km | Read only through Wikipedia, with citation-needed tags. |  | [Songline (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Songline) |
|  | **Whakapapa (Maori)** | tradition | practised | Each being carries its line of descent as its identity. | lived practice | Held in recitation and by experts, not in the thing itself. |  | [Whakapapa (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Whakapapa) |

Ask: `tad q teachings --feeds answers-are-thrown-away-at-each-handover`

</details>

#### What the world adds

**The kind, the variant, and this one.** There is the song, there is a recording of it, and there is this one playing now. Ask a question about one level and answer it at another, and you get nonsense: 'the song is scratched'. Each level needs the other two to mean anything, and the kind is not just what the instances happen to have in common - it is what produces them.

- *FRBR / IFLA Library Reference Model.* Every book exists as a work, an expression, a manifestation and a single item, and each question belongs to one of these. *(FRBR approved 1997; LRM endorsed by IFLA 2017)*
- *Taxonomic type specimens.* The individual specimen anchors the species name, a type species anchors the genus, and a type genus the family. *(Zoological code (secondary source))*
- *Airworthiness directives (14 CFR part 39).* A fault found in individual aircraft becomes a rule for every product of the same type design, so the question is asked at the level of the kind. *(US federal regulation; operating a non-compliant product is a violation)*

**For us.** This is a third side to our picture, beside the kinds of thing and the questions. A service as such, its form for one service manager, and the copy running on this phone are three levels of one thing. Two of our troubles are level mistakes: writing the service twice is having the variants without the kind; copying a version into a test is stating a fact about this one as if it were about the kind.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (8)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **FRBR / IFLA Library Reference Model** | libraries | standardised | Every book exists as a work, an expression, a manifestation and a single item, and each question belongs to one of these. | FRBR approved 1997; LRM endorsed by IFLA 2017 | A conceptual model; cataloguing rules must implement it | Libraries made the levels explicit and standard: the work, its expression, its edition, this copy - and every question belongs to one of them. | [Functional Requirements for Bibliographic Records, Final Report (as amended 2009)](https://www.ifla.org/files/assets/cataloguing/frbr/frbr_2008.pdf); [IFLA Library Reference Model: A Conceptual Model for Bibliographic Information](https://www.ifla.org/files/assets/cataloguing/frbr-lrm/ifla-lrm-august-2017_rev201712.pdf) |
| 2 | **Taxonomic type specimens** | science | practised | The individual specimen anchors the species name, a type species anchors the genus, and a type genus the family. | Zoological code (secondary source) | No types above superfamily | Anchors the levels to each other in practice: one specimen fixes the species name, one species the genus. | [Type (biology) (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Type_(biology)) |
| 3 | **Airworthiness directives (14 CFR part 39)** | aviation | practised | A fault found in individual aircraft becomes a rule for every product of the same type design, so the question is asked at the level of the kind. | US federal regulation; operating a non-compliant product is a violation | Issued only after an unsafe condition is found | A fault found in this aircraft becomes a rule for the kind - asking at the right level, enforced by law. | [14 CFR 39.5 When does FAA issue airworthiness directives?](https://www.law.cornell.edu/cfr/text/14/39.5); [14 CFR 39.7 Legal effect of failing to comply with an airworthiness directive](https://www.law.cornell.edu/cfr/text/14/39.7) |
| 4 | **Hegel: universal, particular, individual; the syllogism** | hegel | stated | The concept is a whole in which each moment is the whole. The true universal is not a common feature but particularises itself; the individual is the return of both. Every judgment says the individual is the universal. In the syllogism each of the three takes the middle in turn, each mediating the other two. |  | From reciprocity; completed mediation becomes the object. | The logic of it: each of the three is understood only through the other two, and the kind is what produces its instances. | [Hegel, Encyclopaedia Logic - The Judgment (par. 171-180)](https://www.marxists.org/reference/archive/hegel/works/sl/sljudge.htm); [Hegel, Encyclopaedia Logic - Doctrine of the Notion, Subjective Notion (par. 160-170, 193)](https://www.marxists.org/reference/archive/hegel/works/sl/slsubjec.htm); [Hegel, Encyclopaedia Logic - The Syllogism (par. 181-192)](https://www.marxists.org/reference/archive/hegel/works/sl/slsyllog.htm) |
| 5 | **Aristotle, Categories** | philosophy | stated | Individual (this man), species (man), genus (animal): the species says more exactly what the individual is than the genus does. | 4th century BCE; argued | Three fixed tiers; no variant between kind and individual. | The oldest statement: individual, species, genus. | [Categories (trans. E. M. Edghill), MIT Internet Classics Archive](https://classics.mit.edu/Aristotle/categories.1.1.html) |
|  | **Records in Contexts (RiC-CM)** | archives | standardised | Separates the record as content from its instantiation as a carrier, and a record from the set it belongs to and the parts it has. | ICA conceptual model, 2023 |  |  | [Records in Contexts - Conceptual Model, Version 1.0](https://www.ica.org/app/uploads/2024/01/ric-cm-1.0_0.pdf) |
|  | **Herbert Simon** | other | stated | Complex things that last are built of stable sub-assemblies; inside a part ties are strong and fast, between parts weak and slow. | 1962; probability argument and examples | Near, not full, decomposability. |  | [The Architecture of Complexity (Proceedings of the American Philosophical Society 106(6))](https://www2.econ.iastate.edu/tesfatsi/ArchitectureOfComplexity.HSimon1962.pdf) |
|  | **Vaisesika** | tradition | stated | Generality (what many share) and particularity (what makes an ultimate thing distinct) are two separate categories beside the substance itself. | classical; argued |  |  | [Vaisheshika (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Vaisheshika) |

Ask: `tad q teachings --feeds kind-variant-and-this-one`

</details>

**The name is not the thing.** The same thing is called differently by different people, and the same name comes to mean something else over time. A name is a tag somebody tied on. To know what is meant, you need to know who tied it on, and when.

- *IFLA LRM nomen.* The link between a thing and a designation is itself an entity: one thing can have many, an agent assigns them, and two can be declared equivalent. *(IFLA standard, 2017)*
- *Taxonomic type specimens.* A scientific name is permanently tied to one physical specimen; when the group's boundaries are redrawn the name follows the specimen. *(Governed by the zoological and botanical codes; types kept in museums and herbaria (secondary source))*
- *Confucius, rectification of names.* If names do not fit, speech fails, work is not finished, rules misfire and people do not know how to act; so fixing names comes first. *(Analects; statecraft doctrine for over two millennia)*

**For us.** Half of our string troubles are names taken for things: a path, a package name, a version, a branch. Our own earlier design already said that names should be labels pointing at things identified some surer way. The fields that handle this best treat the name as an entry of its own, with its own owner and history.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (10)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **IFLA LRM nomen** | libraries | standardised | The link between a thing and a designation is itself an entity: one thing can have many, an agent assigns them, and two can be declared equivalent. | IFLA standard, 2017 |  | Makes the name a thing of its own: who assigned it, to what, and which names are equivalent. | [IFLA Library Reference Model: A Conceptual Model for Bibliographic Information](https://www.ifla.org/files/assets/cataloguing/frbr-lrm/ifla-lrm-august-2017_rev201712.pdf) |
| 2 | **Taxonomic type specimens** | science | practised | A scientific name is permanently tied to one physical specimen; when the group's boundaries are redrawn the name follows the specimen. | Governed by the zoological and botanical codes; types kept in museums and herbaria (secondary source) | Types get lost or destroyed and replacements are tightly restricted; some species have none | Anchors a name to one physical specimen, so the name follows the thing when everything else is redrawn. | [Type (biology) (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Type_(biology)) |
| 3 | **Confucius, rectification of names** | tradition | practised | If names do not fit, speech fails, work is not finished, rules misfire and people do not know how to act; so fixing names comes first. | Analects; statecraft doctrine for over two millennia | Treats the right name as attainable; opposite emphasis to the Daodejing. | The oldest statement of the cost: when names do not fit, speech fails, work is not finished, and people do not know how to act. | [The Analects, Book 13 (MIT Internet Classics Archive; translator not named on page)](https://classics.mit.edu/Confucius/analects.3.3.html) |
| 4 | **Frege** | logic | stated | Two names can pick out one thing and still differ in the way they present it; a name can have sense and no referent. | 1892; argued | Kripke: names are rigid and not disguised descriptions. | Two names for one thing can present it differently; a name can have meaning and nothing behind it. | [Sense and reference (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Sense_and_reference) |
| 5 | **Geological boundary stratotypes (GSSP)** | science | practised | The name of a geological stage boundary is fixed to one marked point in one rock section. | About 80 ratified by three successive votes up to the IUGS | Slow; many boundaries still only proposed | A name fixed to one marked point in one rock. | [Global Boundary Stratotype Section and Points](https://stratigraphy.org/gssps/) |
|  | **Saussure** | linguistics | stated | Nothing natural ties the sound to what it signifies; languages cut experience differently. | 1916; argued |  |  | [Course in General Linguistics (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Course_in_General_Linguistics) |
|  | **Peirce** | logic | stated | A sign works only as a three-place relation of sign, object and the understanding it produces; signs stand by likeness, by real connection, or by convention. | 1867-1910; argued | Late classification unfinished. |  | [Peirce's Theory of Signs (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/peirce-semiotics/) |
|  | **Korzybski** | other | stated | A map is not the territory but a correct one shares its structure, which is why it is useful. | 1931/1933; stated | Slogan; no method. |  | [Map-territory relation (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Map%E2%80%93territory_relation) |
|  | **Container identification number** | trade | practised | A container's name encodes its owner, category and serial, with a check digit that catches copying errors. | Administered by the Bureau International des Containers | Names the owner or operator, which can change |  | [BIC: container identification number](https://www.bic-code.org/identification-number/) |
|  | **Daodejing** | tradition | stated | The name that can be spoken is not the lasting name; the named and the nameless are one thing under different names. | classical China; stated | Aphorism, no test. |  | [Tao Te Ching (trans. James Legge), MIT Internet Classics Archive](https://classics.mit.edu/Lao/taote.1.1.html) |

Ask: `tad q teachings --feeds the-name-is-not-the-thing`

</details>

**There is no 'up': every answer is relative to a reference.** Far from any ground there is no up or down, no here. A position means something only against things you agree to steer by; change the references and the same place has a different address. The references are chosen, not given - and whoever answers 'where?' has to say against what.

- *International Celestial Reference Frame (ICRF3).* Direction in the sky is defined by a list of 4588 distant radio sources, 303 of which fix the axes; there is no direction apart from that list. *(Adopted by the IAU in 2018, in force since 1 January 2019; third realisation)*
- *Einstein 1905.* Nothing corresponds to absolute rest; whether two distant events are simultaneous depends on the frame. *(1905; confirmed physics)*
- *Etak navigators (Caroline Islands).* The canoe is held still in thought and a reference island beyond the horizon is watched moving back under star bearings; position is the island's bearing. *(lived practice of open-sea voyaging; documented 1911-1995)*

*Where it may be wrong:* Newton, bucket and two spheres - two spheres on a cord alone in a universe could rotate or not with all their mutual relations the same; rotation is not relative.

**For us.** Our question 'where are you' has no absolute answer either: a path means something only on one machine, in one container, at one moment. An answer that does not name its reference - which machine, which root, which version of the map - is the string we set out to get rid of.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (10)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **International Celestial Reference Frame (ICRF3)** | navigation | practised | Direction in the sky is defined by a list of 4588 distant radio sources, 303 of which fix the axes; there is no direction apart from that list. | Adopted by the IAU in 2018, in force since 1 January 2019; third realisation | Positions hold at epoch 2015.0 and must be propagated for the most accurate work | Direction itself is a published list of reference objects; there is no direction apart from that list, and the list is revised. | [The third realization of the International Celestial Reference Frame by very long baseline interferometry (arXiv abstract)](https://arxiv.org/abs/2010.13625) |
| 2 | **Einstein 1905** | physics | tested | Nothing corresponds to absolute rest; whether two distant events are simultaneous depends on the frame. | 1905; confirmed physics | Inertial frames remain a privileged class. | Tested physics: nothing corresponds to absolute rest, and even 'at the same time' depends on the frame. | [On the Electrodynamics of Moving Bodies (1923 translation by Perrett and Jeffery, web edition)](https://www.fourmilab.ch/etexts/einstein/specrel/www/) |
| 3 | **Etak navigators (Caroline Islands)** | tradition | practised | The canoe is held still in thought and a reference island beyond the horizon is watched moving back under star bearings; position is the island's bearing. | lived practice of open-sea voyaging; documented 1911-1995 | Outside accounts are reconstructions; Hutchins says he cannot be sure his is adequate. | Lived without instruments: the canoe is held still in thought and a reference island moves under the stars. | [Micronesian Navigation (research page, UC San Diego)](https://pages.ucsd.edu/~ehutchins/MicroNav.html); [Etak (navigation) (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Etak_(navigation)) |
| 4 | **Geodesy under plate motion** | earth-science | standardised | Plates move 50-100 mm a year, so a coordinate holds only in a named frame and changes from year to year in a global one. | current standard practice |  | The ground itself moves, so a coordinate holds only in a named frame at a named date. | [Geodetic datum (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Geodetic_datum) |
| 5 | **Gauge theory** | physics | tested | Many descriptions give one physical situation; the zero of potential and the local phase are free; only what survives the change of description is physical. | Weyl 1918/1929; the base of tested field theories |  | Only what survives a change of description is real - the same lesson in the foundations of physics. | [Gauge theory (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Gauge_theory) |
|  | **Codd, relational model** | mathematics | standardised | No order of rows and no access path is privileged; users are shielded from how the data is laid out. | 1970; formal model, since standard practice |  |  | [A Relational Model of Data for Large Shared Data Banks (Communications of the ACM 13(6))](https://www.engineering.upenn.edu/~zives/03f/cis550/codd.pdf) |
|  | **Deep-space orbit determination (JPL)** | navigation | practised | A spacecraft's sideways position is measured only as the difference between its signal and a quasar's at two stations. | Used by JPL missions since the late 1970s | Needs two far-apart stations and a quasar close in angle |  | [Radiometric Tracking Techniques for Deep-Space Navigation (DESCANSO Monograph 1, JPL Publication 00-11)](https://descanso.jpl.nasa.gov/monograph/series1/Descanso1_all.pdf); [Basics of Space Flight, Chapter 13: Navigation](https://science.nasa.gov/learn/basics-of-space-flight/chapter13-1/) |
|  | **International Terrestrial Reference Frame (ITRF)** | navigation | practised | Position on Earth is a set of station coordinates at a stated epoch plus velocities, because the ground moves; each few years a new realisation replaces the last. | Eleven realisations from ITRF91 to ITRF2020; satellite navigation frames are aligned to it (secondary source) | Earthquakes and seasonal loading need extra terms |  | [International Terrestrial Reference System and Frame (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/International_Terrestrial_Reference_System_and_Frame) |
|  | **Mach** | physics | stated | Motion means something only relative to other bodies; inertia comes from the distant masses. | 1880s; guided Einstein; partly supported by frame dragging | General relativity is not fully Machian (22 to 3 in a 1993 expert poll). |  | [Mach's principle (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Mach%27s_principle) |
|  | **Newton, bucket and two spheres** | physics | tested | AGAINST: Two spheres on a cord alone in a universe could rotate or not with all their mutual relations the same; rotation is not relative. | 1687; argument from observable tension | Relationist replies exist (Mach, Sklar, Huggett, Maudlin). |  | [Absolute and Relational Space and Motion: Classical Theories (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/spacetime-theories-classical/) |

Ask: `tad q teachings --feeds there-is-no-up`

</details>

**What is known has an age and a width.** Nothing is simply known. It was seen at a certain moment, to a certain exactness, and has been drifting since. Good practice says how old the knowledge is and how wide its margin, and gets a better fix by combining several rough sightings instead of trusting one.

- *Guide to the expression of uncertainty (GUM).* A result is only an estimate and is complete only with a stated uncertainty; without it results cannot be compared. *(JCGM 100:2008, amended 2026; maintained by a joint committee at the BIPM)*
- *Kalman filter.* Keeps an estimate together with its uncertainty; the uncertainty grows between observations and each new observation is blended in by how much it can be trusted. *(From about 1960; flown in Apollo navigation; standard in vehicle guidance (secondary source))*
- *Bayes and Laplace.* A prior degree of belief is updated by how likely the evidence is under the claim; a 99 percent test on a 0.3 percent condition is right only about 23 percent of the time. *(1763; proved)*

*Where it may be wrong:* Failure conditions of averaging - many weak observations do not make a good one when they are dependent, heavy-tailed or selected.

**For us.** Our question 'are you still true' was asked as yes or no. It should come back as: true as of when, how sure, and how fast it goes stale. A cached answer without its age is a guess; two tools that disagree are two sightings to be weighed, not a contradiction to be patched.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (10)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Guide to the expression of uncertainty (GUM)** | metrology | standardised | A result is only an estimate and is complete only with a stated uncertainty; without it results cannot be compared. | JCGM 100:2008, amended 2026; maintained by a joint committee at the BIPM |  | The rule of all measurement: a result without its uncertainty is not a result and cannot be compared with another. | [JCGM publications: Guides in Metrology](https://www.bipm.org/en/committees/jc/jcgm/publications); [Evaluation of measurement data - Guide to the expression of uncertainty in measurement (JCGM 100:2008)](https://www.bipm.org/documents/20126/2071204/JCGM_100_2008_E.pdf) |
| 2 | **Kalman filter** | control | tested | Keeps an estimate together with its uncertainty; the uncertainty grows between observations and each new observation is blended in by how much it can be trusted. | From about 1960; flown in Apollo navigation; standard in vehicle guidance (secondary source) | Needs a model of the dynamics and of the noise | The working method: keep the estimate together with its doubt, let the doubt grow between sightings, weigh each new sighting by how far it can be trusted. | [Kalman filter (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Kalman_filter) |
| 3 | **Bayes and Laplace** | mathematics | tested | A prior degree of belief is updated by how likely the evidence is under the claim; a 99 percent test on a 0.3 percent condition is right only about 23 percent of the time. | 1763; proved | Needs a prior. | The proved core: what you knew is updated by how likely the evidence is - and a good test on a rare condition is mostly wrong. | [Bayes' theorem (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Bayes%27_theorem) |
| 4 | **Coordinated Universal Time (UTC)** | metrology | practised | Each laboratory's offset is published at five-day spacing and a rapid weekly version lets clocks be steered in between. | Monthly and weekly BIPM publications |  | Even time is known with an age: each laboratory learns its offset afterwards, at five-day spacing. | [BIPM Time Metrology](https://www.bipm.org/en/time-metrology) |
| 5 | **Deep-space orbit determination (JPL)** | navigation | tested | Range, Doppler, quasar-referenced angles and star-field images are combined by adjusting a trajectory model until weighted residuals are smallest, each datum weighted by its uncertainty. | Practised by JPL for decades, including Voyager; a missed encounter is the test | Round-trip light time of hours; needs precise models of every error source | Many weak sightings fused into one fix, tested by arriving. | [Radiometric Tracking Techniques for Deep-Space Navigation (DESCANSO Monograph 1, JPL Publication 00-11)](https://descanso.jpl.nasa.gov/monograph/series1/Descanso1_all.pdf); [Basics of Space Flight, Chapter 13: Navigation](https://science.nasa.gov/learn/basics-of-space-flight/chapter13-1/) |
|  | **Ice cores** | earth-science | tested | Each depth has an age with an uncertainty that grows downward, and the trapped gas has a different age from the ice around it. | records to about 800,000 years; measured | The gas-ice age gap can be uncertain by over 1,000 years. |  | [Ice core (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Ice_core) |
|  | **Desert ant path integration** | ecology | tested | The ant keeps a running estimate of the way home from its own movements, and the estimate carries small systematic errors that grow from the method itself. | Shown by experiment on Cataglyphis fortis, 1988 | Approximate; error is built into the shortcut the ant uses |  | [Path integration in desert ants, Cataglyphis fortis](https://pmc.ncbi.nlm.nih.gov/articles/PMC281735) |
|  | **Failure conditions of averaging** | mathematics | tested | AGAINST: Many weak observations do not make a good one when they are dependent, heavy-tailed or selected. | proved counterexamples (Cauchy) |  |  | [Inverse-variance weighting (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Inverse-variance_weighting); [Law of large numbers (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Law_of_large_numbers) |
|  | **Inverse-variance weighting and the law of large numbers** | mathematics | tested | Independent unbiased measurements weighted by one over their variance give an estimate tighter than any one of them; averages converge on the true mean. | Bernoulli 1713 to Kolmogorov 1930; proved | Fails with dependence and heavy tails; selection bias does not shrink with more data. |  | [Inverse-variance weighting (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Inverse-variance_weighting); [Law of large numbers (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Law_of_large_numbers); [Propagation of uncertainty (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Propagation_of_uncertainty) |
|  | **International Terrestrial Reference Frame (ITRF)** | navigation | practised | Every coordinate carries a reference epoch and a velocity, so a position without its date is incomplete. | Velocities estimated directly since ITRF2000 (secondary source) |  |  | [International Terrestrial Reference System and Frame (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/International_Terrestrial_Reference_System_and_Frame) |

Ask: `tad q teachings --feeds what-is-known-has-an-age-and-a-width`

</details>

**A hidden relation is a claim until it is tested.** That one thing shapes another is easy to believe and hard to know. It is suggested by things changing together, tested by changing one on purpose and by comparing with a place left alone - and even then it is true here, under these conditions. A striking picture shows that something can happen, not how often or how strongly.

- *Metrological traceability (VIM).* A measurement result counts only if a documented, unbroken chain of calibrations links it to a reference, each link stating what it adds to the doubt. *(International vocabulary, 2012 edition; ILAC elements include accredited competence)*
- *Pearl's causal hierarchy.* Claims come in three grades - seen together, shown by acting, and what would have happened otherwise - and a higher question cannot be answered from lower-grade data. *(A theory, set out in a 2018 technical report)*
- *Evidential languages (Tuyuca, Quechua, Turkish).* The grammar obliges the speaker to mark how a statement is known: seen, sensed otherwise, inferred, reported, assumed. *(lived daily by whole speech communities; surveyed across 418 languages)*

**For us.** Every connection in our picture should carry how it is known: declared by someone, observed happening, or tested. Most of what we call dependencies are only declared. And our own counts deserve the same suspicion: a number worked out from another number is not a second piece of evidence.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (13)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Metrological traceability (VIM)** | metrology | standardised | A measurement result counts only if a documented, unbroken chain of calibrations links it to a reference, each link stating what it adds to the doubt. | International vocabulary, 2012 edition; ILAC elements include accredited competence | Does not guarantee the uncertainty is good enough or that no mistake was made | The strictest practice anywhere: a measurement counts only with a documented, unbroken chain to a reference, every link stating what doubt it adds. | [International Vocabulary of Metrology (JCGM 200), entry 2.41 metrological traceability](https://jcgm.bipm.org/vim/en/2.41.html) |
| 2 | **Pearl's causal hierarchy** | science | stated | Claims come in three grades - seen together, shown by acting, and what would have happened otherwise - and a higher question cannot be answered from lower-grade data. | A theory, set out in a 2018 technical report | Needs an explicit causal model | The exact grading: seen together, shown by acting, what would have happened otherwise - and a higher question cannot be answered from lower evidence. | [The Seven Tools of Causal Inference with Reflections on Machine Learning (UCLA Technical Report R-481)](https://ftp.cs.ucla.edu/pub/stat_ser/r481.pdf) |
| 3 | **Evidential languages (Tuyuca, Quechua, Turkish)** | linguistics | practised | The grammar obliges the speaker to mark how a statement is known: seen, sensed otherwise, inferred, reported, assumed. | lived daily by whole speech communities; surveyed across 418 languages | Marks source, not truth or confidence; 181 of 418 sampled languages have none. | Whole peoples do it in every sentence: their grammar will not let a statement pass without saying how it is known. | [Coding of Evidentiality (World Atlas of Language Structures, chapter 78)](https://wals.info/chapter/78); [Evidentiality (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Evidentiality) |
| 4 | **Nyaya pramana theory** | logic | practised | Every claim is asked by which means it is known: perception, inference from a sign, analogy, or testimony of a trustworthy expert. A claim stands until a defeater appears and is restored by showing the rival leads to absurdity. | classical India; argued and practised in debate for centuries | No ranking of the sources is stated; default is acceptance until challenged; schools disagree on the number (one to six). | The oldest systematic account of the means of knowing, with defeaters and how a claim is restored. | [Epistemology in Classical Indian Philosophy (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/epistemology-india/) |
| 5 | **Rules of evidence (original document and hearsay)** | law | practised | Content must be proved by the original, and a statement made outside court is not accepted for its truth because it could not be tested by cross-examination. | US Federal Rules of Evidence; applied in every federal trial | Many exceptions | Courts grade it daily: the original over the copy, the witness who can be questioned over the report. | [Federal Rules of Evidence, Rule 1002 Requirement of the Original](https://www.law.cornell.edu/rules/fre/rule_1002); [Federal Rules of Evidence, Rule 801 Definitions (hearsay)](https://www.law.cornell.edu/rules/fre/rule_801) |
|  | **Yellowstone: wolves restored: how strong, how general** | ecology | tested | Agreed: since the 1995-96 return woody plants have grown taller in some places and not others. Contested: how strong and general the response is, and how much is due to wolves as against cougars, bears, hunters, bison and water. A twenty-year experiment found a relatively weak cascade; a 2025 claim of a very strong one was answered by a comment calling its measure circular. The famous film gives the chain without caveat. |  | Correlation over time, then manipulation and controls; chosen photographs show that a thing occurs, not how strong it is. |  | [Riparian vegetation recovery in Yellowstone: The first two decades after wolf reintroduction (Biological Conservation 198)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/Beschta_Ripple2016.pdf); [Apex predators not a quick fix for restoring ecosystems, 20-year CSU study finds (ESA press release on Hobbs et al. 2024, Ecological Monographs; secondary)](https://esa.org/blog/2024/02/07/apex-predators-not-a-quick-fix-for-restoring-ecosystems-20-year-csu-study-finds/); [Flawed analysis invalidates claim of a strong Yellowstone trophic cascade after wolf reintroduction: A comment on Ripple et al. (2025) (Global Ecology and Conservation 63, e03899)](https://www.npshistory.com/publications/yell/gec-v63-2025.pdf); [How Wolves Change Rivers (Sustainable Human; video page with transcript)](https://sustainablehuman.org/stories/how-wolves-change-rivers/) |
|  | **Paine's Pisaster removal** | ecology | tested | The relation between a predator and the diversity of a shore was shown by removing the predator and watching species fall from 15 to 8. | Field experiment published 1966 (secondary source) | One site; years of observation |  | [Keystone species (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Keystone_species) |
|  | **W3C SOSA/SSN** | industry | standardised | An observation always states which sensor, which procedure, which property of which thing, the result, and the time it applies to as distinct from when it was produced. | W3C Recommendation and OGC standard, 2017 |  |  | [Semantic Sensor Network Ontology (SOSA/SSN)](https://www.w3.org/TR/vocab-ssn/) |
|  | **Curry-Howard** | logic | tested | A proof is a program and the proposition its type: the claim carries its own checkable evidence. | 1934-1969; proved | Constructive logic only, as stated on the page. |  | [Curry-Howard correspondence (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Curry%E2%80%93Howard_correspondence) |
|  | **Mimamsa** | logic | stated | Adds presumption (best explanation) and non-perception (how one knows an absence) as separate means of knowing. | classical India; argued | Nyaya folds both into inference or perception. |  | [Epistemology in Classical Indian Philosophy (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/epistemology-india/) |
|  | **Bradford Hill viewpoints** | medicine | practised | Nine questions grade whether an association is causal, from its strength and repeatability to whether experiment supports it. | Since 1965; used throughout epidemiology (secondary source) | None is required and none is conclusive; application is debated |  | [The Environment and Disease: Association or Causation? (PMC record)](https://pmc.ncbi.nlm.nih.gov/articles/PMC1898525/); [Bradford Hill criteria (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Bradford_Hill_criteria) |
|  | **GRADE** | medicine | practised | Every body of evidence is given one of four certainty grades before a recommendation is made. | Since 2000; more than 120 organisations in over 20 countries |  |  | [GRADE Working Group home page](https://www.gradeworkinggroup.org/) |
|  | **Hallmarking of precious metals** | trade | tested | The purity mark is applied by an independent assay office, not by the maker, so the claim on the object is a tested one. | UK law; selling unmarked items above the threshold breaks the law |  |  | [Hallmarking is the law: guidance summary](https://www.gov.uk/government/publications/hallmarking-guidance-notes/hallmarking-is-the-law-guidance-summary) |

Ask: `tad q teachings --feeds a-hidden-relation-is-a-claim-until-tested`

</details>

**Causes run in circles, and undoing is not doing backwards.** We like chains: this caused that. In living systems the effect acts back on its cause, and both are better understood as two sides of something third. And what was undone by taking a thing away is not redone by putting it back: in between, the ground itself has changed.

- *Hysteresis (Ewing; cell-cycle switch).* The state depends on the path taken: the threshold to switch on is higher than the one to switch off (cyclin B 32-40 nM in, 16-24 nM out). *(named 1881; shown by experiment in magnets, rubber, cells)*
- *Yellowstone: removal and restoration are not mirror images.* With predators gone, beaver-willow streamsides turned to grassland; beavers left, streams cut down, the water table fell. That state stabilised and resisted return after the predators were back, because the relation that would carry the effect back no longer stood.
- *Donella Meadows.* Systems are run by feedback loops and delays; adding one information loop (a meter in the hall) cut use by about 30 percent. *(1990s essay; practitioner's ordering)*

**For us.** Our picture of where things come from cannot be a tidy family tree; services, settings and data shape each other in circles. And removing something is its own event with its own consequences, not the installation played backwards - anyone who has rolled back an update and found the data already changed has met this.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (4)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Hysteresis (Ewing; cell-cycle switch)** | physics | tested | The state depends on the path taken: the threshold to switch on is higher than the one to switch off (cyclin B 32-40 nM in, 16-24 nM out). | named 1881; shown by experiment in magnets, rubber, cells |  | Measured: the way in and the way out are at different points, in magnets and in living cells. | [Hysteresis (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Hysteresis) |
| 2 | **Yellowstone: removal and restoration are not mirror images** | ecology | tested | With predators gone, beaver-willow streamsides turned to grassland; beavers left, streams cut down, the water table fell. That state stabilised and resisted return after the predators were back, because the relation that would carry the effect back no longer stood. |  | An alternative stable state; hysteresis. | The same in a whole valley, from a twenty-year experiment: the ground had changed, so restoring the cause did not restore the effect. | [Apex predators not a quick fix for restoring ecosystems, 20-year CSU study finds (ESA press release on Hobbs et al. 2024, Ecological Monographs; secondary)](https://esa.org/blog/2024/02/07/apex-predators-not-a-quick-fix-for-restoring-ecosystems-20-year-csu-study-finds/); [Flawed analysis invalidates claim of a strong Yellowstone trophic cascade after wolf reintroduction: A comment on Ripple et al. (2025) (Global Ecology and Conservation 63, e03899)](https://www.npshistory.com/publications/yell/gec-v63-2025.pdf); [Trophic cascade (Wikipedia; secondary)](https://en.wikipedia.org/wiki/Trophic_cascade) |
| 3 | **Donella Meadows** | cybernetics | stated | Systems are run by feedback loops and delays; adding one information loop (a meter in the hall) cut use by about 30 percent. | 1990s essay; practitioner's ordering | The ranking is experience, not tested. | A practitioner's account of loops and delays, with where to act on them. | [Leverage Points: Places to Intervene in a System](https://donellameadows.org/archives/leverage-points-places-to-intervene-in-a-system/) |
| 4 | **Hegel: causality passing into reciprocity** | hegel | stated | The cause is cause only in its effect, and the effect reacts. In reciprocity each side is both, so the distinction empties out. That is not yet enough: to say a people's manners cause its constitution and the constitution its manners explains neither; both must be grasped as moments of a third. |  | From substance; reciprocity stands on the threshold of the concept. | Says why a loop explains nothing until both sides are understood as parts of a third. | [Hegel, Encyclopaedia Logic - Actuality (par. 142-159)](https://www.marxists.org/reference/archive/hegel/works/sl/slactual.htm) |

Ask: `tad q teachings --feeds causes-loop-and-undoing-is-not-reversing`

</details>

#### What the world cautions

**Enough of a little becomes something else.** Water gets warmer and warmer and then, at one point, is no longer water but steam. Grain by grain there is suddenly a heap. Slow change in how much turns, at some point, into a change in what - and the turn is a jump, not a slope.

- *Alternative stable states (Lewontin, May, Scheffer).* A lake pushed past a nutrient threshold turns turbid and stays so when nutrients are cut; reefs overgrown by algae did not return when grazers did. *(since 1969; field cases and some experiments)*
- *Catastrophe theory (Thom, Zeeman).* Under smooth change of a parameter an equilibrium can vanish and the system jumps; with two parameters the jump out and the jump back sit at different places. *(1960s; mathematics)*
- *Hegel: measure; the nodal line.* A quality depends on a quantity that may change within limits; past the limit the quality changes. The quantitative progress is continuous, the qualitative one interrupted, so the transition is a leap; gradualness is only the outer side of change. Examples: water to steam or ice, grains and the heap.

**For us.** A disk fills quietly for months and then, in one moment, the system no longer works. Ten copied values are a nuisance; ten thousand are a different kind of system. So 'are you still true' needs more than a yes or no: it needs the amounts that are creeping and the points at which they tip.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (4)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Alternative stable states (Lewontin, May, Scheffer)** | ecology | tested | A lake pushed past a nutrient threshold turns turbid and stays so when nutrients are cut; reefs overgrown by algae did not return when grazers did. | since 1969; field cases and some experiments | Of 21 valid experiments, 14 supported it; hard to show in the field. | Observed and partly tested in lakes and reefs: past a threshold the system is a different one, and stays so. | [Alternative stable state (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Alternative_stable_state) |
| 2 | **Catastrophe theory (Thom, Zeeman)** | mathematics | tested | Under smooth change of a parameter an equilibrium can vanish and the system jumps; with two parameters the jump out and the jump back sit at different places. | 1960s; mathematics | Over-applied to biology and society (criticised 1977). | The mathematics of it - and a warning, since it was over-applied. | [Catastrophe theory (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Catastrophe_theory) |
| 3 | **Hegel: measure; the nodal line** | hegel | stated | A quality depends on a quantity that may change within limits; past the limit the quality changes. The quantitative progress is continuous, the qualitative one interrupted, so the transition is a leap; gradualness is only the outer side of change. Examples: water to steam or ice, grains and the heap. |  | Unity of quality and quantity; exceeding a measure yields another measure on one substrate; passes into essence. | The first clear statement: gradualness is only the outside of change; the turn is a leap. | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Real Measure: Nodal Line of Measure Relations; The Measureless](https://www.marxists.org/reference/archive/hegel/works/hl/hl348.htm) |
| 4 | **Yellowstone: a stream that flooded every three years, then every thirty** | ecology | tested | In the Gallatin the flow needed to fill the channel returned every 3.1 years in the control reach against 32.4 and 10.6 years in the browsed reaches: gradual loss of streamside plants ended in a channel of a different kind, cut off from its floodplain. |  | Stems slow the flow and trap sediment; roots hold the banks. | One measured stream. | [River channel dynamics following extirpation of wolves in northwestern Yellowstone National Park, USA (Earth Surface Processes and Landforms)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/gallatin_river_channels_bescheta_ripple_2006.pdf) |

Ask: `tad q teachings --feeds enough-of-a-little-is-something-else`

</details>

**The gap between what should be and what is does the work.** Somebody wants something; something is used to get it; something results. The result is then the means to the next wish. What keeps the whole moving is the difference between how things should be and how they are. A wish nobody ever compares with reality just stays a wish.

- *Cannon, Sterling: homeostasis and allostasis.* The body holds variables near a set point by correcting the difference, and the brain moves the set point ahead of need. *(1926 and 1988; physiology)*
- *Jidoka and andon.* When what happens departs from what should, machine or worker stops the line and a board shows it to everyone at once. *(From the 1896 Toyoda loom; a pillar of the Toyota Production System)*
- *Good regulator theorem and requisite variety.* To hold a system to what is wanted, a regulator must be a model of that system and must have as many responses as there are disturbances. *(A theory (Ashby 1956; Conant and Ashby 1970) (secondary source))*

**For us.** Three of our kinds of thing are exactly this sequence: a wish written down, a thing that runs, a thing at rest. A healthy system is one that keeps comparing wishes with what is observed and acting on the difference. And a wish with no check - a rule in a document, a status in a note - is what several of our troubles were made of.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (10)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Cannon, Sterling: homeostasis and allostasis** | biology | tested | The body holds variables near a set point by correcting the difference, and the brain moves the set point ahead of need. | 1926 and 1988; physiology | Whether allostasis is distinct from homeostasis is unsettled. | Every living body does it: holds what matters near where it should be by acting on the difference, and moves the target ahead of need. | [Allostasis (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Allostasis) |
| 2 | **Jidoka and andon** | production | practised | When what happens departs from what should, machine or worker stops the line and a board shows it to everyone at once. | From the 1896 Toyoda loom; a pillar of the Toyota Production System | Stopping the line is costly by design | The practice of it in work: when what happens departs from what should, stop, and show everyone at once. | [Toyota Production System](https://global.toyota/en/company/vision-and-philosophy/production-system/) |
| 3 | **Good regulator theorem and requisite variety** | control | stated | To hold a system to what is wanted, a regulator must be a model of that system and must have as many responses as there are disturbances. | A theory (Ashby 1956; Conant and Ashby 1970) (secondary source) | The model may lose information and the proof's reach is disputed | States what regulating requires: a model of what is regulated, and as many responses as there are disturbances. | [Good regulator theorem (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Good_regulator_theorem); [Variety (cybernetics) (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Variety_(cybernetics)) |
| 4 | **Observability (Kalman)** | control | stated | Asks whether a system's inner state can be worked out from its outputs at all, with an exact test for linear systems. | Control theory since the 1960s (secondary source) | The exact test holds for linear systems | Asks the prior question exactly: can the inner state be known from outside at all. | [Observability (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Observability) |
| 5 | **Hegel: teleology: end, means, realised end** | hegel | stated | An efficient cause passes into its effect and is lost; an end keeps itself in its effect. Three steps: the subjective end, the means it sets between itself and the rest, the realised end. The end lets things wear each other out and stays out of the wear. In finite design every achieved end is again only means for another. |  | From mechanism and chemism; in the realised end the one-sidedness of subject and object falls: the idea. | The structure of purpose: an end keeps itself in its result, and every achieved end is again a means. | [Hegel, Encyclopaedia Logic - The Object: Mechanism, Chemism, Teleology (par. 194-212)](https://www.marxists.org/reference/archive/hegel/works/sl/slobject.htm) |
|  | **REA accounting model** | accounting | stated | Later versions separate commitments (promises to transact) from the events that fulfil them. | A theory (secondary source) |  |  | [Resources, Events, Agents (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Resources,_Events,_Agents) |
|  | **Powers, perceptual control theory** | cybernetics | tested | Behaviour is whatever keeps a perception at its reference value; higher loops set the references of lower ones. | 1960/1973; individual tracking models fit closely | Not accepted in mainstream psychology; higher levels only sketched. |  | [Perceptual control theory (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Perceptual_control_theory) |
|  | **Hegel: identity, difference, contradiction** | hegel | stated | Abstract identity, A is A, is a product of the understanding; true identity contains difference. Positive and negative exist only through each other. Hegel calls contradiction the moving principle of the world. |  | Both sides fall to the ground. |  | [Hegel, Encyclopaedia Logic - Doctrine of Essence, Essence as Ground of Existence (par. 112-130)](https://www.marxists.org/reference/archive/hegel/works/sl/slessenc.htm) |
|  | **Hegel: limitation and the ought** | hegel | stated | A limit becomes a limitation when a thing relates to it as something to be got past; what it is beyond that limit is its ought. Ought and limitation are inseparable. Left alone this gives an endless approach that never arrives. |  | From finitude; resolved in the true infinite, being with oneself in one's other. |  | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Determinate Being: Something, Finitude, Limitation and the Ought](https://www.marxists.org/reference/archive/hegel/works/hl/hl109.htm) |
|  | **Aristotle, four causes** | philosophy | stated | The end, that for the sake of which, is itself a cause: health is why one walks. | 4th century BCE; argued | States purpose as cause but gives no mechanism of correction by the gap. |  | [Physics, Book II (MIT Internet Classics Archive)](https://classics.mit.edu/Aristotle/physics.2.ii.html) |

Ask: `tad q teachings --feeds the-gap-between-wish-and-what-is`

</details>

**The model is a raft.** A map is for finding the way; nobody carries it on their head once they have arrived, and nobody mistakes it for the land. Every way of making things visible leaves other things out and tends to forget that it does. A finger pointing at the moon is useful exactly as long as you do not stare at the finger.

- *Hayek.* The knowledge a society runs on never exists in one place, only as scattered partial bits of particular time and place; prices pass on just what each needs. *(1945; argued)*
- *Elinor Ostrom.* Commons last under many nested centres with locally fitted rules, users' own monitors and graded sanctions; there is no single cure. *(1990 onward; field studies and experiments)*
- *Coordinated Universal Time (UTC).* No single clock keeps the world's time: laboratories each keep a local version and are told afterwards how far theirs was from the computed scale. *(Run by the BIPM with national institutes; monthly circular)*

*Where it may be wrong:* Critics of many-sidedness (Sankara; IEP) - if every view is only one side, so is that claim; the position cannot rule out its denial.

**For us.** Our seven kinds and eleven questions are such a finger. They must stay easy to change, say 'not known' wherever nothing is known, and never be read back as if they were the system. One more caution belongs here: a machine in which everything can be asked is also a machine in which everything, and everyone, can be inventoried. The whole has no centre that owns it - each part reflects the rest from where it stands - and it should stay that way.

<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (21)</summary>

| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |
|---|---|---|---|---|---|---|---|---|
| 1 | **Hayek** | economics | stated | The knowledge a society runs on never exists in one place, only as scattered partial bits of particular time and place; prices pass on just what each needs. | 1945; argued | Hardin's reading of collectivisation points to incentives rather than knowledge. | The most exact statement that no centre can hold the whole: the knowledge a society runs on exists only scattered, and much of it is of one time and place. | [The Use of Knowledge in Society (Econlib edition)](https://www.econlib.org/library/Essays/hykKnw.html); [Seeing Like a State (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Seeing_Like_a_State) |
| 2 | **Elinor Ostrom** | economics | tested | Commons last under many nested centres with locally fitted rules, users' own monitors and graded sanctions; there is no single cure. | 1990 onward; field studies and experiments | Some arrangements failed; the principles were later revised. | Tested in the field: shared things last under many nested centres with local rules, not under one. | [Elinor Ostrom (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Elinor_Ostrom) |
| 3 | **Coordinated Universal Time (UTC)** | metrology | practised | No single clock keeps the world's time: laboratories each keep a local version and are told afterwards how far theirs was from the computed scale. | Run by the BIPM with national institutes; monthly circular | The true scale is known only after the fact | A working whole with no centre that holds the truth: no clock shows the world's time; each is told afterwards how far off it was. | [BIPM Time Metrology](https://www.bipm.org/en/time-metrology) |
| 4 | **The Pali suttas: the raft; the wrongly grasped snake** | buddhism | stated | A man builds a raft to cross a dangerous water; having crossed, carrying it on his head would not be right. The teaching is for crossing over, not for holding on to. A teaching grasped wrongly bites the one who holds it. |  | One lets go even of teachings. | The oldest plain statement that a teaching is for crossing over, not for carrying. | [Alagaddupama Sutta: The Water-Snake Simile (MN 22)](https://www.accesstoinsight.org/tipitaka/mn/mn.022.than.html) |
| 5 | **James C. Scott** | sociology | stated | Making a society legible from the centre (fixed surnames, standard measures, monoculture) strips the local arrangements that made it work. | 1998; historical cases | AGAINST himself: the state is needed for vaccination and disasters; reviewers cite selective evidence and incentives. | The cost of making everything readable from the centre, from history - with its critics. | [Seeing Like a State (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Seeing_Like_a_State) |
| 6 | **Star and Griesemer, boundary objects** | sociology | stated | Groups work together without one shared view through objects kept loose in common use and made tight in each local use. | 1989; case study of a zoology museum | Criticised as too mechanical and not politically neutral. | How groups work together without one shared view: through things kept loose in common and tight in each place - a description of the join we are after. | [Boundary object (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Boundary_object) |
| 7 | **Sheaf theory** | mathematics | tested | Local data that agree on every overlap glue to exactly one global datum; Robinson claims this is the canonical structure for combining sensors. | 20th century mathematics; proved as definition and theorem; applied claim 2016 | Says by itself nothing when the pieces disagree. | The mathematics of the join: local accounts that agree where they overlap fit together into exactly one whole. | [sheaf (nLab)](https://ncatlab.org/nlab/show/sheaf); [Sheaves are the canonical data structure for sensor integration (arXiv abstract 1603.01446)](https://arxiv.org/abs/1603.01446) |
|  | **Stigmergy (Grasse)** | biology | tested | Termites and ants coordinate with no plan and no centre: each acts on the trace the last one left. | 1959; observed in insects | Human cases are analogies. |  | [Stigmergy (Wikipedia, secondary)](https://en.wikipedia.org/wiki/Stigmergy) |
|  | **Huayan: Indra's net; the rafter and the building** | buddhism | stated | A net with a jewel at every knot, each jewel reflecting every other. The rafter is a rafter only by its role in the building, and the building is nothing over its parts, so each is the other: one is all, all is one. (Read through a secondary source.) |  | Extends emptiness: since each thing's identity depends on the others, particulars interpenetrate without obstruction. |  | [Huayan Buddhism (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/buddhism-huayan/) |
|  | **Donella Meadows** | cybernetics | stated | The highest leverage is to hold no paradigm as true. | 1990s essay |  |  | [Leverage Points: Places to Intervene in a System](https://donellameadows.org/archives/leverage-points-places-to-intervene-in-a-system/) |
|  | **Hegel: the absolute idea: method** | hegel | stated | The method is not an outside tool but the movement of the content itself: a beginning, a progress that unfolds only what is contained and yet says something new, an end that keeps the earlier stages. Each step forward is also a step back into the ground. |  | The whole is a circle of circles; the idea taken as immediate is nature. |  | [Hegel, Encyclopaedia Logic - The Idea: Life, Cognition, Absolute Idea (par. 213-244)](https://www.marxists.org/reference/archive/hegel/works/sl/slidea.htm); [Hegel's Dialectics (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/hegel-dialectics/) |
|  | **Heidegger: enframing and standing-reserve** | heidegger | stated | Modern technology is a way of revealing that shows everything, people included, as stock: replaceable, on call for further ordering. The danger is that it presents itself as the only way things can show up and hides that it is one way. The response is not to abolish devices but to inhabit them differently. (Read through a secondary source.) |  | Later work; the danger is said to bring the saving power forward. |  | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
|  | **Torrens title registration** | law | practised | The state register itself is the title: a buyer relies on it alone and the state compensates those harmed by its errors. | Since 1858 in South Australia; used in several countries (secondary source) | Exceptions for fraud and overriding interests; a wrong entry can defeat a true owner, hence the indemnity fund |  | [Torrens title (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Torrens_title) |
|  | **Codd, relational model** | mathematics | standardised | A relation derivable from others is redundant, and consistency of the whole is a state that can be checked. | 1970; formal definition | Codd allows redundancy to remain if it is declared. |  | [A Relational Model of Data for Large Shared Data Banks (Communications of the ACM 13(6))](https://www.engineering.upenn.edu/~zives/03f/cis550/codd.pdf) |
|  | **SI defined by fixed constants** | metrology | standardised | The units rest on seven agreed constant values rather than on any object or place, so the reference is a convention anyone can realise. | Adopted by the 26th CGPM in 2018; worldwide |  |  | [SI defining constants](https://www.bipm.org/en/measurement-units/si-defining-constants) |
|  | **Leibniz and Spinoza** | neighbour | stated | Leibniz: each simple substance mirrors the whole universe from its own point of view, yet relations are not fundamental for him. Spinoza: particular things are modes of one substance, each determined by other finite things. Two ways of having a whole with no thing outside it. (Read through secondary sources.) |  |  |  | [Gottfried Wilhelm Leibniz (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/leibniz/); [Baruch Spinoza (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/spinoza/) |
|  | **Critics of many-sidedness (Sankara; IEP)** | philosophy | stated | AGAINST: If every view is only one side, so is that claim; the position cannot rule out its denial. | classical and modern; argued | Reply: 'in some respect' removes the contradiction. |  | [Jain Philosophy (Internet Encyclopedia of Philosophy, secondary)](https://iep.utm.edu/jain/) |
|  | **Einstein 1905** | physics | tested | Synchrony of distant clocks is set by an explicit definition using light signals: a convention chosen, then built on. | 1905; confirmed physics |  |  | [On the Electrodynamics of Moving Bodies (1923 translation by Perrett and Jeffery, web edition)](https://www.fourmilab.ch/etexts/einstein/specrel/www/) |
|  | **Jain anekantavada and syadvada** | tradition | practised | Reality is many-sided; every statement holds only from a standpoint and should be said with 'in some respect'; seven such forms. | classical India; argued and lived as a discipline of speech | Charged with inconsistency and self-refutation; the article concludes it ends as untenable relativism. |  | [Jain Philosophy (Internet Encyclopedia of Philosophy, secondary)](https://iep.utm.edu/jain/) |
|  | **Zhuangzi** | tradition | stated | Every this/not-that is said from somewhere; nature backs both sides; no single viewpoint is the cosmic one. | 4th-3rd century BCE; argued | Mohist charge of self-condemnation; read through the encyclopedia only. |  | [Zhuangzi (Stanford Encyclopedia of Philosophy, secondary)](https://plato.stanford.edu/entries/zhuangzi/) |
|  | **Zen: the pointing finger; not relying on words** | zen | stated | One who takes the pointing fingertip for the thing pointed at is like one who clings to words as if meaning sat in them. Zen does not reject language; it rejects clinging to words and concepts. Either-or reasoning privileges one part of a whole; 'not two' denies dualism and 'not one' denies settling in unity. |  | Practice comes first; a philosophy can follow as restatement. |  | [Lankavatara Sutra (Wikiquote; excerpts from D. T. Suzuki's 1932 translation)](https://en.wikiquote.org/wiki/La%E1%B9%85k%C4%81vat%C4%81ra_S%C5%ABtra); [Japanese Zen Buddhist Philosophy (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/japanese-zen/) |

Ask: `tad q teachings --feeds the-model-is-a-raft`

</details>

### One example at length: the wolves and the rivers

The wolves first, because the story is famous and the truth is better than the story. In the early 1900s wolves were removed from a mountain valley. With no wolves, elk grazed the streamsides bare. Without willows to slow the floods and hold the banks, the streams cut deeper and wider and lost touch with their floodplains: an animal that never touches the water had been holding the river in shape. That part is measured. The part everyone repeats - that bringing the wolves back in 1995 brought the rivers back - is still argued over by the scientists themselves: in some places the willows returned, in many they did not, because meanwhile the beavers had gone, the streams had cut down and the water had sunk out of reach. Two lessons in one valley: the connection that matters can run through four kinds of thing and be invisible in each; and what was undone by taking something away is not redone by putting it back.

### Are our own lists complete?

We also turned the question on ourselves. Set beside the lists other fields have settled on - what an archive records about a document, what a shipping standard asks of every event, the seven questions lawyers and confessors have asked for two thousand years, Aristotle's ten kinds - our seven kinds of thing and eleven questions have gaps. Others treat a stretch of time and a name as things in their own right; they ask when (and when it was learned), how much, out of what, what is it called, in what condition, who holds it now. And ours has what theirs mostly lack: is it still true and who ends it, who may change it, how do I ask. So the lists in part 2 are a good first draft, not a finished one.

### What we take from it

Three things to take away. First, none of this is waiting to be invented: aviation, medicine, trade, libraries and the science of measurement have each built one or two of these notions into law and daily habit, and know what it costs - what nobody has done is hold all of them together for one system. Second, the people who do it best all start in the same place: the answers are written down when the thing is made and travel with it; they are never reconstructed afterwards. Third, the notions have honest opponents. A thing is not only its relations - it needs an anchor, and the practices all anchor it in its origin; not everything is relative; and a centre that can read everything is dangerous and sometimes necessary. Nothing here is decided; the additions to the picture are listed among the open questions.

<details><summary>The whole finding: how it was searched, the claims checked, the counter-positions, the completeness test, the limits</summary>

The author corrected the last round (turn 2026-12-02-notions-not-names-who-grasps-them-best): Hegel, Heidegger and the wolves were pointers to notions, not the assignment; the task is to state the notions on their own and look for who in the world grasps each best. So the notions were stated without their examples (15 notions of kind insight, five of them new from two texts he pasted), and two readers searched for them: one in working practice and standards - aviation, metrology, navigation, archives, libraries, museums, trade, law, accounting, industry, medicine - one in the sciences, mathematics, linguistics and the world's other traditions, asked also for the strongest counter-positions. 170 ways of grasping a notion are now rows (teachings, tad q teachings), each with how it holds the notion - practised, standardised, tested, stated - and since when; 73 are ranked, with the reason (tad q best).

Who grasps each best, by our judgment (rank 1). A thing is where its relations meet: the Yoneda lemma, a proved theorem; then Saussure, then seven centuries of double-entry bookkeeping. What holds a thing up does not show: Darwin; then Star on infrastructure. We see the web only where it tears: Star, from field study of infrastructure; Heidegger second. Things are slow processes: aircraft parts with a counted life someone must end. Every thing answers for itself: the trade standard in which every event answers what, when, where, why and in what condition; the rhetoricians' circumstances, in use for two thousand years. The answers exist at birth and are lost at each handover: drug batch records, made as the batch is made; aircraft part records that must travel with the part; hallmarks struck into the metal. The kind, the variant, this one: the libraries' work, expression, edition and copy. A hidden relation is a claim until tested: metrological traceability, an unbroken documented chain; Pearl's three grades; whole languages whose grammar will not let a sentence pass without saying how it is known. Undoing is not reversing: hysteresis, measured in magnets and cells. There is no up: the celestial reference frame, which is a published list of objects; Einstein; Caroline Islands navigators who hold the canoe still in thought. What is known has an age and a width: the metrologists' rule that a result without its uncertainty is not a result; the Kalman filter. The name is not the thing: the library model in which the naming is itself a record with an assigner; type specimens. Enough of a little: lakes that tip and stay tipped. The gap between wish and what is: the body's own regulation; the factory line that stops and shows the fault. The model is a raft: Hayek, that no centre can hold the whole; Ostrom, tested; world time, which no clock shows.

What this says about the three first read. Hegel is never first: third on tipping, fourth on levels and on loops, fifth elsewhere. Heidegger is second on breakdown. The wolves are second on undoing and fourth on hidden ground. They were fair pointers; the best grasp is almost always a practice that has had to work, or a result that was proved or measured. That is itself a finding: these notions are not waiting to be discovered - aviation, medicine, trade, libraries and metrology have each built one or two of them into law and daily habit, at a known cost. What nobody has is all of them together for one system, which is the same thing the first search found for computing.

The pasted texts, checked. The deep-space account holds: Sun sensor, Canopus tracker and gyros; range from round-trip light time; line-of-sight speed from Doppler; sideways position against quasars; observations fused weighted by their uncertainty; the solution worked on Earth. Not confirmed: Kalman filtering for Voyager's trajectory (the source describes weighted least squares), and Voyager-specific optical navigation. Its notions are among the strongest found: there is no position without a named reference, and knowledge has an age and a width. The other text's notion - the answers exist when a thing is made and are thrown away at each handover - turned out to be what the best-regulated trades are organised around.

Where the notions may be wrong. The readers were asked for counter-positions and found real ones (rows whose text opens with AGAINST). Against 'a thing is its relations': Aristotle's primary substance, which stays one while its relations change; the objection that relations need things to relate, accepted even by friends of the view; two things in the same relations that are still two (i and -i); Kripke's point that a name holds its thing through every change of description. Against 'there is no up': Newton's two spheres - rotation is not relative. Against combining weak observations: it fails when they are dependent, heavy-tailed or selected. Against the raft: 'every view is one side' undercuts itself, and a centre that can read everything is also what makes vaccination possible. The honest form of our rule is therefore weaker than last round's: things and relations are on a par, and a thing needs an anchor that is not a relation - which the practices supply the same way every time: its origin. A part's birth record, a specimen, a registered birth. Identity is where from, held fast; the rest is relations.

The completeness test. Our seven kinds and eleven questions were set against the entity lists of archives, libraries, museums, trade, provenance and sensor standards, and against Aristotle's categories and causes, the rhetoricians' circumstances, the Indian lists and the roles of grammar. Kinds several of them have and we lack: a time-span or date as a thing of its own (four standards); the name as a thing of its own (two standards); the carrier or copy as distinct from the content; a past happening as distinct from a thing that runs; quantity with its unit; a group or role; and, in the old lists, absence. Questions they ask and we do not: when (and in two senses - when it was so, and when that was learned); how much, in what unit; out of what; what is it called; in what condition; who holds it now as distinct from who made it; where it goes next; what it is a copy of. Our why is one question where Aristotle has four. What ours has that almost none of theirs do: is it still valid and who ends it, who may change it, how to ask - and, outside the sensor standard and the evidential languages, how do we know. So the lists of part 2 are not complete, and the question an-eighth-nature-or-a-twelfth-question is answered: yes to both, with candidates named. They are not yet changed; that is for the author.

Limits. Much was read through encyclopedia pages, marked secondary in each source's title; several official pages refused (the aviation release form, the 1966 keystone paper, Star's own paper). Ranking is this session's judgment on three tests - how exactly the notion is held, how long it has had to work, whether it was proved or measured - and another reader could order the top three differently. Uptake of the industrial self-description standard was not measured. Fields not read at all are listed in the two material files.

**The first reading, of the three traditions named** (Hegel, Heidegger, the Buddhist texts and the wolves confirm our rule from outside computing and add three things: a level to every thing, how each relation is known, and that undoing is not reversing):

The author asked (turn 2026-12-02-philosophy-and-the-wolves) for inspiration from philosophy that takes things as inseparable from their relations and processes - Hegel's Science of Logic with its actual notions, Heidegger, the Buddha and Zen - and from the finding that wolves shaped rivers; and for the best way to approach it. The approach taken: read each from its own text (Hegel's two Logics on marxists.org, the suttas in translation; Heidegger only through encyclopedia entries, his books being in copyright), keep each notion as a row with how it stands to its neighbours (table teachings, 33 rows, tad q teachings), and ask of each one thing only: what does it sharpen, correct or warn of in our picture. Decoration was left out. Ten insights came of it (notions of kind insight); three change the picture, the rest confirm or caution.

What confirms. That a thing is where its relations meet is said, independently, by Hegel (something and other share a limit through which each is what it is; the thing dissolves into its properties), by the Buddhist formula of dependent origination and Nagarjuna's emptiness (what arises dependently has no being of its own - which is exactly why it can change and relate), by Huayan's rafter that is a rafter only in the building, by Heidegger's hammer defined by what it is for, and as a theorem by the Yoneda lemma. That is our rule - the answer to a question is another thing - reached from five directions, none of them about computers. That what holds a thing up shows only in what it does (Hegel: essence is not behind appearance; a person is the series of their acts) says where the answers to where from, why and what do you touch must be looked for: in observed behaviour. That we see the web only where it tears (Heidegger's breakdown) says the retrospective of pains was the right first instrument, and that a cure which must be stopped for and consulted is itself a broken tool. That things are slow processes (becoming; finitude; impermanence) says lifetime belongs to every thing as much as its name.

What changes the picture. First, a third side: the kind, the variant and this one (Hegel's universal, particular and individual, each understood only through the other two, the kind not a common feature but what produces its instances). Our grid has kinds of thing and questions; every cell also has a level. Two of our seven troubles are level mistakes - the service written once per variant is variants without their kind; the version copied into a test is a fact about this one stated as if about the kind. Second, every relation is a claim that carries how it is known. The wolves teach this best, because the famous story is disputed: that removing wolves let elk strip the streamsides and that the channels changed is measured (Gallatin: willow cover 85 percent above the elk range, 26 and 5 within; the channel-filling flood every 3.1 years against 32.4 and 10.6); that restoring wolves restored the rivers is contested (a twenty-year experiment found a weak, patchy response; a 2025 claim of a very strong one was answered as circular - a volume computed from height, then regressed on height). So a link in our picture should say declared, observed or tested, and under what conditions. Third, causes loop and undoing is not reversing (Hegel's causality passing into reciprocity, which he says explains nothing until both sides are grasped as moments of a third; the valley that did not return when the wolves did, because beavers were gone, streams had cut down and the water table had fallen). Our picture of origin cannot be a family tree, and removing or rolling back is an event of its own.

What cautions. Enough of a little becomes something else (Hegel's measure and nodal line; the stream that tipped): 'are you still true' needs the creeping amounts and their tipping points, not a yes or no. The gap between wish and what is does the work (limitation and ought; end, means, realised end): three of our seven kinds are this sequence, and a wish never compared with what is observed stays a wish for ever. And the model is a raft: the simile of the raft and of the snake grasped wrongly, the finger that is not what it points at, Nagarjuna's emptiness that is itself not to be held, Heidegger's warning that a way of revealing which shows everything as stock on call presents itself as the only way. Our seven kinds and eleven questions are a convention for getting across. They must stay easy to change, say not-known where nothing is known, never be read back as the system, and never turn people into inventory. Indra's net - every jewel reflecting all the others, no jewel in the middle - is the shape our direction already chose: owners, each reflecting the rest from its place, and no central store.

Beyond computing. The seven kinds and eleven questions were found in machines, but nothing in them is about machines. A valley has things at rest, things that run, things that arrive, actors, places; ecology's questions about it are ours - where from, what does it touch, is it still so, how do we know. That is an analogy that held in every tradition read, not a proven general law; general systems theory claims such laws and was read only through a secondary page.

Limits. Heidegger was read only through the Stanford and Internet encyclopedias. Hegel's shorter Logic was read where the larger one was not reached (the thing's dissolution, reciprocity, teleology, the absolute idea), through a tool that summarises long pages. Nagarjuna's verses were read as cited in secondary sources; of Dogen one passage. Of the wolves, Hobbs's study and Ripple's 2025 paper were read only through a press release and through their critics. Bateson could not be opened. Each teaching row names what it rests on; what could not be read is listed in the material file. The application to our picture is mine and is offered to consider, not decided.

The readings themselves, whole: [working practices and standards](research/one/2026-12-02/who-grasps-it-best-practices.md); [sciences, mathematics and traditions](research/one/2026-12-02/who-grasps-it-best-sciences-and-traditions.md); [Hegel, Heidegger, the Buddhist texts and the wolves](research/one/2026-12-02/wider-view-philosophy-and-wolves.md); [the two texts the author pasted](research/one/2026-12-02/author-pasted-2026-12-02-existential-questions-and-deep-space.md).

</details>

## 5. Another side: what is baked, and what a machine is

Everything made passes through stages, and at each one something is settled for good. Bread is flour until it is baked; a building is a drawing until it is poured. A program is the same: while it is being written it has names, types, a shape and people who know why; once built, most of that is gone, and what is left has to be dealt with from outside, on other terms.

That much the author saw. Reading how the world understands it adds four things. First, 'baked' is not one line but a chain: writing, building, joining, packing, installing, starting and running each settle a little more, and where the lines fall is a choice. Second, even the source is already baked - the reasons were never in it. Third, each stage also adds things no earlier stage knew, so the result cannot be read from the origin. Fourth, the earlier stage can be made to ride along, and a settled thing can be opened again - but only where someone prepared for it.

And the machine: most of the lines we draw in it are agreements kept by mechanisms, not walls. A few are truly in matter. Knowing which is which says where a system can be made to answer for itself, and where it can only be watched.

### The stages

Two lives, side by side: a program's and a machine's. Read each row as: what this step settles, what it drops, what it adds, and what - if anything - carries the earlier knowledge across.

```mermaid
flowchart LR
  s1["A wish, and an understanding in someone's head"]
  s2["Source text"]
  s3["Compiled"]
  s4["Linked"]
  s5["Packaged"]
  s6["Installed"]
  s7["Loaded"]
  s8["Running"]
  m1["Specification and datasheet"]
  m2["Described as logic"]
  m3["Turned into gates and laid out"]
  m4["Silicon"]
  m5["Written once: fuses, fixed memory, first code"]
  m6["On a board"]
  m7["Started"]
  m8["In use, and ageing"]
  s1 --> s2
  s2 --> s3
  s3 --> s4
  s4 --> s5
  s5 --> s6
  s6 --> s7
  s7 --> s8
  m1 --> m2
  m2 --> m3
  m3 --> m4
  m4 --> m5
  m5 --> m6
  m6 --> m7
  m7 --> m8
  m7 -. is what runs it .-> s7
```

**A program**

| Stage | Settles | Drops | Adds | What carries the earlier knowledge across |
|---|---|---|---|---|
| **1. A wish, and an understanding in someone's head** | what it is for, and why this way and not another | nothing yet - but most of it is never written down at all | '' | the people who hold it |
| **2. Source text** | names, structure, types, the order of things | the reasons, the ways tried and rejected, what the authors took for granted | the accidents of the language it is written in | comments, commit messages, design records - written afterwards, a reconstruction |
| **3. Compiled** | the kind of processor, how data is laid out, which calls are folded in | local names, most types, the shape of the source, every comment | whatever the compiler itself chose or put in | debug information beside the code (DWARF), type tables (BTF), maps back to the source |
| **4. Linked** * | which library and which function each call means; addresses | which piece came from which file; whatever was not used | paths and versions of what it was linked against, kept inside the result | symbol tables and build identifiers, where they are not stripped |
| **5. Packaged** | a version, a list of files, declared needs | where, by whom, with which compiler and settings it was built | the packager's own choices and install scripts | statements of origin, bills of materials, builds that anyone can repeat |
| **6. Installed** * | where it lies on this machine and which settings it gets | which package a file came from, unless the package list is asked; the files as shipped, once edited | local changes and local state | the machine's package list |
| **7. Loaded** * | real addresses, which libraries were found this time, the environment it was started in | nothing by itself - but the file it came from can change under it | this run's arguments, environment and open files | what the kernel shows of a running program |
| **8. Running** | moment by moment, its state | its own past, unless it writes it down | state that exists nowhere else | logs, traces, a dump on failure; and, where prepared, a way to change it while it runs |

**A machine**

| Stage | Settles | Drops | Adds | What carries the earlier knowledge across |
|---|---|---|---|---|
| **1. Specification and datasheet** | what the part shall do | why, and what was tried | '' | the manual; later, lists of where the part differs from it |
| **2. Described as logic** * | structure and behaviour, register by register | the intent behind a layout | '' | machine-readable register maps made from the same origin |
| **3. Turned into gates and laid out** * | gates, wires, distances | the names and the hierarchy of the description | timing as it really came out | '' |
| **4. Silicon** | everything - in matter | whatever is not brought out to a pin or a register | this piece's own variation and flaws, which no drawing shows | test results, where kept; nothing else |
| **5. Written once: fuses, fixed memory, first code** | identity, keys, per-unit values, the first instructions | who wrote them, and from what | facts of this one unit | named cells that can be read; the processor's inner code can be patched in place |
| **6. On a board** | what is wired to what: which line, which address, which voltage | nothing - but no chip on the board knows it | the board's own facts | a description written beside the board (Devicetree, ACPI, system tables) |
| **7. Started** | which first code, which kernel, which description were handed over | what the earlier steps of starting did and kept to themselves | the parts of the machine the operating system is never shown | start-up logs |
| **8. In use, and ageing** | nothing: it drifts | the state it was tested in | wear, and faults that give wrong answers without a sign | wear counters; checking results across many machines |

*Rows marked \* are general knowledge of the craft, not read from a source on the day (5 of 16). Ask: `tad q stages`*

### Which lines are in matter, and which are agreements

The lines people draw in and around a machine, sorted by what they are made of. 'Convention' does not mean unreal: it means the line holds exactly as far as the mechanism that keeps it describes what is really there.

```mermaid
pie showData title What the 13 lines are made of
  "both" : 4
  "an agreement kept by a mechanism" : 4
  "in matter" : 5
```

| The line | Made of | What it is | Where it gives, or what it costs |
|---|---|---|---|
| **Written and baked** | agreement | The line between a program as text and a program as a finished thing. It marks how much was settled early, not two kinds of thing: a compiled program is an interpreter with the source already fed in. | It can be moved or crossed back - turned to source-level state on demand, re-bound to the machine it lands on, swapped while running - wherever the way was prepared, and at that price. *With us: ''* |
| **Hardware and software** | agreement | What one trade calls software another calls hardware. A processor's inner code can be replaced in place; a chip can be a program for a reconfigurable part. | The owner of the machine usually cannot read or write that inner layer. *With us: ''* |
| **One program and another** | agreement | The promise that what one program does cannot be seen or changed by another is kept by a mechanism, and holds as far as the mechanism describes the real state. | Memory cells disturb their neighbours electrically; work the processor undid still left its mark in the fast copies and could be measured. *With us: ''* |
| **The description, and what it describes** | agreement | A table that says what a machine consists of is a second thing beside the machine. Nothing ties the two unless someone checks one against the other. | The common system table is 'more often than not' wrong; a firmware that asks who is reading is answered by every system claiming to be the one that was tested. *With us: Our checks carried values typed from memory, and a self-test used typed partition rows.* |
| **Code and data** | both | A few machines keep them in separate stores with separate wires. Ordinary ones keep one memory and split only the small fast copies near the processor. | After writing code, software must tell the processor to refresh its copies. *With us: ''* |
| **The machine, and what is under it** | both | What the operating system calls the machine is the part it was handed. Around it run other processors and fixed code it cannot see or ask. | The authors who mapped this expect the first provable statements about a real platform to be very weak. *With us: On our phones the first start-up code, the radio and the vendor's fixed code are of this kind: handed over, not asked.* |
| **A part that can say what it is, and one that cannot** | both | Some connections make each part carry its own identity and structure, read when it is plugged in. On others the part has nothing to say, so the knowledge is written in a file beside the board. | The part that answers says what it is, not how it is wired here; the file beside the board is written by people and can be wrong. *With us: Our panel told the kernel its size (62 by 110 mm); our own data did not hold it, and the author saw unreadable text.* |
| **Looking** | both | A probe adds its own load to what it measures, and a debugger changes the timing. Most faults in running systems go away when looked at. | So: fail at once and try again, instead of hunting. *With us: ''* |
| **This unit, and its kind** | matter | Each piece comes out of the factory a little different, enough to tell one from another and to key a secret on. Some pieces compute wrongly and silently. | Found only by checking results, across many machines. *With us: ''* |
| **What is fixed in matter** | matter | What is in the silicon, in a memory written at the factory, or in a fuse once blown cannot be rewritten. | A change made only at that level leaves every drawing looking right. *With us: ''* |
| **Two clocks** | matter | A part that samples a signal timed by another clock can be caught between zero and one. This cannot be ruled out, only made rare. | The guarantee is a mean time between failures, never 'never'. *With us: ''* |
| **Now, and later** | matter | What was true of a unit when it was tested does not stay true: storage wears, and faulty processors often get worse. | Error counts do not reliably foretell the failure. *With us: ''* |
| **Forgetting** | matter | Making a signal independent of where it came from costs heat. The smallest cost was measured on a single bit. | As a general proof the principle is still argued; real chips give off far more. *With us: ''* |

Ask: `tad q boundaries`

### The notions, one by one

**Baked is a matter of when, not of what.** A thing is fixed in steps: each stage settles something the stage before left open. A compiled program is what is left of a program once part of its input is known. Where the line between 'still open' and 'settled' falls is a choice of design, and it can be moved.

<details><summary>Who says or shows it (5)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| ISO/IEC/IEEE vocabulary as summarised on Wikipedia | Binding time is when an association between two entities is made. Early binding is fixed before the program runs and cannot change; late binding is made while it runs. | Only two times are named; the finer chain (link, load, install) was not found in what was read. |
| Java Language Specification | Erasure is a defined mapping from generic types to plain ones. The specification names which types remain available at run time (reifiable) and which do not. | List<String> and List<Integer> are the same thing at run time; unchecked warnings are the visible cost. |
| Luca Cardelli | Execution is two phases, typechecking and running, and simple type systems enforce the line syntactically. Dependent types mix the phases, so the line is a property of the language design, not of computation. | Keeping the phases apart restricts what types may depend on. |
| Oleg Kiselyov, MetaOCaml staging | Each subexpression is annotated static or dynamic, so the programmer says explicitly what is baked now and what is left for later. The type system guarantees the generated code is well-typed and well-scoped. | Some guarantees are only dynamic: ill-scoped generation raises an exception at generation time. |
| Yoshihiko Futamura; partial evaluation | Fix the static part of the input and a residual program remains that awaits the rest. Specialising an interpreter to a source text gives the compiled program, so 'compiled' is a degree of specialisation and not a different kind of thing. | Read through secondary pages; in practice realised by PyPy and Truffle rather than general specialisers. |

Ask: `tad q teachings --feeds a-chain-of-bindings`

</details>

**The reasons stay in people.** No stage holds the why - not even the source. The understanding that makes a program changeable lives in those who built it, and what is written down afterwards is a reconstruction.

<details><summary>Who says or shows it (5)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| G. K. Chesterton | A thing whose reason you do not know should not be removed until you have found out why it was put there. | Read through a secondary page; it gives no method for recovering the reason. |
| Legal interpretation | For contested legislation there may be no coherent and discoverable intention behind the enacted text. Textualists let the text prevail; purposivists subordinate the words to the purpose. | Both sides end up constructing an intention. |
| Parnas and Clements | Designers rarely explain why they did what they did and no project proceeds rationally. The documentation should be written as if it had. | The rationale that survives is a reconstruction, not a recording. |
| Peter Naur | The essential part of a program is a theory held by its programmers that could not conceivably be expressed. When the team dissolves the program is dead even though it runs, and this shows when modifications are demanded. | If Naur is right, no artifact can fully answer for itself; revival means rebuilding the theory. |
| Wirth and Gutknecht, Project Oberon | They set out to understand every detail of a whole system, which fixed its size at what two part-time people could build in three years. They began because the designers of an existing system could not explain it. | Full understanding was bought by keeping the system very small. |

Ask: `tad q teachings --feeds the-reasons-stay-in-people`

</details>

**Each stage also adds.** A later stage holds facts no earlier stage has: what the compiler put in, what the build found on that machine, how this unit came out of the factory. So the result cannot be read from the origin, nor the origin from the result.

<details><summary>Who says or shows it (6)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| Becker, Regazzoni, Paar, Burleson | Changing the dopant polarity of a few transistors alters a chip's behaviour while every wiring layer still looks legitimate. The change exists only at the silicon stage and survives optical inspection and golden-chip comparison. | Shown on two designs; detection remains hard. |
| C. H. Waddington | Development is a ball rolling into one of several valleys, with ridges rising behind it. Cell fates become increasingly irreversible; most cells terminally differentiate, plant cells do not. | A metaphor, not a mechanism; reversal by reprogramming was not read today. |
| Eelco Dolstra, Nix | A build stores paths to its dependencies inside its output. Nix names every input by hash, runs builders with an emptied environment, and finds the retained references by scanning outputs for the hash strings. | Scanning is format-blind; the thesis says it cannot know every file format. |
| Johannsen, Waddington, Taylor and Lewontin | Between genotype and phenotype lies a whole complex of developmental processes, and the mapping is many-to-many. The genotype cannot be read back from the phenotype, and uniform phenotypes do not prove uniform genotypes. |  |
| Ken Thompson | A compiler binary can hold and pass on behaviour that appears in no source text. No amount of source-level scrutiny protects against it, and the lower the level, the harder it is to detect. | Trust cannot be re-established from source alone. |
| NIST digital thread | Product information flows one way from design to manufacture to inspection. Design intent has limited semantic means of reaching inspection, and results have no formal way back. | The project ended in 2018; the carriers (STEP AP242, QIF, MTConnect) were piloted, and adoption is not known from what was read. |

Ask: `tad q teachings --feeds each-stage-also-adds`

</details>

**The earlier stage can ride along - as a shadow.** What was known before can be carried beside the result: debug information, type tables, maps back to the source, statements of origin. It travels as a second thing, which can be missing, stale or wrong while the first still works.

<details><summary>Who says or shows it (8)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| Assaiante, D'Elia, Di Luna, Querzoni | For missing debug information there is no oracle that tells an unavoidable effect of optimisation from a compiler defect. They test conjectures about expected availability and found 24 confirmed bugs in the gcc and clang ecosystems. | The carried description is a second artifact with its own bugs; its completeness cannot be decided in general. |
| BTF in the Linux kernel | Type information is reduced from DWARF to a compact form and shipped inside the kernel and inside BPF objects. The verifier, bpftool and loaders ask it at run time. | The kernel must be built with it; macros are not recorded. |
| CHERI | Pointers become capabilities that carry their permissions, protected by tagged memory. What a compiler knew about a pointer is kept and enforced at run time by the processor. | Needs new processors and adapted compilers and operating systems; exists as prototypes and the experimental Morello board. |
| Ecma TC39 source maps | A separate JSON document maps generated positions back to original files and names, linked by an HTTP header or a trailing comment. | Carries positions and some names only; scopes and variables are not covered, and the map is detachable from the code. |
| Lisp machines | Extra bits in every word held the type and were checked in hardware, and the whole operating system was in Lisp. | Cheaper general-purpose PCs ran Lisp faster without special hardware; most makers were gone by the early 1990s. |
| NTIA SBOM minimum elements | A formal record of components and their supply relationships. It asks the author to mark known unknowns rather than stay silent. | Depth beyond top-level components may not be available from suppliers. |
| Reproducible Builds project | If the same source, environment and instructions give bit-identical output for anyone, the artifact can be checked against its origin by rebuilding. | The whole build environment has to be declared and pinned. |
| SLSA and in-toto | A signed statement travels with the artifact saying who built it, from which parameters and with which resolved dependencies. in-toto records each step of the chain. | Completeness is best effort, and the statement is only as true as the builder is trusted. |

Ask: `tad q teachings --feeds the-shadow-that-rides-along`

</details>

**Unbaking has to be prepared.** A settled thing can be opened again while it runs, but only where the way back was laid in advance: safe points, both versions kept side by side, rules for who moves when.

<details><summary>Who says or shows it (6)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| Andrii Nakryiko, BPF CO-RE | The compiler records intent (which field, by name and type) instead of an offset, and the loader binds it against the running kernel's own types. One binary then fits many kernels. | Incompatible type changes need hand-written workarounds; the earlier route shipped a compiler and kernel headers to every host. |
| Daniel Ingalls, Smalltalk | Every component should present itself for observation and manipulation. An operating system is the things that do not fit the language, and there should not be one. | The cost of the image approach was not read today. |
| Erlang code loading | Two versions of a module live side by side, and a process moves to the new one only at a fully qualified call. | Only two versions are kept; processes still in the old one when a third loads are terminated. |
| Hoelzle, Chambers, Ungar (Self) | Optimised code is turned back into source-level state on demand, only for the activations being debugged. The same mechanism lets a running program be changed. | The compiler must keep debugging information at discrete interrupt points; unbaking is possible only where it was prepared. |
| Linux livepatch | Function calls in a running kernel are redirected to new code, task by task, when each task is deemed safe to switch. | Only traceable functions; needs reliable stack traces; a transition can remain unfinished indefinitely; the page read does not cover data-structure changes. |
| Stephen Kell, liballocs | Unix processes already hold pieces of a meta-level (dynamic loading, DWARF, debuggers) but no object model joining them. He builds whole-process reflection from the debugging information rather than a new VM. | Must be retrofitted and stay compatible; it depends on the quality of the debug information. |

Ask: `tad q teachings --feeds unbaking-must-be-prepared`

</details>

**A thing answers for itself, or someone describes it.** Some things carry their own description and give it when asked. Others cannot say what they are, so a description is written beside them by someone else - and nothing forces that description to be true.

<details><summary>Who says or shows it (8)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| ACPI enumeration | For devices behind I2C and SPI, firmware supplies the identity and resources the bus cannot. PRP0001 lets ACPI reuse Devicetree's compatible strings. | Two description systems exist for the same facts, joined by a bridge. |
| Alastair Reid, Arm | The architecture manual and a machine-readable, executable specification are generated from the same material. Running it against processors and test suites found bugs in all of them. | Five years of work; it covers the architecture, not a board or its peripherals. |
| CMSIS-SVD and IP-XACT | The silicon vendor's register map is published as a machine-readable file, down to single bit fields. Headers and debugger views are generated from the same file. | The vendor maintains it; the page says nothing about accuracy, and IP-XACT was read only as a summary. |
| Devicetree | Hardware that cannot be detected is described in a data structure handed to the kernel. Board knowledge moves from code into data. | It 'doesn't magically make all hardware configuration problems go away'; the description is written by people and can be wrong. |
| Linux nvmem (EEPROM, eFuse) | Facts that belong to one unit (MAC address, revision ID, part number) are written into non-volatile cells on it. Consumers read them as named cells. | Where the cells sit and what they mean still has to be described from outside. |
| SMBIOS/DMI, per dmidecode | A firmware table describes the system's components, serial numbers and BIOS revision. It is read without probing the hardware. | 'More often than not' inaccurate, incomplete or wrong: nothing checks the table against the machine. |
| Solt et al., RemembERR | Vendors publish errata as prose documents. Making them queryable took two people classifying each erratum by hand. | Only the repository page was read; the paper's findings are not known here. |
| USB and PCI | Each device carries its own identity and structure (vendor, product and class codes; configuration space). The host reads it at enumeration and matches a driver. | The device needs logic and memory to answer; it says what it is, not how it is wired on the board. |

Ask: `tad q teachings --feeds it-answers-or-is-described`

</details>

**A description that is read becomes law.** Once another party depends on a description, it can no longer be corrected freely, and those who write it start writing for the reader they know instead of for the truth.

<details><summary>Who says or shows it (2)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| ACPI _OSI | Firmware asks the OS what it supports and branches on the answer, and only the Windows paths are tested. Linux therefore claims to be every version of Windows. | A description that contains code and asks who is reading stops being a fact. |
| Devicetree ABI rule | Once kernels read device trees, a newer kernel must not break on an older tree. An incompatible change needs a new compatible string and a driver that binds both. | Every early mistake in a binding is carried for good. |

Ask: `tad q teachings --feeds a-description-that-is-read-becomes-law`

</details>

**Layers are weak coupling, not walls.** The parts of a machine are nearly independent in the short run and tied together in the long run. The lines we draw - code and data, hardware and software, one process and another, the machine and what is under it - hold as far as that 'nearly' holds, and no further.

<details><summary>Who says or shows it (8)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| Fiedler, Schwyn, Gierczak-Galle, Cock, Roscoe | A real machine is an ensemble of firmware blobs, co-processors and CPUs, most of them invisible to Linux, which is sandboxed on a corner of the chip. They propose modelling exactly what a given platform consists of. | They expect the first provable statements to be 'depressingly weak'; some firmware cannot be replaced. |
| Harvard and von Neumann designs | A pure Harvard machine has physically separate storage and signal paths for code and data. Modern CPUs split only the caches over one shared memory, so software must synchronise caches after writing code. | Read from a secondary page. |
| Herbert Simon | In a nearly decomposable system each part behaves almost independently in the short run and depends on the others only in aggregate in the long run. This is the sense in which layers exist in physical systems. | The 'nearly' is where the leaks are. |
| James Moor (via the Stanford Encyclopedia) | The software/hardware split has pragmatic, not ontological, significance; what is software for one professional is hardware for another. The entry concludes that the distinction is not sharp. | Colburn and Irmak disagree on what software is. |
| Joel Spolsky | All non-trivial abstractions are leaky to some degree. The layer below shows through when it fails or slows. | An observation without a remedy. |
| Kim, Mutlu et al. | Memory isolation assumes that touching one address does not affect another. In scaled-down DRAM cells interact electrically, so repeated reads of one row flip bits in its neighbours. | Manufacturer screening did not keep affected chips out of the field. |
| Kocher et al.; Linux kernel documentation | The architecture promises that mis-speculated work is undone, but cache state is not reverted and can be measured. The ISA did not describe the state that matters. | Mitigations cost performance and are applied case by case with no guarantee of full coverage. |
| Koppe et al. | Microcode is a layer above the physical CPU that lets it be patched in place. Its workings are proprietary and had to be reverse engineered. | The owner of the machine cannot normally read or write this layer. |

Ask: `tad q teachings --feeds layers-are-weak-coupling-not-walls`

</details>

**This unit is not its specification.** Every physical unit has facts of its own that no specification contains - how it came out, what is written into it, where it is flawed - and they change as it ages.

<details><summary>Who says or shows it (3)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| Hochschild et al. (Google); Dixit et al. (Facebook) | Particular cores compute wrong answers silently, from defects that passed manufacturing test. Fleets find them only by checking results; the fail-stop CPU 'has always been a fiction'. | Detection needs fleet scale and knowledge of the hardware that operators mostly lack. |
| Hochschild et al.; Schroeder et al. | Mercurial cores often get worse with time, and ageing is a suspected factor. In flash, raw bit errors grow with wear more slowly than assumed and do not predict uncorrectable errors. | Schroeder was read as abstract only; the ageing evidence in Hochschild is called partial by its authors. |
| Suh and Devadas | Random variation in fabrication gives each chip its own wire and transistor delays. These are stable and unpredictable enough to derive a secret key that is never stored. |  |

Ask: `tad q teachings --feeds this-unit-is-not-its-specification`

</details>

**Forgetting and looking both cost.** Two limits are physical: to make a signal independent of its past, something must be given up as heat; and to observe a thing is to touch it. Standardising is forgetting, and no probe is free.

<details><summary>Who says or shows it (4)</summary>

| Who | What they say or do | Where it fails, or what it costs |
|---|---|---|
| Berut, Petrosyan, Ciliberto | They erased one bit held by a trapped particle and measured the heat. The mean approaches the Landauer bound for long erasure cycles. | The bound is reached only slowly; faster erasure costs more. Today's chips dissipate far above it (not measured in what was read). |
| Jim Gray | Most production faults are Heisenbugs that go away when looked at, because the bug-catcher perturbs the situation. He turns this into design: fail fast and retry. | His figure (1 solid bug in 132) comes from one small log. |
| Ran Ginosar | Any flip-flop sampling a signal that changes near its clock edge can become metastable, and with asynchronous inputs this cannot be ruled out. Synchronisers only make the mean time between failures much longer than the product's life. | The guarantee is statistical, never absolute. |
| Rolf Landauer | Operations without a single-valued inverse must dissipate heat of order kT each. That dissipation is what makes a signal independent of its history, so standardising is forgetting. | The Stanford entry says the principle is often assumed rather than derived, and that it is contested. |

Ask: `tad q teachings --feeds forgetting-and-looking-cost`

</details>

### Our own troubles, read again

Several of our own troubles are of this kind, not of the kind 'a fact kept twice'. A health check run in the wrong system, a service written for one way of starting, a run that took an old build file by its name: in each, a thing made at one stage was met at another with nothing that said which stage it belonged to or what it was made from. And our phone work lives on the boundary between a part that can say what it is and one that cannot: every hour spent on a board description is an hour spent writing down what no chip on the board will tell.

### What it changes

What this changes in the direction. 'Every thing answers for itself' needs a second half: an answer is trustworthy when it is in the thing or made from the one origin the thing was made from, and untrustworthy when it is written beside the thing by someone who does not test it. The world's working cases are all of the first kind - a plugged-in device that carries its own identity, type tables shipped inside the kernel, register maps and manuals made from one file, builds named by what went into them. Its failures are all of the second.

So for each fact one wants to ask, the first question is not 'where is it stored' but 'at which stage is it known, and does that stage hand it on'. Where it does not, there are three honest moves: carry it along from where it is known; ask the thing as it now is; or say plainly that it is lost.

And one limit to keep in mind: the reasons were never in any stage. No system will answer 'why' for its parts unless people write it down while they still know.

**Decided:** An answer about a thing counts when the thing gives it or it is made from the thing's one origin; each fact names the stage that knows it.

<details><summary>The whole finding, and what was not read</summary>

Asked by the author on 2026-12-03: what are the natures of actual machines, and of the change a program undergoes when it is built ('baked'); which boundaries between layers are physical. Read on 2026-12-03 by one reader from 66 sources (material: research/one/2026-12-03/stages-and-machines-reader.md), then drawn together here.

1. Baked is a chain, not a line. Each stage binds what the one before left open (Cardelli: compile time and run time are phases a language design enforces; partial evaluation: the built program is the 'residual' once part of the input is fixed; Futamura: a compiled program is an interpreter specialised to its source). Table stages holds sixteen stages in two tracks with what each settles, drops, adds and carries; rows marked 'known' are general craft knowledge, not read that day.

2. The source is already baked. Naur: the theory of a program 'could not conceivably be expressed' and lives in its people; Parnas: the rationale is reconstructed, not recorded. Law meets the same gap between enacted text and intent.

3. Baking also adds. Thompson's compiler carries behaviour 'with no trace in source anywhere'; a dopant change exists only in silicon; a build keeps paths to what it was built against. Biology states the general form: between origin and result lies a development, and the map is many-to-many.

4. The earlier stage can ride along, as a second artifact that drifts: debug information (24 confirmed toolchain bugs in one study), type tables in the kernel, source maps, statements of origin ('completeness is best effort').

5. Unbaking is possible where prepared: Self turns optimised code back on demand at prepared points; Erlang keeps two versions; kernel live patching moves tasks one by one and can hang; CO-RE records intent and re-binds on the target.

6. A thing answers for itself, or is described from outside. USB and PCI devices carry their identity; I2C and SPI parts carry nothing, hence Devicetree and ACPI. Descriptions written by a party who does not test them fail (the DMI table 'more often than not' wrong); once read they become contract (Devicetree ABI; Linux claiming to be Windows to ACPI).

7. Layers are weak coupling, not walls (Simon: nearly decomposable). Convention kept by mechanism: written/baked, hardware/software (Moor: pragmatic, not ontological), code/data in main memory, isolation between programs (Rowhammer, Spectre), 'the machine' the OS sees (an ensemble of firmware and co-processors).

8. Physical: what is fixed in matter (mask, dopant, blown fuse); per-unit variation and silent faults; ageing; metastability between clocks; the heat cost of erasing (Landauer; measured on one bit; contested as a general proof); the probe disturbing what it measures. Table boundaries holds thirteen lines with what each is made of.

For one: the working carriers put the answer in the thing or derive it from the one origin; the failing ones are written beside it and untested. Ten notions were added (kind insight) and 56 findings feed them. Not covered: see plain row open.

**Not read.** Not read from any source on the day, and so not claimed here: privilege levels, power domains, how reconfigurable chips are loaded, the wear of batteries and the drift of clocks, the speed of signals as a limit, and whether baking can be undone in living cells. The partial-evaluation literature was read only through secondary pages. Per-unit calibration data on our own devices is not sourced at all.

The reading itself, whole: [stages and machines](research/one/2026-12-03/stages-and-machines-reader.md).

</details>

## 6. What the world already has

We are not the first to want this, and nearly every piece of it already exists somewhere. We read about a hundred systems from their own documentation: operating systems, Linux tooling, databases, programming environments. The finding is simple and a little surprising. Each of them solved the problem inside its own walls, and each falls back to plain text exactly where it meets the next one. The connecting piece - letting one tool rely on another tool's knowledge without copying it or re-reading its files - is missing everywhere. That is the very place where our own troubles sit. The world's gap and ours are the same gap.

### The building blocks

Nine ideas come up again and again, invented separately by people who never worked together. They are the building blocks anyone attempting this would reach for.

| The idea | What it is, and who shows it |
|---|---|
| **Adapters, not import** | One question spans sources that stay where they are, each behind a small adapter: Trustfall's four-method Adapter, osquery extensions, Steampipe, Glean indexers. The federation that lets each fact keep one owner. |
| **System state as facts you can ask** | The running or composed system as tables or facts with a query language: osquery, Barrelfish's System Knowledge Base, DBOS's claim, Talos resources, Datomic's datoms, ROSI. |
| **Identity by content** | A thing is named by a hash of what it is and what it rests on; names are labels. Unison definitions, the Nix and Guix stores, git objects, IPLD, Prolly trees, ostree, rhizome's fingerprint. |
| **The lens (a way of working)** | Join where a shape is made instead of taking what is thrown out at the end: the shape (parts, order, relations) is the truth, kept as live data; a representation (text, a file) is a projection made at the moment someone looks, and nothing relies on it. First case: an editor and rust-analyzer's tree-maker as one Rust program, sharing the tree both ways (decision 2026-12-08-the-lens-joins-at-rust-analyzers-tree). Not Boomerang's lenses, Haskell's optics, Cambria's lenses or LSP's CodeLens (decision 2026-12-08-lens-names-a-way-of-working). |
| **nini (name is not identity)** | A thing is its id and nothing relies on a name: the id a counter, enumerated in sequence and loaded into a hash map; a name only a convenient, reliable way for someone to reach the id, kept in a vocabulary beside it, changed without touching the thing (decision 2026-12-08-nini-name-is-not-identity). First applied to directories: ids written nini_ and Crockford base32 (2026-12-08-nini-ids-are-crockford-counters), growing one digit, reused only at the cap (2026-12-08-nini-ids-grow-one-digit-and-wrap-at-the-cap), one unique name with a description and alternative names (2026-12-08-nini-names-unique-with-description-and-also), a nini.edn per directory (2026-12-08-nini-vocabulary-is-nini-edn), a command and a navigator over one core (2026-12-08-nini-two-programs-ports-and-adapters). |
| **Provided and required, paired and checked** | Each part says what it provides and what it needs, and the pairing is checked before running: Android VINTF manifest and matrix, Guix service extensions, Fuchsia use/offer/expose, Genode session routing, Hubris app.toml. |
| **One code path for text and data** | A tool's human output and its typed output come from the same emit calls, so they cannot disagree: FreeBSD's libxo, bootc status ('never parse the human form'), systemd's --json verbs. |
| **A schema laid over what already exists** | The data stays where it is; a declared schema checks it. dt-schema over devicetree, YAML netlink specs, BTF, Android VINTF, apk v3's ADB, Nura's deviceinfo_schema.toml, recutils, tad's tables.toml. |
| **Translation on read** | Old and new shapes of data live together and are converted when read, not migrated in one stroke: Cambria's lenses, Unison's update and upgrade, Baseline's operation-based evolution. |
| **A typed interface that can be introspected** | Programs talk through declared, discoverable interfaces: systemd varlink (io.systemd.*), Fuchsia FIDL, WIT and the component model, Cap'n Proto, Midori's async interfaces, Limbo channels, Nushell's plugin protocol. |
| **Views kept true** | The system tracks what an answer read and recomputes only that when facts change: salsa's red-green in rust-analyzer, differential dataflow, DBSP/Feldera, Talos controllers. |

### What we would use, help, learn from or pass

For every system we looked at: what kind of knowledge it keeps in checked form, whether it could run on phones like ours, and whether we would use it, help it, learn from it or pass. Most are there to learn from. A handful are already on our machines and only need to be asked.

```mermaid
pie showData title Our stance on 433 systems
    "learn" : 244
    "leave" : 137
    "adopt" : 45
    "unknown" : 5
    "contribute" : 2
```

*What to see: most of the world is there to learn from; only a few things are ready to be used as they are.*

```mermaid
mindmap
  root((use or help))
    code-database
      Trustfall and cargo-semver-checks - help
      rust-analyzer crates and rustdoc JSON
      tree-sitter ast-grep Semgrep
    component-model
      systemd Varlink interfaces iosystemd
    declared-needs
      AppStream provides what-provides
      CMake findpackage  FetchContent
      Debian control Depends  shlibs  virtual packages
      Dotter
      Gentoo virtuals
      GoboLinux Recipes  Dependencies
      Meson dependency with wrapsWrapDB
      Nushell use  overlay
      PKGBUILD depends  ALPM hooks
      RPM spec RequiresBuildRequires pkgconfig file provides
      Spack externals packagesyaml
      autoconf PKGCHECKMODULES  ACCHECKPROG pkgconf
      cargo-aur
      cargo-deb
      cargo-generate-rpm
      command -v  which checks in scripts
      equivs
      fpm
      metadeps
      nFPM
      nix-index  nix-locate
      pkg-config crate
      pkgfile
      scriptisto
      system-deps
      systemd sysusersd  tmpfilesd  units
      vcpkg crate
      which crate
    fact-database
      Devicetree bindings and dt-schema
      DuckDB recursive CTEs and DuckPGQ
      ascent crepe datafrog
      cargo metadata
      osquery
      systemd analyze udev database sysext and confext repart mkosi
    interaction-surface
      CLIs generated from types clap derive AWS CLI kubectl explain gh api
      The Unix command line argv env text streams
    ipc-and-transport
      Socket activation and kTLS transport handed to the program
      Unix descriptors sealed memfd passed by SCMRIGHTS
    store-and-build
      Alpine apk-tools v3 ADB format
      git objects
    system-model
      Nura formerly postmarketOS pmaports deviceinfo pmbootstrap - help
      systemd drop-ins sysusersd tmpfilesd units with conditions
      systemd unit sandboxing and live bind
```

*What to see: the things we would take up now - nearly all of them are already on our machines or in our toolchain and only need to be asked.*

<details><summary>The systems we would use or help, with the reason for each</summary>

| System | Stance | What it keeps in checked form | Why |
|---|---|---|---|
| **Alpine apk-tools v3 (ADB format)** | adopt | packages and indexes as a schema-conforming binary object tree; adbdump, adbgen and query applets | osfact's apk adapter can read package facts from a typed dump instead of text |
| **AppStream (provides, what-provides)** | adopt | <provides><binary>/<library> metadata, queried with appstreamcli what-provides; only components that ship metainfo | by its group (satisfied_by: reads-only): The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner |
| **CLIs generated from types (clap derive, AWS CLI, kubectl explain, gh api)** | adopt | the command line derived from a Rust struct or an API model | The CLI as a rendering is everyday practice; argenv already renders help, man and completions from its declaration |
| **CMake find_package / FetchContent** | adopt | find_package checks system libraries; FetchContent downloads and builds sources instead. Never asks the distro | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **Debian control Depends / shlibs / virtual packages** | adopt | Depends with alternatives and virtual Provides; ${shlibs:Depends} computed from binaries. Package names, not capabilities like pkgconfig() | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **Devicetree bindings and dt-schema** | adopt | hardware nodes validated against JSON Schema bindings in YAML; make dt_binding_check and dtbs_check | already required for upstreaming and is the typed base of hardware facts |
| **Dotter** | adopt | Dotfile templating with 'packages' as config groups, not system packages; hooks are plain scripts | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **DuckDB recursive CTEs and DuckPGQ** | adopt | SQL tables; WITH RECURSIVE with USING KEY; SQL/PGQ property graphs via extension | answers 'everything that depends on X' with what we already run |
| **Gentoo virtuals** | adopt | virtual/editor and similar: any of several packages satisfies; capability by hand-kept list | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **GoboLinux Recipes / Dependencies** | adopt | Recipes carry a Dependencies file per program version in /Programs; a separate distro, little release activity | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **Meson dependency() with wraps/WrapDB** | adopt | dependency() checks pkg-config/CMake, then falls back to a subproject wrap built in-tree; distros often disable the fallback | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **Nushell use / overlay** | adopt | use declares Nushell modules only; nothing declares external programs, which fail at call time. No package satisfaction | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **PKGBUILD depends + ALPM hooks** | adopt | Packages declare depends; hooks apply sysusers/tmpfiles declaratively. Arch devblog 2026 prefers hooks over install scriptlets | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **RPM spec Requires/BuildRequires (pkgconfig(), file provides)** | adopt | Declares by capability: pkgconfig(foo), /usr/bin/x, perl(Mod). Fedora guidelines prefer pkgconfig(). Only inside a package | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **Socket activation and kTLS (transport handed to the program)** | adopt | the OS opens and holds the socket; the program receives a descriptor; record crypto in the kernel | Already the OS plug for local binding; it is how the actor decision binds a service |
| **Spack externals (packages.yaml)** | adopt | Declares system-installed packages as externals; spack external find detects them. Detection works only for packages that implement it | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **The Unix command line (argv, env, text streams)** | adopt | a program's start as strings, its output as text, composed by pipes | Composition, automation, a record of what was done, thin remote links, CI, and agents; none of it needs a weak computer - kept, but as a rendering |
| **Unix descriptors: sealed memfd passed by SCM_RIGHTS** | adopt | a handle to a sealed region or a stream, passed as a capability | Every piece of the local half is in the kernel today: seal, pass, map; Android converges on it |
| **ascent, crepe, datafrog** | adopt | Datalog rules as Rust macros or library calls over in-memory relations | small way to run fixed recursive rules over rows read from tad |
| **autoconf PKG_CHECK_MODULES / AC_CHECK_PROG, pkgconf** | adopt | configure checks libraries and programs and stops with a message; nothing installs. Package names are left to the reader | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **cargo metadata** | adopt | packages, targets, features and resolve graph as versioned JSON; typed crate cargo_metadata | versions and crate lists of our own tools become facts instead of copies |
| **cargo-aur** | adopt | Writes a PKGBUILD for a binary release; dependencies are written by hand | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **cargo-deb** | adopt | depends=$auto plus units, sysusers and tmpfiles become a .deb; apt satisfies. Enables and starts units by default | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **cargo-generate-rpm** | adopt | [package.metadata.generate-rpm.requires] and assets become an .rpm; dnf satisfies | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **command -v / which checks in scripts** | adopt | The common idiom: test a program on PATH, then print a hint. Package names written by hand per distro | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **equivs** | adopt | A control file becomes a dummy .deb whose Depends express what a machine or script needs; apt satisfies and tracks it | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **fpm** | adopt | One command turns a dir/gem/pip etc. into deb/rpm/apk/pacman with -d deps; names are per target distro | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **git objects** | adopt | blobs, trees, commits keyed by SHA-1 of header plus content; blob content untyped | already the base; shows what plain git lacks: typed content and structural diff |
| **metadeps** | adopt | The predecessor of system-deps: pkg-config deps declared in Cargo.toml metadata | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **nFPM** | adopt | nfpm.yaml declares depends, files and scripts and produces deb/rpm/apk/archlinux; per-format overrides for names | by its group (satisfied_by: distro-package): The declaration becomes a package of the distro and the distro satisfies it - one owner per fact; already our way (the conveyor's PKGBUILDs, osctrl-arch with units, sysusers and tmpfiles; cargo-deb, cargo-generate-rpm elsewhere) |
| **nix-index / nix-locate** | adopt | Maps a file to the Nixpkgs attribute that ships it; needs a built index | by its group (satisfied_by: reads-only): The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner |
| **osquery** | adopt | system state as SQL tables declared in .table specs (46 Linux, 57 POSIX, 56 cross-platform); extensions add tables over Thrift | its table per owner, filled when asked and read-only, is the adapter pattern the OS description needs; used as the first reader of the owners it has tables for, never as the place questions are joined (research osquery-as-the-read-side-2026-12-07) |
| **pkg-config (crate)** | adopt | build.rs calls pkg-config for a library; a failure prints which .pc file is missing, never which package provides it | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **pkgfile** | adopt | Maps a command or file to the Arch package that holds it; Arch only | by its group (satisfied_by: reads-only): The read side of the join: osquery, pacman -Q/-F, pkgfile, nix-locate answer what is, from its owner |
| **rust-analyzer crates and rustdoc JSON** | adopt | Rust items, types and references (ra_ap_hir); API surface as JSON (rustdoc-types); SCIP export from rust-analyzer | the only sources of typed Rust facts; rhizome already names ra_ap_hir |
| **scriptisto** | adopt | A shebang for any compiled language: the script declares its build command; the compiler and libraries are assumed present, or a Docker build is used | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **system-deps** | adopt | [package.metadata.system-deps] declares pkg-config libraries with versions. Checks at build; can build or fetch, never calls apt/dnf/pacman | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **systemd Varlink interfaces (io.systemd.*)** | adopt | IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261 | ready typed query surface on our Debian and systemd images, usable from Rust as JSON over a socket |
| **systemd analyze, udev database, sysext and confext, repart, mkosi** | adopt | systemd-analyze verify, security and dot; udevadm info --export-db --json; extension-release matching; repart.d partition declarations; mkosi summary --json | verify and the udev JSON export can replace grep-based tests on systemd images |
| **systemd drop-ins: sysusers.d, tmpfiles.d, units with conditions** | adopt | users, groups, files, directories, services and one-shot steps as declared files; a step's condition asks whether it is done | Already how our packages declare state (osctrl-arch); setup steps as units that ask the fact's owner before acting replace setup scripts with no new language |
| **systemd sysusers.d / tmpfiles.d / units** | adopt | Drop-ins declare users, groups, files, modes and services; Condition* checks; installs no packages | by its group (satisfied_by: distro-package), moved from checks-only by the lead: sysusers and tmpfiles make users and files true, shipped inside the program's own package; they install no packages |
| **systemd unit sandboxing and live bind** | adopt | each unit's own view of the one tree: RootImage, BindReadOnlyPaths, TemporaryFileSystem, ProtectSystem; ExtensionImages pins a version per unit; DynamicUser a user; RestrictFileSystems and syscall filters; socket activation holds the socket while the provider behind it changes | it is the owner we already chose for units (decision 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges): the actor's view is fields of the unit it already renders, and systemctl bind changes a running unit's view without a restart - the author's 'change access realtime' for files |
| **tree-sitter, ast-grep, Semgrep** | adopt | syntax trees and structural patterns; no types or name resolution | replaces grep for shell, TOML and other non-Rust files |
| **vcpkg (crate)** | adopt | build.rs finds libraries in a vcpkg tree; cargo-vcpkg (0.1.7, 2022) could build the tree from Cargo.toml metadata | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **which (crate)** | adopt | Finds an executable on PATH from a Rust program; no notion of which package provides it | by its group (satisfied_by: checks-only): A check asked of the fact's owner before acting is the half every reconciler needs (system-deps, pkg-config, pacman -Qo answering 8 of 9 of osctrl's needs); adopt the check, never alone |
| **Nura (formerly postmarketOS): pmaports, deviceinfo, pmbootstrap** | contribute | deviceinfo as shell-sourced key=value with a TOML schema (datatype, enum, interval, mandatory); kconfigcheck.toml; APKBUILD subpackages per init | nearest project to our work; the deviceinfo schema is a small, concrete place to add typed export and our device facts |
| **Trustfall and cargo-semver-checks** | contribute | a schema of vertex types, properties and edges over any source through a four-method Adapter; queries span sources | gives Rust code as typed facts joinable with our tables if tad gets an adapter |

Ask: `tad q candidates --stance adopt`, `--stance contribute`

</details>

<details><summary>The three readings, each in one line, and how they fit</summary>

- **world-code-and-data**: Unison proves code as a typed content-addressed database by owning the language; from Rust: DuckDB recursion, Trustfall, ra_ap_hir, salsa. The dead substrates all asked everyone to move first
- **world-on-linux**: On Linux every system is typed inside and strings at its edge; the join between tools is missing everywhere. Nearest to us: NixOS modular services, varlink, Talos, Nura's deviceinfo schema
- **world-operating-systems**: No OS is one typed queryable whole on an ARM64 phone; 29 systems hold pieces (static description, typed IPC, capability routing, facts as tables); none runs on Qualcomm
- **how-the-pieces-fit**: The world holds every mechanism of one, each inside one system's boundary; the piece nobody has is the typed join between owners - which is also what our own pains are made of

Three readings (106 systems, 202 sources, all read 2026-12-02: research world-operating-systems, world-on-linux, world-code-and-data) and our own retrospective (47 pains) meet in one picture.

The same nine mechanisms recur across operating systems, Linux tooling and code-and-data systems that never coordinated (notions of kind mechanism): identity by content; a schema laid over what already exists; a typed interface that can be introspected; system state as facts you can ask; adapters, not import; views kept true; translation on read; one code path for text and data; provided and required, paired and checked. Each of the author's sentences has a working instance somewhere. "One machine, one program": Hubris, Microkit and Guix declare the whole before it runs; Talos runs a Linux with no shell where state is typed resources. "Cohesive typed data with real relations": Unison for code, Datomic for facts, dt-schema, BTF and YNL inside the very kernel we build. "Programs are just different views": salsa in rust-analyzer, Glamorous Toolkit's view per object, DBSP's maintained views. "It can produce files but does not run on files": NixOS and Guix render unit files from a typed graph; libxo renders text and JSON from one call.

What works today on our ground - mainline Linux on Qualcomm, in Rust - is the half that needs no new kernel: the kernel's own typed data, varlink on systemd images, apk v3's typed database, cargo metadata, DuckDB's recursion under tad, rust-analyzer's graph. What does not exist on our ground: any component or language OS (none on Qualcomm; only Genode reached telephony on any phone, by reusing Linux drivers), and Nix or Guix for our SoCs.

What is missing everywhere is one thing, found independently by all three readings: every system is typed inside its own boundary and meets the next by strings. Nix's builders are bash; systemd's Exec lines are strings; Unison gave up the text-tool world to stay typed; nothing lets one tool refer to another's facts by identity. And that is exactly where our own pains sit: the strongest of the 47 are all at a join between two of our tools, each of which is typed inside. The world's gap and ours are the same gap. So "one" is not chiefly a new kernel, store or language - those exist in pieces and in plenty. It is the join: owners of facts that answer in a declared shape and refer to each other by identity, with programs as questions over their union.

The dead substrates say how not to get there. WinFS, NEPOMUK, OpenDoc, Eve and Subtext each asked every program onto one general substrate before any single user was better off; NEPOMUK's one store for everything duplicated what specific stores did better. Rhizome named the same bar: the first user ahead on day one. This agrees with the refinement our own evidence forced (one owner per fact, not one store) and with what the living systems do (adapters over sources left where they are: Trustfall, osquery, Talos's one controller per resource type).

Genuinely unbuilt in the world, as far as a day's reading shows: a structural fingerprint for Rust definitions (rhizome's core); one identity across code facts, system facts and knowledge rows; schema evolution for checked rows kept as text in git; a service description neutral across inits that distributions share; a typed fact base of one phone's hardware. We hold a beginning of each: rhizome and rust-ide-one, tad and ikb, idealkb's follow-by-pin, osfact's init adapter, the device bases.

Two limits of this picture. 8 of our 47 pains are another nature - limits and lifetimes nobody owns, the nearer instruction winning - and no typed whole cures them (question limits-and-lifetimes-second-nature). And a typed model alone was not enough even for us: osfact's was public and agents still grepped; the join must be nearer to hand than grep.

</details>

<details><summary>The map: capability-os (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **EROS / CapROS / KeyKOS** | object capabilities (repository description only) | none |  | learn |
| **Genode and Sculpt OS** | component tree with parent-routed sessions; system configuration as one tree (XML until 26.11, now HID format) | PinePhone (Allwinner A64): calls, mobile data, browser, camera, Wi-Fi in 2023 image; Sculpt 25.10 PinePhone issue closed 2025-11-21; no Qualcomm seen | AGPLv3 or commercial | learn |
| **Sandstorm** | a grain: one instance of an app per document, in its own sandbox, reaching others only through capabilities |  |  | learn |
| **Spritely Goblins** | distributed objects with local transactions, persistence and upgrade |  |  | learn |
| **seL4 with Microkit / CAmkES** | static system description (XML): protection domains, memory regions, channels, scheduling domains | no Qualcomm and no phone in the lists read | kernel GPLv2; user code any licence | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family capability-os`

</details>

<details><summary>The map: code-database (8 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **rust-analyzer crates and rustdoc JSON** | Rust items, types and references (ra_ap_hir); API surface as JSON (rustdoc-types); SCIP export from rust-analyzer | Rust-embeddable | MIT OR Apache-2.0 | adopt |
| **tree-sitter, ast-grep, Semgrep** | syntax trees and structural patterns; no types or name resolution | tree-sitter and ast-grep-core are Rust crates | MIT (tree-sitter, ast-grep); LGPL-2.1 (Semgrep) | adopt |
| **Trustfall and cargo-semver-checks** | a schema of vertex types, properties and edges over any source through a four-method Adapter; queries span sources | Rust-embeddable; also runs as WASM | Apache-2.0 (rustdoc adapter Apache-2.0 OR MIT) | contribute |
| **Roslyn (.NET compiler platform)** | full-fidelity red-green syntax trees for C# and VB, with the semantic model over them |  |  | learn |
| **SCIP, Glean, Kythe, CodeQL, stack-graphs** | cross-reference indexes (SCIP protobuf, Kythe graph), fact stores with Datalog-like queries (Glean Angle, CodeQL QL), name-resolution graphs | scip and stack-graphs have Rust crates; others are servers or closed engines | SCIP Apache-2.0; Glean BSD; Kythe Apache-2.0; CodeQL queries | learn |
| **Unison** | terms, types, abilities; identity = SHA3-512 of syntax tree with dependency hashes; names as metadata; SQLite codebase; update/upgrade/merge open affected dependents | not Rust-embeddable; own runtime; arm64 Linux not verified | MIT (LICENSE text) | learn |
| **rustc_public (formerly Stable MIR)** | a SemVer-minded API over rustc's MIR, types and layouts for tools |  |  | learn |
| **Universal ASTs: Babelfish UAST, GitHub Semantic, srcML** | one normalised tree across many languages, roles instead of each language's nodes |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family code-database`

</details>

<details><summary>The map: component-model (12 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **systemd Varlink interfaces (io.systemd.*)** | IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261 | any systemd image on arm64; nothing Qualcomm-specific | systemd repository labelled GPL-2.0 on GitHub | adopt |
| **Android VINTF and AIDL HALs** | manifests of provided HALs and matrices of required ones in XML; stable AIDL interfaces frozen by version | every Android phone, including ours as shipped |  | learn |
| **Cap'n Proto** | schema-defined structs and interfaces; interface references are capabilities; promise pipelining | capnp Rust crate | MIT | learn |
| **Fuchsia component framework and FIDL** | component manifests with typed capabilities routed by use/offer/expose along an instance tree; FIDL typed IPC with generated bindings incl. Rust | no Qualcomm and no phone in the hardware page read |  | learn |
| **Protobuf/Buf, TypeSpec, Smithy, JSON Schema, FlatBuffers** | message and API shapes; Buf adds lint and breaking-change checks against git | n/a | Buf Apache-2.0; TypeSpec MIT; Smithy Apache-2.0; FlatBuffers | learn |
| **WASI and the WebAssembly component model** | a component's typed imports and exports in WIT; the host or another component supplies each import |  |  | learn |
| **WebAssembly Component Model, WIT, WASI** | interfaces, worlds, versioned packages, records, variants, resources with own and borrow handles; async streams and futures in 0.3 | wasmtime is a Rust crate; arm64 Linux not verified today | Apache-2.0 WITH LLVM-exception | learn |
| **s6-rc** | longrun, oneshot and bundle definitions compiled into a service database; s6-rc-db queries; s6-rc-update swaps live |  | ISC | learn |
| **Dapr** | a sidecar beside each service offering state, pub-sub and bindings through one API; the backing store is a component chosen by config |  |  | leave |
| **OpenHarmony** | DSoftBus and distributed data management across devices |  |  | leave |
| **dinit and Chimera Linux services** | service files with depends-on, waits-for, before; targets; per-user instances via turnstile |  | dinit Apache-2.0; dinit-chimera BSD-2-Clause | leave |
| **Roc platforms** | not verified on 2026-12-02 |  | UPL-1.0 | unknown |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family component-model`

</details>

<details><summary>The map: dataflow (3 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **DBSP / Feldera and differential dataflow** | SQL tables and views maintained from changes; collections with join, reduce, iterate | Rust crates dbsp and differential-dataflow; embedding dbsp without the service not verified | dbsp MIT OR Apache-2.0; differential-dataflow MIT | learn |
| **salsa** | inputs, tracked functions, tracked and interned structs; memoised queries with red-green reuse and durability | Rust-embeddable; pure Rust | Apache-2.0 OR MIT | learn |
| **Materialize, Skip, Jane Street Incremental, Adapton** | incrementally maintained views (Materialize), reactive services (Skip), self-adjusting computation (Incremental, Adapton) | none Rust-embeddable in practice; Adapton Rust crate is archived | Materialize BSL; Skip MIT; Incremental MIT; Adapton MPL-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family dataflow`

</details>

<details><summary>The map: declared-needs (125 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **AppStream (provides, what-provides)** | <provides><binary>/<library> metadata, queried with appstreamcli what-provides; only components that ship metainfo |  | LGPL-2.1 | adopt |
| **CMake find_package / FetchContent** | find_package checks system libraries; FetchContent downloads and builds sources instead. Never asks the distro |  | BSD-3-Clause | adopt |
| **Debian control Depends / shlibs / virtual packages** | Depends with alternatives and virtual Provides; ${shlibs:Depends} computed from binaries. Package names, not capabilities like pkgconfig() |  |  | adopt |
| **Dotter** | Dotfile templating with 'packages' as config groups, not system packages; hooks are plain scripts |  | Unlicense | adopt |
| **Gentoo virtuals** | virtual/editor and similar: any of several packages satisfies; capability by hand-kept list |  |  | adopt |
| **GoboLinux Recipes / Dependencies** | Recipes carry a Dependencies file per program version in /Programs; a separate distro, little release activity |  |  | adopt |
| **Meson dependency() with wraps/WrapDB** | dependency() checks pkg-config/CMake, then falls back to a subproject wrap built in-tree; distros often disable the fallback |  | Apache-2.0 | adopt |
| **Nushell use / overlay** | use declares Nushell modules only; nothing declares external programs, which fail at call time. No package satisfaction |  | MIT | adopt |
| **PKGBUILD depends + ALPM hooks** | Packages declare depends; hooks apply sysusers/tmpfiles declaratively. Arch devblog 2026 prefers hooks over install scriptlets |  |  | adopt |
| **RPM spec Requires/BuildRequires (pkgconfig(), file provides)** | Declares by capability: pkgconfig(foo), /usr/bin/x, perl(Mod). Fedora guidelines prefer pkgconfig(). Only inside a package |  |  | adopt |
| **Spack externals (packages.yaml)** | Declares system-installed packages as externals; spack external find detects them. Detection works only for packages that implement it |  | Apache-2.0 | adopt |
| **autoconf PKG_CHECK_MODULES / AC_CHECK_PROG, pkgconf** | configure checks libraries and programs and stops with a message; nothing installs. Package names are left to the reader |  |  | adopt |
| **cargo-aur** | Writes a PKGBUILD for a binary release; dependencies are written by hand |  | MIT | adopt |
| **cargo-deb** | depends=$auto plus units, sysusers and tmpfiles become a .deb; apt satisfies. Enables and starts units by default |  | MIT | adopt |
| **cargo-generate-rpm** | [package.metadata.generate-rpm.requires] and assets become an .rpm; dnf satisfies |  | MIT | adopt |
| **command -v / which checks in scripts** | The common idiom: test a program on PATH, then print a hint. Package names written by hand per distro |  |  | adopt |
| **equivs** | A control file becomes a dummy .deb whose Depends express what a machine or script needs; apt satisfies and tracks it |  |  | adopt |
| **fpm** | One command turns a dir/gem/pip etc. into deb/rpm/apk/pacman with -d deps; names are per target distro |  |  | adopt |
| **metadeps** | The predecessor of system-deps: pkg-config deps declared in Cargo.toml metadata |  | MIT/Apache-2.0 | adopt |
| **nFPM** | nfpm.yaml declares depends, files and scripts and produces deb/rpm/apk/archlinux; per-format overrides for names |  | MIT | adopt |
| **nix-index / nix-locate** | Maps a file to the Nixpkgs attribute that ships it; needs a built index |  |  | adopt |
| **pkg-config (crate)** | build.rs calls pkg-config for a library; a failure prints which .pc file is missing, never which package provides it |  | MIT OR Apache-2.0 | adopt |
| **pkgfile** | Maps a command or file to the Arch package that holds it; Arch only |  | MIT | adopt |
| **scriptisto** | A shebang for any compiled language: the script declares its build command; the compiler and libraries are assumed present, or a Docker build is used |  | Apache-2.0 | adopt |
| **system-deps** | [package.metadata.system-deps] declares pkg-config libraries with versions. Checks at build; can build or fetch, never calls apt/dnf/pacman |  | MIT OR Apache-2.0 | adopt |
| **systemd sysusers.d / tmpfiles.d / units** | Drop-ins declare users, groups, files, modes and services; Condition* checks; installs no packages |  | GPL-2.0 | adopt |
| **vcpkg (crate)** | build.rs finds libraries in a vcpkg tree; cargo-vcpkg (0.1.7, 2022) could build the tree from Cargo.toml metadata |  | Apache-2.0 | adopt |
| **which (crate)** | Finds an executable on PATH from a Rust program; no notion of which package provides it |  | MIT | adopt |
| **0install (feeds)** | XML feeds declare requires and versions; it can choose a distro package through <package-implementation>. A small feed ecosystem |  | LGPL-2.1 | learn |
| **Alpine /etc/apk/world** | The world file IS declared state: apk fix/upgrade reconcile to it, removing the rest; packages only |  |  | learn |
| **Ansible** | Playbooks declare packages, users, files and services; the package module does not translate names per distro |  | GPL-3.0 | learn |
| **AppImage (appimagetool)** | Bundles a program with its libraries into one file; no declaration format; still expects host glibc and FUSE |  |  | learn |
| **Apptainer definition files** | %post and Bootstrap declare an image's packages; also runs as the user without root |  |  | learn |
| **Babashka bb.edn** | :deps and :pods declare JVM libraries and pods only; no OS programs |  | EPL-1.0 | learn |
| **Bazel/Buck2 toolchains and modules** | MODULE.bazel and toolchains declare hermetic tools fetched by the build; system_* toolchains in Buck2 fall back to host tools |  | Apache-2.0 | learn |
| **Bcfg2** | Server-side XML bundles of packages, paths and services with client reports; no release since 2014 |  |  | learn |
| **BlueBuild recipes** | recipe.yml declares rpm packages, files, systemd units and flatpaks, compiled to a Containerfile for bootc images |  | Apache-2.0 | learn |
| **CFEngine** | Promises declare packages, users, files and services, converged by agents; terse own language |  |  | learn |
| **Chef Habitat** | plan.sh declares pkg_deps and pkg_build_deps from /hab packages plus service config; its own stack beside the distro |  | Apache-2.0 | learn |
| **Chef Infra / Cinc** | Recipes declare package, user, template and service resources; Chef binaries are commercially licensed, Cinc is the free build |  | Apache-2.0 | learn |
| **Conan** | conanfile declares C/C++ libraries; its system_requirements and package_manager tools can call apt/dnf/pacman/brew |  | MIT | learn |
| **Consfigurator** | Lisp properties for packages, users, files and services, applied by pushing a Lisp image to the host; Debian-centred |  |  | learn |
| **Debian preseed** | debconf answers declare packages (pkgsel), users and late_command for an install; install time only |  |  | learn |
| **Deno npm:/jsr: specifiers** | Imports name packages, fetched on run; --allow-run declares which programs may be called but installs none |  | MIT | learn |
| **Dev Container features (devcontainer.json)** | features declare tools installed by OCI-packaged scripts into a dev container |  | MIT | learn |
| **Distrobox assemble** | INI declares image, additional_packages and hooks; satisfied inside a container; init_hooks run on every start |  | GPL-3.0 | learn |
| **Dockerfile/Containerfile (Docker, Podman)** | RUN apt/dnf lines and USER declare an image's packages and users; imperative steps, not reconciled |  | Apache-2.0 | learn |
| **EasyBuild** | Easyconfigs declare dependencies and toolchains, build software and modulefiles. Sites list OS deps via osdependencies, checked only |  | GPL-2.0 | learn |
| **Flatpak (manifests, runtimes)** | Manifest declares runtime, SDK, modules and finish-args permissions; for desktop apps, not system state |  | LGPL-2.1 | learn |
| **Hermit (Cash App)** | A bin/ of stubs declares per-repo tool versions, fetched on first use. Its own package manifests; no system libraries |  | Apache-2.0 | learn |
| **Home Manager** | Per-user packages, dotfiles and user services as Nix modules; no system users or root services |  | MIT | learn |
| **Homebrew Brewfile (also on Linux)** | Declares formulae, casks and services; bundle install/check/cleanup. On Linux it installs into its own prefix, not the distro's |  | BSD-2-Clause | learn |
| **Image Builder blueprints (osbuild-composer)** | TOML blueprint declares packages, users, groups, services, files and builds an image; RPM distros only |  | Apache-2.0 | learn |
| **JBang (//DEPS)** | //DEPS and //JAVA lines declare Maven artifacts and the JDK, fetched on run; JVM world only |  | MIT | learn |
| **KIWI NG** | config.xml declares packages, users and scripts to build appliance, ISO or container images |  | GPL-3.0 | learn |
| **Kickstart (pykickstart/Anaconda)** | %packages, user, services, %post declare an install; install time only |  | GPL-2.0 | learn |
| **Lmod / Environment Modules** | Modulefiles declare prereq/depends_on on other modules and load them; only from the site's software tree |  |  | learn |
| **Nix shebang (nix-shell -p / nix shell)** | Declares programs and libraries per script; no users, files or services. Not pinned without -I; the new CLI is marked experimental |  | LGPL-2.1 | learn |
| **OpenVox** | The community fork of open-source Puppet: same resource model |  | Apache-2.0 | learn |
| **Organist (Nickel over Nix)** | Typed Nickel declares dev-shell packages and services through Nix; no release since 0.1 |  | MIT | learn |
| **PackageKit** | WhatProvides and InstallProvideFiles across backends; provide values are backend-specific; desktop- and session-oriented |  | GPL-2.0 | learn |
| **Portage @world and sets** | /var/lib/portage/world and /etc/portage/sets declare the machine's packages; emerge --depclean removes the rest |  |  | learn |
| **Propellor** | Typed Haskell properties (Apt.installed, User.accountFor, File.hasContent) and reverts; mostly Debian |  |  | learn |
| **Puppet** | Resources (package, user, file, service) in a catalog with ordering; Perforce moved builds away from open source, hence OpenVox |  | Apache-2.0 | learn |
| **Rex** | Perl Rexfile tasks with pkg, account, file and service resources over SSH |  |  | learn |
| **Rudder** | Web-managed techniques declare packages, users, files and services on a CFEngine-based agent; compliance reporting |  | GPL-3.0 | learn |
| **Salt** | States declare pkg, user, file and service with requisites; names per distro via grains/map.jinja |  | Apache-2.0 | learn |
| **Snapcraft (snapcraft.yaml)** | Declares build-packages and stage-packages (from apt), plugs and daemons; tied to snapd and the Snap Store |  | GPL-3.0 | learn |
| **Spack environments (spack.yaml)** | spack.yaml declares specs (versions, variants, compilers), concretized and locked; builds into its own store |  | Apache-2.0 | learn |
| **Toolbx** | No declaration file of its own; the image (a Containerfile) carries the packages |  | Apache-2.0 | learn |
| **Ubuntu autoinstall (subiquity)** | autoinstall YAML declares packages, snaps, users and embeds cloud-init user-data; install time only |  |  | learn |
| **XBPS (Void)** | Packages declare shlib-requires/provides and the solver uses them; no declarative machine list beyond manual-mode packages |  |  | learn |
| **aconfmgr** | Bash config declares Arch packages and changed files, and can save the live system into config; Arch only |  |  | learn |
| **alpm.rs** | Bindings to libalpm: install and query pacman packages from Rust; no declaration format |  | GPL-3.0 | learn |
| **apt-get satisfy** | Takes raw dependency strings with versions and alternatives and installs; package names, no capability vocabulary |  |  | learn |
| **aqua** | aqua.yaml declares CLI tools by version from its registry of prebuilt binaries; no libraries or system state |  |  | learn |
| **archinstall --config** | JSON config declares disks, packages, users and services for one install; nothing after install |  | GPL-3.0 | learn |
| **asdf (.tool-versions)** | .tool-versions declares runtime versions installed by plugins. Plugins often need distro build deps they do not install |  | MIT | learn |
| **blendOS system.yaml** | system.yaml declares Arch packages, services and containers built into an immutable image (v4, 2024) |  | GPL-3.0 | learn |
| **cargo script (-Zscript, frontmatter)** | Frontmatter declares crates only, never system packages. Still nightly |  |  | learn |
| **cargo-binstall** | Installs prebuilt Rust binaries from release metadata; Rust programs only |  | GPL-3.0 | learn |
| **cargo-dist (dist)** | [dist.dependencies.apt/homebrew/chocolatey] are installed on CI build machines; at run time only the Homebrew installer carries them |  | Apache-2.0 | learn |
| **cdist** | Shell 'types' (__package, __user, __file) pushed over SSH; status of the primary repo not known yet |  |  | learn |
| **cfgd** | GitOps-style declarative machine configuration (packages, files) by description; 8 stars, scope not read in depth |  | MIT OR Apache-2.0 | learn |
| **chezmoi (run_onchange scripts, .chezmoidata)** | Dotfiles, plus package lists in data run through scripts the user writes; packages are not first-class |  | MIT | learn |
| **cloud-init** | #cloud-config declares packages, users, write_files and runcmd; mainly at first boot, no ongoing convergence |  |  | learn |
| **conda (environment.yml)** | Declares programs and libraries per environment from conda channels. Kept beside the distro; no system state |  |  | learn |
| **dcli** | NixOS-inspired declarative package management for Arch (per its description); details not read |  |  | learn |
| **decman** | Python source declares Arch packages (incl. AUR), files and systemd units; Arch only |  | GPL-3.0 | learn |
| **devbox** | devbox.json declares Nixpkgs packages and init hooks per project; no system users or services |  | Apache-2.0 | learn |
| **devenv** | devenv.nix declares packages, languages and processes/services per project; services run in a user process manager, not systemd |  | Apache-2.0 | learn |
| **dnf builddep** | Installs BuildRequires from a spec or SRPM, including pkgconfig() capabilities |  |  | learn |
| **dnf5 install by provides** | dnf install 'pkgconfig(foo)' or /usr/bin/x resolves capabilities to packages; Fedora-family only |  |  | learn |
| **dpkg --set-selections / debconf-set-selections** | A selection list is the machine's declared package set, applied with apt-get dselect-upgrade. No files, users or services |  |  | learn |
| **envhub** | Dotfiles plus packages (via Nix/devbox/Homebrew) from one config |  | MIT | learn |
| **flox** | manifest.toml [install] and [services] from Nixpkgs per project; needs a Nix beside the distro |  | GPL-2.0 | learn |
| **garn** | TypeScript declares Nix dev shells and checks; little activity since |  | Apache-2.0 | learn |
| **guix shell (shebang, manifest.scm)** | Declares packages per script or manifest, pinned with time-machine. Limits: the kernel's 127-byte shebang; the first time-machine run is slow |  |  | learn |
| **makepkg -s** | Installs the PKGBUILD's depends/makedepends through pacman before building; repo packages only, not AUR |  |  | learn |
| **mgmt** | Reactive graph in its typed mcl language: pkg (via PackageKit), file, svc, user, converged continuously; small community |  | GPL-3.0 | learn |
| **mise** | mise.toml [tools] declares tool versions (asdf, aqua and ubi backends) plus env and tasks. Tools only; no system libraries or services |  | MIT | learn |
| **mk-build-deps (devscripts)** | Turns Build-Depends into a metapackage and installs it with apt; build deps only |  |  | learn |
| **mkosi** | mkosi.conf declares distro, packages, files and scripts and builds images or sysexts from distro packages |  |  | learn |
| **nix-darwin** | NixOS-style modules for macOS: packages, launchd services, defaults, Homebrew casks |  | MIT | learn |
| **pacdef** | Multi-backend package groups; README: archived, switch to metapac |  | GPL-3.0 | learn |
| **pacmanfile** | A Brewfile-like package list for pacman, syncing and removing the rest |  |  | learn |
| **pixi** | pixi.toml declares conda-forge programs and libraries, locked per project. [system-requirements] only constrains the solver and is deprecated |  | BSD-3-Clause | learn |
| **pkgsrc** | Packages into its own prefix on many OSes; DEPENDS and buildlink declare libraries. A second package tree beside the host's |  |  | learn |
| **pkgx** | Shebang +pkg declares programs from pkgx's own collection, not the distro's; its docs call a pkgx shebang somewhat limiting |  | Apache-2.0 | learn |
| **proto (moonrepo)** | .prototools declares toolchain versions. Plugins can declare system deps through system_env, which proto installs while building tools |  | MIT | learn |
| **pyinfra** | Python operations (apt.packages, server.user, files.put, systemd.service) over SSH; names per distro module |  | MIT | learn |
| **rattler (Rust crates)** | A library that solves and installs conda environments from Rust: the one crate that satisfies non-Rust programs from a program. conda-forge only |  | BSD-3-Clause | learn |
| **rebos** | NixOS-like repeatability for any distro: package lists per manager plus hooks; names per manager |  | GPL-3.0-or-later | learn |
| **rpm-ostree (and ostree)** | Treefiles declare an image's packages; layering adds packages to the host; each change needs a reboot or apply-live |  |  | learn |
| **rules_nixpkgs** | Bazel rules declare Nixpkgs packages and toolchains; needs Nix on the build host |  | Apache-2.0 | learn |
| **rust-apt** | Bindings to libapt-pkg: a Rust program can resolve and install Debian packages; no declaration format |  | GPL-3.0-or-later | learn |
| **rust-script** | Declares crates in the script; a system declaration in its manifest is accepted and ignored (our measures.md) |  | Apache-2.0 | learn |
| **rustup rust-toolchain.toml** | Declares the toolchain channel, components and targets per repo; Rust toolchain only, not linkers or system libraries |  | Apache-2.0 | learn |
| **sixos** | A Nix-built OS without systemd, using s6 and 'infuse'; small user base (38C3 talk) |  |  | learn |
| **soar (pkgforge)** | Distro-independent installs of static binaries and AppImages; programs only, no libraries or system state |  | MIT | learn |
| **swift-sh** | import X // @user/repo comments declare SwiftPM deps for a script; Swift packages only |  | Unlicense | learn |
| **system_env (moonrepo crate)** | SystemDependency names packages per manager (apt, dnf, pacman, apk, brew, pkg, choco, scoop), with os/arch/exe_name. Names still written by hand |  | MIT | learn |
| **systemd-sysext / confext** | Overlay images onto /usr, /opt or /etc carry programs or config; images must match the host's os-release |  |  | learn |
| **uv run with PEP 723 inline metadata** | # /// script block declares Python version and PyPI deps; uv fetches both. Native libraries come only as wheels |  | Apache-2.0 | learn |
| **vcpkg manifest (vcpkg.json)** | vcpkg.json declares C/C++ libraries and features, built from its ports; some ports still need system tools that the ports print but do not install |  | MIT | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family declared-needs`

</details>

<details><summary>The map: decompiler (1 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Decompilers and lifters: Ghidra (P-code), RetDec, rev.ng, remill/McSema** | machine code lifted into one IR (P-code, LLVM IR) and printed as C |  |  | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family decompiler`

</details>

<details><summary>The map: fact-database (26 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Devicetree bindings and dt-schema** | hardware nodes validated against JSON Schema bindings in YAML; make dt_binding_check and dtbs_check | applies directly to mainline Qualcomm work | BSD-2-Clause | adopt |
| **DuckDB recursive CTEs and DuckPGQ** | SQL tables; WITH RECURSIVE with USING KEY; SQL/PGQ property graphs via extension | embeddable from Rust (duckdb crate); already under tad | MIT | adopt |
| **ascent, crepe, datafrog** | Datalog rules as Rust macros or library calls over in-memory relations | Rust-embeddable; pure Rust | ascent MIT; crepe MIT OR Apache-2.0; datafrog Apache-2.0/MIT | adopt |
| **cargo metadata** | packages, targets, features and resolve graph as versioned JSON; typed crate cargo_metadata | n/a |  | adopt |
| **osquery** | system state as SQL tables declared in .table specs (46 Linux, 57 POSIX, 56 cross-platform); extensions add tables over Thrift | AArch64 CI exists; no phone-specific tables found | Apache-2.0 OR GPL-2.0-only | adopt |
| **systemd analyze, udev database, sysext and confext, repart, mkosi** | systemd-analyze verify, security and dot; udevadm info --export-db --json; extension-release matching; repart.d partition declarations; mkosi summary --json | arm64 generic | systemd repository labelled GPL-2.0 on GitHub; mkosi null | adopt |
| **BTF and drgn** | kernel types as data in 22 BTF kinds; drgn exposes types and variables of a running kernel to Python | needs BTF enabled in our kernel configs; arm64 support of drgn null | drgn LGPL-2.1-or-later; libbpf null | learn |
| **Barrelfish System Knowledge Base** | hardware and system facts in ECLiPSe Prolog with constraints; PCI, resource and interrupt configuration as queries; Sockeye decoding nets compiled to facts | none | MIT | learn |
| **DBOS** | research claim: all OS state as relational tables, services as queries; today: durable workflow library | none | MIT (library) | learn |
| **DDlog, Souffle, egglog, Mangle** | Datalog dialects: incremental (DDlog), compiled to C++ (Souffle), with equality saturation (egglog), with aggregation (Mangle) | egglog is Rust; others not | MIT (DDlog, egglog), UPL-1.0 (Souffle), Apache-2.0 (Mangle) | learn |
| **Datalog in Rust: ascent, datafrog, crepe, differential-dataflow** | relations and recursive rules over facts, as Rust crates; differential-dataflow incrementally |  |  | learn |
| **Datomic, Datalevin, DataScript, Datahike** | datoms (entity, attribute, value, transaction, op), schema as attributes, immutable db values, Datalog | JVM/Clojure; not Rust-embeddable | Datomic binaries Apache-2.0 (source closed); Datalevin EPL-2 | learn |
| **Dolt, Noms and Prolly trees** | SQL tables, indexes and schemas in content-addressed Prolly trees; branch, merge, diff of rows | Go server with MySQL wire; not Rust-embeddable | Apache-2.0 | learn |
| **DuckPGQ** | SQL/PGQ property graphs declared over existing tables: vertex and edge tables, path patterns |  | MIT | learn |
| **GNU recutils** | text records with declared types, keys, constraints and foreign keys | C tools; n/a |  | learn |
| **SPDX 3, CycloneDX, Software Heritage graph, Repology** | SPDX elements and typed relationships in profiles; SWH compressed Merkle DAG; Repology per-repository package versions and status | n/a | swh-graph GPL-3.0; Repology code GPLv3+; SPDX and CycloneDX  | learn |
| **Steampipe** | APIs as Postgres foreign tables, one plugin per API |  | AGPL-3.0 | learn |
| **TypeDB 3** | entities, relations with roles, attributes; inheritance and interfaces; TypeQL functions | Rust codebase; server with drivers; in-process use not verified | MPL-2.0 | learn |
| **Ubuntu Core / snapd assertions** | signed documents with typed headers, primary key and revision; snap known <type> queries |  | GPL-3.0 | learn |
| **YAML netlink specs (YNL)** | netlink families, attribute sets and operations in YAML with JSON Schema; generates uAPI headers, policies and docs | applies to any mainline kernel | specs GPL-2.0 with syscall note or BSD-3-Clause | learn |
| **Zephyr devicetree to generated macros** | dts plus binding YAML through edtlib to devicetree_generated.h at build time | none | Apache-2.0 | learn |
| **CozoDB** | stored relations with recursive Datalog, graph algorithms, time travel | Rust-embeddable; README says it runs embedded on phones | MPL-2.0 | leave |
| **IndraDB** | property graph of vertices and edges with UUIDs; traversal, no rules |  | MPL-2.0 | leave |
| **Oxigraph** | RDF triples, SPARQL 1.1 | Rust library on RocksDB | MIT OR Apache-2.0 | leave |
| **TerminusDB** | schema-checked JSON-LD documents in a graph with commits, diff/patch, WOQL datalog | Prolog and Rust server; not embeddable | Apache-2.0 | leave |
| **XTDB v2** | SQL rows with system time and valid time, dynamic tables, Arrow storage | JVM server; not Rust-embeddable | MPL-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family fact-database`

</details>

<details><summary>The map: idea-model (9 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Argument models: IBIS, Toulmin, AIF, Argdown, Kialo** | issues, positions, claims, data, warrants, rebuttals; in AIF every relation is a node of its own (inference, conflict, preference) |  |  | learn |
| **Design rationale: QOC, DRL, ADRs (Nygard, MADR)** | questions, options, criteria, assessments; context, options, decision, consequences |  |  | learn |
| **Explorable explanations and the ladder of abstraction (Bret Victor)** | a running model with its parameters, shown at several levels of abstraction |  |  | learn |
| **Goal models: KAOS, i*, GRL, GSN** | goals refined AND/OR, obstacles, agents, operations; GSN: goal, strategy, solution (evidence), context, assumption |  |  | learn |
| **Hold That Thought** | the body, what code interprets, what a model interprets, and the bindings between them |  | a text, none given | learn |
| **Lean blueprints: leanblueprint, Verso Blueprint, LeanArchitect** | definitions, lemmas and theorems with uses edges (statement apart from proof), each realised by a named Lean declaration; done or not read from the code |  |  | learn |
| **Meaning as a graph: concept maps, conceptual graphs, OWL/BFO, AMR, FrameNet, RST** | concepts and propositions; classes and properties; a sentence's meaning as a graph of roles; relations between spans of text |  |  | learn |
| **Requirements traceability: OSLC RM, ReqIF, SysML v2, Sphinx-Needs, StrictDoc** | requirements with typed links - implementedBy, satisfiedBy, validatedBy; markers in code comments |  |  | learn |
| **Literate programming: WEB, org-babel; Isabelle's document model** | prose and code chunks woven into a document and tangled into a program; a prover-checked document |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family idea-model`

</details>

<details><summary>The map: image-system (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Fedora Silverblue (and Atomic desktops)** | the OS as one image (ostree), apps outside it in Flatpak and Toolbox containers |  |  | learn |
| **Lisp machines (Genera) and Mezzano** | OS written in Common Lisp (Mezzano); Genera not read | none | MIT (Mezzano) | learn |
| **Pharo / Squeak images** | everything is an object, reflective |  | MIT (Pharo) | learn |
| **systemd portable services** | an image carrying a service and its own /usr, attached to the host's systemd with a profile (default, strict, trusted) |  |  | learn |
| **Vanilla OS** | an A/B image (ABRoot) and packages of any distro in containers (apx over distrobox) |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family image-system`

</details>

<details><summary>The map: interaction-surface (13 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **CLIs generated from types (clap derive, AWS CLI, kubectl explain, gh api)** | the command line derived from a Rust struct or an API model |  |  | adopt |
| **The Unix command line (argv, env, text streams)** | a program's start as strings, its output as text, composed by pipes |  |  | adopt |
| **Android intents and content providers** | actions with a URI and extras between apps; providers as URI plus rows |  |  | learn |
| **Apple App Intents** | intents and entities as Swift types, metadata extracted at build time |  |  | learn |
| **Continuous UI** | cards and links that say what they mean; places from one layout function; detail from the size drawn |  | MIT | learn |
| **Jupyter kernels and notebooks** | a kernel messaging protocol and a stateful document |  |  | learn |
| **LSP, DAP and MCP** | a tool's surface as a JSON-RPC protocol for editors and agents, declared by a specification or JSON Schema per tool |  |  | learn |
| **PowerShell** | cmdlets as .NET types; objects in the pipeline; help and parameters read from metadata |  |  | learn |
| **Spaceship** | typed controls (scale or choice, position, strength) over a running text |  | MIT | learn |
| **git porcelain and plumbing** | two outputs per command: for people (may change) and for scripts (--porcelain, -z, stable) |  |  | learn |
| **AppleScript scripting dictionaries and Apple Events** | an app's object model declared in an sdef XML dictionary, driven by Apple Events |  |  | leave |
| **Windows COM and OLE automation** | interfaces described by type libraries, driven by any automation client |  |  | leave |
| **jc and libxo** | structure recovered from text after the fact (jc, ~200 parsers) or emitted by the tool on request (libxo) |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family interaction-surface`

</details>

<details><summary>The map: ipc-and-transport (20 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Socket activation and kTLS (transport handed to the program)** | the OS opens and holds the socket; the program receives a descriptor; record crypto in the kernel |  |  | adopt |
| **Unix descriptors: sealed memfd passed by SCM_RIGHTS** | a handle to a sealed region or a stream, passed as a capability |  |  | adopt |
| **Amoeba** | location-transparent RPC, objects named by sparse capabilities |  |  | learn |
| **Android Binder, AIDL and Fast Message Queue** | typed calls with object references; a shared ring handed over by its descriptor |  |  | learn |
| **Apache Arrow IPC, Flight and Dissociated IPC** | schema plus columnar buffers readable in place; Flight over gRPC |  |  | learn |
| **Chromium Mojo and ipcz** | message pipes, shared buffers, handles, mojom IDL |  |  | learn |
| **D-Bus (dbus-broker)** | messages on named objects through a broker, descriptors passed |  |  | learn |
| **DDS and ROS 2** | typed samples by IDL, QoS; the middleware layer switches transport |  |  | learn |
| **Eclipse Zenoh** | put, get, subscribe on key expressions; shared memory for large payloads on one host |  |  | learn |
| **Erlang / BEAM distribution** | terms copied between processes, pids location-transparent |  |  | learn |
| **Flow-IPC** | Cap'n Proto structures in shared memory, end-to-end zero-copy |  |  | learn |
| **MMCaps** | a page granted by an MMU-checked capability, remapped on send |  |  | learn |
| **Mach ports and the netmsgserver** | messages, out-of-line memory as copy-on-write, port rights |  |  | learn |
| **Multics single-level store** | segments as the one unit of stored information, named the same in every process |  |  | learn |
| **OpenAPI and AsyncAPI** | contracts for HTTP calls (OpenAPI) and for messages and channels (AsyncAPI), with protocol bindings |  |  | learn |
| **QNX Neutrino and Qnet** | synchronous send-receive-reply messages, remote nodes under /net |  |  | learn |
| **gRPC and protobuf** | serialized messages over HTTP/2 by .proto |  |  | learn |
| **iceoryx2** | loaned samples in shared memory; services named by a string and typed by a Rust payload |  |  | learn |
| **RDMA and CXL shared memory** | remote memory regions read without the CPU (RDMA); pooled memory by load and store (CXL) |  |  | leave |
| **Service meshes (Envoy, Linkerd, Istio ambient)** | retries, TLS and routing in a proxy beside or under the program |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family ipc-and-transport`

</details>

<details><summary>The map: language-os (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **RedLeaf** | language-based isolation domains without hardware address spaces; dynamic load and clean termination | none seen |  | learn |
| **Singularity and Midori** | software-isolated processes, contract-based channels, manifest-based programs; Midori: strongly typed async interfaces with generated stubs | none | proprietary (Midori) | learn |
| **Theseus OS** | cells (one Rust crate per object file) with per-section dependency metadata derived from ELF relocations; goal of runtime replacement of any component | none seen | MIT | learn |
| **Tock** | Rust type system isolates kernel drivers; MPU isolates applications | microcontroller class only | Apache-2.0 or MIT | learn |
| **Oberon / A2** | not verified on 2026-12-02 |  |  | unknown |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family language-os`

</details>

<details><summary>The map: language-workbench (1 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Language workbenches: Spoofax, Xtext, Rascal** | a grammar gives a parser, an AST and a pretty-printer; several notations per language |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family language-workbench`

</details>

<details><summary>The map: lisp (113 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Cakelisp** | C++ semantics in s-expressions with compile-time code generation, no runtime; state not read today |  |  | learn |
| **Canonical S-expressions (csexp)** | length-prefixed binary-safe s-expressions; one canonical byte form |  |  | learn |
| **Carp** | a statically typed Lisp: inferred types, ownership of values tracked by the compiler, macros over s-expressions |  | Apache-2.0 | learn |
| **Clojure, EDN, Babashka, jank** | persistent immutable maps, vectors and sets as literal syntax; EDN as a data notation; the home of Datomic's model |  |  | learn |
| **Dale** | Lisp-flavoured C: manual memory, macros, no GC |  | BSD-3-Clause | learn |
| **Extempore (xtlang)** | live coding: GC-free typed xtlang plus a Scheme, hot-swapped at runtime |  |  | learn |
| **GOAL / OpenGOAL** | Naughty Dog's game Lisp revived as a compiler to run the original game code |  | ISC | learn |
| **ISLE (Cranelift)** | typed s-expression term-rewriting DSL compiled into Rust; a Lisp syntax inside a Rust compiler |  |  | learn |
| **Metacarp** | Carp's compiler written in Carp, its phases separate libraries; the compiler's model asked as data: inferred types (--annotate) and the move/borrow/delete plan (--ownership) as JSON |  | MIT | learn |
| **SBCL with Coalton** | Common Lisp; Coalton adds Hindley-Milner types and type classes inside it |  | MIT (Coalton) | learn |
| **Scopes** | retargetable Lisp-like language with borrow checking, compiles for CPU and GPU (SPIR-V); state not read today |  |  | learn |
| **Steel** | a Scheme embedded in a Rust program: Rust functions and types registered into it, s-expressions as data, a REPL over the host's live values |  | Apache-2.0 or MIT | learn |
| **lexpr / serde-lexpr** | Lisp data values and serde mapping in Rust; ~73k recent downloads |  | MIT OR Apache-2.0 | learn |
| **rlisp (Rust but Lisp)** | s-expressions to Rust: Rust ownership plus Lisp macros; README: weekend project |  |  | learn |
| **ABCL (Armed Bear Common Lisp)** | full CL on the JVM with Java interop |  |  | leave |
| **ACL2** | applicative CL subset that is also a theorem prover; programs and proofs together |  |  | leave |
| **Allegro CL** | commercial CL from Franz; ARM on Mac and Linux |  |  | leave |
| **Arc (and Anarki)** | Paul Graham's terse Lisp; Anarki is the community fork |  |  | leave |
| **AutoLISP** | CAD automation Lisp since 1986 |  |  | leave |
| **Babashka** | fast-starting Clojure for shell scripts |  | EPL-1.0 | leave |
| **Basilisp** | Clojure-compatible(-ish) on Python with Python interop |  | EPL-1.0 | leave |
| **Bigloo** | optimising Scheme compiler with optional type annotations |  |  | leave |
| **BiwaScheme** | Scheme interpreter in JS |  | MIT | leave |
| **CHICKEN Scheme** | Cheney-on-the-MTA compile to C; large egg library; 6.x is R7RS |  |  | leave |
| **Cadence SKILL** | proprietary Lisp extension language of chip-design tools |  |  | leave |
| **Cherry** | ClojureScript to ES6 modules without Closure; says experimental |  |  | leave |
| **Chez Scheme** | R6RS, among the fastest Schemes; nanopass compiler |  | Apache-2.0 | leave |
| **Chibi-Scheme** | small R7RS reference-quality implementation for embedding in C |  |  | leave |
| **Clasp** | CL on LLVM that links C++ libraries directly |  |  | leave |
| **Clojerl** | unofficial Clojure on the Erlang VM |  | EPL-1.0 | leave |
| **Clojure** | persistent immutable data, REPL-driven; strong Java interop |  |  | leave |
| **ClojureCLR** | official Clojure port to .NET |  |  | leave |
| **ClojureDart** | Clojure for Flutter apps |  |  | leave |
| **ClojureScript** | Clojure compiled to JS |  | EPL-1.0 | leave |
| **Clozure CL** | fast compiler, good macOS/ObjC bridge; ACL2 often built on it |  | Apache-2.0 | leave |
| **Coalton** | Hindley-Milner with type classes, embedded in CL; mixes with untyped CL |  | MIT | leave |
| **Cyclone** | R7RS to C with Cheney-on-the-MTA and concurrent GC for native threads |  | MIT | leave |
| **ECL (Embeddable Common Lisp)** | CL as a C library; compiles to C; runs on Android/iOS/WASM |  |  | leave |
| **EDN (Extensible Data Notation)** | Clojure's data syntax with tagged literals; spec frozen, readers in many languages |  |  | leave |
| **Emacs Lisp** | the Lisp most people meet; bytecode plus native compilation; dynamic and lexical binding |  | GPL-3.0 | leave |
| **Fennel** | compiles to plain Lua with no runtime |  | MIT | leave |
| **Ferret** | Clojure subset for microcontrollers and real-time control |  | BSD-2-Clause | leave |
| **Foment** | R7RS implementation; full Unicode and threads |  | MIT | leave |
| **GCL (GNU Common Lisp)** | compiles through C; old Kyoto CL lineage |  |  | leave |
| **GNU CLISP** | bytecode CL; commits continue but no release in 16 years |  |  | leave |
| **GNU Guile** | Scheme: s-expressions, hygienic macros, GOOPS, delimited continuations; the language of Guix |  | LGPL-3.0-or-later | leave |
| **GNU Guix** | package manager and OS configured as Scheme data and code |  |  | leave |
| **Gambit Scheme** | portable compiler to C; strong threads and FFI |  |  | leave |
| **GameLisp** | Lisp for scripting Rust games, GC tuned for frame budgets |  | Apache-2.0 | leave |
| **Gauche** | R7RS scripting engine, fast start; no release since 2024-04 but daily commits |  |  | leave |
| **Gerbil Scheme** | Racket-style modules and macros on Gambit, aimed at systems programming |  | LGPL-2.1 | leave |
| **Glojure** | Clojure interpreter hosted on Go with Go interop |  | EPL-1.0 | leave |
| **Guile Hoot** | Scheme to Wasm GC compiler with its own Wasm toolchain in Scheme |  |  | leave |
| **Hackett** | Haskell-like typed Lisp with macros that see types; says WIP |  | ISC | leave |
| **Hy** | Lisp that compiles to Python AST |  |  | leave |
| **JSCL** | CL-to-JS compiler bootstrapped from CL; partial CL |  | GPL-3.0 | leave |
| **Janet** | a small Lisp with tables, arrays and PEG grammars; code as data |  | MIT | leave |
| **Joker** | small Clojure interpreter, also a linter and formatter |  | EPL-1.0 | leave |
| **Kawa** | Scheme compiled to JVM bytecode with optional type declarations |  |  | leave |
| **Ketos** | scripting and extension Lisp for Rust programs |  | Apache-2.0 | leave |
| **LFE (Lisp Flavoured Erlang)** | Lisp-2 on the Erlang VM with OTP |  | Apache-2.0 | leave |
| **LIPS** | Scheme in the browser and Node with JS interop |  |  | leave |
| **Larceny** | R7RS/R6RS research compiler; GC research lineage |  |  | leave |
| **LispBM** | concurrent Lisp for microcontrollers with message passing |  | GPL-3.0 | leave |
| **LispWorks** | commercial CL with CAPI GUI; 8.1 adds GTK+3 and Wayland |  |  | leave |
| **Loko Scheme** | R6RS/R7RS compiled to machine code; can boot without an OS |  |  | leave |
| **Lone** | Lisp interpreter making Linux system calls directly, no libc; public since 2023-02, no release |  | AGPL-3.0 | leave |
| **Lux** | statically typed functional Lisp with type-level macros |  | Apache-2.0 | leave |
| **MIT/GNU Scheme** | the SICP Scheme; Edwin editor |  |  | leave |
| **Medley Interlisp** | Xerox Interlisp-D environment revived; image-based residential system |  | MIT | leave |
| **Mezzano** | whole OS in CL: one address space, live objects, no Unix underneath |  | MIT | leave |
| **Open Dylan** | Lisp semantics with infix syntax; multiple dispatch, optional types |  |  | leave |
| **Owl Lisp** | purely functional Scheme: no mutation |  |  | leave |
| **Phel** | Clojure-inspired Lisp compiling to PHP |  | MIT | leave |
| **PicoLisp** | tiny interpreter with built-in database and Prolog (Pilog) |  |  | leave |
| **Pixie** | small Clojure-like Lisp with a tracing JIT |  | GPL-3.0 | leave |
| **Racket** | Scheme family, language-oriented: languages as libraries; Typed Racket optional |  |  | leave |
| **Rhombus** | Racket's macro power with infix, shrubbery-notation syntax |  |  | leave |
| **Ribbit** | R4RS in a few KB; the VM is rewritten per target |  | BSD-3-Clause | leave |
| **SBCL (Steel Bank Common Lisp)** | the default CL; monthly releases; type inference from declarations |  |  | leave |
| **SCI (Small Clojure Interpreter)** | configurable Clojure interpreter for DSLs and sandboxed eval |  | EPL-1.0 | leave |
| **SICL** | fresh modular CL; its parts (Eclector, Cleavir, Trucler) reused by Clasp and others |  |  | leave |
| **STklos** | R7RS with CLOS-like object system; many SRFIs |  | GPL-2.0 | leave |
| **Sagittarius Scheme** | R6RS/R7RS with large crypto and network library |  |  | leave |
| **Scheme 48** | VM written in Pre-Scheme; base of scsh |  |  | leave |
| **Schism** | self-hosting Scheme to Wasm compiler (Google); superseded in spirit by Hoot |  | Apache-2.0 | leave |
| **Shen** | optional sequent-calculus type system and Prolog built in; shen-cl repo calls itself unmaintained |  | BSD-3-Clause | leave |
| **Small Lisps in Rust: tulisp, scheme-rs, Ketos, rust_lisp, glisp** | Lisp interpreters as Rust crates |  |  | leave |
| **Squint** | light ClojureScript dialect using native JS data structures |  | EPL-1.0 | leave |
| **Stalin** | aggressive whole-program optimising R4RS compiler; showed how fast Scheme can be |  |  | leave |
| **Symbolics Genera** | the Lisp machine OS: every object live and inspectable; commercial, closed |  |  | leave |
| **TinyScheme** | tiny embeddable R5RS interpreter; lives on in forks |  |  | leave |
| **Typed Clojure** | optional type system checked over ordinary Clojure |  | EPL-1.0 | leave |
| **Typed Racket** | sound gradual typing with occurrence typing; contracts at typed/untyped edges |  |  | leave |
| **Unsyntax** | portable R7RS expander with syntax-case (Marc Nieper-Wisskirchen) |  |  | leave |
| **Urn** | Lisp to Lua with optimiser |  | BSD-3-Clause | leave |
| **Wisp** | little Clojure-like Lisp compiled to JS |  |  | leave |
| **Ypsilon** | R6RS/R7RS; README names LLVM-based features |  | BSD-2-Clause | leave |
| **Zuo** | tiny Racket for build scripts; replaces make logic |  |  | leave |
| **femtolisp** | small fast Scheme-like Lisp; lives on inside Julia |  | BSD-3-Clause | leave |
| **glisp** | Lisp in Go; zygomys is its continued fork |  | BSD-2-Clause | leave |
| **jank** | Clojure dialect with C++ interop and JIT; alpha; startup regression named on its blog 2026-03 |  | MPL-2.0 | leave |
| **let-go** | almost-Clojure in Go, boots in ~7 ms (HN 2026-05) |  | MIT | leave |
| **newLISP** | scripting Lisp with ORO memory (one reference only), no GC; state not read today |  |  | leave |
| **rust_lisp** | small Rust-embeddable Lisp; no crate release since 2022 |  | MIT | leave |
| **s7** | embeddable Scheme in one C file, first-class environments |  |  | leave |
| **scheme-rs** | embedded Scheme for async Rust; tiny use (hundreds of downloads) |  | MPL-2.0 | leave |
| **schemesh** | interactive Unix shell and Scheme REPL fused; shell syntax and Lisp mix |  | GPL-2.0 | leave |
| **scsh (Scheme Shell)** | Unix process and pipe notation embedded in Scheme; the classic Lisp shell |  |  | leave |
| **tulisp** | Emacs-Lisp-like embeddable interpreter for Rust; few downloads |  | GPL-3.0 | leave |
| **uLisp** | Lisp REPL on microcontrollers with a few KB RAM |  | MIT | leave |
| **zygomys** | scripting that composes Go struct trees, then calls compiled Go |  | BSD-2-Clause | leave |
| **Pre-Scheme restoration** | a statically typed Scheme subset compiled to C, without a runtime GC |  |  | unknown |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family lisp`

</details>

<details><summary>The map: live-environment (6 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Dynamicland / Realtalk** | objects make statements and wishes; rules of the form when-you-see-this-say-that | n/a |  | learn |
| **Erlang/OTP** | the actor model itself: processes with mailboxes, supervisors that restart them, two versions of a module loaded at once |  |  | learn |
| **Eve, Subtext and Baseline** | relational live programming (Eve); unified language, database and UI (Subtext); operation-based data and schema versioning (Baseline) | n/a | Eve Apache-2.0 | learn |
| **Glamorous Toolkit** | objects with contextual views and tools per object | Pharo image with Rust parts; not embeddable | MIT | learn |
| **Darklang** | language, editor and backend as one hosted system | n/a | Apache-2.0 | leave |
| **Decker, Boxer Sunrise, Enso** | cards and scripts (Decker), boxes (Boxer), visual data workflows (Enso Analytics) | n/a | Decker MIT; Boxer Sunrise BSD-3-Clause; Enso Apache-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family live-environment`

</details>

<details><summary>The map: local-first (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Automerge, Loro, Yrs** | JSON-like documents with full change history merged without conflict | Rust crates automerge, loro, yrs | MIT | learn |
| **Cambria schema lenses** | bidirectional lenses between schema versions in a graph; translate on read; lenses stored with the data | TypeScript prototype; idea portable | MIT | learn |
| **Malleable software, Patchwork, Riffle** | tools over a shared data substrate; universal version control; app state as a reactive relational database | n/a |  | learn |
| **Upstream** | a board of GitHub Projects as local tables, with the last agreed state and a queue of writes |  | none given | learn |
| **Electric, cr-sqlite, Jazz, DXOS, Braid** | synced relational or document state; cr-sqlite adds CRDT columns and explicit alter primitives | cr-sqlite is a SQLite extension; others TypeScript or servers | Electric Apache-2.0; cr-sqlite MIT; Jazz MIT; DXOS FSL-1.1-A | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family local-first`

</details>

<details><summary>The map: namespace-os (6 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **GNU Hurd translators** | a user-space server (translator) attached to any node of the tree, by its owner, while others use it |  |  | learn |
| **Inferno (Styx, Limbo)** | Styx file protocol for all resources; Limbo typed channels (chan of T) |  |  | learn |
| **Plan 9 / 9front** | per-process namespaces of file trees over 9P; content is bytes with per-file conventions, no type system |  |  | learn |
| **Redox OS** | scheme-rooted paths as one naming and interface for resources; namespace and cwd moving to capabilities | none seen; PC-class hardware list | MIT | learn |
| **bubblewrap** | an unprivileged launcher that builds one process's mount, pid, user and network namespaces from its arguments |  |  | learn |
| **systemd-nspawn and machinectl** | a whole OS tree per container, booted with its own init |  |  | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family namespace-os`

</details>

<details><summary>The map: other (17 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Arcan** | one IPC system (SHMIF) between engine and clients; A12 network protocol |  |  | learn |
| **Asking the distro by capability: dnf5 provides, apt-get satisfy, PackageKit, AppStream, pacman -Qo/-F, pkgfile** | a need named as a command, a file or a pkg-config name, resolved by the distro to its package |  |  | learn |
| **CUE** | types and values in one lattice; order-independent unification; converts JSON Schema, OpenAPI, Protobuf | n/a | Apache-2.0 | learn |
| **Haiku BFS attributes and queries** | indexed typed file attributes with live queries | n/a | MIT (mostly) | learn |
| **Landlock** | a process restricts its own access to files and ports, unprivileged, and its children inherit it |  |  | learn |
| **Nickel** | gradual static types, contracts as schemas, record merge | n/a | MIT | learn |
| **ROSI relational OS interface** | operating system environment as relations, commands as relational statements | n/a |  | learn |
| **Urbit Arvo** | state as a pure function of the event log; typed Hoon kernel; typed transactional pokes |  | MIT | learn |
| **WinFS, NEPOMUK, OpenDoc** | relational file system; RDF semantic desktop; compound-document components | n/a |  | learn |
| **utrans / unit-translator (Debian)** | translates systemd service, socket and timer units to openrc-run scripts, xinetd and cron | n/a | BSD-2-Clause | learn |
| **Dhall** | total, non-Turing-complete typed configuration with a formal standard | n/a | BSD-3-Clause | leave |
| **Jsonnet** | JSON with functions, imports and inheritance |  | Apache-2.0 | leave |
| **KCL** | schemas, constraints and rules with a static type system | n/a | Apache-2.0 | leave |
| **KDL** | node trees with arguments and properties; no references, no types |  | spec own; kdl-rs Apache-2.0 | leave |
| **Nanos and Unikraft** | not verified on 2026-12-02 | none | Apache-2.0 (Nanos) | leave |
| **Pkl** | configuration as code with validation | n/a | Apache-2.0 | leave |
| **Steampipe and Hydro** | APIs exposed as SQL tables through plugins (Steampipe); Rust dataflow for distributed programs (Hydro) | Hydro is Rust; Steampipe is a separate binary | Steampipe AGPL-3.0; Hydro Apache-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family other`

</details>

<details><summary>The map: polyglot-runtime (1 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **GraalVM Truffle (polyglot)** | languages written as self-specialising AST interpreters on one framework, sharing memory and values through interop |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family polyglot-runtime`

</details>

<details><summary>The map: single-level-store (3 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **IBM i** | objects with a fixed type that decides allowed operations; single-level store; integrated Db2 (secondary source) | none | proprietary | learn |
| **Twizzler** | persistent objects with invariant pointers in a global object space |  | BSD-3-Clause | learn |
| **Phantom OS** | persistent environment where programs survive reboot | none | LGPL-3.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family single-level-store`

</details>

<details><summary>The map: store-and-build (14 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Alpine apk-tools v3 (ADB format)** | packages and indexes as a schema-conforming binary object tree; adbdump, adbgen and query applets | base of Alpine and Nura on arm64 |  | adopt |
| **git objects** | blobs, trees, commits keyed by SHA-1 of header plus content; blob content untyped | n/a (already under tad) |  | adopt |
| **AerynOS (moss, boulder, stone)** | typed metadata and layout payloads in .stone; content-addressed store; system state per transaction; SystemModel struct | no aarch64 manifest found | MPL-2.0 | learn |
| **Bazel and Buck2 query languages** | target, configured-target and action graphs asked with deps, rdeps, somepath, allpaths; proto, Dot and Starlark output | n/a | Apache-2.0 | learn |
| **Fossil and Pijul** | Fossil: versions, tickets, wiki, forum in one SQLite file; Pijul: commuting changes with first-class conflicts | n/a |  | learn |
| **IPLD data model and schemas** | JSON-like kinds plus bytes and hash links; structural schemas with representation strategies | Rust library listed, completeness not verified | Apache-2.0 OR MIT | learn |
| **Irmin** | user-defined content types with custom merge functions over a git-like store | OCaml, not Rust-embeddable | ISC | learn |
| **Jujutsu (jj)** | operations as first-class records with repo snapshots; undo and --at-op | n/a | Apache-2.0 | learn |
| **Nix (store and derivations)** | store paths and derivations as a reference DAG; nix derivation show gives JSON; nix why-depends gives reference paths | aarch64 capable; phone use only through Mobile NixOS | LGPL-2.1 | learn |
| **Nix buildFHSEnv** | a program sees an ordinary FHS built by bubblewrap from a Nix closure: every library at the version the lock pins |  |  | learn |
| **cargo-deb and cargo-generate-rpm** | a crate made into a distro package: dependencies derived from the binary (dpkg-shlibdeps, ldd), systemd units, sysusers and tmpfiles carried |  |  | learn |
| **osbuild** | machine-generated JSON manifest of pipelines and stages; a schema file per stage (179 .meta.json) |  | Apache-2.0 | learn |
| **ostree and composefs** | content-addressed OS trees; composefs as EROFS metadata plus fs-verity data over overlayfs |  |  | learn |
| **Yocto / BitBake** | task dependency graph (bitbake -g), variable environment with provenance (-e), task signatures |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family store-and-build`

</details>

<details><summary>The map: structure-editor (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Enso (formerly Luna)** | one program shown as connected nodes and as text, kept in sync |  |  | learn |
| **MPS, Hazel, Lamdu, tylr, Pantograph** | code edited as structure; Hazel gives every editor state a type and a result through holes | n/a | MPS Apache-2.0; Hazel MIT; Lamdu GPL-3.0; tylr MIT | learn |
| **ProjecturEd** | typed data shown as JSON, Markdown, Julia or graphics; edits in any view are typed operations on the data |  |  | learn |
| **Intentional Programming (Simonyi; Intentional Software)** | a tree of intentions shown as C#, Lisp-like text, tables |  |  | leave |
| **Dion Systems** | structured C-like code with projectional views (Handmade talk) |  |  | unknown |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family structure-editor`

</details>

<details><summary>The map: syntax-view (8 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Boomerang and bidirectional lenses** | a view of a source with get and put laws, so an edited view goes back without loss; keyed alignment |  |  | learn |
| **Lean 4 notation, macros and delaborator (also Rocq Notation, Agda mixfix)** | user-made syntax that both parses and prints back, hygienically; terms elaborated into one kernel language |  |  | learn |
| **Racket #lang** | any reader turns text into syntax objects; every language expands into Racket's core; modules of different languages interoperate |  |  | learn |
| **Reason over OCaml (and ReScript, which left)** | a second surface syntax over OCaml's Parsetree; refmt prints one program in either |  |  | learn |
| **Scala 3: braces and indentation** | one compiler's trees printed in two layouts; -rewrite -indent / -no-indent converts a codebase |  |  | learn |
| **camlp5 (OCaml's revised syntax)** | OCaml AST with normal and revised syntaxes; pr_o and pr_r print one program in either |  |  | learn |
| **Infix over s-expressions: Dylan, Julia, sweet-expressions (SRFI 110), Wisp (SRFI 119)** | an infix or indented surface over Lisp data |  |  | leave |
| **Isomorf** | a language shown in a syntax of the user's choice |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family syntax-view`

</details>

<details><summary>The map: system-model (19 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **systemd drop-ins: sysusers.d, tmpfiles.d, units with conditions** | users, groups, files, directories, services and one-shot steps as declared files; a step's condition asks whether it is done |  |  | adopt |
| **systemd unit sandboxing and live bind** | each unit's own view of the one tree: RootImage, BindReadOnlyPaths, TemporaryFileSystem, ProtectSystem; ExtensionImages pins a version per unit; DynamicUser a user; RestrictFileSystems and syscall filters; socket activation holds  ... |  |  | adopt |
| **Nura (formerly postmarketOS): pmaports, deviceinfo, pmbootstrap** | deviceinfo as shell-sourced key=value with a TOML schema (datatype, enum, interval, mandatory); kconfigcheck.toml; APKBUILD subpackages per init | generic device-qcom-sm7150 in community with kernel, firmware, UCM; no msm8998 device package found at probed paths |  | contribute |
| **Android: per-app sandbox, binder, VINTF, APEX** | a UID and SELinux domain per app, binder services by name, HALs matched by version, system modules (APEX) at pinned versions | walleye shipped it; the only system here that runs every program isolated on a Qualcomm phone |  | learn |
| **GNU Guix and Guix System** | operating-system declaration; service types connected by extensions into a DAG; G-expressions stage build code; extension-graph and shepherd-graph in Dot, queries in recutils | aarch64-linux supported; image types for Pine64, Pinebook Pro, Rock64, Novena; no phone or Qualcomm work found |  | learn |
| **Hubris (Oxide)** | app.toml declares every task, priority, memory region and interrupt binding; no runtime task creation; static IPC mask | microcontroller class only | MPL-2.0 | learn |
| **MirageOS** | config.ml: unikernel as a functor over typed devices, checked at configure time, main.ml generated; Irmin as a Git-like store | arm64 not mentioned in pages read | ISC | learn |
| **NixOS declarative containers** | nspawn containers declared as NixOS options, sharing the host's store read-only |  |  | learn |
| **NixOS module system and modular services** | declared options with types, merged definitions, nixos-option; system.services.<name> with portable process.argv plus a systemd-specific module | via Mobile NixOS only | MIT | learn |
| **Talos Linux** | node state as typed resources (namespace, type, id, version); controllers with one output type; talosctl get as JSON or YAML with watch; dependency graph | arm64 SBC overlays (Rockchip, Raspberry Pi, Allwinner, Jetson, Freescale); no phones | MPL-2.0 | learn |
| **comtrya (comtrya-lib)** | manifests of packages, users, groups, files and commands, applied through 14 package providers |  |  | learn |
| **finix, NixNG, sixos, not-os** | NixOS-style typed options rendered for finit, runit or s6 instead of systemd | none verified; NixNG runs only as containers | finix MIT, sixos GPLv3, not-os MIT, NixNG null | learn |
| **metapac** | TOML package lists per backend (21 backends), synced and cleaned |  |  | learn |
| **numtide system-manager** | NixOS modules - packages, /etc files - applied to Ubuntu or Debian |  |  | learn |
| **Ignition and Butane** | versioned JSON config for disks, files, units and users applied once in the initramfs; Butane YAML transpiles to it |  | Apache-2.0 | leave |
| **Mobile NixOS** | NixOS options per device | 12 device directories; Qualcomm sdm845, sc7180, msm8953 (broken); no msm8998 or sm7150 | MIT | leave |
| **Qubes OS** | a VM per domain of trust, templates shared, qrexec calls between them under a policy | none: a Xen VM per qube; walleye has 4 GB and Qualcomm's hypervisor at EL2 |  | leave |
| **bootc** | OS as an OCI image; bootc status as versioned YAML or JSON |  | MIT and Apache licence files present | leave |
| **Spectrum** | not verified on 2026-12-02 |  |  | unknown |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family system-model`

</details>

<details><summary>The map: typed-shell (3 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Nushell** | typed values and tables in pipelines; plugin protocol with signatures over JSON or MsgPack | Rust; nu-plugin crate | MIT | learn |
| **libxo and jc** | structured output from the tool's own emit calls (libxo); JSON parsed from existing text output (jc) | libxo is C; jc is Python | libxo BSD-2-Clause; jc MIT | learn |
| **PowerShell, YSH/Oils, Elvish, Murex** | objects (PowerShell) or structured values in pipelines | not Rust | PowerShell MIT; Elvish BSD-2-Clause; Murex GPL-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family typed-shell`

</details>

### What went wrong for others

Several earlier attempts at the grand version of this idea failed, and they failed alike: they asked everyone to move onto a new foundation before anyone was better off. That, and the cost of writing a whole operating system's hardware support again, are the main things to stay clear of.

| The risk | What happened |
|---|---|
| **A kernel of one's own** | Every component or language OS (Genode, seL4, Fuchsia, Redox, Theseus, Hubris) needs its own drivers per SoC; none was found on a Qualcomm phone, and only Genode reached telephony on any phone (PinePhone), by reusing Linux drivers. |
| **Changing the shape of living data** | Typed, long-lived state must change shape without a stop-the-world migration; local-first research calls it open, and tad's checked rows in git have no answer yet beyond editing every row. |
| **The general substrate first** | WinFS, NEPOMUK, OpenDoc, Eve and Subtext each asked every program and user onto one new general substrate before any one of them was better off, and each fell with its patron or its performance bar. Rhizome named the same risk. |
| **Typed inside, strings at the edge** | Every system read is typed within its own boundary and falls back to strings where it meets another: Nix's bash builders and activation script, systemd Exec lines, deviceinfo sourced by shell, 9P's bytes. The join between owners is absent everywhere - it is the piece nobody has. |

## 7. What we already have

Our own tools already do the right thing inside their walls, like everyone else's. One keeps knowledge as checked tables. One knows exactly what goes into a system image. One tracks which of our changes ride on which outside project. One lists which tool knows what. And, like everyone else's, they still talk to each other through names and copied text. So we are a small, honest specimen of the world's problem - which makes us a good place to try the cure. An earlier design of ours, rhizome, already imagined the far end of this road for program code.

```mermaid
flowchart LR
    o_rust_ide_one["rust-ide-one"] -->|carries| p_asking_nearer_than_deriving(["Asking is nearer than re-deriving"])
    o_tools_table["the tools table"] -->|carries| p_asking_nearer_than_deriving(["Asking is nearer than re-deriving"])
    o_git_rhizoid["git-rhizoid"] -->|carries| p_one_owner_per_fact(["One owner per fact"])
    o_shell_logic_and_drift_round["shell-logic and the drift round"] -->|carries| p_pays_on_day_one(["Each step pays on day one"])
    o_tad_and_ikb["tad and ikb"] -->|carries| p_programs_are_views(["Programs are views"])
    o_rhizome["rhizome"] -->|carries| p_reference_by_identity(["Owners refer to each other by identity"])
    o_osfact["osfact"] -->|carries| p_whole_known_before_it_runs(["The whole is known before it runs"])
    p_crius(["crius: typed live data between running programs"]):::bare
    p_text_is_a_rendering(["Text is a rendering"]):::bare
    classDef bare stroke-dasharray: 5 5
```

*What to see: each of our tools (left) already carries one property of the ideal (right); a dashed property is carried by nothing of ours yet.*

<details><summary>Each of our tools: what it keeps in checked form, and where it still meets the others through text</summary>

| Ours | Lives in | What it keeps in checked form today | Where it still meets the others through text |
|---|---|---|---|
| **git-rhizoid** | git-rhizoid/rhizoid | The edges between repositories (slice, layer, tool, reference), each pin in one place with one named mover; our changes carried over upstreams as topics. | idealkb's followers are named a second time in its consumers file; the layer edge is not yet moved by it; versions still get copied into tests and prose where it cannot see them. |
| **osfact** | linux-phone-oco/lab-tools | The composed system: parts, a composition of device, distribution and parts, the init adapter (how OpenRC or systemd switches a neutral service on), package formats (apk, deb), and since 0.31.0 which run proved a part. | It cannot yet be asked: no compose --format json, no verify --root (open items), so walleye's tests grep its TOML; paths are compared as text; the device manifest carries its tables unread; a service is still written once per init. |
| **rhizome** | rhizome-oco/rhizome | Imagined whole, nothing built: every definition named by a fingerprint of its structure and what it rests on; the graph as the source of truth, text as a rendering; views instead of files; values in the graph instead of configuration. | It reaches code definitions, not system facts - which part is in which image, which run proved what - and its first milestone (Hypha) is unstarted. |
| **rust-ide-one** | grenudi/rust-ide-one | Rust's own typed graph - rust-analyzer behind one composed IDE (Zed through our rhizcut) - as the way agents and the author read, rename and refactor code. | Decided on 2026-12-02, not built: agents still edit Rust as text (447 sed -i on .rs files in 400 transcripts, no language-server call). |
| **shell-logic and the drift round** | grenudi/ideal-agent | A count of where logic still lives in shell, per repository, and a patrol round scheduled to record drift. | One kind counted of five; no script carries the phone-side mark; no round recorded yet; it counts, it does not prove. |
| **tad and ikb** | creation-guidelines/tad-engine, grenudi/ideal-knowledge-base | Rows, keys and references inside one base, declared in tables.toml and checked on every change; named queries to ask and named records to write; the about link from every record to its subject. | Nothing points from one base into another: --project, pull-request numbers, ids of another base and versions sit in prose fields; free-text notes carry state; a table cannot be another tool's answer. |
| **the tools table** | linux-phone-oco/docs | Which tool models what, and how to ask it - the catalogue of owners (practice 46). | One row so far; models and ask are prose nobody runs; its osfact row already carries a stale version (v0.30.2 when the latest was v0.31.1); its test is a shell script. |

Rhizome (rhizome-oco/rhizome, September 2026; idea whole, nothing built, kept on the periphery on purpose) is "one" for code. Its one move: replace a guess with a calculation. Already decided there: identity by a fingerprint of structure plus everything beneath (blake3 over a hash form with local names as positions, cycles hashed as one unit); the graph is the source of truth and text appears once on the way in and once on the way out; no files but views over the graph; a value (a setting) is an item in the graph, so no configuration files; secrets as handles outside the graph; evidence attached to the exact value it concerns; the program is a receipt recomputed from the graph; absent, not forbidden (a program sees only what built it); live change computed beforehand; no new language (Rust's types, structure extracted with rust-analyzer's ra_ap_hir); one store per machine; the kernel is not in the prototype. Its prior art: Unison (structural identity), the whole-tree-visible stores of Google, Microsoft and Meta, josh (reversible slicing), the kernel's Kconfig, Rust's API descriptions and editions, Android's zygote, live patching. Its own named risk is adoption, not engineering: the first user must come out ahead on day one, alone. That bar binds "one" too.

What rhizome does not cover is what our pains are made of: not code definitions but system facts - which part is in which image, which init reads which file, which run proved which part, which pin follows which release, who owns which fact. Rhizome's move applies to them unchanged (each of our 39 pains of the first five roots is a guess that could be a calculation), but its mechanism (hashing Rust definitions) does not reach them.

git-rhizoid is rhizome's working part for the world of files as it is: a typed graph of edges (slice, layer, tool, reference), each pin in one place with a named mover. The canon (creation-guidelines/software-engineering-canon) already states the principles "one" follows: derive, don't verify; parse, don't validate; make illegal states unrepresentable; the why needs a carrier that cannot drift. essence-oco gives the four questions; text-as-data-template is retired into tad init and idealkb; open-smartphone-commons only points to linux-phone-oco.

What we have toward the cure, and where each still meets the others by strings (read off main, 2026-12-02): tad/ikb type rows, keys and references inside a base - but --project, --about across bases, pull-request numbers, versions inside prose fields and free-text notes are strings, and there is no reference from one base to another. osfact types parts, composition, the init adapter, package formats and, since 0.31.0, which run proved a part - but until osfact-model-askable lands there is no compose --format json or verify --root, paths are compared as text, and the device manifest carries osfact's tables unread. git-rhizoid types the edges between repositories - but followers are named again in idealkb's consumers file. The tools table (docs) says what each tool models and how to ask it - one row so far, its models and ask fields prose, already carrying a stale version. rust-ide-one makes Rust's own typed graph (rust-analyzer) the way agents and the author work on code - decided, not built. The patrol's drift round and ideal-agent shell-logic count where logic still lives in shell - rough by its own word. So: the typed pieces exist, each inside its own tool; nothing yet lets one piece refer to another by anything but a name.

</details>

## 8. The direction, and the next steps

The decision: do not build a new foundation; connect what exists. Give every tool a way to answer for what it knows, in a fixed and checked form. Let tools point at each other's facts instead of copying them. Treat tests, reports and checks as questions put to that connected knowledge. Keep Linux underneath. Every step has to pay for itself on the day it lands.

The steps, in order:

1. ideal-agent: what a run makes that outlives it - a worktree, a user unit or timer - names its owner (the session) and its end when it is made, by the tool that makes it (branch, systemd-run), and the patrol counts what names none or whose owner has ended
2. argenv grows from what a program is given to what it needs: commands, libraries, users, files, services, setup steps - declared once in Rust, emitted as package depends and systemd drop-ins, checked by PROGRAM needs --check
3. lab-tools: the os-data reader answers the CPU's capability needs - providers(need) asked of cpuid (auxv HWCAP on ARM), best first, the fallback every machine has last, and choose(need) saying which adapter, who said so and why the better ones were passed over
4. The measure that decides a Lisp: in crius' first shell, a REPL over a typed value received live from another program - Steel embedded vs a typed command language in Rust
5. Teach the tool that composes our system images to answer questions about an image in a fixed form, so that tests ask it instead of picking its files apart. This is the first tool made able to answer for itself.
6. every repository declares its checks once, in land-check, and its GitHub workflow only calls that
7. Count the CPU probes in our own crates' dependency trees - std_detect, cpufeatures, memchr's, pulp's, each crate asking cpuid on its own - and the adapters each keeps; a measure per lane
8. A reader measure where the names carry the meaning: questions on what the driver's own fields, parameters and locals hold, and a seeded defect to find, ten fresh readers a version
9. The leftovers measured 2026-12-07 raised to their owners, nothing removed: 11 kernel worktrees wt-k-* and 2 walleye builder worktrees (14-16 days, uncommitted changes), and rust-ide-pin-move.timer held failed after its file was removed
10. Propose to the Top and ideal-agent: a machine's setup is units that ask the fact's owner before they act, shipped in packages (osctrl-arch PR #6's shape), never a setup script
11. Let our database treat another tool's answer as one of its tables, and let a row in one knowledge base point at a row in another. This is the connecting piece itself - the one nobody has.
12. A third twin under the same tests: ISO 11179 in kernel snake case with no ABBR (domain at file scope, object, property, representation), its text and readers measured beside the two
13. Look at the Lisps again by 2027-06: Metacarp as Carp's compiler, Steel at 1.0 or in Helix, Pre-Scheme's state
14. Measure whether needs named by capability resolve on Arch: of our programs' commands and libraries, how many map to one package through pacman -F or pkgfile
15. Build one of our Rust tools at the baseline, at x86-64-v3, and with multiversion on its hot path; measure time, size and what each run chose, to say whether a recipe per machine pays beside run-time dispatch
16. Turn our list of which tool knows what into something a machine checks: each entry names the question to ask, the check really asks it, and no entry repeats a version number that will go stale.
17. Arch packages for [grenudi] are built in a clean chroot here, signed here and pushed to arch-repository at once
18. a-program-composition calls the whole of its layers the lowering chain, each layer with its binding time (compile, link, load, run) and how a Rust program reaches it (layer_reach), on its page and in tad q layers
19. Describe a background service once, and let the tool write out the two forms that the two service managers need - instead of writing both by hand and forgetting one.
20. what runs on GitHub's cron moves to declared host timers that a pause can stop
21. Count, on a schedule, how much string glue and how many copies each project still has, so that progress is a number and not a feeling.
22. Later: keep what a phone knows about its own hardware as rows that tools can ask for, instead of facts buried in scripts.
23. argenv's protected main requires land/check from any source instead of four checks pinned to GitHub Actions
24. Let the database write a document like this one by itself. Today a small helper command stands between the data and the page.
25. Let the knowledge base summarise a topic whose knowledge sits in a project's own tables, not only in the standard ones.
26. Draw the same grid for our own tools: which kinds of thing each one holds, and which of the eleven questions it can answer - so that every gap has a name before it bites.
27. For osfact's and the device layer's facts: a column saying at which stage each is known and how it reaches us (asked of the thing, carried from its origin, typed)
28. tad-engine and ikb: every change to a row is kept as a change row - which row, who made it (the session's name), when, and why in the writer's words - so the base's owner tells its changes instead of leaving them to git's diffs
29. tad-engine or ikb: a review is a row keyed by a content identity - a git tree or blob id, a Nix store path or NAR hash - with the reviewer's key, the verdict and a transparency-log entry; one table every base can hold and Nix's substituter trust can read
30. argenv: each need a program declares says how it acts on its state - read or write, rate, how fresh, how long it may wait - so every actor on one state is seen before any runs
31. lab-tools: what a running actor sees is answered as rows - (actor, path, provider) from the unit's main PID and its own mount table, never parsed from text output; osquery has no such table
32. lab-tools: bundled copies are a drift query - each copy a program carries of what a distro package provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()), observed, never kept by hand
33. Measure fanotify as the check for writes that go around a state's owner: what it sees with the writer named (write, mmap, io_uring, another mount namespace) and when its queue overflows
34. Composed pages share their recurring blocks (sources, decisions with what was rejected, next steps) as named pieces, not copies in each query - Scribble's abstraction, offered to tad-engine and ikb
35. Measure the CPU's own events: a write to a shared cell wakes its waiter in hardware (MONITORX/MWAITX here, UMWAIT on Intel, LDXR then WFE on an ARM core) within 2 us at the median, the change saying who wrote it and why
36. A page's diagrams are parsed before it lands, and its render is the same twice
37. An EDN Datalog query answered by Rust over a graph Rust holds: choose the engine (datafrog, ascent, or tad's DuckDB), then answer over the rhizome's uses graph at rust-analyzer
38. linux-phone-oco: every topic carried in our forks is an upstream item unless it is marked local, with the reason - forwarding the default, staying local the declared exception; then measure what is sent and what lands
39. Before any PCIe FPGA board is bought: name one task that crosses the link once per batch (a whole heap trace, a queue of events), with its CPU baseline measured and the gain it would need
40. Measure give-back as the rhizome makes it default: of the topics carried in our forks, how many are sent and how many landed, each month, beside Debian's 9% forwarded
41. Propose to ideal-knowledge-base the idea parts its standing tables lack - assumption, consequence, objection as rows; assumes, uses, is-a-kind-of as links - sized by the encoding measure
42. Encode two real decisions whole as idea parts and relations - this subject's and a-programs-surface's - and count what the 20 parts and the base's tables leave over
43. rust-ide-one: show one function at a chosen layer - HIR, THIR, MIR, LLVM IR, assembly - asked of rustc on demand (-Z unpretty, --emit) and never stored
44. The lens draws Check Syntax's set for a Rust file - arrows binding to uses, tooltip, unused import, rename set, docs by binding - asked in-process of rust-analyzer and held across edits
45. rust-analyzer's analysis host holds the editor's own tree: its parse query takes the editor's Parse (or the edit), not the file's whole text, in a patch carried in a fork of rust-analyzer's base-db until upstream has it
46. Ask rust-analyzer whether its database could take a tree (or an edit) as input beside a file's text, so an editor linking ra_ap_ide in-process shares one shape with it - our measure and test attached
47. low-latency-arch's check.sh as a Rust check
48. argenv and the OS description: each declared need gets a binding row (actor, need, provider: real, mock, pinned version, another actor); an unbound need is a check failing before start
49. argenv: a program's declared needs name the tree's needs (program_needs ids), so a declaration and the question what provides it share one vocabulary
50. The nini command line, declared with argenv: next, add, rename, also, remove, show, check - it reads and writes only the current directory's nini.edn, never creates or deletes anything else, and answers as EDN, JSON or text
51. The nini core: a Rust crate holding a level's vocabulary as two hash maps (id to entry, name to id) - add, rename, remove, move, the cap and its wrap, drift - with EDN and JSON adapters, no file system in it
52. A small navigator in Rust that takes nini's core in as a rhizcut: shows names with the id small above, which vocabulary is in use, creates folders and files under their ids, renames in the vocabulary only, keeps nini's records in step on add and delete
53. A first trial: one new directory under ~/Projects kept by nini - things made through the navigator and the command line, lived with for a while, what other programs (Zed, the shell, git) do with ids noted
54. lab-tools: one lab machine's declared units and users as tad rows, rendered to native files by a Rust generator of their owner (systemd: units, drop-ins, presets, sysusers.d, tmpfiles.d)
55. lab-tools: drift is a named query - what is declared and not observed, and what is observed and not declared - over declared rows joined to the owners' live answers
56. osctrl-arch: osquery 5.24 or later on Arch, so pacman_packages answers what is installed and why (explicit or dependency)
57. Run sum_of_squares through Cranelift and rustc_codegen_gcc beside LLVM and add their layers' real output: what each backend makes of the same MIR
58. Measure: the surfaces our own programs (tad, ikb, conveyor, lab-tools, osctrl) give and offer, each as value, stream or capability - how much a value door covers, and whether any needs to reach another machine
59. argenv: a door's owner sends each change of its state to those who subscribed - who, when, the action's name and the caller's stated why - and says when a subscriber fell behind; asked instead of told only where volume is high
60. Offer Oxur's maintainer what the round trip counted - let, & and &mut, macro_rules and bool, char, float literals not read back; parameters and return types lost; comments dropped by syn - as an issue on oxur/oxur
61. lab-tools: the os-data reader answers what provides a need here - providers(need) read live from the owners that declare provision (kernel, Wayland globals, portals, packages, units), with how each was asked; never parsed from a listing
62. How Racket CS runs, stage by stage: pipeline_stages chain racket-cs with stage_parallels beside Rust's and the JVM's, composed as docs/composed/how-is/racket-cs-lowering-pipeline.md
63. A blueprint for Rust: an idea row names the Rust items that realise it; a check through rust-analyzer says each exists and is done (no todo!, unimplemented!), and works out which ideas use which from the calls between their items
64. Measure the network plug: one declared value door served to another machine by zenoh and by varlink over ssh, the far end killed mid-read - latency, what the reader sees, what the contract had to say
65. Measure where our own tools parse another program's printed output instead of asking its owner, and mark each: a workaround with an upstream item asking for structured output, or a record of what was shown
66. When rustc_public is on crates.io: read the MIR of one of our crates from a stable toolchain, and say whether a structure below syntax can be held without nightly
67. Before/after numbers for sound-and-games-first: xruns, frame times, build time under reproduced load
68. Round 3 toward buttery smooth: under our real builds (docker, cargo), which universal setup keeps a game's worst frames closest to its own
69. Choose each actor's way of sharing a state from the view of all of them - no dependence, a subscription, a hold window, or the single writer for a term only where writes conflict - computed from declarations, checked against the running system
70. A skin measured: an s-expression printer and parser over rust-analyzer's lossless tree, round-tripped on our own Rust crates - share of files back byte for byte, comments included, and every construct it cannot spell
71. On a SoC with fabric beside its cores (PYNQ-Z2 at 129 USD with openXC7 first; Kria if published latencies matter more than open tools): the fabric writes a change into a cache line over ACP and wakes a core sleeping on it with WFE - measured against cpu-told-measured
72. Measure how many states on this machine have more than one actor, and more than one writer, at once - the size of what a view of all would have to choose for
73. lab-tools: what a running program holds - its descriptors, sockets, shared mappings and memfds - read as rows (program, surface, kind, target) first through osquery's process_open_files, process_open_sockets and process_memory_map, Rust only where it lacks; drift against declared doors is a query
74. Measure the symptoms beyond one machine: Repology's per-project counts from a network that reaches it, and the same counts on a Debian and a Fedora image
75. lab-tools: systemd's units, users, groups, the kernel and mounts read live as rows in a declared shape - first through osquery's tables (osqueryi --json), never parsed from text and never stored
76. lab-tools: the systemd crate renders each actor's bindings into its unit's view (BindReadOnlyPaths, TemporaryFileSystem, ExtensionImages, DynamicUser, sockets) and rebinds live with systemctl bind
77. tad and ikb: a base says it does not commit table pages - a key in tad's base config, tad render honours it, ikb's after-record render follows, tad.yml checks only that render succeeds
78. tad-engine: a declared view - a named, possibly recursive SQL view that queries and reference rules use like a table
79. tad-engine: read a row nested with what it refers to (pull), and list what refers to it (inbound), from the declared reference rules alone
80. tad-engine: a reference rule over a list field checks each element and names the one that names nothing
81. Apply the four checks - print, ask, step, add not hide - to every layer one proposes (tad rows, the owner crates that render them, argenv's doors, the actor view, the os-data reader) before it is built; a layer that fails one is redesigned or not made
82. linux-phone-oco: what waits on the author - his word, authorship, sign-off, go - is one ordered view the author opens, so the narrowest gate of give-back is seen and spent first
83. Check the tree's coverage by counting: every name of the twelve lists (about 700 - syscall classes, portals, Android groups and HALs, WASI, FIDL families, web APIs, systemd groups, Wayland protocols, freedesktop specs) tagged with a need; an untagged name is a gap
84. walleye: does our mainline kernel config enable user namespaces, Landlock and KVM - read from the kernel pack's config, no device change
85. argenv: given a program's declared needs, ask the distro which provider answers each and what the program would duplicate - the distro speaking to the developer before acting
86. lab-tools: the os-data reader answers who acts on a state now - each open with its mode, each lock and waiter, each watch and mapping of one path, with pid and program, read from /proc/locks and /proc/PID/fd, fdinfo and maps; since and why said not known, never parsed from lsof
87. ideal-agent: a worktree ends when its change lands - 26 of one-research's, all clean and merged, were left under the worktree home on 2026-12-07

```mermaid
flowchart TD
    s_osfact_answers_in_a_declared_shape["step 5: osfact-answers-in-a-declared-shape"] -->|answers| n_model_not_askable(["A model exists but cannot be asked"])
    s_tad_joins_another_owners_answer["step 11: tad-joins-another-owners-answer"] -->|answers| n_reference_by_identity(["Owners refer to each other by identity"])
    s_tools_table_is_the_catalogue_of_owners["step 16: tools-table-is-the-catalogue-of-owners"] -->|answers| n_one_owner_per_fact(["One owner per fact"])
    s_one_service_declared_once["step 19: one-service-declared-once"] -->|answers| n_once_per_variant(["Written once per variant"])
    s_one_joins_shrink["step 21: one-joins-shrink"] -->|answers| n_one(["one"])
    s_device_facts_as_rows["step 22: device-facts-as-rows"] -->|answers| n_facts_as_tables(["System state as facts you can ask"])
    s_tad_renders_a_document_from_a_query["step 24: tad-renders-a-document-from-a-query"] -->|answers| n_text_is_a_rendering(["Text is a rendering"])
    s_idealkb_summary_over_a_bases_own_rows["step 25: idealkb-summary-over-a-bases-own-rows"] -->|answers| n_one(["one"])
    s_owners_say_which_questions_they_answer["step 26: owners-say-which-questions-they-answer"] -->|answers| n_q_ask(["How do I ask you?"])
    s_facts_name_their_stage["step 27: facts-name-their-stage"] -->|answers| n_it_answers_or_is_described(["A thing answers for itself, or someone describes it"])
    s_diagrams_checked_on_land["step 36: diagrams-checked-on-land"] -->|answers| n_text_is_a_rendering(["Text is a rendering"])
    s_table_pages_off_by_key["step 77: table-pages-off-by-key"] -->|answers| n_one(["one"])
    s_worktrees_end_on_land["step 87: worktrees-end-on-land"] -->|answers| n_one(["one"])
    s_argenv_declares_offered_doors -.->|must come before| s_accesses_declared
    s_systemd_answers_as_a_table -.->|must come before| s_actor_view_is_a_table
    s_releases_made_locally -.->|must come before| s_arch_packages_made_here
    s_land_merges_locally -.->|must come before| s_argenv_checks_any_source
    s_os_drift_is_a_query -.->|must come before| s_bundled_copies_are_a_query
    s_providers_of_a_need -.->|must come before| s_capability_providers_asked
    s_tad_joins_another_owners_answer -.->|must come before| s_device_facts_as_rows
    s_give_back_measured_against_debian -.->|must come before| s_forwarding_is_the_default_in_our_forks
    s_cpu_told_measured -.->|must come before| s_fpga_batch_task_named
    s_ideas_encoded_measured -.->|must come before| s_idea_gaps_proposed_to_idealkb
    s_skin_round_trip_measured -.->|must come before| s_layer_views_asked_of_rustc
    s_lens_host_takes_the_tree -.->|must come before| s_lens_check_syntax_set
    s_lens_tree_asked_upstream -.->|must come before| s_lens_host_takes_the_tree
    s_argenv_declares_needs -.->|must come before| s_needs_bound_to_providers
    s_argenv_declares_needs -.->|must come before| s_needs_named_from_the_tree
    s_providers_of_a_need -.->|must come before| s_needs_named_from_the_tree
    s_nini_core -.->|must come before| s_nini_cli
    s_nini_core -.->|must come before| s_nini_navigator
    s_nini_cli -.->|must come before| s_nini_trial_directory
    s_nini_navigator -.->|must come before| s_nini_trial_directory
    s_os_declared_rows_rendered_by_their_owner -.->|must come before| s_os_drift_is_a_query
    s_systemd_answers_as_a_table -.->|must come before| s_os_drift_is_a_query
    s_tad_joins_another_owners_answer -.->|must come before| s_os_drift_is_a_query
    s_tools_table_is_the_catalogue_of_owners -.->|must come before| s_owners_say_which_questions_they_answer
    s_argenv_declares_offered_doors -.->|must come before| s_owners_tell_by_default
    s_systemd_answers_as_a_table -.->|must come before| s_providers_of_a_need
    s_land_merges_locally -.->|must come before| s_releases_made_locally
    s_argenv_declares_offered_doors -.->|must come before| s_remote_door_measured
    s_our_programs_surfaces_counted -.->|must come before| s_remote_door_measured
    s_accesses_declared -.->|must come before| s_sharing_chosen_from_the_view
    s_who_acts_on -.->|must come before| s_sharing_chosen_from_the_view
    s_cpu_told_measured -.->|must come before| s_soc_fabric_tells_core
    s_tad_joins_another_owners_answer -.->|must come before| s_systemd_answers_as_a_table
    s_actor_view_is_a_table -.->|must come before| s_systemd_renders_the_actor_view
    s_needs_bound_to_providers -.->|must come before| s_systemd_renders_the_actor_view
    s_os_declared_rows_rendered_by_their_owner -.->|must come before| s_systemd_renders_the_actor_view
    s_tad_reference_in_a_list -.->|must come before| s_tad_pull_and_inbound
    s_argenv_declares_needs -.->|must come before| s_what_would_i_duplicate
    s_bundled_copies_are_a_query -.->|must come before| s_what_would_i_duplicate
    s_surfaces_held_is_a_table -.->|must come before| s_who_acts_on
```

*What to see: every step answers one of the problems or carries one property of the ideal; the dotted arrow is the only ordering that is forced.*

<details><summary>Each step in our terms: who takes it, what proves it done, what it waits on</summary>

| Step | In our terms | Its proof | Waits on |
|---|---|---|---|
| 1 | **ideal-agent: what a run makes that outlives it - a worktree, a user unit or timer - names its owner (the session) and its end when it is made, by the tool that makes it (branch, systemd-run), and the patrol counts what names none or whose owner has ended** (`a-made-thing-names-its-owner-and-end`) | research/there-is-no-one-offs/2026-12-07/one_off_has_an_owner.rs passes in ideal-agent's tests on grig |  |
| 2 | **argenv grows from what a program is given to what it needs: commands, libraries, users, files, services, setup steps - declared once in Rust, emitted as package depends and systemd drop-ins, checked by PROGRAM needs --check** (`argenv-declares-needs`) | test still to write, in argenv's repository, in Rust: a program declaring a command and a library it needs, one absent, gets from needs --check the unmet one named with its owner (pacman -Qo / pkg-config), before it runs - fails until argenv declares needs | argenv's owner, through the Top |
| 3 | **lab-tools: the os-data reader answers the CPU's capability needs - providers(need) asked of cpuid (auxv HWCAP on ARM), best first, the fallback every machine has last, and choose(need) saying which adapter, who said so and why the better ones were passed over** (`capability-providers-asked`) | research/hardware-aware-rust/2026-12-07/capability_ports.rs |  Blocked by: providers-of-a-need |
| 4 | **The measure that decides a Lisp: in crius' first shell, a REPL over a typed value received live from another program - Steel embedded vs a typed command language in Rust** (`lisp-measure-repl-in-crius-shell`) | test still to write, in crius' repository, in Rust: a typed value sent by one running program is read and changed from the shell's REPL and handed on, with no text in between; run once with Steel embedded and once with a typed command language in Rust; fails until the shell exists | crius' first Rust shell (crius is the author's direction for later; it starts on his word) |
| 5 | **lab-tools: osfact answers for its model in a declared shape, from the same code path as its text (first owner made askable)** (`osfact-answers-in-a-declared-shape`) | walleye's profile tests are one Rust test that asks osfact (docs item walleye-profile-tests-ask-osfact) and no host test parses a part's TOML: measure model-rederived for google-walleye-lab falls from 15 toward 0 | the Top Coordinator passes it to the lab-tools lane (docs base); it is that lane's own open items ranked first, not a new one |
| 6 | **every repository declares its checks once, in land-check, and its GitHub workflow only calls that** (`checks-declared-once`) | for every repository with a workflow: its Makefile has land-check, and the workflow's run steps are only make land-check (a query over the repositories, to write with the Rust land) | grenudi/ideal-agent's toolchain-fetch-command, then argenv moves make land-check-msrv into land-check |
| 7 | **Count the CPU probes in our own crates' dependency trees - std_detect, cpufeatures, memchr's, pulp's, each crate asking cpuid on its own - and the adapters each keeps; a measure per lane** (`cpu-probes-counted`) | a measure row per lane: kind cpu-probes |  |
| 8 | **A reader measure where the names carry the meaning: questions on what the driver's own fields, parameters and locals hold, and a seeded defect to find, ten fresh readers a version** (`kns-names-reader-measure`) | the counts in a research row, the questions and key fixed in the material before the first reader |  |
| 9 | **The leftovers measured 2026-12-07 raised to their owners, nothing removed: 11 kernel worktrees wt-k-* and 2 walleye builder worktrees (14-16 days, uncommitted changes), and rust-ide-pin-move.timer held failed after its file was removed** (`leftovers-of-2026-12-07-to-their-owners`) | each owner's answer recorded in its base; the patrol's next round finds none of these |  |
| 10 | **Propose to the Top and ideal-agent: a machine's setup is units that ask the fact's owner before they act, shipped in packages (osctrl-arch PR #6's shape), never a setup script** (`setup-is-units-not-scripts`) | the proposal sent to the Top, and its answer recorded as a turn or decision here |  |
| 11 | **tad-engine: a table may be another owner's answer, and a reference may point into another base (the join nobody has)** (`tad-joins-another-owners-answer`) | research/the-os-described-as-data/2026-12-07/probe/joins: tad check says all is well there (2026-12-07 with tad 0.8.0: 5 problems - decided_by names nothing in one-research:decisions, observed_as names nothing in running); the probe belongs in tad-engine's suite as a fixture | the Top Coordinator passes it to the tad-engine builder; research first (look around: DuckDB read_json and ATTACH, Trustfall's adapter, osquery's table specs) |
| 12 | **A third twin under the same tests: ISO 11179 in kernel snake case with no ABBR (domain at file scope, object, property, representation), its text and readers measured beside the two** (`kns-frame-without-abbr`) | tests/identical_machine_code.rs extended to every twin and passing; the measures of kns-readers-and-text counted for the third |  |
| 13 | **Look at the Lisps again by 2027-06: Metacarp as Carp's compiler, Steel at 1.0 or in Helix, Pre-Scheme's state** (`lisp-look-again`) | a new landscape research row about a-lisp-for-one that supersedes lisp-landscape-2026-12-07, with its sources read that day |  |
| 14 | **Measure whether needs named by capability resolve on Arch: of our programs' commands and libraries, how many map to one package through pacman -F or pkgfile** (`needs-by-capability-measure`) | a research row with the count: needs resolved to exactly one package, to several, to none | root on the lab machine for pacman -Fy, on the author's go |
| 15 | **Build one of our Rust tools at the baseline, at x86-64-v3, and with multiversion on its hot path; measure time, size and what each run chose, to say whether a recipe per machine pays beside run-time dispatch** (`per-level-build-measured`) | measure rows per build: kind build-per-level |  |
| 16 | **docs: the tools table becomes the checked catalogue of owners - what each owns, the command that answers, no version written** (`tools-table-is-the-catalogue-of-owners`) | tad check in docs refuses a tools row whose ask command does not run or whose answer does not match its declared shape; no row holds a version (measure version-copies for docs' tools table is 0) | the Top Coordinator passes it to orchestration (docs base); item lab-tools-tools-records (rank 17) is its second half |
| 17 | **Arch packages for [grenudi] are built in a clean chroot here, signed here and pushed to arch-repository at once** (`arch-packages-made-here`) | rust-ide-one's next release is served by [grenudi] within 15 minutes of its tag, with no Actions run in conveyor or arch-repository | a standing owner session for conveyor and arch-repository, put up by the Top for the author to start (2026-12-09); handed to it then Blocked by: releases-made-locally |
| 18 | **a-program-composition calls the whole of its layers the lowering chain, each layer with its binding time (compile, link, load, run) and how a Rust program reaches it (layer_reach), on its page and in tad q layers** (`lowering-chain-named`) | tad q layers shows binding time and reach for all 21 layers |  |
| 19 | **lab-tools: a service is declared once in osfact and rendered for each init - no unit and init script written side by side** (`one-service-declared-once`) | osfact check passes lpoco-awake, lpoco-health and console-scale on both an OpenRC and a systemd composition from one declaration each; on systemd the rendered unit passes systemd-analyze verify | the Top Coordinator passes it to the lab-tools lane; it continues decision 2026-12-02-system-relations-are-osfact-s-typed-model and item lpoco-awake-openrc |
| 20 | **what runs on GitHub's cron moves to declared host timers that a pause can stop** (`host-timers-replace-cron`) | lpoco host plan lists every former cron job as a timer, a paused one as 'paused, left disabled', and prepare enables none of the paused |  |
| 21 | **ideal-agent: the drift round records, place by place, the string joins and copies - four kinds beside logic in shell - so the trend is a query** (`one-joins-shrink`) | tad q shrinking in one-research shows, for every lane, a second dated row of each kind; phone-side scripts carry their mark so logic-shell counts drift only | the Top Coordinator passes it to ideal-agent (the patrol's drift round, scheduled 05:30 by ideal-agent #138) |
| 22 | **A device's hardware facts as rows the tools ask: devicetree, the udev export, what was measured on the device (later)** (`device-facts-as-rows`) | a query answers 'what is the panel's size on walleye' and 'which driver bound which node' from rows read on the device, not from a script |  Blocked by: tad-joins-another-owners-answer |
| 23 | **argenv's protected main requires land/check from any source instead of four checks pinned to GitHub Actions** (`argenv-checks-any-source`) | gh api repos/argenv-opencommons/argenv/branches/main/protection lists land/check with app_id -1 (any source), and a landing goes through without --admin |  Blocked by: land-merges-locally |
| 24 | **tad-engine: a document rendered from a named query - text out as it is, so no jq stands between the data and the page** (`tad-renders-a-document-from-a-query`) | in tad-engine's suite: a named query whose rows are Markdown blocks is written to a file by tad alone, byte for byte what the rows hold | the Top Coordinator passes it to the tad-engine builder |
| 25 | **ideal-knowledge-base: a summary of a subject whose knowledge is the base's own rows, and a summary in ordered parts** (`idealkb-summary-over-a-bases-own-rows`) | in idealkb's suite: ikb summary on a subject known only through a base's own table (here a root notion, known through its pains) is kept, and names those rows in condenses | the Top Coordinator passes it to the ikb lane |
| 26 | **The catalogue of owners says, for each of our tools, which natures of thing it holds and which of the eleven questions it answers - our own grid** (`owners-say-which-questions-they-answer`) | a query over the tools table prints our grid - nature by question, which tool answers, in what form - and every empty cell is a named gap, not a surprise | the Top Coordinator passes it to orchestration (docs base), with step tools-table-is-the-catalogue-of-owners Blocked by: tools-table-is-the-catalogue-of-owners |
| 27 | **For osfact's and the device layer's facts: a column saying at which stage each is known and how it reaches us (asked of the thing, carried from its origin, typed)** (`facts-name-their-stage`) | a query lists every fact with its stage and route, and counts the typed ones; the count is the measure to bring down |  |
| 28 | **tad-engine and ikb: every change to a row is kept as a change row - which row, who made it (the session's name), when, and why in the writer's words - so the base's owner tells its changes instead of leaving them to git's diffs** (`a-change-says-who-and-why`) | test still to write: after ikb set or a replacing record, tad q changes --key K shows the change with who made it, when and the stated why |  |
| 29 | **tad-engine or ikb: a review is a row keyed by a content identity - a git tree or blob id, a Nix store path or NAR hash - with the reviewer's key, the verdict and a transparency-log entry; one table every base can hold and Nix's substituter trust can read** (`a-review-is-keyed-by-content`) | a test: a review row naming a git tree id and signed by a key is read back by tad and checked against the signature; a row naming a name and not a hash is refused |  |
| 30 | **argenv: each need a program declares says how it acts on its state - read or write, rate, how fresh, how long it may wait - so every actor on one state is seen before any runs** (`accesses-declared`) | a program's declaration names each state it touches with its access - read or write, how often, how fresh it must be, how long it may wait - and tad q lists every actor on one state from the declarations alone |  Blocked by: argenv-declares-offered-doors |
| 31 | **lab-tools: what a running actor sees is answered as rows - (actor, path, provider) from the unit's main PID and its own mount table, never parsed from text output; osquery has no such table** (`actor-view-is-a-table`) | the read half of research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs: actor.view().provider_of(path) gives the provider bound at start |  Blocked by: systemd-answers-as-a-table |
| 32 | **lab-tools: bundled copies are a drift query - each copy a program carries of what a distro package provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()), observed, never kept by hand** (`bundled-copies-are-a-query`) | research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs |  Blocked by: os-drift-is-a-query |
| 33 | **Measure fanotify as the check for writes that go around a state's owner: what it sees with the writer named (write, mmap, io_uring, another mount namespace) and when its queue overflows** (`bypass-seen-by-fanotify`) | a measure: of writes to a watched tree by write(2), mmap, io_uring and another mount namespace, how many fanotify (FAN_REPORT_FID, pidfd) reports with the writer, and the rate at which it overflows | root on a lab machine (not a test device) |
| 34 | **Composed pages share their recurring blocks (sources, decisions with what was rejected, next steps) as named pieces, not copies in each query - Scribble's abstraction, offered to tad-engine and ikb** (`composed-shared-pieces`) | one composed page of one-research written with a shared piece, and ikb compose --check passing |  |
| 35 | **Measure the CPU's own events: a write to a shared cell wakes its waiter in hardware (MONITORX/MWAITX here, UMWAIT on Intel, LDXR then WFE on an ARM core) within 2 us at the median, the change saying who wrote it and why** (`cpu-told-measured`) | research/event-lisps-and-layers/2026-12-07/told_by_the_cpu.rs |  |
| 36 | **A page's diagrams are parsed before it lands, and its render is the same twice** (`diagrams-checked-on-land`) | a check that fails on a quadrant label with a colon, on a sequence note with a semicolon, and on a query whose two renders differ |  |
| 37 | **An EDN Datalog query answered by Rust over a graph Rust holds: choose the engine (datafrog, ascent, or tad's DuckDB), then answer over the rhizome's uses graph at rust-analyzer** (`edn-query-over-rust-graph`) | research/clojure-lowering-chain/2026-12-09/edn-query: cargo test - the_query_answers_over_the_uses_graph passes; then the same query over the uses graph rust-analyzer holds for one of our crates | the author's go: all other work is on hold at his word (2026-12-09); one-research holds no code, so the engine lands in the tool that owns the graph |
| 38 | **linux-phone-oco: every topic carried in our forks is an upstream item unless it is marked local, with the reason - forwarding the default, staying local the declared exception; then measure what is sent and what lands** (`forwarding-is-the-default-in-our-forks`) | a query in linux-phone-oco's base: carried topics with no upstream item and no local mark is zero; the give-back measure before and after |  Blocked by: give-back-measured-against-debian |
| 39 | **Before any PCIe FPGA board is bought: name one task that crosses the link once per batch (a whole heap trace, a queue of events), with its CPU baseline measured and the gain it would need** (`fpga-batch-task-named`) |  | the author's word: a board is his decision and his purchase Blocked by: cpu-told-measured |
| 40 | **Measure give-back as the rhizome makes it default: of the topics carried in our forks, how many are sent and how many landed, each month, beside Debian's 9% forwarded** (`give-back-measured-against-debian`) |  |  |
| 41 | **Propose to ideal-knowledge-base the idea parts its standing tables lack - assumption, consequence, objection as rows; assumes, uses, is-a-kind-of as links - sized by the encoding measure** (`idea-gaps-proposed-to-idealkb`) | a proposal row with its changes, approved or refused by the author | the author's word on the proposal, and idealkb's owner Blocked by: ideas-encoded-measured |
| 42 | **Encode two real decisions whole as idea parts and relations - this subject's and a-programs-surface's - and count what the 20 parts and the base's tables leave over** (`ideas-encoded-measured`) | a research row with the counts: parts used, relations used, what no part or relation could hold |  |
| 43 | **rust-ide-one: show one function at a chosen layer - HIR, THIR, MIR, LLVM IR, assembly - asked of rustc on demand (-Z unpretty, --emit) and never stored** (`layer-views-asked-of-rustc`) | asking rust-ide-one for sum_of_squares at MIR and at LLVM IR gives what rustc -Z unpretty=mir and --emit=llvm-ir give for it |  Blocked by: skin-round-trip-measured |
| 44 | **The lens draws Check Syntax's set for a Rust file - arrows binding to uses, tooltip, unused import, rename set, docs by binding - asked in-process of rust-analyzer and held across edits** (`lens-check-syntax-set`) | research/racket-and-drracket/2026-12-20/arrows: cargo test - the_arrows_follow_an_edit_without_the_whole_text passes |  Blocked by: lens-host-takes-the-tree |
| 45 | **rust-analyzer's analysis host holds the editor's own tree: its parse query takes the editor's Parse (or the edit), not the file's whole text, in a patch carried in a fork of rust-analyzer's base-db until upstream has it** (`lens-host-takes-the-tree`) | research/lens-into-lowering-chain/2026-12-08/lens/tests/analysis.rs: the_analysis_host_holds_the_editors_tree passes (fails 2026-12-08: 32592 bytes handed per 3-byte keystroke, 0 of 16181 elements shared) |  Blocked by: lens-tree-asked-upstream |
| 46 | **Ask rust-analyzer whether its database could take a tree (or an edit) as input beside a file's text, so an editor linking ra_ap_ide in-process shares one shape with it - our measure and test attached** (`lens-tree-asked-upstream`) |  | the author's go: it is a message on his behalf |
| 47 | **low-latency-arch's check.sh as a Rust check** (`low-latency-arch-rust-check`) |  |  |
| 48 | **argenv and the OS description: each declared need gets a binding row (actor, need, provider: real, mock, pinned version, another actor); an unbound need is a check failing before start** (`needs-bound-to-providers`) | a tad probe base with needs and bindings where tad check refuses a binding to a need no actor declared, and a named query lists unbound needs |  Blocked by: argenv-declares-needs |
| 49 | **argenv: a program's declared needs name the tree's needs (program_needs ids), so a declaration and the question what provides it share one vocabulary** (`needs-named-from-the-tree`) |  |  Blocked by: argenv-declares-needs,providers-of-a-need |
| 50 | **The nini command line, declared with argenv: next, add, rename, also, remove, show, check - it reads and writes only the current directory's nini.edn, never creates or deletes anything else, and answers as EDN, JSON or text** (`nini-cli`) | a test to write: in an empty temporary directory, nini add --name research --format edn answers the entry with id nini_0000, nini.edn is the only file there, and a second add of research is refused with the id that holds the name |  Blocked by: nini-core |
| 51 | **The nini core: a Rust crate holding a level's vocabulary as two hash maps (id to entry, name to id) - add, rename, remove, move, the cap and its wrap, drift - with EDN and JSON adapters, no file system in it** (`nini-core`) | research/name-is-not-identity/2026-12-08/nini/tests/vocabulary.rs: all 7 tests pass against the core (fail 2026-12-08: every operation is todo!()) |  |
| 52 | **A small navigator in Rust that takes nini's core in as a rhizcut: shows names with the id small above, which vocabulary is in use, creates folders and files under their ids, renames in the vocabulary only, keeps nini's records in step on add and delete** (`nini-navigator`) | a test to write: driven headless, the navigator creates a folder named research in an empty directory - the disk holds nini_0000 and nini.edn names it research; a rename to notes changes nini.edn and leaves the disk as it was; deleting it leaves nini_0000 as gone |  Blocked by: nini-core |
| 53 | **A first trial: one new directory under ~/Projects kept by nini - things made through the navigator and the command line, lived with for a while, what other programs (Zed, the shell, git) do with ids noted** (`nini-trial-directory`) | a test to write: nini check over the trial directory finds no drift after a week of use, and the notes of what broke are recorded as research |  Blocked by: nini-cli,nini-navigator |
| 54 | **lab-tools: one lab machine's declared units and users as tad rows, rendered to native files by a Rust generator of their owner (systemd: units, drop-ins, presets, sysusers.d, tmpfiles.d)** (`os-declared-rows-rendered-by-their-owner`) | a test to write in lab-tools: the generator's output for the rows of the lab machine is byte-equal to the files it replaces, and systemd-analyze verify passes on it |  |
| 55 | **lab-tools: drift is a named query - what is declared and not observed, and what is observed and not declared - over declared rows joined to the owners' live answers** (`os-drift-is-a-query`) | on the lab machine the query lists nothing once the generator's files are in place, and lists exactly a unit disabled by hand |  Blocked by: tad-joins-another-owners-answer,os-declared-rows-rendered-by-their-owner,systemd-answers-as-a-table |
| 56 | **osctrl-arch: osquery 5.24 or later on Arch, so pacman_packages answers what is installed and why (explicit or dependency)** (`osquery-5-24-on-arch`) | on the lab machine osqueryi --json "select count(*) from pacman_packages where install_reason = 'explicit'" equals pacman -Qqe / wc -l (262 on 2026-12-07) |  |
| 57 | **Run sum_of_squares through Cranelift and rustc_codegen_gcc beside LLVM and add their layers' real output: what each backend makes of the same MIR** (`other-backends-run`) | the cranelift-clif and gcc-libgccjit layers carry excerpts from a run | a nightly toolchain with rustc-codegen-cranelift-preview, and a libgccjit, on a machine where installing them is agreed |
| 58 | **Measure: the surfaces our own programs (tad, ikb, conveyor, lab-tools, osctrl) give and offer, each as value, stream or capability - how much a value door covers, and whether any needs to reach another machine** (`our-programs-surfaces-counted`) | a measures row: counts by kind and by reach, read from the programs' code and their running descriptors |  |
| 59 | **argenv: a door's owner sends each change of its state to those who subscribed - who, when, the action's name and the caller's stated why - and says when a subscriber fell behind; asked instead of told only where volume is high** (`owners-tell-by-default`) | a declared door's change reaches a subscribed second program with who, when and the action's name, and a subscriber that falls behind is told it lost changes, not silently dropped |  Blocked by: argenv-declares-offered-doors |
| 60 | **Offer Oxur's maintainer what the round trip counted - let, & and &mut, macro_rules and bool, char, float literals not read back; parameters and return types lost; comments dropped by syn - as an issue on oxur/oxur** (`oxur-gaps-told`) | an upstream item in tad q upstream, sent, with its state moved on as replies come | the author's go: a message to Oxur's maintainer is sent on his behalf |
| 61 | **lab-tools: the os-data reader answers what provides a need here - providers(need) read live from the owners that declare provision (kernel, Wayland globals, portals, packages, units), with how each was asked; never parsed from a listing** (`providers-of-a-need`) | research/the-tree-of-needs/2026-12-07/providers_of_a_need.rs |  Blocked by: systemd-answers-as-a-table |
| 62 | **How Racket CS runs, stage by stage: pipeline_stages chain racket-cs with stage_parallels beside Rust's and the JVM's, composed as docs/composed/how-is/racket-cs-lowering-pipeline.md** (`racket-cs-how-is-page`) | ikb compose --check passes with the how-is page listed in docs/composed/README.md |  |
| 63 | **A blueprint for Rust: an idea row names the Rust items that realise it; a check through rust-analyzer says each exists and is done (no todo!, unimplemented!), and works out which ideas use which from the calls between their items** (`realised-by-rust-checked`) | research/a-program-composition/2026-12-07/idea_realised_by.rs passes |  |
| 64 | **Measure the network plug: one declared value door served to another machine by zenoh and by varlink over ssh, the far end killed mid-read - latency, what the reader sees, what the contract had to say** (`remote-door-measured`) | a measures row for both, and a decision choosing the remote binding or none |  Blocked by: argenv-declares-offered-doors,our-programs-surfaces-counted |
| 65 | **Measure where our own tools parse another program's printed output instead of asking its owner, and mark each: a workaround with an upstream item asking for structured output, or a record of what was shown** (`representation-says-its-kind`) |  |  |
| 66 | **When rustc_public is on crates.io: read the MIR of one of our crates from a stable toolchain, and say whether a structure below syntax can be held without nightly** (`rustc-public-read-on-stable`) | a research row with the MIR of one function read through rustc_public on stable, or why not | rustc_public's first crates.io release (a 2026 project goal, not out on 2026-12-07) |
| 67 | **Before/after numbers for sound-and-games-first: xruns, frame times, build time under reproduced load** (`sagf-before-after`) | counted: pw-top ERR per node over 5 min, MangoHud frame-time log (1% low, p99) for Helldivers 2, wall time of one known cargo build; each with and without the drop-ins, build load reproduced | the author: a game session and one command run by him |
| 68 | **Round 3 toward buttery smooth: under our real builds (docker, cargo), which universal setup keeps a game's worst frames closest to its own** (`sagf-round-3`) | the re-run of BASE TOP LAYERED with a clean background: layered at the game-alone p99 under docker and cargo builds; then decision 2026-12-13-sagf-scx-layered carried out by the builder | the Top: a quiet window; the author: run setups BASE TOP LAYERED |
| 69 | **Choose each actor's way of sharing a state from the view of all of them - no dependence, a subscription, a hold window, or the single writer for a term only where writes conflict - computed from declarations, checked against the running system** (`sharing-chosen-from-the-view`) | given the declared accesses of every actor on one state, a query or solver gives each actor its way - none (a snapshot), subscribe, a hold window (lease) or the single writer for a term - monotonic operations first with no coordination, and the choice is checked against what who-acts-on observes |  Blocked by: accesses-declared,who-acts-on |
| 70 | **A skin measured: an s-expression printer and parser over rust-analyzer's lossless tree, round-tripped on our own Rust crates - share of files back byte for byte, comments included, and every construct it cannot spell** (`skin-round-trip-measured`) | research/a-program-composition/2026-12-07/skin_round_trip.rs passes, then the count over our crates is recorded as a measure |  |
| 71 | **On a SoC with fabric beside its cores (PYNQ-Z2 at 129 USD with openXC7 first; Kria if published latencies matter more than open tools): the fabric writes a change into a cache line over ACP and wakes a core sleeping on it with WFE - measured against cpu-told-measured** (`soc-fabric-tells-core`) |  | the author's word: a board is his decision and his purchase Blocked by: cpu-told-measured |
| 72 | **Measure how many states on this machine have more than one actor, and more than one writer, at once - the size of what a view of all would have to choose for** (`states-with-many-writers`) | a measure on the author's desktop: how many files and shared mappings have more than one process acting on them at once, how many with more than one writer, read from /proc, with the command |  |
| 73 | **lab-tools: what a running program holds - its descriptors, sockets, shared mappings and memfds - read as rows (program, surface, kind, target) first through osquery's process_open_files, process_open_sockets and process_memory_map, Rust only where it lacks; drift against declared doors is a query** (`surfaces-held-is-a-table`) | tad q on one lab machine lists a service's held surfaces beside its declared doors, and names one held but undeclared |  |
| 74 | **Measure the symptoms beyond one machine: Repology's per-project counts from a network that reaches it, and the same counts on a Debian and a Fedora image** (`symptoms-measured-on-a-second-distro`) |  |  |
| 75 | **lab-tools: systemd's units, users, groups, the kernel and mounts read live as rows in a declared shape - first through osquery's tables (osqueryi --json), never parsed from text and never stored** (`systemd-answers-as-a-table`) | the table running of research/the-os-described-as-data/2026-12-07/probe/joins answered on the lab machine by osqueryi --json select id as unit, active_state as active from systemd_units, and tad check there passes |  Blocked by: tad-joins-another-owners-answer |
| 76 | **lab-tools: the systemd crate renders each actor's bindings into its unit's view (BindReadOnlyPaths, TemporaryFileSystem, ExtensionImages, DynamicUser, sockets) and rebinds live with systemctl bind** (`systemd-renders-the-actor-view`) | research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs passes on the lab machine, run by its keeper as root: a need rebound while the actor runs changes what it sees, same PID |  Blocked by: actor-view-is-a-table,needs-bound-to-providers,os-declared-rows-rendered-by-their-owner |
| 77 | **tad and ikb: a base says it does not commit table pages - a key in tad's base config, tad render honours it, ikb's after-record render follows, tad.yml checks only that render succeeds** (`table-pages-off-by-key`) | in one-research with the key set, ikb decision ... leaves no docs/*.md behind and CI passes | ikb's owner asks tad-engine's lane (carried by ikb's docs-pages-rendered-in-ci); the Top routes |
| 78 | **tad-engine: a declared view - a named, possibly recursive SQL view that queries and reference rules use like a table** (`tad-declared-views`) | a test to write in tad-engine: a view wanted_by (recursive) declared beside the tables; a named query selects from it, and a reference rule may point into it; tad check fails when the view's SQL fails |  |
| 79 | **tad-engine: read a row nested with what it refers to (pull), and list what refers to it (inbound), from the declared reference rules alone** (`tad-pull-and-inbound`) | a test to write in tad-engine over research/the-os-described-as-data/2026-12-07/probe/joins: tad pull --id sshd --depth 2 gives sshd with its host walleye and its wanted units nested; tad pull --id walleye --inbound lists sshd and network-online - with no query written for either |  Blocked by: tad-reference-in-a-list |
| 80 | **tad-engine: a reference rule over a list field checks each element and names the one that names nothing** (`tad-reference-in-a-list`) | research/the-os-described-as-data/2026-12-07/probe/dangling-list: tad check exits 1 with exactly one problem, naming u-missing (2026-12-07, tad 0.8.0: 2 problems, comparing the lists' whole text, neither naming u-missing); and in research/the-os-described-as-data/2026-12-07/probe/joins the wants lists pass |  |
| 81 | **Apply the four checks - print, ask, step, add not hide - to every layer one proposes (tad rows, the owner crates that render them, argenv's doors, the actor view, the os-data reader) before it is built; a layer that fails one is redesigned or not made** (`the-four-checks-on-ones-layers`) | a row per layer of one's design with the four checks answered and evidence; none failing 'add, not hide' |  |
| 82 | **linux-phone-oco: what waits on the author - his word, authorship, sign-off, go - is one ordered view the author opens, so the narrowest gate of give-back is seen and spent first** (`the-narrowest-gate-is-seen`) | a query in linux-phone-oco's docs base that lists every upstream item and backlog item waiting on the author, oldest first, with what each would unblock; 20 items on 2026-12-07 |  |
| 83 | **Check the tree's coverage by counting: every name of the twelve lists (about 700 - syscall classes, portals, Android groups and HALs, WASI, FIDL families, web APIs, systemd groups, Wayland protocols, freedesktop specs) tagged with a need; an untagged name is a gap** (`the-tree-checked-by-count`) |  |  |
| 84 | **walleye: does our mainline kernel config enable user namespaces, Landlock and KVM - read from the kernel pack's config, no device change** (`walleye-kernel-has-actor-views`) | the three CONFIG values read from the built config and recorded with the day and the build they came from |  |
| 85 | **argenv: given a program's declared needs, ask the distro which provider answers each and what the program would duplicate - the distro speaking to the developer before acting** (`what-would-i-duplicate`) | a test in argenv: a need the distro provides and the program also carries is reported as a duplicate, with the provider |  Blocked by: argenv-declares-needs,bundled-copies-are-a-query |
| 86 | **lab-tools: the os-data reader answers who acts on a state now - each open with its mode, each lock and waiter, each watch and mapping of one path, with pid and program, read from /proc/locks and /proc/PID/fd, fdinfo and maps; since and why said not known, never parsed from lsof** (`who-acts-on`) | research/event-based-model/2026-12-07/who_acts_on.rs |  Blocked by: surfaces-held-is-a-table |
| 87 | **ideal-agent: a worktree ends when its change lands - 26 of one-research's, all clean and merged, were left under the worktree home on 2026-12-07** (`worktrees-end-on-land`) | after land, git worktree list no longer shows the worktree the change came from | the Top passes it to ideal-agent's builder (land, or the patrol's round) |

Ask: `tad q next`

</details>

<details><summary>The decision as recorded, whole</summary>

**One is the typed join among owners of facts over mainline Linux - one owner per fact, asked in a declared shape, referred to by identity, programs as views - not a new kernel, store or language** (`2026-12-02-one-is-the-join-among-owners`, 2026-12-02)

What the one system is. One is the machine's facts and relations as one typed whole that can be asked: every fact has one owner that answers for it in a declared shape; owners refer to each other by identity, never by a name, a path or a version typed as text; a program - a test, a check, a report, a build step, an agent's question - is a view over the union of owners, kept true as facts change; and files (unit files, images, pages, patches, a command's text) are renderings produced from it, never read back to learn what the system is. One whole, not one store: the union is made by joins between owners left where they are. The kernel under it stays mainline Linux, whose own typed data (devicetree bindings, BTF, netlink specs) is one more owner. This is the author's sentence - one machine, one program, cohesive typed data with real relations, programs as views - reached from where we stand rather than from an empty disk.

Which of its parts already exist among ours. tad and ikb: typed rows, keys, references and named queries inside a base - the store and the asking. osfact: the composed system typed - parts, composition, the init adapter, package formats, which run proved a part. git-rhizoid: the edges between repositories and each pin's one mover. The tools table (docs): the catalogue of owners - who holds which facts and how to ask. rust-ide-one: Rust's own typed graph as the way agents and the author work on code. rhizome: identity by structure for code, imagined whole - the far end of the same road. ideal-agent's shell-logic and the patrol's drift round: the beginning of the measure. What none of them has, and no system read in the world has either: the join - an owner's answer in a declared shape that another owner can check and refer into.

The next steps, few, each paying on its first use (backlog, by rank; each is its lane's to take, passed by the Top Coordinator): 1 osfact-answers-in-a-declared-shape (lab-tools: the lane's own open items ranked first, the answer's shape declared - the first owner made askable); 2 tad-joins-another-owners-answer (tad-engine: a table that is another owner's answer, a reference into another base - the join itself); 3 tools-table-is-the-catalogue-of-owners (docs: ask becomes a checked command, no version written in a row); 4 one-service-declared-once (lab-tools: one declaration rendered per init); 5 one-joins-shrink (ideal-agent: the measure, recorded each drift round). Later, blocked on 2: device-facts-as-rows.

The measure. measures holds one count per place, day and kind; tad q shrinking gives first, latest and change per lane. Kinds: logic-shell and shell-total (ideal-agent shell-logic; baseline 2026-12-02: google-walleye-lab 202 of 223, docs 35 of 37, surya-lab 28 of 33, lab-tools 24 of 30, ideal-knowledge-base 20 of 24), model-rederived (walleye 15, from a recorded reading), version-copies and name-joins (no counter yet: not known yet, never zero). The direction works if these fall lane by lane while the lanes' own proofs keep passing; a falling count beside a failing lane is not progress.

The failing test. The proofs named on steps 1 and 2 are the tests the direction needs; both fail today (no host test can ask osfact; tad refuses nothing about another base). They belong in the suites of lab-tools and tad-engine, which this research may not write: each row carries its proof for its lane to put in its suite first.

**Why.** Our own records: 39 of 47 pains of three weeks are a fact that existed and could not be asked, so a string or a copy stood in, and the strongest sit at a join between two tools each typed inside (research retrospective-pains-2026-11-10-to-12-02). The world: 106 systems read from their sources hold every mechanism of one, each inside its own boundary, strings at the edge; the join is the piece nobody has (research how-the-pieces-fit, world-operating-systems, world-on-linux, world-code-and-data). Our own earlier thinking: rhizome's one move - replace a guess with a calculation - and its bar, the first user ahead on day one (research our-own-thinking-toward-one). The canon: derive, don't verify; parse, don't validate. The author, 2026-12-02: one machine, one program, cohesive typed data with real relations, programs as views (turn 2026-12-02-research-toward-one); everything we work on is slowly crawling into one system.

</details>

### How we will know it works

Count, on a schedule, how much string glue and how many copies each project still has, so that progress is a number and not a feeling. The first count we have is how much of each project's shell scripting carries real logic - loops, text cutting - that belongs in a proper program asking a proper question.

```mermaid
xychart-beta horizontal
    title "Shell files that carry logic, percent (2026-12-02)"
    x-axis ["google-walleye-lab", "docs", "surya-lab", "lab-tools", "ideal-knowledge-base", "device-template", "rhizoid", "tad-engine", "ideal-agent", "rust-ide-one"]
    y-axis "percent of shell files" 0 --> 100
    bar [91, 95, 85, 80, 83, 60, 50, 50, 33, 33]
```

*What to see: where we start from. The bars should get shorter, project by project; a bar that shrinks while that project's own tests fail is not progress.*

<details><summary>The counts, and how each was counted</summary>

| Place | What was counted | Day | Count | How |
|---|---|---|---|---|
| google-walleye-lab | logic-shell | 2026-12-02 | 202 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| docs | logic-shell | 2026-12-02 | 35 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| surya-lab | logic-shell | 2026-12-02 | 28 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| lab-tools | logic-shell | 2026-12-02 | 24 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| ideal-knowledge-base | logic-shell | 2026-12-02 | 20 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| device-template | logic-shell | 2026-12-02 | 3 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| rhizoid | logic-shell | 2026-12-02 | 2 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| tad-engine | logic-shell | 2026-12-02 | 2 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| ideal-agent | logic-shell | 2026-12-02 | 1 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| rust-ide-one | logic-shell | 2026-12-02 | 1 | ideal-agent shell-logic (plugin 0.3.82) on the whole tree at origin/main; a reader's run, not a recorded drift round |
| google-walleye-lab | model-rederived | 2026-12-02 | 15 | taken from ideal-agent research agents-route-around-the-model (ideal-agent #136, docs #1200): host tests that parse osfa |

A kind with no row has not been counted: not known yet, never zero. Ask: `tad q shrinking`

</details>

## 9. What we will not do now

Just as deliberate is what we leave alone for now. No new operating system kernel: none of the promising ones runs on our phones' chips, and each would need all its hardware support written again. No move to a fully declarative distribution such as NixOS or Guix: neither supports our devices. No single great database for everything: that is exactly how the famous earlier attempts died. And no new programming language, editor or synchronisation machinery until a measured need shows up. Nothing is sent to outside projects without the author's word.

<details><summary>Each road not taken, with its reason and what would reopen it</summary>

Five vectors were weighed; the join among owners over mainline Linux was chosen (certain progress from the first step, no new kernel, nothing asked to move first).

A component or language operating system as the base (Genode/Sculpt, seL4 with Microkit, Fuchsia, Redox, Theseus, Hubris): not now. None was found on a Qualcomm SoC; each needs its own drivers per SoC, which is the work our lanes already do on mainline, twice; Genode alone reached telephony on a phone, by reusing Linux drivers. We take their ideas - the whole declared before it runs, provided-and-required routing as data - not their kernels. Reopen if mainline bring-up on our devices is complete and a kernel with typed isolation serves a need Linux cannot.

Nix or Guix as the base under osfact: not now. Neither covers msm8998 or sm7150 (Mobile NixOS: sdm845, sc7180, a broken msm8953; Guix: no phone work, and a libre-kernel policy that excludes our firmware); either would replace Alpine and Debian a day after the Debian decision; and both are still strings at their edge (bash builders, a bash activation script). We learn NixOS's modular services and Guix's extension graph for osfact's adapter.

Building rhizome's Hypha first (identity for Rust definitions, then everything on it): not now. It cures none of the 47 pains directly - they are system facts, not code definitions - and its own bar (the first user ahead on day one) is not met by a store with nothing joined to it. It stays the far end; question rust-definition-fingerprint asks whether rust-ide-one's graph is where its first step lands.

One general store for everything (one database, an RDF graph, a single image): rejected. WinFS and NEPOMUK died of exactly this - one substrate everything must move onto, performing as well as each thing it replaces; our own evidence chose a copy or a separate home on purpose twice in one day. One owner per fact, joined, not one store.

Also not now, each waiting on evidence: a new language or configuration language (Nickel, CUE - TOML plus Rust types still suffice; rhizome already decided no new language); a Datalog or incremental engine (salsa, DBSP, ascent - until DuckDB recomputing is measured too slow); Trustfall as the query surface (question trustfall-as-the-query-surface); CRDTs and local-first sync (git with one writer per base already answers many writers); a structure editor (rust-ide-one is the editor); a resident fact daemon on the phone such as osquery (question a-running-phone-asked-typed); typed IPC between our tools beyond JSON in a declared shape (varlink, Cap'n Proto, WIT - when two of our tools talk at run time, not before). Nothing goes upstream (Nura's deviceinfo schema, a Trustfall adapter) without the author's word.

</details>

## 10. What is still open

What we do not know yet. These questions are where the next round of research starts; some of them need the author's word rather than more reading.

- Should the picture get its third side - the kind, the variant, this one - so that every answer says which level it speaks of? It would name two of our troubles exactly (variants without their kind; a fact about this one stated of the kind) and it is what osfact already half does with a part, its form per init, and the installed file. *(about: the kind, the variant, and this one)*
- On the running phone, what answers typed? On systemd images varlink (io.systemd.*) and udevadm's JSON export exist; on OpenRC images nothing does. Is a small resident answerer (Talos's resources, osquery's tables) wanted, or is asking at composition enough? *(about: system state as facts you can ask)*
- General systems theory claims laws that hold for systems of any kind, and Bateson wrote of the pattern which connects; neither was read from its own text. Do they state the seven kinds or the eleven questions already, or contradict them? *(about: the model is a raft)*
- Should every connection between things carry how it is known - declared, observed or tested, and under what conditions? Most dependencies in our tools are only declared; a device run that proved a part is the one tested kind we already record. *(about: a hidden relation is a claim until it is tested)*
- The counter-positions say a thing cannot be only its relations: something must anchor it. The practices anchor it in its origin - a birth record, a specimen, a registration. Should 'which one are you' be answered by origin held fast, with names as labels, for every kind of thing we model? *(about: a thing is where its relations meet)*
- 8 of 47 pains are limits and lifetimes nobody owns and the nearer instruction winning - not a matter of types. Does one make them visible enough (every run, lease and leftover a row with an owner), or do they need their own direction? *(about: limits and lifetimes nobody owns)*
- Does the author want our device facts and a typed export offered to Nura's (formerly postmarketOS) deviceinfo_schema.toml? It is the smallest shared vocabulary found; nothing goes upstream without his word. *(about: a schema laid over what already exists)*
- Oberon/A2, Genera, IBM i (from IBM's own documentation) and 9front were not read from a primary source on 2026-12-02. What do they add to the picture, if anything beyond the mechanisms already named? *(about: one)*
- No tool was found that fingerprints Rust definitions by structure and dependencies (rhizome's Hypha phase 3). When rust-ide-one runs rust-analyzer for every agent, is its graph the place to compute it - rhizome's first step delivered as rows? *(about: identity by content)*
- How does a tad table change shape without editing every row and every reader at once? Cambria's translate-on-read lenses and a buf-breaking style check on tables.toml are the two leads; idealkb's followers already feel it at every release. *(about: changing the shape of living data)*
- Is a dependency graph read from our own Rust binaries' relocations (Theseus's per-section graph) worth having on Linux, outside a single address space? Cheap to try; value unknown. *(about: identity by content)*
- Should the join layer be Trustfall (one schema over tad, osfact, cargo metadata, rustdoc, each behind an adapter; a tad adapter could go upstream) rather than DuckDB foreign tables? Open: whether it expresses transitive closure, its cost on 10^5 rows, one main maintainer. *(about: adapters, not import)*
- Where in our work is removing or rolling back treated as installing played backwards - package removal, a pin moved back, a schema change undone - and what did the ground already change in between? *(about: causes run in circles, and undoing is not doing backwards)*
- The completeness test found kinds and questions that archives, libraries, museums, trade standards and the old lists have and ours lack. Which belong in ours? Strongest candidates: a time-span and a name as kinds of thing; when (and when learned), how much in what unit, and what is it called as questions. *(about: every thing can answer for itself)*
- What does each of our phones consist of beneath what Linux is shown - which processors, which fixed code, which per-unit values - and which of it can be asked at all? *(about: layers are weak coupling, not walls)*
- The reasons are in no artifact. Is recording the author's turns and decisions with the work (as now) enough to answer 'why' for a part later, or does each part need its reasons attached where it is made? *(about: the reasons stay in people)*
- For the facts our tools ask today (which kernel, which init, which panel, which run proved a part): at which stage is each known, and which of them do we now type by hand at a later stage? *(about: baked is a matter of when, not of what)*
- Is the join among owners of facts a Datalog over facts in Rust (ascent, differential-dataflow) - Datomic's model without its JVM - or do tad's typed tables and named queries already hold it; and what does an owner's live state look like as facts? *(about: one owner per fact)*
- Should every program run as an isolated actor that sees an ordinary FHS and declares what it takes from other actors - each input real, a mock, a pinned version, or changed live - so the OS manages all software one way; and has someone built it already? *(about: one)*
- Is most software bloat and mess - duplicated libraries, language package managers beside the distro, curl-pipe-sh, containers around the distro, drift, one-off scripts - caused by one split in how people think, the separation of responsibilities that lets a developer ignore the OS, distro and stack beneath; or is that split a necessary division of labour whose fault is missing contracts between layers; and what would make one system with preferences as options, and a distro that speaks for itself to developers? *(about: one)*
- Should a program's needs be declared once (one's decision 2026-12-07-needs-declared-once-made-true-by-their-owners) or computed from what it actually uses (the rhizome's calculation, raised in idea-koyaanisqatsi) - or the declaration checked against the computed closure, and who owns each? *(about: one)*
- (event-based-model) Are our own owners - practice 47 (one owner per fact, others ask it) and the keeper (the only session that changes a device, serving its queue under a lease) - the workaround the author names, made because no one could see the whole, or the outcome a view of all would choose? Weighed 2026-12-07 (sharing-chosen-from-all-2026-12-07): the keeper is a single writer where writes conflict (a reboot, a flash), bounded by a lease and with a visible queue - closer to a chosen outcome - but fixed in advance, never re-chosen, and those waiting are not told when their turn comes; practice 47 guards against copies that drift (17 of 47 pains), which is about one truth, not about who may act, yet others ask the owner rather than being told. Not settled: the author's word on whether he means these too. *(about: one)*
- Is a one-off - a change or act with no owner, no end and no record - a destructive habit that costs its maker and others soon after, as our own records show; what separates it from a legitimate try; and what does one already do against it and what is missing?
- How can Rust itself alter the lowering chain at each stage - tokens and the lossless tree, AST and expansion, HIR, THIR, MIR, the codegen backend, LLVM IR and its passes, machine code, the linker, the binary: what hook, stable or nightly, who uses it, can a Rust program read and write it - and where would a per-machine adapter be chosen?
- Where along Rust's lowering chain does a graph like the rhizome's already live - definitions linked by what they use - how can our Rust program hold each such graph as live data in its own process, and how does the whole pipeline come into the project as rhizoid cuttings and prebuilt crates so a small change rebuilds little? *(about: the lens (a way of working))*
- nini, name is not identity: can a thing be known by an id alone - a counter, enumerated in sequence, loaded into a hash map - with names only a convenient way to reach it, and how does it apply first to directories: the id's alphabet and width, the vocabulary file, the nini command declared with argenv, a small navigator, and what it asks of argenv? *(about: nini (name is not identity))*
- How does nini apply to code - identifiers of a program as ids in a hash map with names a vocabulary beside them, as Unison does by hash - and where along the lowering chain would such a vocabulary live? The author, 2026-12-08: it depends on the structure the file is used in, so that structure is adapted to have a notion of nini; for Rust it is a research of its own, with the IDE accounted for (a language without its IDE is not a language) - later. *(about: nini (name is not identity))*
- When two machines (or two clones synced by git) each add to the same directory's vocabulary, both counters give the same next id: is a level's counter owned by one machine, split by a prefix per machine, or merged by renumbering one side - and what does a merge of nini.edn look like? *(about: nini (name is not identity))*
- What happens when every abbreviated name in one of our kernel drivers is spelled out in full under a frame like the agents' ABBR--role--domain--purpose (the first part the abbreviation of the rest): does the compiled code stay the same, what changes for its readers, and which frame of groups fits every kind of name in code and describes itself? *(about: nini (name is not identity))*
- Seen from where one-research stands on composition, the lowering chain and THE ONE / rhizome, what are Racket, DrRacket and Scribble: Racket's lowering chain stage by stage and what a program reaches of it, its runtime (Chez Scheme, GC, places, futures, custodians) against the JVM, rustc's code and the other Lisps, why Racket and above all DrRacket are slow (nature or fixable), which DrRacket features touch our notions (binding arrows, module graph, no file navigation, macro stepper, #lang per file), Scribble against tad/ikb by their natures, and where language-oriented programming already is what we are discovering
- In the overview's web, would a thing's line appearing under its name as one zooms in, with every box staying where it is, help a reader more than opening the thing's own picture?
- Would the pace serve better as one value every agent reads, kept with the author's words that set it, than as a sentence each agent remembers?
- How often do two branches change the same row of a base, and in different fields? Only that count says whether a merge by field is worth building.
- What are the few general verbs for shaping an idea (join, split, pin, branch, merge ...), and do our relations between the parts of an idea already hold them?

Ask: `tad q questions`

---

How this stands for those working on it: `tad q about --subject one`. The readers' reports behind the findings, whole: [research/one/2026-12-02/](research/one/2026-12-02/README.md). The research pages, each composed whole from the rows: [docs/composed/](docs/composed/README.md). Every table, as a page on your own machine: `tad render` writes one per table into docs/.

