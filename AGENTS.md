# AGENTS.md - one-research

Probing toward "one": the machine as one typed system of related data, programs as views over it. This
repository is a tad knowledge base and nothing else - the pains of our own work that ask for it, the notions as
they emerge, the systems of the world that hold a piece, the open questions, the author's words. Licence 0BSD.

| To know | Ask |
|---|---|
| where the probing stands | `tad q about --subject one` |
| our pains, by root cause | `tad q pains` (`--root R`) |
| the notions so far | `tad q notions` (`--kind root\|property\|mechanism\|risk\|nature\|question`) |
| how each question is answered on Linux today, per nature of thing | `tad q answers` (`--nature N`, `--form asked\|text\|scattered\|nobody`) |
| who in the world grasps each of our notions best - practice, science, mathematics, traditions - with why | `tad q best` (`--notion N`); every way found: `tad q teachings` (`--tradition FIELD`, `--feeds NOTION`); the notions: `tad q notions --kind insight` |
| the systems looked at, and our stance on each | `tad q candidates` (`--family F`, `--stance S`) |
| every surface of a program - what crosses, when, how it is declared, whether it is a region plus a schema | `tad q surfaces` (`--group G`, `--contract C`, `--fits yes\|partly\|no`) |
| what is still open | `tad q questions` |
| whether string joins and copies shrink, place by place | `tad q shrinking` |
| the proposals for the ways, as one document | [WAYS.md](WAYS.md), the answer of `tad q ways` written down |
| whether one has a Lisp, which, and how it sits beside Rust | [docs/lisp.md](docs/lisp.md), the answer of `tad q lisp` written down; `tad q about --subject a-lisp-for-one` |
| what a script or program needs and who makes it true - cargo, Nix, the distro, systemd - and why needs are declared once in Rust | [docs/needs.md](docs/needs.md), the answer of `tad q needs` written down; `tad q about --subject a-script-that-declares-its-needs` |
| what the description of a whole OS as data is, and its stack - tad rows, one Rust crate per owner (render, read live, check), drift a query, and the five edges tad grows - with the field of formats and engines | [docs/os-data.md](docs/os-data.md), the answer of `tad q os-data` written down; `tad q about --subject the-os-described-as-data` |
| whether every program should run as an isolated actor with declared, swappable inputs (real, mock, pinned, changed live), and who built it - 25 systems by what isolates a program and when an input can be swapped, the decision (needs bound to providers, the view rendered by systemd) and its failing test | [docs/actors.md](docs/actors.md), the answer of `tad q actors` written down; `tad q about --subject every-program-an-actor-with-declared-inputs` |
| what all the surfaces of a program are - arguments to shared memory, sockets, signals, rights - and whether each is a region of memory plus how to read it, with the network a plug of the OS; 32 systems that tried, the decision (doors declared once in Rust, value, stream or capability with their semantics; the network an explicit binding; the command line one rendering, no longer first) and its failing tests | [docs/a-programs-surface.md](docs/a-programs-surface.md), the answer of `tad q a-programs-surface` written down; `tad q about --subject a-programs-surface` |
| how a program is composed, from its text to the bytes the CPU runs - each layer of one Rust function with its real output, where it is defined, what makes it, what it keeps and loses; 18 languages by the layer where they join a shared one; 27 systems that made syntax a view; the decision (hold the lossless tree, lower layers asked of rustc, a skin over one semantics measured first) and its failing test; above them the idea layers - 20 parts of an idea and their relations, which tad tables already hold them, 34 systems that held ideas as structure, one drawing from idea to bytes | [docs/a-program-composition.md](docs/a-program-composition.md), the answer of `tad q a-program-composition` written down; `tad q layers` (`--stage S`, `--toolchain T`), `tad q languages` (`--joins-at J`), `tad q idea-parts`, `tad q idea-relations`; `tad q about --subject a-program-composition` |
| whether one-offs are a destructive habit - 27 of ours with what each cost later and who paid, what the world measured, what separates a one-off from a try, the decision (no one-offs on what others can reach: owner and end named by the tool that makes a thing) and its failing test | [docs/there-is-no-one-offs.md](docs/there-is-no-one-offs.md), the answer of `tad q there-is-no-one-offs` written down; `tad q one-offs` (`--kind K`, `--guard G`); `tad q about --subject there-is-no-one-offs` |
| where software's bloat and mess comes from - 13 symptoms (duplicated libraries, language managers beside the distro, curl-pipe-sh, containers around it, drift, config formats, one-off scripts ...) each with evidence, a measure on our machine, who pays and the cause its evidence points to; the author's thesis (the split of responsibilities) beside the counter-thesis (missing contracts at the seams); the author's sharpening (a shared view of the whole) measured on linux-phone-oco, and what rhizoid and the rhizome do to acceptance, licences and review; the layers above the OS and four checks for when a layer is natural; state and action as the floor, sending by default, and the author's pictured flow against what exists; one system with preferences as options; what makes a distro speak for itself; the decision, amended, and its failing test | [docs/idea-koyaanisqatsi.md](docs/idea-koyaanisqatsi.md), the answer of `tad q idea-koyaanisqatsi` written down; `tad q symptoms` (`--root R`); `tad q about --subject idea-koyaanisqatsi` |
| every need a computer program has, as one tree bottom up - what provides each on this machine and how many duplicate it, why nothing finds a need, and why a representation is composed and not data; the decision (needs as rows, providers asked of their owners) and its failing test | [docs/the-tree-of-needs.md](docs/the-tree-of-needs.md), the answer of `tad q the-tree-of-needs` written down; `tad q program-needs` (`--under N`); `tad q about --subject the-tree-of-needs` |
| the whole as one document for people | [OVERVIEW.md](OVERVIEW.md), the answer of `tad q overview` written down (decision `2026-12-02-the-overview-is-a-query`) |

