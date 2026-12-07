<!-- Generated from data/ by tad. Do not edit by hand. -->

# Backlog

<a id="osfact-answers-in-a-declared-shape"></a>
### lab-tools: osfact answers for its model in a declared shape, from the same code path as its text (first owner made askable)

Status
: open

Note
: For the lab-tools lane. The lane already holds the items: osfact-model-askable, osfact-composition-as-data (rank 14), osfact-verify-root (rank 15), walleye-profile-tests-ask-osfact (docs base). The direction asks two things of them. Rank them first: of 47 pains this is the root with the most cost per pain (9 pains, the walleye run losses among them). And give the answer a declared shape: the JSON's schema generated from osfact's own types and published with the release, text and JSON from the same emit path (libxo's rule; bootc status: never parse the human form), so that tad or any tool can check what it reads. Prior art read: osbuild's schema file per stage, Talos talosctl get -o json, Hubris app.toml, systemd's varlink style guide. When the lane ranks its rows, this row names them and carries no detail of its own.

Waits
: the Top Coordinator passes it to the lab-tools lane (docs base); it is that lane's own open items ranked first, not a new one

About
: model-not-askable

Opened
: 2026-12-02

Needs
: build

Proof
: walleye's profile tests are one Rust test that asks osfact (docs item walleye-profile-tests-ask-osfact) and no host test parses a part's TOML: measure model-rederived for google-walleye-lab falls from 15 toward 0

Rank
: 1


<a id="tad-joins-another-owners-answer"></a>
### tad-engine: a table may be another owner's answer, and a reference may point into another base (the join nobody has)

Status
: open

Note
: For tad-engine. Today tad types rows and references inside one base; between bases and between tools there are only names (--project, pull-request numbers, versions in prose, ids of another base typed as text). Two additions, each small and each paying on its first use. (a) A declared foreign table: tables.toml names a table whose rows come from a command's typed output (osfact compose --format json, cargo metadata, udevadm info --export-db --json, another base's tad query), with its fields declared and checked like any table; queries join it; nothing is copied into data/. This is adapters, not import (Trustfall, osquery extensions, Steampipe) on what tad already runs (DuckDB reads JSON). (b) A reference rule whose target is a table of another base (to = ["docs:backlog"]), resolved through the base key tad 0.8.0 already reads, so that a row here can point at a row there and tad check refuses a dangling one. Unknowns to settle first, cheaply: how a base finds the other base on a machine and in CI (rhizoid's graph already knows the edges); what a check does when the other owner's command is absent (not known yet, never passed). Not in this step: Trustfall as the query surface, recursion helpers, incremental views - each waits on evidence.

Waits
: the Top Coordinator passes it to the tad-engine builder; research first (look around: DuckDB read_json and ATTACH, Trustfall's adapter, osquery's table specs)

About
: reference-by-identity

Opened
: 2026-12-02

Needs
: build

Proof
: research/the-os-described-as-data/2026-12-07/probe/joins: tad check says all is well there (2026-12-07 with tad 0.8.0: 5 problems - decided_by names nothing in one-research:decisions, observed_as names nothing in running); the probe belongs in tad-engine's suite as a fixture

Rank
: 2


<a id="tools-table-is-the-catalogue-of-owners"></a>
### docs: the tools table becomes the checked catalogue of owners - what each owns, the command that answers, no version written

Status
: open

Note
: For docs and orchestration. The tools table (practice 46, docs #1204 and #1207) is already the place that says who owns which facts - the schema of the whole. It has one row, its models and ask fields are prose, and its about already carries a stale copy (osfact-v0.30.2 while the latest tag is osfact-v0.31.1; osfact released four versions on 2026-12-02). Make ask a command with a declared answer that a check runs; take the version out of the row (it is asked of the release, or read through rhizoid's graph); add the other lab-tools tools (lab-tools-tools-records). With tad-joins-another-owners-answer, a tools row is what declares a foreign table - one place, not two.

Waits
: the Top Coordinator passes it to orchestration (docs base); item lab-tools-tools-records (rank 17) is its second half

About
: one-owner-per-fact

Opened
: 2026-12-02

Needs
: build

Proof
: tad check in docs refuses a tools row whose ask command does not run or whose answer does not match its declared shape; no row holds a version (measure version-copies for docs' tools table is 0)

Rank
: 3


<a id="one-service-declared-once"></a>
### lab-tools: a service is declared once in osfact and rendered for each init - no unit and init script written side by side

Status
: open

Note
: For the lab-tools lane. Three pains of the last days come from a service or package written for one init or one format (walleye runs 26 and 27 failed both awake checks on OpenRC). osfact's init adapter already holds how each init switches a neutral service on; the step is that the service itself - what runs, when, what it needs - is declared once and both forms are rendered. Read first: NixOS modular services (a portable core, process.argv, plus one module per service manager; in development since 25.11, the only typed init-neutral core found), finix and sixos rendering one module tree for other inits, s6-rc's compiled and checked service database, Debian's utrans for what survives translation from a unit. No distribution shares such a description: Alpine and Nura write two files per service. If ours works it is worth offering - the author's word first.

Waits
: the Top Coordinator passes it to the lab-tools lane; it continues decision 2026-12-02-system-relations-are-osfact-s-typed-model and item lpoco-awake-openrc

About
: once-per-variant

Opened
: 2026-12-02

Needs
: build

Proof
: osfact check passes lpoco-awake, lpoco-health and console-scale on both an OpenRC and a systemd composition from one declaration each; on systemd the rendered unit passes systemd-analyze verify

Rank
: 4


<a id="one-joins-shrink"></a>
### ideal-agent: the drift round records, place by place, the string joins and copies - four kinds beside logic in shell - so the trend is a query

Status
: open

Note
: For ideal-agent and the patrol. The measure that shows whether the direction works. One kind exists: ideal-agent shell-logic (baseline of 2026-12-02 in measures: google-walleye-lab 202 of 223 .sh files carry logic, docs 35 of 37, surya-lab 28 of 33, lab-tools 24 of 30, ideal-knowledge-base 20 of 24). Three kinds are not counted by anything yet, so they are not known yet: model-rederived (tests that parse another tool's files instead of asking it; a reader counted 15 in walleye by hand), version-copies (a release's version written outside the one place its pin lives; google-walleye-lab #1806 was one), name-joins (fields holding another base's id as free text with no reference rule). Each drift round writes a row per place and kind (ikb measure here, or the same table where the patrol records); tad q shrinking gives first, latest and change. Also wanted: no script carries the phone-side mark yet, so legitimate phone shell and drift are counted together. The measure counts, it does not prove - a falling count with a failing lane is not progress.

Waits
: the Top Coordinator passes it to ideal-agent (the patrol's drift round, scheduled 05:30 by ideal-agent #138)

About
: one

Opened
: 2026-12-02

Needs
: build

Proof
: tad q shrinking in one-research shows, for every lane, a second dated row of each kind; phone-side scripts carry their mark so logic-shell counts drift only

Rank
: 5


<a id="device-facts-as-rows"></a>
### A device's hardware facts as rows the tools ask: devicetree, the udev export, what was measured on the device (later)

Status
: open

Note
: Later, after the join exists. The display pain (the panel reports 62x110 mm and no tool held it) is one fact of many a device knows about itself and no owner holds. Precedents: Barrelfish's System Knowledge Base, osquery's table specs, dt-schema, Nura's deviceinfo_schema.toml. Not now because nothing could join such rows to osfact's composition yet. A contribution to Nura's deviceinfo schema would be the shared form - question nura-deviceinfo-contribution, the author's word.

Blocked by
: tad-joins-another-owners-answer

About
: facts-as-tables

Opened
: 2026-12-02

Needs
: research

Proof
: a query answers 'what is the panel's size on walleye' and 'which driver bound which node' from rows read on the device, not from a script

Rank
: 6


<a id="tad-renders-a-document-from-a-query"></a>
### tad-engine: a document rendered from a named query - text out as it is, so no jq stands between the data and the page

Status
: open

Note
: Seen making OVERVIEW.md (the author's turn 2026-12-02-a-summary-rendered-from-the-data). tad render makes one page per table and nothing else; tad query writes box, csv, json, markdown (a table) or line, none of which gives a text column back as text. So the overview is one named query, queries/overview.sql, whose rows are the document's blocks - every table and mermaid diagram built in SQL from the rows - and one pipe turns its JSON into the file: tad q overview --format json | jq -r '.[].md' > OVERVIEW.md. Wanted, either form: a text format for query (each row's one column written as it is), or tad render taking named queries as pages (render --query overview --to OVERVIEW.md) so CI can keep such a page fresh like the table pages. Until then the page is renewed by hand with that one command and no check sees it go stale.

Waits
: the Top Coordinator passes it to the tad-engine builder

About
: text-is-a-rendering

Opened
: 2026-12-02

Needs
: build

Proof
: in tad-engine's suite: a named query whose rows are Markdown blocks is written to a file by tad alone, byte for byte what the rows hold

Rank
: 7


<a id="idealkb-summary-over-a-bases-own-rows"></a>
### ideal-knowledge-base: a summary of a subject whose knowledge is the base's own rows, and a summary in ordered parts

Status
: open

Note
: Seen making the structured summary (the author's turn 2026-12-02-a-summary-rendered-from-the-data: 'we have summary record for it ?'). There is one: ikb summary, one row per subject, at most 1500 characters, condensing the standing records about it (decisions, research, log, turns). It fits the whole ('one' has its summary) and was refused for the parts: a root's knowledge is its pains, rows of this base's own table tied by pains.root, not by about, so the record found nothing to condense ('condenses is required'). The base therefore keeps each root's plain explanation on the notion itself (notions.explained, ikb notion-explained), and the order of the parts lives in the overview query. Wanted: the summary record reading what a base declares as a subject's own rows (a base says which of its tables point at a subject, as it says what about may name); whether a summary needs ordered parts is for idealkb to weigh - this base did without.

Waits
: the Top Coordinator passes it to the ikb lane

About
: one

Opened
: 2026-12-02

Needs
: build

Proof
: in idealkb's suite: ikb summary on a subject known only through a base's own table (here a root notion, known through its pains) is kept, and names those rows in condenses

Rank
: 8


<a id="owners-say-which-questions-they-answer"></a>
### The catalogue of owners says, for each of our tools, which natures of thing it holds and which of the eleven questions it answers - our own grid

Status
: open

Note
: From research natures-of-things-and-their-questions. The grid in answers describes a plain Linux machine. The same grid for our own tools would say what the direction is building toward in countable terms: osfact holds things at rest and wishes written down and answers what, where and (since 0.31.0) how do we know; tad and ikb hold observations and wishes and answer whose and why; git-rhizoid holds where things came from between repositories; nothing of ours answers who ends you. It also gives the declared shape of an owner's answer (step osfact-answers-in-a-declared-shape) its fields: wherever one of the eleven applies, the answer carries it, as a reference to the thing that is the answer.

Waits
: the Top Coordinator passes it to orchestration (docs base), with step tools-table-is-the-catalogue-of-owners

Blocked by
: tools-table-is-the-catalogue-of-owners

About
: q-ask

Opened
: 2026-12-02

Needs
: research

Proof
: a query over the tools table prints our grid - nature by question, which tool answers, in what form - and every empty cell is a named gap, not a surprise

Rank
: 9


<a id="facts-name-their-stage"></a>
### For osfact's and the device layer's facts: a column saying at which stage each is known and how it reaches us (asked of the thing, carried from its origin, typed)

Status
: open

About
: it-answers-or-is-described

Opened
: 2026-12-03

Needs
: research

Proof
: a query lists every fact with its stage and route, and counts the typed ones; the count is the measure to bring down

Rank
: 10


<a id="kinds-and-questions-owned-by-idealkb"></a>
### Point the natures and questions at idealkb's rows as their owner

Status
: done

Note
: Done 2026-12-03 at idealkb 0.33.0: answers.nature and notions.answer_is refer to kinds, answers.question and notions.lacks to thing_questions; the overview takes the wording and the order of the questions from those rows; the 18 notions say idealkb owns the list and keep what the research says around it. Left as a copy: each such notion's name (a required field), and the order of the seven kinds in the overview (kinds has no order field).

About
: thing-at-rest

Opened
: 2026-12-03

Proof
: tad check passes with the references pointing at kinds and thing_questions


<a id="lisp-measure-repl-in-crius-shell"></a>
### The measure that decides a Lisp: in crius' first shell, a REPL over a typed value received live from another program - Steel embedded vs a typed command language in Rust

Status
: open

Note
: Decision 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius (replacing 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one). Read schemesh (a shell fused with a Chez REPL) and scsh first. Count for each way: lines of glue between the REPL and the Rust type, copies of the value, whether the REPL sees the type's fields without a schema written twice. The way with no second schema and no copy wins; if neither needs a Lisp, the answer is no Lisp. Steel's cost, known now: pin 0.8.x in process, register our types by value (values cross by clone), no dylib path (abi_stable quiet since 2023), our own sandbox (none yet).

Waits
: crius' first Rust shell (crius is the author's direction for later; it starts on his word)

About
: a-lisp-for-one

Opened
: 2026-12-07

Needs
: research

Proof
: test still to write, in crius' repository, in Rust: a typed value sent by one running program is read and changed from the shell's REPL and handed on, with no text in between; run once with Steel embedded and once with a typed command language in Rust; fails until the shell exists

Rank
: 1


<a id="crius-turns-recorded"></a>
### Record the author's crius turns of 2026-12-03 and 2026-12-04 here, verbatim, as turns about the notion crius

Status
: done

Note
: Done 2026-12-07: turns 2026-12-03-225521 and 2026-12-03-231118 (UTC; the second is 00:11 on 2026-12-04 local time), verbatim from the Top coordinator's note author-crius-turns.md.

Waits
: the Top coordinator, which holds the transcript

About
: crius

Opened
: 2026-12-07

Proof
: tad q about --subject crius shows his turns of 2026-12-03 and 2026-12-04

Rank
: 2


<a id="lisp-look-again"></a>
### Look at the Lisps again by 2027-06: Metacarp as Carp's compiler, Steel at 1.0 or in Helix, Pre-Scheme's state

Status
: open

Note
: What would change the decision: Steel 1.0, or merged into Helix after its next release (none since 25.07.1, 2025-07-18); Metacarp replacing the reference compiler with more than one author; a Rust-native Lisp with static types sharing Rust's types; a Lisp DSL compiled into Rust (ISLE's way) wanted by a tool of ours; Snix becoming a drop-in Nix; Pre-Scheme's restoration landing. Also read what the census could not: Scopes, Cakelisp, newLISP.

About
: a-lisp-for-one

Opened
: 2026-12-07

Needs
: research

Proof
: a new landscape research row about a-lisp-for-one that supersedes lisp-landscape-2026-12-07, with its sources read that day

Rank
: 3


<a id="argenv-declares-needs"></a>
### argenv grows from what a program is given to what it needs: commands, libraries, users, files, services, setup steps - declared once in Rust, emitted as package depends and systemd drop-ins, checked by PROGRAM needs --check

Status
: open

Note
: Decision 2026-12-07-needs-declared-once-made-true-by-their-owners. The test cannot live here (one-research holds no code): it belongs in argenv's repository, raised to the Top for argenv's owner. First step there: the declaration type and the check, asking pacman -Qo and pkg-config (pacman answered 8 of 9 of osctrl's needs); then emitting PKGBUILD depends through the conveyor, and sysusers.d/tmpfiles.d/units. A need is named by capability (a command, a library by pkg-config name, a file) where the distro can resolve it, else by package.

Waits
: argenv's owner, through the Top

About
: a-script-that-declares-its-needs

Opened
: 2026-12-07

Needs
: build

Proof
: test still to write, in argenv's repository, in Rust: a program declaring a command and a library it needs, one absent, gets from needs --check the unmet one named with its owner (pacman -Qo / pkg-config), before it runs - fails until argenv declares needs

Rank
: 1


<a id="setup-is-units-not-scripts"></a>
### Propose to the Top and ideal-agent: a machine's setup is units that ask the fact's owner before they act, shipped in packages (osctrl-arch PR #6's shape), never a setup script

Status
: open

Note
: Decision 2026-12-07-needs-declared-once-made-true-by-their-owners. Our three reconcilers by hand (osctrl's first start, conveyor init-repo, the lab machine's idempotent scripts) each re-ask what an owner already answers. Arch's devblog (2026-08-09) moves its own scriptlets to hooks applying sysusers and tmpfiles. The proposal names osctrl-arch #6 as the example and lists which lab-machine steps would become units.

About
: a-script-that-declares-its-needs

Opened
: 2026-12-07

Needs
: research

Proof
: the proposal sent to the Top, and its answer recorded as a turn or decision here

Rank
: 2


<a id="needs-by-capability-measure"></a>
### Measure whether needs named by capability resolve on Arch: of our programs' commands and libraries, how many map to one package through pacman -F or pkgfile

Status
: open

Note
: Decision 2026-12-07-needs-declared-once-made-true-by-their-owners. pkgfile's database is empty on the lab machine and pacman -Fy needs root: not run. RPM's pkgconfig()/file provides is the vocabulary to copy; this measure says whether Arch can answer it.

Waits
: root on the lab machine for pacman -Fy, on the author's go

About
: a-script-that-declares-its-needs

Opened
: 2026-12-07

Needs
: research

Proof
: a research row with the count: needs resolved to exactly one package, to several, to none

Rank
: 3


<a id="tad-reference-in-a-list"></a>
### tad-engine: a reference rule over a list field checks each element and names the one that names nothing

Status
: open

Note
: For tad-engine, passed by the Top. Today check_rules compares a list's JSON text with the target keys, so a good list is refused and a bad element is never named (research what-tad-lacks-for-one-view-2026-12-07). Multi-valued references are how a unit wants several units, a package depends on several, a service runs on several nodes; without this they become link tables or unchecked comma strings (the base's own world_sources field is one).

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: research/the-os-described-as-data/2026-12-07/probe/dangling-list: tad check exits 1 with exactly one problem, naming u-missing (2026-12-07, tad 0.8.0: 2 problems, comparing the lists' whole text, neither naming u-missing); and in research/the-os-described-as-data/2026-12-07/probe/joins the wants lists pass


<a id="tad-pull-and-inbound"></a>
### tad-engine: read a row nested with what it refers to (pull), and list what refers to it (inbound), from the declared reference rules alone

Status
: open

Note
: For tad-engine, passed by the Top. The author's 'assemble nested views only on read' and 'traverse forward and backward': tad knows every edge from rules.references, so both reads are generic - no hand-written joins per question. JSON out, the same shape as Datomic's pull; across bases once tad-joins-another-owners-answer lands.

Blocked by
: tad-reference-in-a-list

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: a test to write in tad-engine over research/the-os-described-as-data/2026-12-07/probe/joins: tad pull --id sshd --depth 2 gives sshd with its host walleye and its wanted units nested; tad pull --id walleye --inbound lists sshd and network-online - with no query written for either


<a id="tad-declared-views"></a>
### tad-engine: a declared view - a named, possibly recursive SQL view that queries and reference rules use like a table

Status
: open

Note
: For tad-engine, passed by the Top. The rule of Datalog without a second language: a view is defined once and every question builds on it, instead of each named query repeating its recursion. DuckDB runs it (WITH RECURSIVE, USING KEY); timed at 0.63 s over 100k rows (research tad-scale-and-a-desktops-facts-2026-12-07).

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: a test to write in tad-engine: a view wanted_by (recursive) declared beside the tables; a named query selects from it, and a reference rule may point into it; tad check fails when the view's SQL fails


<a id="os-declared-rows-rendered-by-their-owner"></a>
### lab-tools: one lab machine's declared units and users as tad rows, rendered to native files by a Rust generator of their owner (systemd: units, drop-ins, presets, sysusers.d, tmpfiles.d)

Status
: open

Note
: For the lab-tools lane (osfact holds the init adapter), passed by the Top. One owner, three faces in one Rust crate: render (declared rows to the owner's native files), read (the owner's live answer as rows, the adapter), and its fixed checks (ascent where a fixpoint is needed). Rows first for systemd, then pacman (explicit packages), then a kernel config fragment, then argenv surfaces. Few: this desktop declares a few hundred rows (research tad-scale-and-a-desktops-facts-2026-12-07).

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: a test to write in lab-tools: the generator's output for the rows of the lab machine is byte-equal to the files it replaces, and systemd-analyze verify passes on it


<a id="systemd-answers-as-a-table"></a>
### lab-tools: systemd's units, users, groups, the kernel and mounts read live as rows in a declared shape - first through osquery's tables (osqueryi --json), never parsed from text and never stored

Status
: open

Note
: For the lab-tools lane, passed by the Top. Decision 2026-12-07-osquery-is-the-first-reader: a tad table answered by its owner names an osqueryi --json select (systemd_units, users, groups, user_groups, kernel_info, kernel_modules, mounts); the select maps osquery's names to our declared shape once. A Rust adapter of ours only where osquery lacks the table or the fact: pacman's dependencies and file lists through libalpm, argenv surfaces, a kernel config fragment.

Blocked by
: tad-joins-another-owners-answer

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: the table running of research/the-os-described-as-data/2026-12-07/probe/joins answered on the lab machine by osqueryi --json select id as unit, active_state as active from systemd_units, and tad check there passes


<a id="os-drift-is-a-query"></a>
### lab-tools: drift is a named query - what is declared and not observed, and what is observed and not declared - over declared rows joined to the owners' live answers

Status
: open

Note
: For the lab-tools lane, passed by the Top. The check that asks the owners: no copy of state, no second owner; ascent only where a rule needs a fixpoint SQL says badly.

Blocked by
: tad-joins-another-owners-answer,os-declared-rows-rendered-by-their-owner,systemd-answers-as-a-table

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: on the lab machine the query lists nothing once the generator's files are in place, and lists exactly a unit disabled by hand


<a id="osquery-5-24-on-arch"></a>
### osctrl-arch: osquery 5.24 or later on Arch, so pacman_packages answers what is installed and why (explicit or dependency)

Status
: open

Note
: For the osctrl-arch lane, passed by the Top. Upstream merged pacman_packages on 2026-08-13 (PR 9035), in 5.24.0, 5.24.1 and 5.25.0; Arch extra and CachyOS still ship 5.23.1. Either the Arch package is flagged out of date and moves, or osctrl-arch carries osquery itself in its signed repository (its own choice). Dependencies and file lists are not in that table: those stay for a Rust adapter over libalpm.

About
: the-os-described-as-data

Opened
: 2026-12-07

Needs
: build

Proof
: on the lab machine osqueryi --json "select count(*) from pacman_packages where install_reason = 'explicit'" equals pacman -Qqe | wc -l (262 on 2026-12-07)


<a id="actor-view-is-a-table"></a>
### lab-tools: what a running actor sees is answered as rows - (actor, path, provider) from the unit's main PID and its own mount table, never parsed from text output; osquery has no such table

Status
: open

Note
: First: without this table no test of an actor's view can ask the owner. Read /proc/PID/mountinfo through a Rust crate (procfs) for the unit's main PID from systemd over D-Bus or varlink; offer it upstream to osquery as a table after.

Blocked by
: systemd-answers-as-a-table

About
: every-program-an-actor-with-declared-inputs

Opened
: 2026-12-07

Needs
: build

Proof
: the read half of research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs: actor.view().provider_of(path) gives the provider bound at start


<a id="needs-bound-to-providers"></a>
### argenv and the OS description: each declared need gets a binding row (actor, need, provider: real, mock, pinned version, another actor); an unbound need is a check failing before start

Status
: open

Note
: The one new relation: a mock and a pinned version are two values of one field. Lives with the needs declaration (argenv) and the OS rows, not in a new manifest.

Blocked by
: argenv-declares-needs

About
: every-program-an-actor-with-declared-inputs

Opened
: 2026-12-07

Needs
: research

Proof
: a tad probe base with needs and bindings where tad check refuses a binding to a need no actor declared, and a named query lists unbound needs


<a id="systemd-renders-the-actor-view"></a>
### lab-tools: the systemd crate renders each actor's bindings into its unit's view (BindReadOnlyPaths, TemporaryFileSystem, ExtensionImages, DynamicUser, sockets) and rebinds live with systemctl bind

Status
: open

Note
: Render, read, check - the three faces the OS decision gave each owner's crate, applied to a unit's view. Socket activation for service providers: the caller waits on the socket while the provider changes.

Blocked by
: actor-view-is-a-table,needs-bound-to-providers,os-declared-rows-rendered-by-their-owner

About
: every-program-an-actor-with-declared-inputs

Opened
: 2026-12-07

Needs
: build

Proof
: research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs passes on the lab machine, run by its keeper as root: a need rebound while the actor runs changes what it sees, same PID


<a id="walleye-kernel-has-actor-views"></a>
### walleye: does our mainline kernel config enable user namespaces, Landlock and KVM - read from the kernel pack's config, no device change

Status
: open

Note
: For the walleye lane, read only. A VM per actor is already ruled out (4 GB; Qualcomm's hypervisor at EL2, reported); namespaces and Landlock decide whether actors cost the same few milliseconds on the phone as on Arch.

About
: every-program-an-actor-with-declared-inputs

Opened
: 2026-12-07

Needs
: research

Proof
: the three CONFIG values read from the built config and recorded with the day and the build they came from


<a id="argenv-declares-offered-doors"></a>
### argenv: an input gets an offered door - direction, kind (value, stream, capability), a local binding (a sealed memfd handed by a typed varlink call) and semantics (order, failure, release, authority) - emitted in the contract; a remote door must declare its failure

Status
: open

Note
: The failing test is written against argenv's real Input, to_record and document; it moves to crates/argenv/tests/surface_doors.rs. Additive, as ARCHITECTURE.md's 'third binding' seam allows. Proposed to argenv's owner through the Top; nothing built here.

About
: a-programs-surface

Opened
: 2026-12-07

Needs
: build

Proof
: research/a-programs-surface/2026-12-07/surface_doors.rs passes in argenv's tests


<a id="surfaces-held-is-a-table"></a>
### lab-tools: what a running program holds - its descriptors, sockets, shared mappings and memfds - read as rows (program, surface, kind, target) first through osquery's process_open_files, process_open_sockets and process_memory_map, Rust only where it lacks; drift against declared doors is a query

Status
: open

Note
: The read side of the decision, as actor-view-is-a-table is for the actors decision; osquery is already the first reader (2026-12-07-osquery-is-the-first-reader).

About
: a-programs-surface

Opened
: 2026-12-07

Needs
: build

Proof
: tad q on one lab machine lists a service's held surfaces beside its declared doors, and names one held but undeclared


<a id="our-programs-surfaces-counted"></a>
### Measure: the surfaces our own programs (tad, ikb, conveyor, lab-tools, osctrl) give and offer, each as value, stream or capability - how much a value door covers, and whether any needs to reach another machine

Status
: open

Note
: Decides how far the remote door is needed at all before a transport is chosen.

About
: a-programs-surface

Opened
: 2026-12-07

Needs
: research

Proof
: a measures row: counts by kind and by reach, read from the programs' code and their running descriptors


<a id="remote-door-measured"></a>
### Measure the network plug: one declared value door served to another machine by zenoh and by varlink over ssh, the far end killed mid-read - latency, what the reader sees, what the contract had to say

Status
: open

Note
: Not now: only after the local door works and the count says a remote one is wanted.

Blocked by
: argenv-declares-offered-doors,our-programs-surfaces-counted

About
: a-programs-surface

Opened
: 2026-12-07

Needs
: research

Proof
: a measures row for both, and a decision choosing the remote binding or none


<a id="skin-round-trip-measured"></a>
### A skin measured: an s-expression printer and parser over rust-analyzer's lossless tree, round-tripped on our own Rust crates - share of files back byte for byte, comments included, and every construct it cannot spell

Status
: open

Note
: The measure that decides whether syntax as a view is worth carrying: write the skin (print and parse over ra_ap_syntax, Rust's semantics untouched), run it over the ecosystem's Rust crates, count exact round trips and list what cannot be spelled (macro inputs first). Its home - rust-ide-one or a crate of its own - is its builder's call; proposed through the Top, nothing built here.

About
: a-program-composition

Opened
: 2026-12-07

Needs
: build

Proof
: research/a-program-composition/2026-12-07/skin_round_trip.rs passes, then the count over our crates is recorded as a measure


<a id="layer-views-asked-of-rustc"></a>
### rust-ide-one: show one function at a chosen layer - HIR, THIR, MIR, LLVM IR, assembly - asked of rustc on demand (-Z unpretty, --emit) and never stored

Status
: open

Note
: The lower layers are derived views, like the page's pipeline: asked when wanted, keyed by the source's hash, thrown away after. Waits on the skin measure only so rust-ide-one takes one change at a time; independent in kind.

Blocked by
: skin-round-trip-measured

About
: a-program-composition

Opened
: 2026-12-07

Needs
: build

Proof
: asking rust-ide-one for sum_of_squares at MIR and at LLVM IR gives what rustc -Z unpretty=mir and --emit=llvm-ir give for it


<a id="rustc-public-read-on-stable"></a>
### When rustc_public is on crates.io: read the MIR of one of our crates from a stable toolchain, and say whether a structure below syntax can be held without nightly

Status
: open

Waits
: rustc_public's first crates.io release (a 2026 project goal, not out on 2026-12-07)

About
: a-program-composition

Opened
: 2026-12-07

Needs
: research

Proof
: a research row with the MIR of one function read through rustc_public on stable, or why not


<a id="other-backends-run"></a>
### Run sum_of_squares through Cranelift and rustc_codegen_gcc beside LLVM and add their layers' real output: what each backend makes of the same MIR

Status
: open

Waits
: a nightly toolchain with rustc-codegen-cranelift-preview, and a libgccjit, on a machine where installing them is agreed

About
: a-program-composition

Opened
: 2026-12-07

Needs
: research

Proof
: the cranelift-clif and gcc-libgccjit layers carry excerpts from a run


<a id="argenv-renders-its-doors"></a>
### argenv: the command line becomes a rendering - argument, variable, --help, man page, completion, a varlink IDL and one door an agent reads alone, all rendered from the one declaration; hand-written verbs on top pass check only over declared doors

Status
: open

Note
: argenv already renders usage, man pages and completions from arg and env; what is new is the varlink method of the same key (zlink's shape), reading one door alone, and verbs. Proposed to argenv's owner through the Top.

Blocked by
: argenv-declares-offered-doors

About
: a-programs-surface

Opened
: 2026-12-07

Needs
: build

Proof
: research/a-programs-surface/2026-12-07/render_doors.rs passes in argenv's tests


<a id="ideas-encoded-measured"></a>
### Encode two real decisions whole as idea parts and relations - this subject's and a-programs-surface's - and count what the 20 parts and the base's tables leave over

Status
: open

Note
: The measure that decides which missing parts become rows: if assumption, consequence and objection are needed in most decisions, they earn a table; if the open linking phrase fills most gaps, the set is wrong. One-research's own work.

About
: a-program-composition

Opened
: 2026-12-07

Needs
: research

Proof
: a research row with the counts: parts used, relations used, what no part or relation could hold


<a id="realised-by-rust-checked"></a>
### A blueprint for Rust: an idea row names the Rust items that realise it; a check through rust-analyzer says each exists and is done (no todo!, unimplemented!), and works out which ideas use which from the calls between their items

Status
: open

Note
: The missing downward link (idea_relations specification-realised-by-code, held no), done as the Lean blueprints do it and never written twice. Home - tad or rust-ide-one - is its builder's call; proposed through the Top, nothing built here. Shares rust-analyzer with skin-round-trip-measured.

About
: a-program-composition

Opened
: 2026-12-07

Needs
: build

Proof
: research/a-program-composition/2026-12-07/idea_realised_by.rs passes


<a id="idea-gaps-proposed-to-idealkb"></a>
### Propose to ideal-knowledge-base the idea parts its standing tables lack - assumption, consequence, objection as rows; assumes, uses, is-a-kind-of as links - sized by the encoding measure

Status
: open

Waits
: the author's word on the proposal, and idealkb's owner

Blocked by
: ideas-encoded-measured

About
: a-program-composition

Opened
: 2026-12-07

Needs
: research

Proof
: a proposal row with its changes, approved or refused by the author


<a id="a-made-thing-names-its-owner-and-end"></a>
### ideal-agent: what a run makes that outlives it - a worktree, a user unit or timer - names its owner (the session) and its end when it is made, by the tool that makes it (branch, systemd-run), and the patrol counts what names none or whose owner has ended

Status
: open

Note
: Today branch (scripts/agent-env) makes a worktree with no owner or end, and ideal-agent prune removes one untouched three days and keeps a dirty one 'for its owner' - an owner recorded nowhere; on 2026-12-07, 13 worktrees older than three days hold uncommitted changes nobody can attribute. The owner and end go where the fact's owner keeps them: git's per-worktree config for a worktree, the unit's own properties for a systemd-run try (docs 2026-11-23-a-try-ends-by-itself already sets RuntimeMaxSec). Proposed to ideal-agent's owner through the Top; one-research builds nothing.

About
: there-is-no-one-offs

Opened
: 2026-12-07

Needs
: build

Proof
: research/there-is-no-one-offs/2026-12-07/one_off_has_an_owner.rs passes in ideal-agent's tests on grig

Rank
: 1


<a id="leftovers-of-2026-12-07-to-their-owners"></a>
### The leftovers measured 2026-12-07 raised to their owners, nothing removed: 11 kernel worktrees wt-k-* and 2 walleye builder worktrees (14-16 days, uncommitted changes), and rust-ide-pin-move.timer held failed after its file was removed

Status
: open

Note
: From research/there-is-no-one-offs/2026-12-07/measure.txt. Chesterton's fence: what a worktree holds may be the only copy, so each owner looks before anything goes (decision 2026-12-02-a-run-leaves-nothing-of-its-own: removing another run's files waits on its owner or the author). The timer is done: the Top, its maker, cleared it with systemctl --user reset-failed on 2026-12-07, and no rust-ide unit is listed since (read back here). Left: the 13 worktrees, raised through the Top.

About
: there-is-no-one-offs

Opened
: 2026-12-07

Needs
: research

Proof
: each owner's answer recorded in its base; the patrol's next round finds none of these

Rank
: 2


<a id="bundled-copies-are-a-query"></a>
### lab-tools: bundled copies are a drift query - each copy a program carries of what a distro package provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()), observed, never kept by hand

Status
: open

Note
: Measured 2026-12-07: five Chromium copies on the author's machine, three carried by applications; no tool names them. The reader asks pacman's database (owners, provides) and ELF headers (soname); osquery has file and package tables but no relation between them - raise it to osquery if the reader proves it. Widened 2026-12-07 (browsers-and-vms-moved-the-cause-up-2026-12-07): the same query names one runtime per app (each Electron app's Chromium by version and content) and classes copied or shaded into archives (log4shell: 65% of copies were copied classes), found by content hash, not by name.

Blocked by
: os-drift-is-a-query

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: build

Proof
: research/idea-koyaanisqatsi/2026-12-07/bundled_copy_is_drift.rs


<a id="symptoms-measured-on-a-second-distro"></a>
### Measure the symptoms beyond one machine: Repology's per-project counts from a network that reaches it, and the same counts on a Debian and a Fedora image

Status
: open

Note
: Repology was unreachable from the lab machine on 2026-12-07; the measures so far are one CachyOS machine.

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: research


<a id="what-would-i-duplicate"></a>
### argenv: given a program's declared needs, ask the distro which provider answers each and what the program would duplicate - the distro speaking to the developer before acting

Status
: open

Note
: The developer's one layer down, asked rather than memorised.

Blocked by
: argenv-declares-needs,bundled-copies-are-a-query

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: build

Proof
: a test in argenv: a need the distro provides and the program also carries is reported as a duplicate, with the provider


<a id="the-narrowest-gate-is-seen"></a>
### linux-phone-oco: what waits on the author - his word, authorship, sign-off, go - is one ordered view the author opens, so the narrowest gate of give-back is seen and spent first

Status
: open

Note
: Measured 2026-12-07 (linux-phone-oco-as-a-case-2026-12-07): 20 of 31 unsent items wait on the author. Raise to the Top: the item belongs in linux-phone-oco's base, offered from here.

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: build

Proof
: a query in linux-phone-oco's docs base that lists every upstream item and backlog item waiting on the author, oldest first, with what each would unblock; 20 items on 2026-12-07


<a id="give-back-measured-against-debian"></a>
### Measure give-back as the rhizome makes it default: of the topics carried in our forks, how many are sent and how many landed, each month, beside Debian's 9% forwarded

Status
: open

Note
: 2026-12-07: 22 carried, 2 of 34 outside items sent, 1 landed. The measure tells whether offered-by-default becomes accepted.

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: research


<a id="the-four-checks-on-ones-layers"></a>
### Apply the four checks - print, ask, step, add not hide - to every layer one proposes (tad rows, the owner crates that render them, argenv's doors, the actor view, the os-data reader) before it is built; a layer that fails one is redesigned or not made

Status
: open

Note
: From a-natural-layer-has-a-transparent-seam-2026-12-07: one's own layers must not become the next disease.

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: research

Proof
: a row per layer of one's design with the four checks answered and evidence; none failing 'add, not hide'


<a id="a-review-is-keyed-by-content"></a>
### tad-engine or ikb: a review is a row keyed by a content identity - a git tree or blob id, a Nix store path or NAR hash - with the reviewer's key, the verdict and a transparency-log entry; one table every base can hold and Nix's substituter trust can read

Status
: open

Note
: The narrowest join of the author's pictured flow (communication-opt-in-and-the-flow-2026-12-07): search, graph and trust exist apart under different identities; trust on content joins them. Learn from cargo-crev's proofs and sigstore's Rekor before choosing a format.

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: build

Proof
: a test: a review row naming a git tree id and signed by a key is read back by tad and checked against the signature; a row naming a name and not a hash is refused


<a id="forwarding-is-the-default-in-our-forks"></a>
### linux-phone-oco: every topic carried in our forks is an upstream item unless it is marked local, with the reason - forwarding the default, staying local the declared exception; then measure what is sent and what lands

Status
: open

Note
: The smallest test of the author's opt-out claim (communication-opt-in-and-the-flow-2026-12-07); needs nothing new. Offered to linux-phone-oco through the Top.

Blocked by
: give-back-measured-against-debian

About
: idea-koyaanisqatsi

Opened
: 2026-12-07

Needs
: build

Proof
: a query in linux-phone-oco's base: carried topics with no upstream item and no local mark is zero; the give-back measure before and after


<a id="providers-of-a-need"></a>
### lab-tools: the os-data reader answers what provides a need here - providers(need) read live from the owners that declare provision (kernel, Wayland globals, portals, packages, units), with how each was asked; never parsed from a listing

Status
: open

Note
: Fails today: no os_data::needs. First rows: know-the-screen from wl_registry and /sys/class/drm, secure-channel from pacman and pkg-config. Then program_needs.provided_here becomes a query, not a field.

Blocked by
: systemd-answers-as-a-table

About
: the-tree-of-needs

Opened
: 2026-12-07

Needs
: build

Proof
: research/the-tree-of-needs/2026-12-07/providers_of_a_need.rs


<a id="needs-named-from-the-tree"></a>
### argenv: a program's declared needs name the tree's needs (program_needs ids), so a declaration and the question what provides it share one vocabulary

Status
: open

Note
: Joins what-would-i-duplicate: given the declared needs, the distro says which provider answers each and what the program would duplicate.

Blocked by
: argenv-declares-needs,providers-of-a-need

About
: the-tree-of-needs

Opened
: 2026-12-07

Needs
: build


<a id="the-tree-checked-by-count"></a>
### Check the tree's coverage by counting: every name of the twelve lists (about 700 - syscall classes, portals, Android groups and HALs, WASI, FIDL families, web APIs, systemd groups, Wayland protocols, freedesktop specs) tagged with a need; an untagged name is a gap

Status
: open

Note
: Today the tree was drawn by judgment from the lists' groups (needs-tree-2026-12-07); counting makes its completeness a measure.

About
: the-tree-of-needs

Opened
: 2026-12-07

Needs
: research


<a id="representation-says-its-kind"></a>
### Measure where our own tools parse another program's printed output instead of asking its owner, and mark each: a workaround with an upstream item asking for structured output, or a record of what was shown

Status
: open

Note
: From representation-not-data-2026-12-07: six of the twelve hardware tools here already emit JSON of their own when asked; libxo's one emitting site is the pattern for our Rust tools.

About
: the-tree-of-needs

Opened
: 2026-12-07

Needs
: research


<a id="who-acts-on"></a>
### lab-tools: the os-data reader answers who acts on a state now - each open with its mode, each lock and waiter, each watch and mapping of one path, with pid and program, read from /proc/locks and /proc/PID/fd, fdinfo and maps; since and why said not known, never parsed from lsof

Status
: open

Note
: The first step of event-based-model: the person met by a stall, or a program before it acts, can ask who else acts on the state. The inverse join of surfaces-held-is-a-table (by target, not by program), plus /proc/locks. Proof: who_acts_on.rs fails today (no os_data::acts_on).

Blocked by
: surfaces-held-is-a-table

About
: event-based-model

Opened
: 2026-12-07

Needs
: build

Proof
: research/event-based-model/2026-12-07/who_acts_on.rs


<a id="a-change-says-who-and-why"></a>
### tad-engine and ikb: every change to a row is kept as a change row - which row, who made it (the session's name), when, and why in the writer's words - so the base's owner tells its changes instead of leaving them to git's diffs

Status
: open

Note
: Our own case: backlog rows are replaced in place (8 earlier versions only in git); decisions and turns already append. The owner of a state is the one place that can state why (changes-told-who-why-lost-2026-12-07).

About
: event-based-model

Opened
: 2026-12-07

Needs
: build

Proof
: test still to write: after ikb set or a replacing record, tad q changes --key K shows the change with who made it, when and the stated why


<a id="owners-tell-by-default"></a>
### argenv: a door's owner sends each change of its state to those who subscribed - who, when, the action's name and the caller's stated why - and says when a subscriber fell behind; asked instead of told only where volume is high

Status
: open

Blocked by
: argenv-declares-offered-doors

About
: event-based-model

Opened
: 2026-12-07

Needs
: research

Proof
: a declared door's change reaches a subscribed second program with who, when and the action's name, and a subscriber that falls behind is told it lost changes, not silently dropped


<a id="bypass-seen-by-fanotify"></a>
### Measure fanotify as the check for writes that go around a state's owner: what it sees with the writer named (write, mmap, io_uring, another mount namespace) and when its queue overflows

Status
: open

Waits
: root on a lab machine (not a test device)

About
: event-based-model

Opened
: 2026-12-07

Needs
: research

Proof
: a measure: of writes to a watched tree by write(2), mmap, io_uring and another mount namespace, how many fanotify (FAN_REPORT_FID, pidfd) reports with the writer, and the rate at which it overflows


<a id="accesses-declared"></a>
### argenv: each need a program declares says how it acts on its state - read or write, rate, how fresh, how long it may wait - so every actor on one state is seen before any runs

Status
: open

Blocked by
: argenv-declares-offered-doors

About
: event-based-model

Opened
: 2026-12-07

Needs
: build

Proof
: a program's declaration names each state it touches with its access - read or write, how often, how fresh it must be, how long it may wait - and tad q lists every actor on one state from the declarations alone


<a id="sharing-chosen-from-the-view"></a>
### Choose each actor's way of sharing a state from the view of all of them - no dependence, a subscription, a hold window, or the single writer for a term only where writes conflict - computed from declarations, checked against the running system

Status
: open

Blocked by
: accesses-declared,who-acts-on

About
: event-based-model

Opened
: 2026-12-07

Needs
: research

Proof
: given the declared accesses of every actor on one state, a query or solver gives each actor its way - none (a snapshot), subscribe, a hold window (lease) or the single writer for a term - monotonic operations first with no coordination, and the choice is checked against what who-acts-on observes


<a id="states-with-many-writers"></a>
### Measure how many states on this machine have more than one actor, and more than one writer, at once - the size of what a view of all would have to choose for

Status
: open

About
: event-based-model

Opened
: 2026-12-07

Needs
: research

Proof
: a measure on the author's desktop: how many files and shared mappings have more than one process acting on them at once, how many with more than one writer, read from /proc, with the command


<a id="cpu-told-measured"></a>
### Measure the CPU's own events: a write to a shared cell wakes its waiter in hardware (MONITORX/MWAITX here, UMWAIT on Intel, LDXR then WFE on an ARM core) within 2 us at the median, the change saying who wrote it and why

Status
: open

Note
: Fails today: no one_events. Its home is chosen with event-based-model's backlog (a change told by whoever writes it). Run on the x86 desktop (Ryzen 5 3600: mwaitx present, waitpkg and uintr absent) and on an ARM board or phone we already hold (WFE; WFET only on ARMv8.7). Its numbers are what any fabric is weighed against.

About
: event-lisps-and-layers

Opened
: 2026-12-07

Needs
: build

Proof
: research/event-lisps-and-layers/2026-12-07/told_by_the_cpu.rs


<a id="soc-fabric-tells-core"></a>
### On a SoC with fabric beside its cores (PYNQ-Z2 at 129 USD with openXC7 first; Kria if published latencies matter more than open tools): the fabric writes a change into a cache line over ACP and wakes a core sleeping on it with WFE - measured against cpu-told-measured

Status
: open

Note
: From lisp-hardware-beyond-pcs-2026-12-07: on Zynq UltraScale+ an ACP write lands in L2 in under 100 ns, a core's read of the fabric costs 590 ns. Unknown: whether a coherent fabric write clears the core's exclusive monitor and wakes WFE - the first thing to see.

Waits
: the author's word: a board is his decision and his purchase

Blocked by
: cpu-told-measured

About
: event-lisps-and-layers

Opened
: 2026-12-07

Needs
: research


<a id="fpga-batch-task-named"></a>
### Before any PCIe FPGA board is bought: name one task that crosses the link once per batch (a whole heap trace, a queue of events), with its CPU baseline measured and the gain it would need

Status
: open

Note
: If named and the CPU baseline leaves room: a LiteFury (M.2, XC7A100T, 109 USD in April 2026) with LiteX, in a PC or an ARM board with PCIe (Rock 5B, Pi 5). A custom JLCPCB board only after the FPGA proof measured a gain (lisp-hardware-paths-2026-12-07).

Waits
: the author's word: a board is his decision and his purchase

Blocked by
: cpu-told-measured

About
: event-lisps-and-layers

Opened
: 2026-12-07

Needs
: research


<a id="diagrams-checked-on-land"></a>
### A page's diagrams are parsed before it lands, and its render is the same twice

Status
: open

Note
: Seen: session-log 2026-12-07-two-diagrams-unrendered. CI (or make check) parses every mermaid block in docs/ with Mermaid's own parser, offline, and renders each page twice to compare, so a label GitHub refuses or an unordered aggregate stops the change. Look first whether ideal-agent or tad already has a page check to grow, rather than a check of our own. 2026-12-07, steward: half of it now runs - CI writes every composed page from its query (bin/compose-pages.sh) and refuses a difference from the committed page, so an unordered aggregate shows as a failing check on some runs; idea-koyaanisqatsi's was found by running each query 6 times and fixed. Still open: parsing each mermaid block, and running the composition twice in CI to compare.

About
: text-is-a-rendering

Opened
: 2026-12-07

Proof
: a check that fails on a quadrant label with a colon, on a sequence note with a semicolon, and on a query whose two renders differ


<a id="capability-providers-asked"></a>
### lab-tools: the os-data reader answers the CPU's capability needs - providers(need) asked of cpuid (auxv HWCAP on ARM), best first, the fallback every machine has last, and choose(need) saying which adapter, who said so and why the better ones were passed over

Status
: open

Note
: Fails today: no os_data::needs. One port taken first: compute-in-vectors, against dispatch.rs's three adapters.

Blocked by
: providers-of-a-need

About
: hardware-aware-rust

Opened
: 2026-12-07

Needs
: build

Proof
: research/hardware-aware-rust/2026-12-07/capability_ports.rs

Rank
: 1


<a id="cpu-probes-counted"></a>
### Count the CPU probes in our own crates' dependency trees - std_detect, cpufeatures, memchr's, pulp's, each crate asking cpuid on its own - and the adapters each keeps; a measure per lane

Status
: open

Note
: Evidence for capability-providers-asked: how many places would ask one owner instead.

About
: hardware-aware-rust

Opened
: 2026-12-07

Needs
: research

Proof
: a measure row per lane: kind cpu-probes

Rank
: 2


<a id="per-level-build-measured"></a>
### Build one of our Rust tools at the baseline, at x86-64-v3, and with multiversion on its hot path; measure time, size and what each run chose, to say whether a recipe per machine pays beside run-time dispatch

Status
: open

Note
: The distro already serves v3 packages here (1134 names); the question is whether our own tools should.

About
: hardware-aware-rust

Opened
: 2026-12-07

Needs
: research

Proof
: measure rows per build: kind build-per-level

Rank
: 3


<a id="lowering-chain-named"></a>
### a-program-composition calls the whole of its layers the lowering chain, each layer with its binding time (compile, link, load, run) and how a Rust program reaches it (layer_reach), on its page and in tad q layers

Status
: open

About
: hardware-aware-rust

Opened
: 2026-12-07

Needs
: research

Proof
: tad q layers shows binding time and reach for all 21 layers

Rank
: 4


<a id="oxur-weighed"></a>
### Run Oxur's oxur-ast two-way converter through skin-round-trip-measured's test on our own crates, before any skin of ours is written: share of files back byte for byte, comments included, and what it cannot spell

Status
: open

Note
: Practice 13: build on what exists. If it round-trips, contribute to it; if not, its gaps size our own skin.

About
: hardware-aware-rust

Opened
: 2026-12-07

Needs
: research

Proof
: research/a-program-composition/2026-12-07/skin_round_trip.rs run against oxur-ast, counted

Rank
: 5


<a id="composed-pages-checked"></a>
### one-research: composed pages in docs/composed/, listed as rows, written by bin/compose-pages.sh and checked by CI

Status
: done

Note
: Done by the steward's PR (steward/docs-structure): 14 pages moved and listed, idea-koyaanisqatsi's query made stable, links deepened and checked, README map one row.

About
: one

Opened
: 2026-12-07

Proof
: CI's step 'canonical, and the pages fresh' fails on a composed page that differs from its query


<a id="worktrees-end-on-land"></a>
### ideal-agent: a worktree ends when its change lands - 26 of one-research's, all clean and merged, were left under the worktree home on 2026-12-07

Status
: open

Note
: Measured 2026-12-07 with git worktree list and merge-base against origin/main: 26 worktrees, 0 dirty, 0 unmerged; names mix research/X, research-lead/X, research-X and read-N. Not removed by the steward: each belongs to its session. The sign: land reads main back but does not end the worktree it landed from.

Waits
: the Top passes it to ideal-agent's builder (land, or the patrol's round)

About
: one

Opened
: 2026-12-07

Proof
: after land, git worktree list no longer shows the worktree the change came from
