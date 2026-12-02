# Toward one

**The problem.** Every working computer system is built from parts that are each well made inside - a package manager, a service manager, a build tool, a database - and that talk to each other in plain text: file names, version numbers, lines of output that the next program cuts apart again. Each part knows things precisely; between the parts that knowledge is flattened into strings and rebuilt by guesswork. Most of the daily friction of running software comes from those seams, not from the parts: a script that breaks when some output changes its wording, a version updated in one place and forgotten in three, a setting nobody can trace to its origin. Anyone who has kept a server, a build or a phone alive has met it.

**The idea.** The idea we call one is to treat a machine as what it is: one system. Its facts - what is installed, what runs, what depends on what, what was tested and by whom - are kept as checked, connected data that can simply be asked, the way a program written in a strict language knows its own structure. Programs then become different views of that one body of knowledge. Files become something the system prints, not something it runs on.

**What we do next.** We do not begin by building a new operating system. We begin at the seams. Make each tool we already have able to answer for what it knows, in a fixed and checked form. Let one tool point at another's facts instead of copying them. And count, round after round, whether the string glue shrinks. Our own project - bringing mainline Linux to phones - is the test bed, and its troubles of the last three weeks are the evidence in this document.

---

*How to read this. Every part opens in plain words, with the world's experience first and ours as the live example. The evidence follows, folded under a line you can open: 47 troubles of our own, 106 systems of the world, 262 sources each with the day it was read. Nothing here is written by hand: the page is printed from the research database (`tad q overview`, 2026-12-02).*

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
| **One owner per fact** | Every fact has exactly one place that holds it and answers for it; everywhere else it is asked for or derived, never written again. One whole does not mean one store. | git-rhizoid | [Don't repeat yourself (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself); [Single source of truth (Wikipedia, secondary source)](https://en.wikipedia.org/wiki/Single_source_of_truth) |
| **Each step pays on day one** | Every step toward one must leave its first user better off at once, alone - rhizome's bar. No step asks everything to move first. | shell-logic and the drift round | [[Nepomuk] Nepomuk in 4.13 and beyond](https://mail.kde.org/pipermail/nepomuk/2013-December/004858.html); [Update to the Update (WinFS team blog)](https://learn.microsoft.com/en-us/archive/blogs/winfs/update-to-the-update) |
| **Programs are views** | A test, a report, a check, a build step is a question asked of the whole and kept true as it changes - the author's 'different views, different states, and functions that relate in the same one'. | tad and ikb |  |
| **Owners refer to each other by identity** | A fact in one owner points at a fact in another through a checked reference - an id that must exist there, or a fingerprint of the thing - not through a name, a path or a version typed as text. | rhizome |  |
| **Text is a rendering** | Unit files, images, pages, patches and command output are produced from the typed whole, from the same code path as its data form; nothing reads them back to learn what the system is. | nothing yet | [libxo: Introduction](https://libxo.readthedocs.io/en/latest/intro.html) |
| **The whole is known before it runs** | What is in the system - parts, services, who reads what, what was proven - is declared and checked in one place before anything boots, so that a gap is refused at composition, not found on the device. | osfact | [Snowflake Server](https://martinfowler.com/bliki/SnowflakeServer.html); [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/) |

Ask: `tad q notions --kind property`

</details>

## 4. A wider view: not only computers

Nothing in the last two parts is really about computers. A thing that cannot say where it came from or what depends on it is as familiar in a valley, a company or a family as in a machine. People have thought hard about this for a very long time - about things that are what they are only through other things, about connections that stay hidden until something breaks. So we went to read some of them: a philosopher who built a whole logic out of how notions pass into one another, another who asked what a tool is, and a tradition two and a half thousand years old that says nothing has a being of its own. And one piece of field science, about wolves and rivers. We asked of each a single thing: what does it sharpen, correct or warn of in our picture?

### The wolves and the rivers

The wolves first, because the story is famous and the truth is better than the story. In the early 1900s wolves were removed from a mountain valley. With no wolves, elk grazed the streamsides bare. Without willows to slow the floods and hold the banks, the streams cut deeper and wider and lost touch with their floodplains: an animal that never touches the water had been holding the river in shape. That part is measured. The part everyone repeats - that bringing the wolves back in 1995 brought the rivers back - is still argued over by the scientists themselves: in some places the willows returned, in many they did not, because meanwhile the beavers had gone, the streams had cut down and the water had sunk out of reach. Two lessons in one valley: the connection that matters can run through four kinds of thing and be invisible in each; and what was undone by taking something away is not redone by putting it back.

<details><summary>What the studies measured, what is disputed, and where it was read</summary>

| | What it says | How it is known | Read from |
|---|---|---|---|
| **A stream that flooded every three years, then every thirty** | In the Gallatin the flow needed to fill the channel returned every 3.1 years in the control reach against 32.4 and 10.6 years in the browsed reaches: gradual loss of streamside plants ended in a channel of a different kind, cut off from its floodplain. | Stems slow the flow and trap sediment; roots hold the banks. | [River channel dynamics following extirpation of wolves in northwestern Yellowstone National Park, USA (Earth Surface Processes and Landforms)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/gallatin_river_channels_bescheta_ripple_2006.pdf) |
| **Removal and restoration are not mirror images** | With predators gone, beaver-willow streamsides turned to grassland; beavers left, streams cut down, the water table fell. That state stabilised and resisted return after the predators were back, because the relation that would carry the effect back no longer stood. | An alternative stable state; hysteresis. | [Apex predators not a quick fix for restoring ecosystems, 20-year CSU study finds (ESA press release on Hobbs et al. 2024, Ecological Monographs; secondary)](https://esa.org/blog/2024/02/07/apex-predators-not-a-quick-fix-for-restoring-ecosystems-20-year-csu-study-finds/); [Flawed analysis invalidates claim of a strong Yellowstone trophic cascade after wolf reintroduction: A comment on Ripple et al. (2025) (Global Ecology and Conservation 63, e03899)](https://www.npshistory.com/publications/yell/gec-v63-2025.pdf); [Trophic cascade (Wikipedia; secondary)](https://en.wikipedia.org/wiki/Trophic_cascade) |
| **Wolves, elk, willows and river channels: the removal** | After wolves were removed from the upper Gallatin in the early 1900s, elk browsed the streamsides and willow was lost; willow cover was 85 percent above the elk winter range against 26 and 5 percent within it. Channels widened or cut down and lost connection with their floodplains. The authors call it, to their knowledge, the first link from a large carnivore to a floodplain and channel. | A trophic cascade: an indirect effect running down a food web. | [River channel dynamics following extirpation of wolves in northwestern Yellowstone National Park, USA (Earth Surface Processes and Landforms)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/gallatin_river_channels_bescheta_ripple_2006.pdf) |
| **Wolves restored: how strong, how general** | Agreed: since the 1995-96 return woody plants have grown taller in some places and not others. Contested: how strong and general the response is, and how much is due to wolves as against cougars, bears, hunters, bison and water. A twenty-year experiment found a relatively weak cascade; a 2025 claim of a very strong one was answered by a comment calling its measure circular. The famous film gives the chain without caveat. | Correlation over time, then manipulation and controls; chosen photographs show that a thing occurs, not how strong it is. | [Riparian vegetation recovery in Yellowstone: The first two decades after wolf reintroduction (Biological Conservation 198)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/Beschta_Ripple2016.pdf); [Apex predators not a quick fix for restoring ecosystems, 20-year CSU study finds (ESA press release on Hobbs et al. 2024, Ecological Monographs; secondary)](https://esa.org/blog/2024/02/07/apex-predators-not-a-quick-fix-for-restoring-ecosystems-20-year-csu-study-finds/); [Flawed analysis invalidates claim of a strong Yellowstone trophic cascade after wolf reintroduction: A comment on Ripple et al. (2025) (Global Ecology and Conservation 63, e03899)](https://www.npshistory.com/publications/yell/gec-v63-2025.pdf); [How Wolves Change Rivers (Sustainable Human; video page with transcript)](https://sustainablehuman.org/stories/how-wolves-change-rivers/) |

</details>

### What the reading gave

Ten things came of the reading. The first four say, from far outside computing, that the picture in part 2 is sound. The next three change it. The last three are cautions.

```mermaid
flowchart LR
    t_hegel["Hegel"] --> i_relations_make_the_thing(["A thing is where its relations meet"])
    t_hegel["Hegel"] --> i_the_ground_shows_in_the_thing(["What holds a thing up does not show by itself - and yet it is nowhere else"])
    t_hegel["Hegel"] --> i_process_before_thing(["Things are slow processes"])
    t_hegel["Hegel"] --> i_kind_variant_and_this_one(["The kind, the variant, and this one"])
    t_hegel["Hegel"] --> i_causes_loop_and_undoing_is_not_reversing(["Causes run in circles, and undoing is not doing backwards"])
    t_hegel["Hegel"] --> i_enough_of_a_little_is_something_else(["Enough of a little becomes something else"])
    t_hegel["Hegel"] --> i_the_gap_between_wish_and_what_is(["The gap between what should be and what is does the work"])
    t_hegel["Hegel"] --> i_the_model_is_a_raft(["The model is a raft"])
    t_heidegger["Heidegger"] --> i_relations_make_the_thing(["A thing is where its relations meet"])
    t_heidegger["Heidegger"] --> i_the_ground_shows_in_the_thing(["What holds a thing up does not show by itself - and yet it is nowhere else"])
    t_heidegger["Heidegger"] --> i_breakdown_reveals(["We see the web only where it tears"])
    t_heidegger["Heidegger"] --> i_the_model_is_a_raft(["The model is a raft"])
    t_buddhism["the Buddhist texts"] --> i_relations_make_the_thing(["A thing is where its relations meet"])
    t_buddhism["the Buddhist texts"] --> i_process_before_thing(["Things are slow processes"])
    t_buddhism["the Buddhist texts"] --> i_the_model_is_a_raft(["The model is a raft"])
    t_zen["Zen"] --> i_relations_make_the_thing(["A thing is where its relations meet"])
    t_zen["Zen"] --> i_the_model_is_a_raft(["The model is a raft"])
    t_ecology["the wolves research"] --> i_the_ground_shows_in_the_thing(["What holds a thing up does not show by itself - and yet it is nowhere else"])
    t_ecology["the wolves research"] --> i_a_hidden_relation_is_a_claim_until_tested(["A hidden relation is a claim until it is tested"])
    t_ecology["the wolves research"] --> i_causes_loop_and_undoing_is_not_reversing(["Causes run in circles, and undoing is not doing backwards"])
    t_ecology["the wolves research"] --> i_enough_of_a_little_is_something_else(["Enough of a little becomes something else"])
    t_neighbour["neighbours"] --> i_relations_make_the_thing(["A thing is where its relations meet"])
    t_neighbour["neighbours"] --> i_breakdown_reveals(["We see the web only where it tears"])
    t_neighbour["neighbours"] --> i_process_before_thing(["Things are slow processes"])
    t_neighbour["neighbours"] --> i_the_model_is_a_raft(["The model is a raft"])
```

*What to see: no insight rests on one tradition alone where it matters most - that a thing is where its relations meet is said by nearly all of them.*

#### What confirms the picture

**A thing is where its relations meet.** We speak as if things came first and then happened to be connected. Look closely and it is the other way round: take away everything a thing depends on, borders on and is used for, and nothing is left to point at. A rafter is a rafter only in a building; a hammer is a hammer only among nails, boards and somebody building.

*Said by:* Hegel (Something and other; limit, The thing and its properties, Whole and parts; force and its expression); Heidegger (Equipment and the whole of involvements); the Buddhist texts (Dependent origination, Emptiness of own-being; the two truths); Zen (Dogen: forgetting the self); neighbours (The Yoneda lemma).

**For us.** Our first question - which one are you - is not separate from the others. A name is a label people agreed on; what makes a thing this thing is what it is made of and what it rests on. That is the idea our earlier design, rhizome, had for program code: identify a thing by a fingerprint of itself and everything beneath it. It should hold for every kind of thing, not only code.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Something and other; limit** | Something and its other are both somethings and both others. A something has its being-in-itself and its being-for-other, each containing the other; an in-itself stripped of all relation is an empty abstraction. The limit is common to both: through it the something is what it is, and there it also ends. | From determinate being; passes into finitude, limitation and the ought. | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Determinate Being: Something, Finitude, Limitation and the Ought](https://www.marxists.org/reference/archive/hegel/works/hl/hl109.htm) |
| Hegel | **The thing and its properties** | A thing has properties; made independent they become matters, and the thing is then only their outward combination. The thing is this contradiction and so is appearance. The model fails for organisms, whose parts subsist only in their union. | From ground and existence, a network of existents each ground and consequence of others; passes into appearance. | [Hegel, Encyclopaedia Logic - Doctrine of Essence, Essence as Ground of Existence (par. 112-130)](https://www.marxists.org/reference/archive/hegel/works/sl/slessenc.htm) |
| Hegel | **Whole and parts; force and its expression** | Parts are parts only through the whole, and dividing the whole destroys it: limbs are what they are only in the living body. Force explains only by naming what it should explain, and needs something outside to call it forth. | Passes into inner and outer. | [Hegel, Encyclopaedia Logic - Appearance (par. 131-141)](https://www.marxists.org/reference/archive/hegel/works/sl/slappear.htm) |
| Heidegger | **Equipment and the whole of involvements** | A piece of equipment is defined by its involvements: with what, in what, in order to what, toward what. A hammer is for hammering, for making fast, for shelter. These references form a whole that rests on a for-the-sake-of-which, a way for someone to be. A world is such a whole. (Read through a secondary source.) | Readiness-to-hand is prior; presence-at-hand is derived from it. | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
| the Buddhist texts | **Dependent origination** | The short formula: when this is, that is; from the arising of this, that arises; when this is not, that is not. Twelve links run from ignorance to aging and death, and cessation runs the same chain. | Not-self and impermanence follow from it. | [Bodhi Sutta: Awakening (3) (Ud 1.3)](https://www.accesstoinsight.org/tipitaka/kn/ud/ud.1.03.than.html) |
| the Buddhist texts | **Emptiness of own-being; the two truths** | What arises dependently is called empty: it lacks own-being, an inherent self-sufficiency caused by nothing else. Emptiness is not non-existence; things with fixed natures could neither change nor relate, so emptiness is what makes arising possible. Names are dependent designations. The ultimate is taught only by relying on convention. (Verses read as cited in secondary sources.) | Emptiness is itself not a thing to hold: a corrective, put down after use. | [Nagarjuna (Internet Encyclopedia of Philosophy; secondary)](https://iep.utm.edu/nagarjun/); [Nagarjuna (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/nagarjuna/); [Mulamadhyamakakarika (Wikipedia; secondary, quoting Garfield 1995)](https://en.wikipedia.org/wiki/M%C5%ABlamadhyamakak%C4%81rik%C4%81) |
| Zen | **Dogen: forgetting the self** | To study the way is to study oneself; to study oneself is to forget oneself; to forget oneself is to be made real by the myriad things. (One passage read, in translation.) | Practice and realisation are not two. | [Dogen (Wikiquote; Genjokoan excerpt in Paul Jaffe's 1996 translation)](https://en.wikiquote.org/wiki/D%C5%8Dgen) |
| neighbours | **The Yoneda lemma** | In category theory two objects are the same, up to isomorphism, exactly when their relations to all other objects are the same: an object is told apart by its relations alone. A theorem, not a view. |  | [Yoneda lemma (nLab)](https://ncatlab.org/nlab/show/Yoneda+lemma) |

Ask: `tad q teachings --feeds relations-make-the-thing`

</details>

**What holds a thing up does not show by itself - and yet it is nowhere else.** A river's shape does not announce the wolves; a file does not announce the program that wrote it. What holds a thing up is hidden in plain sight. Yet it is not locked away in some inner room: it shows in what the thing does, to anyone who watches long enough. A person is the sum of what they do, not of what they say they intend.

*Said by:* Hegel (Appearance; inner and outer, Ground; existence as a network of grounds); Heidegger (Truth as unconcealment); the wolves research (Wolves, elk, willows and river channels: the removal).

**For us.** Two consequences. Hidden relations are the normal case, so the questions where from, why and what do you touch will never answer themselves - something has to bring them out. And the surest answer is what a thing was seen to do, not what its description claims: which files a program actually opened says more than its manual.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Appearance; inner and outer** | Essence must appear and is not behind appearance. The outer has the same content as the inner; what is only inner is thereby only outer. A person is the series of their acts, not their professed intentions. | From whole and parts and force and its expression; inner and outer collapse into actuality. | [Hegel, Encyclopaedia Logic - Appearance (par. 131-141)](https://www.marxists.org/reference/archive/hegel/works/sl/slappear.htm) |
| Hegel | **Ground; existence as a network of grounds** | Ground is the unity of identity and difference; a bare sufficient ground is formal, since grounds can be found for anything. What exists is an indefinite network of existents, each both ground and consequence of others. | From identity, difference and contradiction; passes into the thing. | [Hegel, Encyclopaedia Logic - Doctrine of Essence, Essence as Ground of Existence (par. 112-130)](https://www.marxists.org/reference/archive/hegel/works/sl/slessenc.htm) |
| Heidegger | **Truth as unconcealment** | Before a statement can be correct, a field must be open in which things show up at all. Every such opening also withholds other possibilities and conceals that it does. Heidegger later conceded that calling this 'truth' misleads. (Read through a secondary source.) | Propositional truth depends on it. | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
| the wolves research | **Wolves, elk, willows and river channels: the removal** | After wolves were removed from the upper Gallatin in the early 1900s, elk browsed the streamsides and willow was lost; willow cover was 85 percent above the elk winter range against 26 and 5 percent within it. Channels widened or cut down and lost connection with their floodplains. The authors call it, to their knowledge, the first link from a large carnivore to a floodplain and channel. | A trophic cascade: an indirect effect running down a food web. | [River channel dynamics following extirpation of wolves in northwestern Yellowstone National Park, USA (Earth Surface Processes and Landforms)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/gallatin_river_channels_bescheta_ripple_2006.pdf) |

Ask: `tad q teachings --feeds the-ground-shows-in-the-thing`

</details>

**We see the web only where it tears.** While a tool works you look through it at the job. The moment it breaks you see the tool - and, behind it, everything it silently depended on. A flat tyre shows you the whole business of roads, spares and garages. Breakdowns are how hidden connections introduce themselves.

*Said by:* Heidegger (Breakdown, The they); neighbours (Actor-network theory).

**For us.** This is why reading back our own troubles was the right way to begin: each one showed a connection that had been carrying weight unseen. It also says what a cure must feel like. A model you have to stop and consult is already a broken tool; asking must be part of the smooth doing, or people and agents will keep working around it.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Heidegger | **Breakdown** | In skilled use the tool is transparent. When it breaks, goes missing or is in the way it is noticed - still relative to the interrupted task - and the surrounding involvements, the world, come into view. (Read through a secondary source.) | The passage from ready-to-hand toward present-at-hand. | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
| Heidegger | **The they** | The anonymous norm of what one does is the source of shared intelligibility - and of doing things because that is how they are done. (Read through a secondary source.) | Tied to fallenness: absorption in what everyone does. | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
| neighbours | **Actor-network theory** | Everything exists in shifting networks of relationships, human and non-human alike. A network passes as one thing until it fails - the car and its engine - and relations must keep being performed or they dissolve. (Read through a secondary source.) |  | [Actor-network theory (Wikipedia; secondary)](https://en.wikipedia.org/wiki/Actor%E2%80%93network_theory) |

Ask: `tad q teachings --feeds breakdown-reveals`

</details>

**Things are slow processes.** A mountain is a very slow event. Whatever looks fixed is something still happening, or the trace of something that happened. Whatever begins also ends - its end is part of what it is, not an accident that befalls it later.

*Said by:* Hegel (Becoming; finitude); the Buddhist texts (Not-self and impermanence); neighbours (Whitehead: actual occasions).

**For us.** A file is what a program left behind; an installed system is a build that stopped. So when it began, what keeps it and when it ends belong to every thing, as much as its name does. Our 'thing at rest' and 'thing that runs' are one thing seen at two speeds, and a stale thing is one that kept its name after what held it up had gone.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Becoming; finitude** | Pure being is wholly empty and so is nothing; their truth is becoming, the first concrete thought. Finite things are not merely limited: ceasing to be belongs to their nature, their beginning already contains their end. | Becoming settles into determinate being; finitude passes into the ought and the infinite. | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Determinate Being: Something, Finitude, Limitation and the Ought](https://www.marxists.org/reference/archive/hegel/works/hl/hl109.htm) |
| the Buddhist texts | **Not-self and impermanence** | Each of the five aggregates is declared not self: it cannot be commanded, and what is inconstant is not fit to be regarded as mine. The texts read say 'not self' of each aggregate; they do not assert 'there is no self', and reject the charge of teaching annihilation. | Passes into disenchantment and release through not clinging. | [Alagaddupama Sutta: The Water-Snake Simile (MN 22)](https://www.accesstoinsight.org/tipitaka/mn/mn.022.than.html); [Anatta-lakkhana Sutta: The Discourse on the Not-self Characteristic (SN 22.59)](https://www.accesstoinsight.org/tipitaka/sn/sn22/sn22.059.than.html) |
| neighbours | **Whitehead: actual occasions** | Reality is made of process-like occasions, not enduring substances; each occasion is constituted by how it takes in what came before. To treat a bit of matter as simply located is to mistake an abstraction for the concrete. (Read through a secondary source.) |  | [Alfred North Whitehead (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/whitehead/) |

Ask: `tad q teachings --feeds process-before-thing`

</details>

#### What changes it

**The kind, the variant, and this one.** There is the song, there is a recording of it, and there is this one playing now. Ask a question about one level and answer it at another, and you get nonsense: 'the song is scratched'. Each level needs the other two to mean anything, and the kind is not just what the instances happen to have in common - it is what produces them.

*Said by:* Hegel (Universal, particular, individual; the syllogism).

**For us.** This is a third side to our picture, beside the kinds of thing and the questions. A service as such, its form for one service manager, and the copy running on this phone are three levels of one thing. Two of our troubles are level mistakes: writing the service twice is having the variants without the kind; copying a version into a test is stating a fact about this one as if it were about the kind.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Universal, particular, individual; the syllogism** | The concept is a whole in which each moment is the whole. The true universal is not a common feature but particularises itself; the individual is the return of both. Every judgment says the individual is the universal. In the syllogism each of the three takes the middle in turn, each mediating the other two. | From reciprocity; completed mediation becomes the object. | [Hegel, Encyclopaedia Logic - The Judgment (par. 171-180)](https://www.marxists.org/reference/archive/hegel/works/sl/sljudge.htm); [Hegel, Encyclopaedia Logic - Doctrine of the Notion, Subjective Notion (par. 160-170, 193)](https://www.marxists.org/reference/archive/hegel/works/sl/slsubjec.htm); [Hegel, Encyclopaedia Logic - The Syllogism (par. 181-192)](https://www.marxists.org/reference/archive/hegel/works/sl/slsyllog.htm) |

Ask: `tad q teachings --feeds kind-variant-and-this-one`

</details>

**A hidden relation is a claim until it is tested.** That one thing shapes another is easy to believe and hard to know. It is suggested by things changing together, tested by changing one on purpose and by comparing with a place left alone - and even then it is true here, under these conditions. A striking picture shows that something can happen, not how often or how strongly.

*Said by:* the wolves research (Wolves restored: how strong, how general).

**For us.** Every connection in our picture should carry how it is known: declared by someone, observed happening, or tested. Most of what we call dependencies are only declared. And our own counts deserve the same suspicion: a number worked out from another number is not a second piece of evidence.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| the wolves research | **Wolves restored: how strong, how general** | Agreed: since the 1995-96 return woody plants have grown taller in some places and not others. Contested: how strong and general the response is, and how much is due to wolves as against cougars, bears, hunters, bison and water. A twenty-year experiment found a relatively weak cascade; a 2025 claim of a very strong one was answered by a comment calling its measure circular. The famous film gives the chain without caveat. | Correlation over time, then manipulation and controls; chosen photographs show that a thing occurs, not how strong it is. | [Riparian vegetation recovery in Yellowstone: The first two decades after wolf reintroduction (Biological Conservation 198)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/Beschta_Ripple2016.pdf); [Apex predators not a quick fix for restoring ecosystems, 20-year CSU study finds (ESA press release on Hobbs et al. 2024, Ecological Monographs; secondary)](https://esa.org/blog/2024/02/07/apex-predators-not-a-quick-fix-for-restoring-ecosystems-20-year-csu-study-finds/); [Flawed analysis invalidates claim of a strong Yellowstone trophic cascade after wolf reintroduction: A comment on Ripple et al. (2025) (Global Ecology and Conservation 63, e03899)](https://www.npshistory.com/publications/yell/gec-v63-2025.pdf); [How Wolves Change Rivers (Sustainable Human; video page with transcript)](https://sustainablehuman.org/stories/how-wolves-change-rivers/) |

Ask: `tad q teachings --feeds a-hidden-relation-is-a-claim-until-tested`

</details>

**Causes run in circles, and undoing is not doing backwards.** We like chains: this caused that. In living systems the effect acts back on its cause, and both are better understood as two sides of something third. And what was undone by taking a thing away is not redone by putting it back: in between, the ground itself has changed.

*Said by:* Hegel (Causality passing into reciprocity); the wolves research (Removal and restoration are not mirror images).

**For us.** Our picture of where things come from cannot be a tidy family tree; services, settings and data shape each other in circles. And removing something is its own event with its own consequences, not the installation played backwards - anyone who has rolled back an update and found the data already changed has met this.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Causality passing into reciprocity** | The cause is cause only in its effect, and the effect reacts. In reciprocity each side is both, so the distinction empties out. That is not yet enough: to say a people's manners cause its constitution and the constitution its manners explains neither; both must be grasped as moments of a third. | From substance; reciprocity stands on the threshold of the concept. | [Hegel, Encyclopaedia Logic - Actuality (par. 142-159)](https://www.marxists.org/reference/archive/hegel/works/sl/slactual.htm) |
| the wolves research | **Removal and restoration are not mirror images** | With predators gone, beaver-willow streamsides turned to grassland; beavers left, streams cut down, the water table fell. That state stabilised and resisted return after the predators were back, because the relation that would carry the effect back no longer stood. | An alternative stable state; hysteresis. | [Apex predators not a quick fix for restoring ecosystems, 20-year CSU study finds (ESA press release on Hobbs et al. 2024, Ecological Monographs; secondary)](https://esa.org/blog/2024/02/07/apex-predators-not-a-quick-fix-for-restoring-ecosystems-20-year-csu-study-finds/); [Flawed analysis invalidates claim of a strong Yellowstone trophic cascade after wolf reintroduction: A comment on Ripple et al. (2025) (Global Ecology and Conservation 63, e03899)](https://www.npshistory.com/publications/yell/gec-v63-2025.pdf); [Trophic cascade (Wikipedia; secondary)](https://en.wikipedia.org/wiki/Trophic_cascade) |

Ask: `tad q teachings --feeds causes-loop-and-undoing-is-not-reversing`

</details>

#### What cautions

**Enough of a little becomes something else.** Water gets warmer and warmer and then, at one point, is no longer water but steam. Grain by grain there is suddenly a heap. Slow change in how much turns, at some point, into a change in what - and the turn is a jump, not a slope.

*Said by:* Hegel (Measure; the nodal line); the wolves research (A stream that flooded every three years, then every thirty).

**For us.** A disk fills quietly for months and then, in one moment, the system no longer works. Ten copied values are a nuisance; ten thousand are a different kind of system. So 'are you still true' needs more than a yes or no: it needs the amounts that are creeping and the points at which they tip.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Measure; the nodal line** | A quality depends on a quantity that may change within limits; past the limit the quality changes. The quantitative progress is continuous, the qualitative one interrupted, so the transition is a leap; gradualness is only the outer side of change. Examples: water to steam or ice, grains and the heap. | Unity of quality and quantity; exceeding a measure yields another measure on one substrate; passes into essence. | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Real Measure: Nodal Line of Measure Relations; The Measureless](https://www.marxists.org/reference/archive/hegel/works/hl/hl348.htm) |
| the wolves research | **A stream that flooded every three years, then every thirty** | In the Gallatin the flow needed to fill the channel returned every 3.1 years in the control reach against 32.4 and 10.6 years in the browsed reaches: gradual loss of streamside plants ended in a channel of a different kind, cut off from its floodplain. | Stems slow the flow and trap sediment; roots hold the banks. | [River channel dynamics following extirpation of wolves in northwestern Yellowstone National Park, USA (Earth Surface Processes and Landforms)](https://trophiccascades.forestry.oregonstate.edu/sites/trophic/files/gallatin_river_channels_bescheta_ripple_2006.pdf) |

Ask: `tad q teachings --feeds enough-of-a-little-is-something-else`

</details>

**The gap between what should be and what is does the work.** Somebody wants something; something is used to get it; something results. The result is then the means to the next wish. What keeps the whole moving is the difference between how things should be and how they are. A wish nobody ever compares with reality just stays a wish.

*Said by:* Hegel (Identity, difference, contradiction, Limitation and the ought, Teleology: end, means, realised end).

**For us.** Three of our kinds of thing are exactly this sequence: a wish written down, a thing that runs, a thing at rest. A healthy system is one that keeps comparing wishes with what is observed and acting on the difference. And a wish with no check - a rule in a document, a status in a note - is what several of our troubles were made of.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **Identity, difference, contradiction** | Abstract identity, A is A, is a product of the understanding; true identity contains difference. Positive and negative exist only through each other. Hegel calls contradiction the moving principle of the world. | Both sides fall to the ground. | [Hegel, Encyclopaedia Logic - Doctrine of Essence, Essence as Ground of Existence (par. 112-130)](https://www.marxists.org/reference/archive/hegel/works/sl/slessenc.htm) |
| Hegel | **Limitation and the ought** | A limit becomes a limitation when a thing relates to it as something to be got past; what it is beyond that limit is its ought. Ought and limitation are inseparable. Left alone this gives an endless approach that never arrives. | From finitude; resolved in the true infinite, being with oneself in one's other. | [Hegel, Encyclopaedia Logic - Doctrine of Being (par. 84-111)](https://www.marxists.org/reference/archive/hegel/works/sl/slbeing.htm); [Hegel, Science of Logic - Determinate Being: Something, Finitude, Limitation and the Ought](https://www.marxists.org/reference/archive/hegel/works/hl/hl109.htm) |
| Hegel | **Teleology: end, means, realised end** | An efficient cause passes into its effect and is lost; an end keeps itself in its effect. Three steps: the subjective end, the means it sets between itself and the rest, the realised end. The end lets things wear each other out and stays out of the wear. In finite design every achieved end is again only means for another. | From mechanism and chemism; in the realised end the one-sidedness of subject and object falls: the idea. | [Hegel, Encyclopaedia Logic - The Object: Mechanism, Chemism, Teleology (par. 194-212)](https://www.marxists.org/reference/archive/hegel/works/sl/slobject.htm) |

Ask: `tad q teachings --feeds the-gap-between-wish-and-what-is`

</details>

**The model is a raft.** A map is for finding the way; nobody carries it on their head once they have arrived, and nobody mistakes it for the land. Every way of making things visible leaves other things out and tends to forget that it does. A finger pointing at the moon is useful exactly as long as you do not stare at the finger.

*Said by:* Hegel (The absolute idea: method); Heidegger (Enframing and standing-reserve); the Buddhist texts (The raft; the wrongly grasped snake, Indra's net; the rafter and the building); Zen (The pointing finger; not relying on words); neighbours (Leibniz and Spinoza).

**For us.** Our seven kinds and eleven questions are such a finger. They must stay easy to change, say 'not known' wherever nothing is known, and never be read back as if they were the system. One more caution belongs here: a machine in which everything can be asked is also a machine in which everything, and everyone, can be inventoried. The whole has no centre that owns it - each part reflects the rest from where it stands - and it should stay that way.

<details><summary>What each of them says, in its own terms, and where it was read</summary>

| From | The notion | What it says | How it stands to its neighbours | Read from |
|---|---|---|---|---|
| Hegel | **The absolute idea: method** | The method is not an outside tool but the movement of the content itself: a beginning, a progress that unfolds only what is contained and yet says something new, an end that keeps the earlier stages. Each step forward is also a step back into the ground. | The whole is a circle of circles; the idea taken as immediate is nature. | [Hegel, Encyclopaedia Logic - The Idea: Life, Cognition, Absolute Idea (par. 213-244)](https://www.marxists.org/reference/archive/hegel/works/sl/slidea.htm); [Hegel's Dialectics (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/hegel-dialectics/) |
| Heidegger | **Enframing and standing-reserve** | Modern technology is a way of revealing that shows everything, people included, as stock: replaceable, on call for further ordering. The danger is that it presents itself as the only way things can show up and hides that it is one way. The response is not to abolish devices but to inhabit them differently. (Read through a secondary source.) | Later work; the danger is said to bring the saving power forward. | [Martin Heidegger (Stanford Encyclopedia of Philosophy, Fall 2020 archive; secondary)](https://plato.stanford.edu/archives/fall2020/entries/heidegger/); [Martin Heidegger (Stanford Encyclopedia of Philosophy, entry first published 2025; secondary)](https://plato.stanford.edu/entries/heidegger/) |
| the Buddhist texts | **The raft; the wrongly grasped snake** | A man builds a raft to cross a dangerous water; having crossed, carrying it on his head would not be right. The teaching is for crossing over, not for holding on to. A teaching grasped wrongly bites the one who holds it. | One lets go even of teachings. | [Alagaddupama Sutta: The Water-Snake Simile (MN 22)](https://www.accesstoinsight.org/tipitaka/mn/mn.022.than.html) |
| the Buddhist texts | **Indra's net; the rafter and the building** | A net with a jewel at every knot, each jewel reflecting every other. The rafter is a rafter only by its role in the building, and the building is nothing over its parts, so each is the other: one is all, all is one. (Read through a secondary source.) | Extends emptiness: since each thing's identity depends on the others, particulars interpenetrate without obstruction. | [Huayan Buddhism (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/buddhism-huayan/) |
| Zen | **The pointing finger; not relying on words** | One who takes the pointing fingertip for the thing pointed at is like one who clings to words as if meaning sat in them. Zen does not reject language; it rejects clinging to words and concepts. Either-or reasoning privileges one part of a whole; 'not two' denies dualism and 'not one' denies settling in unity. | Practice comes first; a philosophy can follow as restatement. | [Lankavatara Sutra (Wikiquote; excerpts from D. T. Suzuki's 1932 translation)](https://en.wikiquote.org/wiki/La%E1%B9%85k%C4%81vat%C4%81ra_S%C5%ABtra); [Japanese Zen Buddhist Philosophy (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/japanese-zen/) |
| neighbours | **Leibniz and Spinoza** | Leibniz: each simple substance mirrors the whole universe from its own point of view, yet relations are not fundamental for him. Spinoza: particular things are modes of one substance, each determined by other finite things. Two ways of having a whole with no thing outside it. (Read through secondary sources.) |  | [Gottfried Wilhelm Leibniz (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/leibniz/); [Baruch Spinoza (Stanford Encyclopedia of Philosophy; secondary)](https://plato.stanford.edu/entries/spinoza/) |

Ask: `tad q teachings --feeds the-model-is-a-raft`

</details>

### What we take from it

What we take from this, to consider: three additions to the picture - every thing has a level (the kind, the variant, this one); every connection says how it is known (declared, observed, tested); and removal is an event of its own, not installation played backwards. And one rule for ourselves: the seven kinds and eleven questions are a raft for crossing, to be changed or left behind when they stop helping. None of this is decided; it is offered.

<details><summary>The whole finding, how it was approached, and what could not be read</summary>

The author asked (turn 2026-12-02-philosophy-and-the-wolves) for inspiration from philosophy that takes things as inseparable from their relations and processes - Hegel's Science of Logic with its actual notions, Heidegger, the Buddha and Zen - and from the finding that wolves shaped rivers; and for the best way to approach it. The approach taken: read each from its own text (Hegel's two Logics on marxists.org, the suttas in translation; Heidegger only through encyclopedia entries, his books being in copyright), keep each notion as a row with how it stands to its neighbours (table teachings, 33 rows, tad q teachings), and ask of each one thing only: what does it sharpen, correct or warn of in our picture. Decoration was left out. Ten insights came of it (notions of kind insight); three change the picture, the rest confirm or caution.

What confirms. That a thing is where its relations meet is said, independently, by Hegel (something and other share a limit through which each is what it is; the thing dissolves into its properties), by the Buddhist formula of dependent origination and Nagarjuna's emptiness (what arises dependently has no being of its own - which is exactly why it can change and relate), by Huayan's rafter that is a rafter only in the building, by Heidegger's hammer defined by what it is for, and as a theorem by the Yoneda lemma. That is our rule - the answer to a question is another thing - reached from five directions, none of them about computers. That what holds a thing up shows only in what it does (Hegel: essence is not behind appearance; a person is the series of their acts) says where the answers to where from, why and what do you touch must be looked for: in observed behaviour. That we see the web only where it tears (Heidegger's breakdown) says the retrospective of pains was the right first instrument, and that a cure which must be stopped for and consulted is itself a broken tool. That things are slow processes (becoming; finitude; impermanence) says lifetime belongs to every thing as much as its name.

What changes the picture. First, a third side: the kind, the variant and this one (Hegel's universal, particular and individual, each understood only through the other two, the kind not a common feature but what produces its instances). Our grid has kinds of thing and questions; every cell also has a level. Two of our seven troubles are level mistakes - the service written once per variant is variants without their kind; the version copied into a test is a fact about this one stated as if about the kind. Second, every relation is a claim that carries how it is known. The wolves teach this best, because the famous story is disputed: that removing wolves let elk strip the streamsides and that the channels changed is measured (Gallatin: willow cover 85 percent above the elk range, 26 and 5 within; the channel-filling flood every 3.1 years against 32.4 and 10.6); that restoring wolves restored the rivers is contested (a twenty-year experiment found a weak, patchy response; a 2025 claim of a very strong one was answered as circular - a volume computed from height, then regressed on height). So a link in our picture should say declared, observed or tested, and under what conditions. Third, causes loop and undoing is not reversing (Hegel's causality passing into reciprocity, which he says explains nothing until both sides are grasped as moments of a third; the valley that did not return when the wolves did, because beavers were gone, streams had cut down and the water table had fallen). Our picture of origin cannot be a family tree, and removing or rolling back is an event of its own.

What cautions. Enough of a little becomes something else (Hegel's measure and nodal line; the stream that tipped): 'are you still true' needs the creeping amounts and their tipping points, not a yes or no. The gap between wish and what is does the work (limitation and ought; end, means, realised end): three of our seven kinds are this sequence, and a wish never compared with what is observed stays a wish for ever. And the model is a raft: the simile of the raft and of the snake grasped wrongly, the finger that is not what it points at, Nagarjuna's emptiness that is itself not to be held, Heidegger's warning that a way of revealing which shows everything as stock on call presents itself as the only way. Our seven kinds and eleven questions are a convention for getting across. They must stay easy to change, say not-known where nothing is known, never be read back as the system, and never turn people into inventory. Indra's net - every jewel reflecting all the others, no jewel in the middle - is the shape our direction already chose: owners, each reflecting the rest from its place, and no central store.

Beyond computing. The seven kinds and eleven questions were found in machines, but nothing in them is about machines. A valley has things at rest, things that run, things that arrive, actors, places; ecology's questions about it are ours - where from, what does it touch, is it still so, how do we know. That is an analogy that held in every tradition read, not a proven general law; general systems theory claims such laws and was read only through a secondary page.

Limits. Heidegger was read only through the Stanford and Internet encyclopedias. Hegel's shorter Logic was read where the larger one was not reached (the thing's dissolution, reciprocity, teleology, the absolute idea), through a tool that summarises long pages. Nagarjuna's verses were read as cited in secondary sources; of Dogen one passage. Of the wolves, Hobbs's study and Ripple's 2025 paper were read only through a press release and through their critics. Bateson could not be opened. Each teaching row names what it rests on; what could not be read is listed in the material file. The application to our picture is mine and is offered to consider, not decided.

The reading itself - the whole outline of Hegel's Science of Logic, each notion with its neighbours, the texts not reached: [research/one/2026-12-02/wider-view-philosophy-and-wolves.md](research/one/2026-12-02/wider-view-philosophy-and-wolves.md).

</details>

## 5. What the world already has

We are not the first to want this, and nearly every piece of it already exists somewhere. We read about a hundred systems from their own documentation: operating systems, Linux tooling, databases, programming environments. The finding is simple and a little surprising. Each of them solved the problem inside its own walls, and each falls back to plain text exactly where it meets the next one. The connecting piece - letting one tool rely on another tool's knowledge without copying it or re-reading its files - is missing everywhere. That is the very place where our own troubles sit. The world's gap and ours are the same gap.

### The building blocks

Nine ideas come up again and again, invented separately by people who never worked together. They are the building blocks anyone attempting this would reach for.

| The idea | What it is, and who shows it |
|---|---|
| **Adapters, not import** | One question spans sources that stay where they are, each behind a small adapter: Trustfall's four-method Adapter, osquery extensions, Steampipe, Glean indexers. The federation that lets each fact keep one owner. |
| **System state as facts you can ask** | The running or composed system as tables or facts with a query language: osquery, Barrelfish's System Knowledge Base, DBOS's claim, Talos resources, Datomic's datoms, ROSI. |
| **Identity by content** | A thing is named by a hash of what it is and what it rests on; names are labels. Unison definitions, the Nix and Guix stores, git objects, IPLD, Prolly trees, ostree, rhizome's fingerprint. |
| **Provided and required, paired and checked** | Each part says what it provides and what it needs, and the pairing is checked before running: Android VINTF manifest and matrix, Guix service extensions, Fuchsia use/offer/expose, Genode session routing, Hubris app.toml. |
| **One code path for text and data** | A tool's human output and its typed output come from the same emit calls, so they cannot disagree: FreeBSD's libxo, bootc status ('never parse the human form'), systemd's --json verbs. |
| **A schema laid over what already exists** | The data stays where it is; a declared schema checks it. dt-schema over devicetree, YAML netlink specs, BTF, Android VINTF, apk v3's ADB, Nura's deviceinfo_schema.toml, recutils, tad's tables.toml. |
| **Translation on read** | Old and new shapes of data live together and are converted when read, not migrated in one stroke: Cambria's lenses, Unison's update and upgrade, Baseline's operation-based evolution. |
| **A typed interface that can be introspected** | Programs talk through declared, discoverable interfaces: systemd varlink (io.systemd.*), Fuchsia FIDL, WIT and the component model, Cap'n Proto, Midori's async interfaces, Limbo channels, Nushell's plugin protocol. |
| **Views kept true** | The system tracks what an answer read and recomputes only that when facts change: salsa's red-green in rust-analyzer, differential dataflow, DBSP/Feldera, Talos controllers. |

### What we would use, help, learn from or pass

For every system we looked at: what kind of knowledge it keeps in checked form, whether it could run on phones like ours, and whether we would use it, help it, learn from it or pass. Most are there to learn from. A handful are already on our machines and only need to be asked.

```mermaid
pie showData title Our stance on 106 systems
    "learn" : 70
    "leave" : 21
    "adopt" : 10
    "unknown" : 3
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
    fact-database
      Devicetree bindings and dt-schema
      DuckDB recursive CTEs and DuckPGQ
      ascent crepe datafrog
      cargo metadata
      systemd analyze udev database sysext and confext repart mkosi
    store-and-build
      Alpine apk-tools v3 ADB format
      git objects
    system-model
      Nura formerly postmarketOS pmaports deviceinfo pmbootstrap - help
```

*What to see: the things we would take up now - nearly all of them are already on our machines or in our toolchain and only need to be asked.*

<details><summary>The systems we would use or help, with the reason for each</summary>

| System | Stance | What it keeps in checked form | Why |
|---|---|---|---|
| **Alpine apk-tools v3 (ADB format)** | adopt | packages and indexes as a schema-conforming binary object tree; adbdump, adbgen and query applets | osfact's apk adapter can read package facts from a typed dump instead of text |
| **Devicetree bindings and dt-schema** | adopt | hardware nodes validated against JSON Schema bindings in YAML; make dt_binding_check and dtbs_check | already required for upstreaming and is the typed base of hardware facts |
| **DuckDB recursive CTEs and DuckPGQ** | adopt | SQL tables; WITH RECURSIVE with USING KEY; SQL/PGQ property graphs via extension | answers 'everything that depends on X' with what we already run |
| **ascent, crepe, datafrog** | adopt | Datalog rules as Rust macros or library calls over in-memory relations | small way to run fixed recursive rules over rows read from tad |
| **cargo metadata** | adopt | packages, targets, features and resolve graph as versioned JSON; typed crate cargo_metadata | versions and crate lists of our own tools become facts instead of copies |
| **git objects** | adopt | blobs, trees, commits keyed by SHA-1 of header plus content; blob content untyped | already the base; shows what plain git lacks: typed content and structural diff |
| **rust-analyzer crates and rustdoc JSON** | adopt | Rust items, types and references (ra_ap_hir); API surface as JSON (rustdoc-types); SCIP export from rust-analyzer | the only sources of typed Rust facts; rhizome already names ra_ap_hir |
| **systemd Varlink interfaces (io.systemd.*)** | adopt | IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261 | ready typed query surface on our Debian and systemd images, usable from Rust as JSON over a socket |
| **systemd analyze, udev database, sysext and confext, repart, mkosi** | adopt | systemd-analyze verify, security and dot; udevadm info --export-db --json; extension-release matching; repart.d partition declarations; mkosi summary --json | verify and the udev JSON export can replace grep-based tests on systemd images |
| **tree-sitter, ast-grep, Semgrep** | adopt | syntax trees and structural patterns; no types or name resolution | replaces grep for shell, TOML and other non-Rust files |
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

<details><summary>The map: capability-os (4 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **EROS / CapROS / KeyKOS** | object capabilities (repository description only) | none |  | learn |
| **Genode and Sculpt OS** | component tree with parent-routed sessions; system configuration as one tree (XML until 26.11, now HID format) | PinePhone (Allwinner A64): calls, mobile data, browser, camera, Wi-Fi in 2023 image; Sculpt 25.10 PinePhone issue closed 2025-11-21; no Qualcomm seen | AGPLv3 or commercial | learn |
| **Spritely Goblins** | distributed objects with local transactions, persistence and upgrade |  |  | learn |
| **seL4 with Microkit / CAmkES** | static system description (XML): protection domains, memory regions, channels, scheduling domains | no Qualcomm and no phone in the lists read | kernel GPLv2; user code any licence | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family capability-os`

</details>

<details><summary>The map: code-database (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **rust-analyzer crates and rustdoc JSON** | Rust items, types and references (ra_ap_hir); API surface as JSON (rustdoc-types); SCIP export from rust-analyzer | Rust-embeddable | MIT OR Apache-2.0 | adopt |
| **tree-sitter, ast-grep, Semgrep** | syntax trees and structural patterns; no types or name resolution | tree-sitter and ast-grep-core are Rust crates | MIT (tree-sitter, ast-grep); LGPL-2.1 (Semgrep) | adopt |
| **Trustfall and cargo-semver-checks** | a schema of vertex types, properties and edges over any source through a four-method Adapter; queries span sources | Rust-embeddable; also runs as WASM | Apache-2.0 (rustdoc adapter Apache-2.0 OR MIT) | contribute |
| **SCIP, Glean, Kythe, CodeQL, stack-graphs** | cross-reference indexes (SCIP protobuf, Kythe graph), fact stores with Datalog-like queries (Glean Angle, CodeQL QL), name-resolution graphs | scip and stack-graphs have Rust crates; others are servers or closed engines | SCIP Apache-2.0; Glean BSD; Kythe Apache-2.0; CodeQL queries | learn |
| **Unison** | terms, types, abilities; identity = SHA3-512 of syntax tree with dependency hashes; names as metadata; SQLite codebase; update/upgrade/merge open affected dependents | not Rust-embeddable; own runtime; arm64 Linux not verified | MIT (LICENSE text) | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family code-database`

</details>

<details><summary>The map: component-model (10 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **systemd Varlink interfaces (io.systemd.*)** | IDL-described methods and typed JSON; 52 interface definitions; introspection with varlinkctl; enums in io.systemd.Unit since 261 | any systemd image on arm64; nothing Qualcomm-specific | systemd repository labelled GPL-2.0 on GitHub | adopt |
| **Android VINTF and AIDL HALs** | manifests of provided HALs and matrices of required ones in XML; stable AIDL interfaces frozen by version | every Android phone, including ours as shipped |  | learn |
| **Cap'n Proto** | schema-defined structs and interfaces; interface references are capabilities; promise pipelining | capnp Rust crate | MIT | learn |
| **Fuchsia component framework and FIDL** | component manifests with typed capabilities routed by use/offer/expose along an instance tree; FIDL typed IPC with generated bindings incl. Rust | no Qualcomm and no phone in the hardware page read |  | learn |
| **Protobuf/Buf, TypeSpec, Smithy, JSON Schema, FlatBuffers** | message and API shapes; Buf adds lint and breaking-change checks against git | n/a | Buf Apache-2.0; TypeSpec MIT; Smithy Apache-2.0; FlatBuffers | learn |
| **WebAssembly Component Model, WIT, WASI** | interfaces, worlds, versioned packages, records, variants, resources with own and borrow handles; async streams and futures in 0.3 | wasmtime is a Rust crate; arm64 Linux not verified today | Apache-2.0 WITH LLVM-exception | learn |
| **s6-rc** | longrun, oneshot and bundle definitions compiled into a service database; s6-rc-db queries; s6-rc-update swaps live |  | ISC | learn |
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

<details><summary>The map: fact-database (22 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Devicetree bindings and dt-schema** | hardware nodes validated against JSON Schema bindings in YAML; make dt_binding_check and dtbs_check | applies directly to mainline Qualcomm work | BSD-2-Clause | adopt |
| **DuckDB recursive CTEs and DuckPGQ** | SQL tables; WITH RECURSIVE with USING KEY; SQL/PGQ property graphs via extension | embeddable from Rust (duckdb crate); already under tad | MIT | adopt |
| **ascent, crepe, datafrog** | Datalog rules as Rust macros or library calls over in-memory relations | Rust-embeddable; pure Rust | ascent MIT; crepe MIT OR Apache-2.0; datafrog Apache-2.0/MIT | adopt |
| **cargo metadata** | packages, targets, features and resolve graph as versioned JSON; typed crate cargo_metadata | n/a |  | adopt |
| **systemd analyze, udev database, sysext and confext, repart, mkosi** | systemd-analyze verify, security and dot; udevadm info --export-db --json; extension-release matching; repart.d partition declarations; mkosi summary --json | arm64 generic | systemd repository labelled GPL-2.0 on GitHub; mkosi null | adopt |
| **BTF and drgn** | kernel types as data in 22 BTF kinds; drgn exposes types and variables of a running kernel to Python | needs BTF enabled in our kernel configs; arm64 support of drgn null | drgn LGPL-2.1-or-later; libbpf null | learn |
| **Barrelfish System Knowledge Base** | hardware and system facts in ECLiPSe Prolog with constraints; PCI, resource and interrupt configuration as queries; Sockeye decoding nets compiled to facts | none | MIT | learn |
| **DBOS** | research claim: all OS state as relational tables, services as queries; today: durable workflow library | none | MIT (library) | learn |
| **DDlog, Souffle, egglog, Mangle** | Datalog dialects: incremental (DDlog), compiled to C++ (Souffle), with equality saturation (egglog), with aggregation (Mangle) | egglog is Rust; others not | MIT (DDlog, egglog), UPL-1.0 (Souffle), Apache-2.0 (Mangle) | learn |
| **Datomic, Datalevin, DataScript, Datahike** | datoms (entity, attribute, value, transaction, op), schema as attributes, immutable db values, Datalog | JVM/Clojure; not Rust-embeddable | Datomic binaries Apache-2.0 (source closed); Datalevin EPL-2 | learn |
| **Dolt, Noms and Prolly trees** | SQL tables, indexes and schemas in content-addressed Prolly trees; branch, merge, diff of rows | Go server with MySQL wire; not Rust-embeddable | Apache-2.0 | learn |
| **GNU recutils** | text records with declared types, keys, constraints and foreign keys | C tools; n/a |  | learn |
| **SPDX 3, CycloneDX, Software Heritage graph, Repology** | SPDX elements and typed relationships in profiles; SWH compressed Merkle DAG; Repology per-repository package versions and status | n/a | swh-graph GPL-3.0; Repology code GPLv3+; SPDX and CycloneDX  | learn |
| **TypeDB 3** | entities, relations with roles, attributes; inheritance and interfaces; TypeQL functions | Rust codebase; server with drivers; in-process use not verified | MPL-2.0 | learn |
| **Ubuntu Core / snapd assertions** | signed documents with typed headers, primary key and revision; snap known <type> queries |  | GPL-3.0 | learn |
| **YAML netlink specs (YNL)** | netlink families, attribute sets and operations in YAML with JSON Schema; generates uAPI headers, policies and docs | applies to any mainline kernel | specs GPL-2.0 with syscall note or BSD-3-Clause | learn |
| **Zephyr devicetree to generated macros** | dts plus binding YAML through edtlib to devicetree_generated.h at build time | none | Apache-2.0 | learn |
| **osquery** | system state as SQL tables declared in .table specs (46 Linux, 57 POSIX, 56 cross-platform); extensions add tables over Thrift | AArch64 CI exists; no phone-specific tables found | Apache-2.0 OR GPL-2.0-only | learn |
| **CozoDB** | stored relations with recursive Datalog, graph algorithms, time travel | Rust-embeddable; README says it runs embedded on phones | MPL-2.0 | leave |
| **Oxigraph** | RDF triples, SPARQL 1.1 | Rust library on RocksDB | MIT OR Apache-2.0 | leave |
| **TerminusDB** | schema-checked JSON-LD documents in a graph with commits, diff/patch, WOQL datalog | Prolog and Rust server; not embeddable | Apache-2.0 | leave |
| **XTDB v2** | SQL rows with system time and valid time, dynamic tables, Arrow storage | JVM server; not Rust-embeddable | MPL-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family fact-database`

</details>

<details><summary>The map: image-system (2 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Lisp machines (Genera) and Mezzano** | OS written in Common Lisp (Mezzano); Genera not read | none | MIT (Mezzano) | learn |
| **Pharo / Squeak images** | everything is an object, reflective |  | MIT (Pharo) | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family image-system`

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

<details><summary>The map: live-environment (5 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Dynamicland / Realtalk** | objects make statements and wishes; rules of the form when-you-see-this-say-that | n/a |  | learn |
| **Eve, Subtext and Baseline** | relational live programming (Eve); unified language, database and UI (Subtext); operation-based data and schema versioning (Baseline) | n/a | Eve Apache-2.0 | learn |
| **Glamorous Toolkit** | objects with contextual views and tools per object | Pharo image with Rust parts; not embeddable | MIT | learn |
| **Darklang** | language, editor and backend as one hosted system | n/a | Apache-2.0 | leave |
| **Decker, Boxer Sunrise, Enso** | cards and scripts (Decker), boxes (Boxer), visual data workflows (Enso Analytics) | n/a | Decker MIT; Boxer Sunrise BSD-3-Clause; Enso Apache-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family live-environment`

</details>

<details><summary>The map: local-first (4 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Automerge, Loro, Yrs** | JSON-like documents with full change history merged without conflict | Rust crates automerge, loro, yrs | MIT | learn |
| **Cambria schema lenses** | bidirectional lenses between schema versions in a graph; translate on read; lenses stored with the data | TypeScript prototype; idea portable | MIT | learn |
| **Malleable software, Patchwork, Riffle** | tools over a shared data substrate; universal version control; app state as a reactive relational database | n/a |  | learn |
| **Electric, cr-sqlite, Jazz, DXOS, Braid** | synced relational or document state; cr-sqlite adds CRDT columns and explicit alter primitives | cr-sqlite is a SQLite extension; others TypeScript or servers | Electric Apache-2.0; cr-sqlite MIT; Jazz MIT; DXOS FSL-1.1-A | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family local-first`

</details>

<details><summary>The map: namespace-os (3 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Inferno (Styx, Limbo)** | Styx file protocol for all resources; Limbo typed channels (chan of T) |  |  | learn |
| **Plan 9 / 9front** | per-process namespaces of file trees over 9P; content is bytes with per-file conventions, no type system |  |  | learn |
| **Redox OS** | scheme-rooted paths as one naming and interface for resources; namespace and cwd moving to capabilities | none seen; PC-class hardware list | MIT | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family namespace-os`

</details>

<details><summary>The map: other (13 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Arcan** | one IPC system (SHMIF) between engine and clients; A12 network protocol |  |  | learn |
| **CUE** | types and values in one lattice; order-independent unification; converts JSON Schema, OpenAPI, Protobuf | n/a | Apache-2.0 | learn |
| **Haiku BFS attributes and queries** | indexed typed file attributes with live queries | n/a | MIT (mostly) | learn |
| **Nickel** | gradual static types, contracts as schemas, record merge | n/a | MIT | learn |
| **ROSI relational OS interface** | operating system environment as relations, commands as relational statements | n/a |  | learn |
| **Urbit Arvo** | state as a pure function of the event log; typed Hoon kernel; typed transactional pokes |  | MIT | learn |
| **WinFS, NEPOMUK, OpenDoc** | relational file system; RDF semantic desktop; compound-document components | n/a |  | learn |
| **utrans / unit-translator (Debian)** | translates systemd service, socket and timer units to openrc-run scripts, xinetd and cron | n/a | BSD-2-Clause | learn |
| **Dhall** | total, non-Turing-complete typed configuration with a formal standard | n/a | BSD-3-Clause | leave |
| **KCL** | schemas, constraints and rules with a static type system | n/a | Apache-2.0 | leave |
| **Nanos and Unikraft** | not verified on 2026-12-02 | none | Apache-2.0 (Nanos) | leave |
| **Pkl** | configuration as code with validation | n/a | Apache-2.0 | leave |
| **Steampipe and Hydro** | APIs exposed as SQL tables through plugins (Steampipe); Rust dataflow for distributed programs (Hydro) | Hydro is Rust; Steampipe is a separate binary | Steampipe AGPL-3.0; Hydro Apache-2.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family other`

</details>

<details><summary>The map: single-level-store (3 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **IBM i** | objects with a fixed type that decides allowed operations; single-level store; integrated Db2 (secondary source) | none | proprietary | learn |
| **Twizzler** | persistent objects with invariant pointers in a global object space |  | BSD-3-Clause | learn |
| **Phantom OS** | persistent environment where programs survive reboot | none | LGPL-3.0 | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family single-level-store`

</details>

<details><summary>The map: store-and-build (12 systems)</summary>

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
| **osbuild** | machine-generated JSON manifest of pipelines and stages; a schema file per stage (179 .meta.json) |  | Apache-2.0 | learn |
| **ostree and composefs** | content-addressed OS trees; composefs as EROFS metadata plus fs-verity data over overlayfs |  |  | learn |
| **Yocto / BitBake** | task dependency graph (bitbake -g), variable environment with provenance (-e), task signatures |  |  | leave |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family store-and-build`

</details>

<details><summary>The map: structure-editor (1 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **MPS, Hazel, Lamdu, tylr, Pantograph** | code edited as structure; Hazel gives every editor state a type and a result through holes | n/a | MPS Apache-2.0; Hazel MIT; Lamdu GPL-3.0; tylr MIT | learn |

Empty means not read from a source, never guessed. Ask: `tad q candidates --family structure-editor`

</details>

<details><summary>The map: system-model (11 systems)</summary>

| System | What it keeps in checked form | Fit for our phones | Licence | Stance |
|---|---|---|---|---|
| **Nura (formerly postmarketOS): pmaports, deviceinfo, pmbootstrap** | deviceinfo as shell-sourced key=value with a TOML schema (datatype, enum, interval, mandatory); kconfigcheck.toml; APKBUILD subpackages per init | generic device-qcom-sm7150 in community with kernel, firmware, UCM; no msm8998 device package found at probed paths |  | contribute |
| **GNU Guix and Guix System** | operating-system declaration; service types connected by extensions into a DAG; G-expressions stage build code; extension-graph and shepherd-graph in Dot, queries in recutils | aarch64-linux supported; image types for Pine64, Pinebook Pro, Rock64, Novena; no phone or Qualcomm work found |  | learn |
| **Hubris (Oxide)** | app.toml declares every task, priority, memory region and interrupt binding; no runtime task creation; static IPC mask | microcontroller class only | MPL-2.0 | learn |
| **MirageOS** | config.ml: unikernel as a functor over typed devices, checked at configure time, main.ml generated; Irmin as a Git-like store | arm64 not mentioned in pages read | ISC | learn |
| **NixOS module system and modular services** | declared options with types, merged definitions, nixos-option; system.services.<name> with portable process.argv plus a systemd-specific module | via Mobile NixOS only | MIT | learn |
| **Talos Linux** | node state as typed resources (namespace, type, id, version); controllers with one output type; talosctl get as JSON or YAML with watch; dependency graph | arm64 SBC overlays (Rockchip, Raspberry Pi, Allwinner, Jetson, Freescale); no phones | MPL-2.0 | learn |
| **finix, NixNG, sixos, not-os** | NixOS-style typed options rendered for finit, runit or s6 instead of systemd | none verified; NixNG runs only as containers | finix MIT, sixos GPLv3, not-os MIT, NixNG null | learn |
| **Ignition and Butane** | versioned JSON config for disks, files, units and users applied once in the initramfs; Butane YAML transpiles to it |  | Apache-2.0 | leave |
| **Mobile NixOS** | NixOS options per device | 12 device directories; Qualcomm sdm845, sc7180, msm8953 (broken); no msm8998 or sm7150 | MIT | leave |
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

## 6. What we already have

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

## 7. The direction, and the next steps

The decision: do not build a new foundation; connect what exists. Give every tool a way to answer for what it knows, in a fixed and checked form. Let tools point at each other's facts instead of copying them. Treat tests, reports and checks as questions put to that connected knowledge. Keep Linux underneath. Every step has to pay for itself on the day it lands.

The steps, in order:

1. Teach the tool that composes our system images to answer questions about an image in a fixed form, so that tests ask it instead of picking its files apart. This is the first tool made able to answer for itself.
2. Let our database treat another tool's answer as one of its tables, and let a row in one knowledge base point at a row in another. This is the connecting piece itself - the one nobody has.
3. Turn our list of which tool knows what into something a machine checks: each entry names the question to ask, the check really asks it, and no entry repeats a version number that will go stale.
4. Describe a background service once, and let the tool write out the two forms that the two service managers need - instead of writing both by hand and forgetting one.
5. Count, on a schedule, how much string glue and how many copies each project still has, so that progress is a number and not a feeling.
6. Later: keep what a phone knows about its own hardware as rows that tools can ask for, instead of facts buried in scripts.
7. Let the database write a document like this one by itself. Today a small helper command stands between the data and the page.
8. Let the knowledge base summarise a topic whose knowledge sits in a project's own tables, not only in the standard ones.
9. Draw the same grid for our own tools: which kinds of thing each one holds, and which of the eleven questions it can answer - so that every gap has a name before it bites.

```mermaid
flowchart TD
    s_osfact_answers_in_a_declared_shape["step 1: osfact-answers-in-a-declared-shape"] -->|answers| n_model_not_askable(["A model exists but cannot be asked"])
    s_tad_joins_another_owners_answer["step 2: tad-joins-another-owners-answer"] -->|answers| n_reference_by_identity(["Owners refer to each other by identity"])
    s_tools_table_is_the_catalogue_of_owners["step 3: tools-table-is-the-catalogue-of-owners"] -->|answers| n_one_owner_per_fact(["One owner per fact"])
    s_one_service_declared_once["step 4: one-service-declared-once"] -->|answers| n_once_per_variant(["Written once per variant"])
    s_one_joins_shrink["step 5: one-joins-shrink"] -->|answers| n_one(["one"])
    s_device_facts_as_rows["step 6: device-facts-as-rows"] -->|answers| n_facts_as_tables(["System state as facts you can ask"])
    s_tad_renders_a_document_from_a_query["step 7: tad-renders-a-document-from-a-query"] -->|answers| n_text_is_a_rendering(["Text is a rendering"])
    s_idealkb_summary_over_a_bases_own_rows["step 8: idealkb-summary-over-a-bases-own-rows"] -->|answers| n_one(["one"])
    s_owners_say_which_questions_they_answer["step 9: owners-say-which-questions-they-answer"] -->|answers| n_q_ask(["How do I ask you?"])
    s_tad_joins_another_owners_answer -.->|must come before| s_device_facts_as_rows
    s_tools_table_is_the_catalogue_of_owners -.->|must come before| s_owners_say_which_questions_they_answer
```

*What to see: every step answers one of the problems or carries one property of the ideal; the dotted arrow is the only ordering that is forced.*

<details><summary>Each step in our terms: who takes it, what proves it done, what it waits on</summary>

| Step | In our terms | Its proof | Waits on |
|---|---|---|---|
| 1 | **lab-tools: osfact answers for its model in a declared shape, from the same code path as its text (first owner made askable)** (`osfact-answers-in-a-declared-shape`) | walleye's profile tests are one Rust test that asks osfact (docs item walleye-profile-tests-ask-osfact) and no host test parses a part's TOML: measure model-rederived for google-walleye-lab falls from 15 toward 0 | the Top Coordinator passes it to the lab-tools lane (docs base); it is that lane's own open items ranked first, not a new one |
| 2 | **tad-engine: a table may be another owner's answer, and a reference may point into another base (the join nobody has)** (`tad-joins-another-owners-answer`) | in tad-engine's suite: a query joins a base's rows to a declared command's JSON answer with no file parsed; a reference to an id absent from the other base is refused by tad check | the Top Coordinator passes it to the tad-engine builder; research first (look around: DuckDB read_json and ATTACH, Trustfall's adapter, osquery's table specs) |
| 3 | **docs: the tools table becomes the checked catalogue of owners - what each owns, the command that answers, no version written** (`tools-table-is-the-catalogue-of-owners`) | tad check in docs refuses a tools row whose ask command does not run or whose answer does not match its declared shape; no row holds a version (measure version-copies for docs' tools table is 0) | the Top Coordinator passes it to orchestration (docs base); item lab-tools-tools-records (rank 17) is its second half |
| 4 | **lab-tools: a service is declared once in osfact and rendered for each init - no unit and init script written side by side** (`one-service-declared-once`) | osfact check passes lpoco-awake, lpoco-health and console-scale on both an OpenRC and a systemd composition from one declaration each; on systemd the rendered unit passes systemd-analyze verify | the Top Coordinator passes it to the lab-tools lane; it continues decision 2026-12-02-system-relations-are-osfact-s-typed-model and item lpoco-awake-openrc |
| 5 | **ideal-agent: the drift round records, place by place, the string joins and copies - four kinds beside logic in shell - so the trend is a query** (`one-joins-shrink`) | tad q shrinking in one-research shows, for every lane, a second dated row of each kind; phone-side scripts carry their mark so logic-shell counts drift only | the Top Coordinator passes it to ideal-agent (the patrol's drift round, scheduled 05:30 by ideal-agent #138) |
| 6 | **A device's hardware facts as rows the tools ask: devicetree, the udev export, what was measured on the device (later)** (`device-facts-as-rows`) | a query answers 'what is the panel's size on walleye' and 'which driver bound which node' from rows read on the device, not from a script |  Blocked by: tad-joins-another-owners-answer |
| 7 | **tad-engine: a document rendered from a named query - text out as it is, so no jq stands between the data and the page** (`tad-renders-a-document-from-a-query`) | in tad-engine's suite: a named query whose rows are Markdown blocks is written to a file by tad alone, byte for byte what the rows hold | the Top Coordinator passes it to the tad-engine builder |
| 8 | **ideal-knowledge-base: a summary of a subject whose knowledge is the base's own rows, and a summary in ordered parts** (`idealkb-summary-over-a-bases-own-rows`) | in idealkb's suite: ikb summary on a subject known only through a base's own table (here a root notion, known through its pains) is kept, and names those rows in condenses | the Top Coordinator passes it to the ikb lane |
| 9 | **The catalogue of owners says, for each of our tools, which natures of thing it holds and which of the eleven questions it answers - our own grid** (`owners-say-which-questions-they-answer`) | a query over the tools table prints our grid - nature by question, which tool answers, in what form - and every empty cell is a named gap, not a surprise | the Top Coordinator passes it to orchestration (docs base), with step tools-table-is-the-catalogue-of-owners Blocked by: tools-table-is-the-catalogue-of-owners |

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

## 8. What we will not do now

Just as deliberate is what we leave alone for now. No new operating system kernel: none of the promising ones runs on our phones' chips, and each would need all its hardware support written again. No move to a fully declarative distribution such as NixOS or Guix: neither supports our devices. No single great database for everything: that is exactly how the famous earlier attempts died. And no new programming language, editor or synchronisation machinery until a measured need shows up. Nothing is sent to outside projects without the author's word.

<details><summary>Each road not taken, with its reason and what would reopen it</summary>

Five vectors were weighed; the join among owners over mainline Linux was chosen (certain progress from the first step, no new kernel, nothing asked to move first).

A component or language operating system as the base (Genode/Sculpt, seL4 with Microkit, Fuchsia, Redox, Theseus, Hubris): not now. None was found on a Qualcomm SoC; each needs its own drivers per SoC, which is the work our lanes already do on mainline, twice; Genode alone reached telephony on a phone, by reusing Linux drivers. We take their ideas - the whole declared before it runs, provided-and-required routing as data - not their kernels. Reopen if mainline bring-up on our devices is complete and a kernel with typed isolation serves a need Linux cannot.

Nix or Guix as the base under osfact: not now. Neither covers msm8998 or sm7150 (Mobile NixOS: sdm845, sc7180, a broken msm8953; Guix: no phone work, and a libre-kernel policy that excludes our firmware); either would replace Alpine and Debian a day after the Debian decision; and both are still strings at their edge (bash builders, a bash activation script). We learn NixOS's modular services and Guix's extension graph for osfact's adapter.

Building rhizome's Hypha first (identity for Rust definitions, then everything on it): not now. It cures none of the 47 pains directly - they are system facts, not code definitions - and its own bar (the first user ahead on day one) is not met by a store with nothing joined to it. It stays the far end; question rust-definition-fingerprint asks whether rust-ide-one's graph is where its first step lands.

One general store for everything (one database, an RDF graph, a single image): rejected. WinFS and NEPOMUK died of exactly this - one substrate everything must move onto, performing as well as each thing it replaces; our own evidence chose a copy or a separate home on purpose twice in one day. One owner per fact, joined, not one store.

Also not now, each waiting on evidence: a new language or configuration language (Nickel, CUE - TOML plus Rust types still suffice; rhizome already decided no new language); a Datalog or incremental engine (salsa, DBSP, ascent - until DuckDB recomputing is measured too slow); Trustfall as the query surface (question trustfall-as-the-query-surface); CRDTs and local-first sync (git with one writer per base already answers many writers); a structure editor (rust-ide-one is the editor); a resident fact daemon on the phone such as osquery (question a-running-phone-asked-typed); typed IPC between our tools beyond JSON in a declared shape (varlink, Cap'n Proto, WIT - when two of our tools talk at run time, not before). Nothing goes upstream (Nura's deviceinfo schema, a Trustfall adapter) without the author's word.

</details>

## 9. What is still open

What we do not know yet. These questions are where the next round of research starts; some of them need the author's word rather than more reading.

- Should the picture get its third side - the kind, the variant, this one - so that every answer says which level it speaks of? It would name two of our troubles exactly (variants without their kind; a fact about this one stated of the kind) and it is what osfact already half does with a part, its form per init, and the installed file. *(about: the kind, the variant, and this one)*
- On the running phone, what answers typed? On systemd images varlink (io.systemd.*) and udevadm's JSON export exist; on OpenRC images nothing does. Is a small resident answerer (Talos's resources, osquery's tables) wanted, or is asking at composition enough? *(about: system state as facts you can ask)*
- Is the list complete? Time and change are folded into origin and lifetime, and money, energy and attention into places and limits. Does any system or pain show a thing that is none of the seven natures, or a need that is none of the eleven questions? *(about: one)*
- General systems theory claims laws that hold for systems of any kind, and Bateson wrote of the pattern which connects; neither was read from its own text. Do they state the seven kinds or the eleven questions already, or contradict them? *(about: the model is a raft)*
- Should every connection between things carry how it is known - declared, observed or tested, and under what conditions? Most dependencies in our tools are only declared; a device run that proved a part is the one tested kind we already record. *(about: a hidden relation is a claim until it is tested)*
- 8 of 47 pains are limits and lifetimes nobody owns and the nearer instruction winning - not a matter of types. Does one make them visible enough (every run, lease and leftover a row with an owner), or do they need their own direction? *(about: limits and lifetimes nobody owns)*
- Does the author want our device facts and a typed export offered to Nura's (formerly postmarketOS) deviceinfo_schema.toml? It is the smallest shared vocabulary found; nothing goes upstream without his word. *(about: a schema laid over what already exists)*
- Oberon/A2, Genera, IBM i (from IBM's own documentation) and 9front were not read from a primary source on 2026-12-02. What do they add to the picture, if anything beyond the mechanisms already named? *(about: one)*
- No tool was found that fingerprints Rust definitions by structure and dependencies (rhizome's Hypha phase 3). When rust-ide-one runs rust-analyzer for every agent, is its graph the place to compute it - rhizome's first step delivered as rows? *(about: identity by content)*
- How does a tad table change shape without editing every row and every reader at once? Cambria's translate-on-read lenses and a buf-breaking style check on tables.toml are the two leads; idealkb's followers already feel it at every release. *(about: changing the shape of living data)*
- Is a dependency graph read from our own Rust binaries' relocations (Theseus's per-section graph) worth having on Linux, outside a single address space? Cheap to try; value unknown. *(about: identity by content)*
- Should the join layer be Trustfall (one schema over tad, osfact, cargo metadata, rustdoc, each behind an adapter; a tad adapter could go upstream) rather than DuckDB foreign tables? Open: whether it expresses transitive closure, its cost on 10^5 rows, one main maintainer. *(about: adapters, not import)*
- Where in our work is removing or rolling back treated as installing played backwards - package removal, a pin moved back, a schema change undone - and what did the ground already change in between? *(about: causes run in circles, and undoing is not doing backwards)*

Ask: `tad q questions`

---

How this stands for those working on it: `tad q about --subject one`. The readers' reports behind the findings, whole: [research/one/2026-12-02/](research/one/2026-12-02/README.md). Every table as a page: [docs/index.md](docs/index.md).