Record a notion, pain, candidate or question with `ikb notion|notion-explained|notion-in-the-world|notion-links|answer|teaching|teaching-ranked|example|pain|candidate|question|measure|ours|plain`; a finding is `ikb research`,
a page read is `ikb source` (its `--takes` says what it said and the day it was read). Nothing here is built
yet: no code, only what was found and decided.

<!-- idealkb:begin - kept by grenudi/ideal-knowledge-base at the release idealkb.toml names: change it there -->
## Finding what is known
Ask a query; never read `data/` or `docs/` to answer - they are the database's files and the pages for people.

| To know | Ask |
|---|---|
| how a subject stands, then all that is known of it | `tad q about --subject S` (`--whole true` for every record in full; `tad q about` lists the subjects, and where a summary is due) |
| the work ahead (an item closed without doing is `--status dropped`, with its note: why, and whose word) | `tad q next` (`--about S` for one subject) |
| what you may take now, and why the rest may not | `tad q ready --for keeper\|builder\|research` (`--show ready` for the picks only) - the one picking query; a brief names it and carries no picking SQL. An item `--witness person` is skipped ("needs a witness") until a person's go is open: `ikb backlog-go --id ID --until "$(date -Is -d +1hour)" --outcomes "if X then it proves Y"` (a go lists its outcomes; they go into the item's note; `--image-sha256` names the image the go covers, exactly 64 lowercase hex, kept as the item's own field `image_sha256` for a gate to read). An item with no rank shows `finding: unranked` and comes first, not last |
| the author's turn as said, with the moment, tied to what it led to | `ikb turn --at "$(date -Is)" --text "his words verbatim" --about ID [--after TURN_ID]` - the base of the question's owner keeps it; `tad q about ID` and `tad q recent` show it |
| a thing, its kind, and its answers to the eleven questions (which are left) | `ikb thing --title T --kind K [--level kind\|variant\|one]`, `ikb answer --thing ID --question q-which --says "..."` (or `--to ROW`; not known yet is said: `--says "not known yet"`), then `tad q unanswered [--thing ID]`; the kinds and the questions are rows (`tad q row --id q-why`), never copied into a skill |
| how far what we send has got, per target and stage | `tad q upstreaming` (`--upstream U`); `tad q upstreaming-counts` for the totals |
| where something is said | `tad q find --text WORDS` |
| one record whole | `tad q row --id ID` |
| what was recorded lately | `tad q recent` (`--days N`) |
| anything else | `tad statements`: every query and record, with its parameters |

At a task's start ask only about its subject (`about --subject S`, or `next --about S`) and act. Every
answer gives each record by its brief, its one line. Read deeper - `row --id`, `--whole true`, a file past
its first paragraph, another subject, `tad statements` - only when a step needs more. Long answers read best
with `--format csv`.

## Recording
Record with `ikb` (`sh bin/install-ikb.sh` once installs it): `ikb --help` lists the records of this base, one line each; `ikb help RECORD` gives the one you need, its options written from `records/*.sql`. Then `ikb RECORD --option value`: long text from a file or stdin (`--found @-`), the id made from the brief, canon and render done after - never SQL, never by hand. Each record names what it is about (`--about`) and, for a decision or a research, its brief (the record in one line; the title is the brief of the rest), then land. A change to a row no record covers (a status, a wait, a field of a decision, a source taken away): `ikb set TABLE --key K --field NAME=VALUE`, `ikb remove TABLE --key K` - checked, never `tad sql`. Where `tad q about` says a summary is due for a subject you recorded into, renew it: `ikb summary --about S --says ...` - how it stands now, naming the records that carry it.
A purpose's name is its record's id: made without a date it is cut at 24 characters and said on a line `name ID`; an agent working on it is called ABBR--ROLE--DOMAIN--PURPOSE, which `ikb name --role R --purpose ID [--domain D]` prints (DOMAIN is this repository, or a lane by `--domain`; ABBR is one part per name part: initials, a thing's `--abbr` kept whole - ideal-knowledge-base is ikb).
A thing there are many of with one shape is a row; prose read once in order is a file (README, this entry,
a brief), and a file opens with its own brief: its first paragraph says what it holds. Research is both: its finding a row, its own material - notes, excerpts, measurements - a dated
folder the row names (`--material auto` makes `research/ABOUT/DATE/`); redone, a new row `--supersedes` the old.
Work headed to others (a patch, finding, correction or question for a project, list, wiki, standard, person or another base) is an upstream item: `tad q upstream` shows where each stands; record with `ikb upstream-item --from-work ID`. A prepared series, its cover letter and send notes go in `upstream/DESTINATION/ITEM/` (`--file auto` makes it; any other place is refused); research keeps only the material behind it. A patch carried in a fork until its upstream has it names the fork (`--carried-in FORK-ID/BRANCH`; the fork is an upstream of its own: `ikb upstream --fork-of ORIGINAL`); `tad q carried` says which to keep and which to drop at the next rebase. Its tag column - UPSTREAM, FROMGIT, FROMLIST, OURS - is how far the patch has travelled, read off the item's state; the fork's commit subjects carry it as `FROMLIST(item-id): subject` (`bin/check-fork-tags.sh BASE REPO RANGE` finds one that disagrees). A workaround standing in for an upstream fault is marked `WORKAROUND(item-id)` in place and its place goes in the item's `--local-ref`; it ends when the item lands. Move an item on as the replies come (`ikb upstream-state --state accepted --reviewed-by "Name"`), never leave it as it was sent.
A value that comes from observing something - a version, a count, a state - is a field with the day it was observed and what it was observed from, or it is not stored and the query asks; a row never carries one without its age.
A decision never edited when it changes: a new one `--supersedes` it whole or `--amends` it in part, says who it binds (`--scope`) and the backlog item that carries it out (`--tracked-by`); `tad q decided` reads where each stands - superseded, in work, carried out, untracked - from that work.
<!-- idealkb:end -->
