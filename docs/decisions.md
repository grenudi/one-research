<!-- Generated from data/ by tad. Do not edit by hand. -->

# Decisions

<a id="2026-12-02-the-base-is-the-repository"></a>
### 2026-12-02-the-base-is-the-repository

Date
: 2026-12-02

Brief
: one-research is a tad base at the repository root following idealkb 0.31.1, 0BSD, with tables for probing: notions, pains, candidates, questions

Decision
: one-research holds nothing but its knowledge base, at the repository root (no tad.toml base key), following ideal-knowledge-base 0.31.1 and tad 0.8.0, licensed 0BSD. Its own tables: notions (concepts as they emerge, by kind: root, property, mechanism, risk), pains (what we met in our own work, each tied to its root notion), candidates (systems of the world: what each types, kernel, phone fit, licence, governance, activity, cost, stance), questions (open, then answered by a research or decision). Findings are research rows, pages read are sources rows, the author's words are turns. about may name a notion, pain, candidate, question or backlog item.

Why
: The brief (the Top Coordinator, 2026-12-02, on the author's word): the base is this repository's whole meaning; the author: ikb is the only simple tool at hand to organise the notioning and researching itself. 0BSD is the author's preference (rust-ide-one decision 2026-12-02-licence-0bsd).

Rejected
: A knowledge-base/ folder as rust-ide-one has: there is no code beside the base here, so the folder would be a level with one meaning twice. A generic subjects table: notions, pains, candidates and questions are the subjects, each with its own shape; one more table naming them again would be a copy. A findings table of its own: a finding is what a research row already is. A root-cause table beside notions: a root cause is a notion; kind says which.

About
: one

Scope
: one-research; every session that records here


<a id="2026-12-02-one-is-the-join-among-owners"></a>
### 2026-12-02-one-is-the-join-among-owners

Date
: 2026-12-02

Brief
: One is the typed join among owners of facts over mainline Linux - one owner per fact, asked in a declared shape, referred to by identity, programs as views - not a new kernel, store or language

Decision
: What the one system is. One is the machine's facts and relations as one typed whole that can be asked: every fact has one owner that answers for it in a declared shape; owners refer to each other by identity, never by a name, a path or a version typed as text; a program - a test, a check, a report, a build step, an agent's question - is a view over the union of owners, kept true as facts change; and files (unit files, images, pages, patches, a command's text) are renderings produced from it, never read back to learn what the system is. One whole, not one store: the union is made by joins between owners left where they are. The kernel under it stays mainline Linux, whose own typed data (devicetree bindings, BTF, netlink specs) is one more owner. This is the author's sentence - one machine, one program, cohesive typed data with real relations, programs as views - reached from where we stand rather than from an empty disk.

Which of its parts already exist among ours. tad and ikb: typed rows, keys, references and named queries inside a base - the store and the asking. osfact: the composed system typed - parts, composition, the init adapter, package formats, which run proved a part. git-rhizoid: the edges between repositories and each pin's one mover. The tools table (docs): the catalogue of owners - who holds which facts and how to ask. rust-ide-one: Rust's own typed graph as the way agents and the author work on code. rhizome: identity by structure for code, imagined whole - the far end of the same road. ideal-agent's shell-logic and the patrol's drift round: the beginning of the measure. What none of them has, and no system read in the world has either: the join - an owner's answer in a declared shape that another owner can check and refer into.

The next steps, few, each paying on its first use (backlog, by rank; each is its lane's to take, passed by the Top Coordinator): 1 osfact-answers-in-a-declared-shape (lab-tools: the lane's own open items ranked first, the answer's shape declared - the first owner made askable); 2 tad-joins-another-owners-answer (tad-engine: a table that is another owner's answer, a reference into another base - the join itself); 3 tools-table-is-the-catalogue-of-owners (docs: ask becomes a checked command, no version written in a row); 4 one-service-declared-once (lab-tools: one declaration rendered per init); 5 one-joins-shrink (ideal-agent: the measure, recorded each drift round). Later, blocked on 2: device-facts-as-rows.

The measure. measures holds one count per place, day and kind; tad q shrinking gives first, latest and change per lane. Kinds: logic-shell and shell-total (ideal-agent shell-logic; baseline 2026-12-02: google-walleye-lab 202 of 223, docs 35 of 37, surya-lab 28 of 33, lab-tools 24 of 30, ideal-knowledge-base 20 of 24), model-rederived (walleye 15, from a recorded reading), version-copies and name-joins (no counter yet: not known yet, never zero). The direction works if these fall lane by lane while the lanes' own proofs keep passing; a falling count beside a failing lane is not progress.

The failing test. The proofs named on steps 1 and 2 are the tests the direction needs; both fail today (no host test can ask osfact; tad refuses nothing about another base). They belong in the suites of lab-tools and tad-engine, which this research may not write: each row carries its proof for its lane to put in its suite first.

Why
: Our own records: 39 of 47 pains of three weeks are a fact that existed and could not be asked, so a string or a copy stood in, and the strongest sit at a join between two tools each typed inside (research retrospective-pains-2026-11-10-to-12-02). The world: 106 systems read from their sources hold every mechanism of one, each inside its own boundary, strings at the edge; the join is the piece nobody has (research how-the-pieces-fit, world-operating-systems, world-on-linux, world-code-and-data). Our own earlier thinking: rhizome's one move - replace a guess with a calculation - and its bar, the first user ahead on day one (research our-own-thinking-toward-one). The canon: derive, don't verify; parse, don't validate. The author, 2026-12-02: one machine, one program, cohesive typed data with real relations, programs as views (turn 2026-12-02-research-toward-one); everything we work on is slowly crawling into one system.

Rejected
: Five vectors were weighed; the join among owners over mainline Linux was chosen (certain progress from the first step, no new kernel, nothing asked to move first).

A component or language operating system as the base (Genode/Sculpt, seL4 with Microkit, Fuchsia, Redox, Theseus, Hubris): not now. None was found on a Qualcomm SoC; each needs its own drivers per SoC, which is the work our lanes already do on mainline, twice; Genode alone reached telephony on a phone, by reusing Linux drivers. We take their ideas - the whole declared before it runs, provided-and-required routing as data - not their kernels. Reopen if mainline bring-up on our devices is complete and a kernel with typed isolation serves a need Linux cannot.

Nix or Guix as the base under osfact: not now. Neither covers msm8998 or sm7150 (Mobile NixOS: sdm845, sc7180, a broken msm8953; Guix: no phone work, and a libre-kernel policy that excludes our firmware); either would replace Alpine and Debian a day after the Debian decision; and both are still strings at their edge (bash builders, a bash activation script). We learn NixOS's modular services and Guix's extension graph for osfact's adapter.

Building rhizome's Hypha first (identity for Rust definitions, then everything on it): not now. It cures none of the 47 pains directly - they are system facts, not code definitions - and its own bar (the first user ahead on day one) is not met by a store with nothing joined to it. It stays the far end; question rust-definition-fingerprint asks whether rust-ide-one's graph is where its first step lands.

One general store for everything (one database, an RDF graph, a single image): rejected. WinFS and NEPOMUK died of exactly this - one substrate everything must move onto, performing as well as each thing it replaces; our own evidence chose a copy or a separate home on purpose twice in one day. One owner per fact, joined, not one store.

Also not now, each waiting on evidence: a new language or configuration language (Nickel, CUE - TOML plus Rust types still suffice; rhizome already decided no new language); a Datalog or incremental engine (salsa, DBSP, ascent - until DuckDB recomputing is measured too slow); Trustfall as the query surface (question trustfall-as-the-query-surface); CRDTs and local-first sync (git with one writer per base already answers many writers); a structure editor (rust-ide-one is the editor); a resident fact daemon on the phone such as osquery (question a-running-phone-asked-typed); typed IPC between our tools beyond JSON in a declared shape (varlink, Cap'n Proto, WIT - when two of our tools talk at run time, not before). Nothing goes upstream (Nura's deviceinfo schema, a Trustfall adapter) without the author's word.

About
: one

Research
: how-the-pieces-fit

Scope
: one-research; passed by the Top Coordinator to lab-tools, tad-engine, docs and orchestration, ideal-agent and the patrol; rhizome and rust-ide-one for the far end

Tracked by
: one-joins-shrink


<a id="2026-12-02-the-overview-is-a-query"></a>
### 2026-12-02-the-overview-is-a-query

Date
: 2026-12-02

Brief
: The overview document is one named query over the rows (tables and mermaid built in SQL), written to OVERVIEW.md by one command; the summary's parts are data: summaries, notions.explained, ours

Decision
: The summary of the probing is data: the whole in summaries (about one), each root explained plainly on its notion (notions.explained), our own parts as rows of ours (what each types, where it still meets by strings, the property it carries), beside the pains, notions, candidates, backlog, measures, questions and the decision already there. The document is their rendering: queries/overview.sql returns the Markdown blocks in order - the problems by root, the ideal, the world with the candidates as a map, what we have, the direction and steps, what we will not do, what is open - with every table and diagram (pie, mindmap, flowcharts, bar chart) composed in SQL from the rows. OVERVIEW.md at the repository root is that answer written down: tad q overview --format json | jq -r '.[].md' > OVERVIEW.md, run on the lab machine after the data changes; no CI keeps it fresh, on the author's word.

Why
: The author, 2026-12-02 (turn 2026-12-02-a-summary-rendered-from-the-data): a summary composed from all the data in a structured way, rendered simply into one .md with diagrams and info from the real data, problems first, the ideal after, no CI needed. Practices 21 and 46: logic belongs where the model is - SQL over the rows - not in a shell renderer. It is also the direction in small: the page is a view, the text a rendering.

Rejected
: A shell or Rust renderer walking the tables: logic beside the model, the very thing the direction removes; tad lacks only a way to write a query's text out (backlog tad-renders-a-document-from-a-query). A hand-written document: stale at the next row, and a second copy of every fact in it. The summaries table for every part: its record condenses standing records about a subject and was refused for roots, whose knowledge is their pains (backlog idealkb-summary-over-a-bases-own-rows). A sections table holding the prose of each part: the prose would be a copy of what the rows already say. The page under docs/: that folder is tad render's, one page per table, checked by CI; this page is not.

About
: one

Scope
: one-research; tad-engine and ideal-knowledge-base for the two gaps


<a id="2026-12-02-the-overview-leads-in-plain-words-world-first"></a>
### 2026-12-02-the-overview-leads-in-plain-words-world-first

Date
: 2026-12-02

Brief
: Every part of the overview leads in plain words - the world's phenomenon first, us as the live example - and the details follow folded; the plain words are rows too (plain, notions.world)

Decision
: The overview opens with a plain page of its own - the problem, the idea, what we do next - and every part after it leads with a few plain sentences, free of our identifiers, that a reader who has never heard of our projects can follow. Each root of our pains is stated first as the world at large knows it (what it is, who meets it, why it keeps happening), with the names it commonly goes by and where it is seen outside us, each read from a cited source; our own cases follow as one live example. Details - counts, ids, tables, the records whole, the queries to ask - come after the claim they support, folded under a line that opens. Every diagram has a one-line caption saying what to see. All of it is data: notions.world, also_called, outside and world_sources for the world-level statement; notions.explained for our case; the table plain for the lead of each part and each step. The document is still the answer of the one query. A notion that cannot be stated in general terms is printed as such - possibly a local quirk, not part of the nature we claim; on 2026-12-02 all seven roots could be.

Why
: The author, 2026-12-02 (turn 2026-12-02-the-overview-in-plain-words-world-first): the symptom is of broader world origin and each element should convey that, so anyone with no knowledge of our project can relate; and it read boring and technical because it hit the reader with unasked details - details are good when they follow in support of what was said before in plain words, with a broad view.

Rejected
: Plain sentences written into the query: prose that claims something is a row, so it can be asked, corrected and cited; the query keeps only headings, captions and the order. Dropping the details: the author wants them, after the claim. World-level statements from memory: each rests on a source read that day (eleven added, Wikipedia marked as secondary), or names none. A second, popular document beside the technical one: two copies of one account.

About
: one

Amends
: 2026-12-02-the-overview-is-a-query

Scope
: one-research; whoever renews OVERVIEW.md


<a id="2026-12-02-every-general-statement-has-an-everyday-example"></a>
### 2026-12-02-every-general-statement-has-an-everyday-example

Date
: 2026-12-02

Brief
: Each general statement in the overview is followed by a small everyday example from widely used tools - prose first, the two ways side by side folded - kept as rows of examples

Decision
: After each plain 'In the world' passage, and after each property of the ideal, the overview gives one small case any reader has met: a sentence or two of prose, then, folded under 'example', the same task twice in a few lines - the way that guesses, copies or assumes, and the way that asks the thing that knows. The cases come from widely used tools (ip, df, findmnt, systemctl, git, cargo, nginx, sshd, SQL), not from ours; ours stay where they are, as the live example after. The examples are rows (table examples, record ikb example), rendered by the overview query; every command shown was run on the lab machine or is its tool's documented use, and a snippet that is a sketch and no real format says so in its label.

Why
: The author, 2026-12-02 (turn 2026-12-02-small-examples-with-snippets-folded): small examples in prose with code or shell snippets foldable away would give a person an analogy and context, from which their own cases come to mind more easily.

Rejected
: Examples taken from our own tools: the reader this is for does not know them. A long example per notion: each is one case, a few lines a side. Snippets written into the query: they are content, so rows. An invented neutral service format shown as if it existed: labelled a sketch.

About
: one

Amends
: 2026-12-02-the-overview-leads-in-plain-words-world-first

Scope
: one-research; whoever renews OVERVIEW.md


<a id="2026-12-02-every-thing-answers-the-same-questions"></a>
### 2026-12-02-every-thing-answers-the-same-questions

Date
: 2026-12-02

Brief
: One, stated from the things themselves: seven natures of thing, each able to answer the same eleven questions through its owner, each answer a reference to another thing

Decision
: The direction stands; this says what the join carries. A machine holds seven natures of thing - at rest, running, arriving, an actor, a place, a wish written down, something observed - and one is the system in which every such thing can answer the same eleven questions through its owner: which one, what, where, who answers for you, how do I ask, where from, why, what do you touch, are you still true and who ends you, who may change you, how do we know. The answer to a question is a reference to another thing, never a string to be parsed; that is what 'typed data with real relations' means here. An owner's declared answer therefore has a known set of fields - the eleven, wherever they apply - and a cell nobody can answer is shown as not known yet. The two roots of our pains first called a second nature (limits and lifetimes nobody owns; the nearer instruction wins) are inside this picture: they are the questions 'who ends you' and 'why are you here' left unanswered. The steps keep their order; the first three now have a measure of completeness beyond counting shell: how many cells of our own grid can be asked.

Why
: The author, 2026-12-02 (turn 2026-12-02-the-natures-of-things-and-what-all-need): what are the basic natures, what do all of them need, and how do they come together - with his own notion of where a thing is, a source of truth, a transparent way to ask and an intelligible answer. The research: the seven natures cover every pain and every system collected; three of them are the W3C provenance model's own; on a plain Linux machine 16 of 77 answers can be asked and origin, purpose and reach are held by nobody; each root of our pains is one question unanswered.

Rejected
: Treating lifetimes and imitation as outside the direction, as the first finding did: they are two of the eleven questions. A fixed universal schema every tool must fill in at once: that is the general substrate first; the eleven are a checklist for each owner's answer as it becomes askable, a cell at a time. Adopting an existing model whole (W3C PROV, the DMTF's CIM): PROV covers three natures and one question well and is a vocabulary to borrow; CIM modelled every managed element in one schema and is the kind of whole we decided not to start from. Time as an eighth nature: held open as a question.

About
: one

Research
: natures-of-things-and-their-questions

Amends
: 2026-12-02-one-is-the-join-among-owners

Scope
: one-research; the lanes that take steps 1 to 3 (lab-tools, tad-engine, docs)

Tracked by
: owners-say-which-questions-they-answer


<a id="2026-12-03-an-answer-comes-from-the-thing-or-its-one-origin"></a>
### 2026-12-03-an-answer-comes-from-the-thing-or-its-one-origin

Date
: 2026-12-03

Brief
: An answer about a thing counts when the thing gives it or it is made from the thing's one origin; each fact names the stage that knows it

Decision
: For every fact one wants to ask of a thing, record at which stage it is known and whether that stage hands it on. Take the answer from the thing as it now is, or carry it from the stage that knows it, made from the same origin the thing was made from. Where neither is possible, say that it is lost. The reasons (why) are asked of people and records, never expected of the artifact.

Why
: Every carrier the world has that works is of this kind (devices that carry their identity, type tables inside the kernel, manuals and register maps from one file, builds named by their inputs), and every one that fails is a description written beside the thing by a party that does not test it (system tables, firmware that asks who is reading). Our own typed check values and stale build files are the same failure.

Rejected
: Writing a separate description of the system and keeping it true by care: this is what SMBIOS and typed fixtures are. Demanding that built artifacts answer 'why': Naur and Parnas show the reasons were never in any stage.

About
: it-answers-or-is-described

Research
: stages-and-machines

Amends
: 2026-12-02-every-thing-answers-the-same-questions


<a id="2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one"></a>
### 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one

Date
: 2026-12-07

Brief
: Not yet: one takes no Lisp now and logic stays in Rust; if crius' shell wants a Lisp REPL, an embedded one (Steel) is tried first, decided by a measure

Decision
: One takes no Lisp now. Logic stays in Rust (practice 21 holds); no tool or base brings a Lisp in on its own. The one place a Lisp would earn its keep is a REPL over live typed values, and that is crius' shell, which does not exist yet. If it wants a Lisp, the Lisp lives inside the Rust program, its values Rust values - Steel is tried first - never a language with its own runtime beside Rust and never one reached through C. What decides: the measure on backlog lisp-measure-repl-in-crius-shell - in crius' first shell, a typed value received live from another program is read and changed from the REPL with no text and no second schema, Steel embedded against a typed command language in Rust. The code-as-data, fact-store, reference, versioning and id themes are answered by models and stores that can be asked, not by a language: ask the compiler's model (rust-analyzer through rust-ide-one), keep facts in tad and question a-store-of-facts-for-one, ids by kind (content hash for values, key or sequence for entities).

Why
: The author's rule of 2026-12-07: a Lisp is chosen once, for everything, by research, and practice 21 holds until then. Research lisp-themes-answered: five of his six themes are answered by a model or a store, in any language; the shape of code as lists does not tell what a name means or what owns what - only a compiler does, and even Metacarp answers that through its compiler as JSON. Research lisp-landscape-2026-12-07: only Steel lives inside a Rust process; every other Lisp brings a second runtime or a C boundary where typed values are rebuilt - the copy crius exists to remove, and a second owner of each value against one owner per fact. Nothing is built yet for a Lisp to serve: crius is for later.

Rejected
: Carp as one's Lisp (the author's lead): the closest to Rust's ground - no GC, ownership, static types - but its own README calls it a research project not for anything important yet, it had no release from 2022-04 to 2026-03, and it reaches Rust only through a C ABI, so every typed value is copied and rebuilt at the boundary and two type systems describe one value. Metacarp: self-hosting and admirable - its compiler answers types and ownership as JSON, the shape one wants of every tool - but 0.0.x, one author, not a drop-in replacement; learn from it. Guile (Guix's way): mature and one language for a whole system, but a GC runtime in C beside Rust, and two languages for logic; learn from Guix as a system model (candidate guix-system). Janet, Racket, SBCL with Coalton: healthy, but each its own runtime. Clojure with Datomic, DataScript, XTDB: their gift is the data model - immutable values, facts, Datalog, pull - which is taken without the JVM (candidate rust-datalog, question a-store-of-facts-for-one). Pre-Scheme: state not known. Small Rust Lisps (tulisp, scheme-rs, Ketos, rust_lisp, glisp): dormant or barely used where Steel covers the place. Choosing Steel now: there is no shell to embed it in, and the measure is not run - a choice before its check is a conclusion written before a check counted it.

About
: a-lisp-for-one

Research
: lisp-themes-answered

Scope
: every base and tool of the ecosystem (no Lisp enters through one tool); one-research; crius when it starts

Tracked by
: lisp-measure-repl-in-crius-shell


<a id="2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius"></a>
### 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius

Date
: 2026-12-07

Brief
: Still not yet, on the whole field of 113 Lisps: four memory groups ruled out, no-GC learned; only a Lisp inside crius' Rust shell stays open, Steel first, decided by a measure

Decision
: One takes no Lisp now, and its logic stays in Rust. The decision rests on the whole field - 113 Lisps grouped by how they hold memory - and rules out four of the five groups for one:

- **gc-native** (30), **own-vm** (23), **host-runtime** (28): each brings a second runtime that owns our values beside Rust's, so every value has two owners and crosses a boundary. What they teach (Clojure's immutable values and EDN, Datomic's facts, Guix's declared system, Coalton's types in a live image) is taken as ideas, without the runtime.
- **interpreter** (20): a foreign dependency for one feature; the ones written in Rust are dormant or barely used.
- **no-gc** (12): learned, not adopted - closest to Rust's ground, but each reaches Rust through C, brings a second type system for the same values, and only OpenGOAL and ISLE have production users.

One place stays open: **a Lisp embedded in crius' Rust shell**, sharing its values - Steel first, decided by the measure lisp-measure-repl-in-crius-shell (schemesh and scsh read first). What Steel would take: pin 0.8.x in process, register our types by value, no dylib path, our own sandbox. A second shape is noted, not chosen: a Lisp syntax compiled into Rust at build time, as Cranelift's ISLE does - weighed only if a tool of ours needs a DSL.

Guix's model - the OS as one declared value, with extensions and generations - is learned; its Lisp is not adopted, because it replaces the distro's owners instead of joining them, and like every declared-OS model it hands /var back to hand steps. How a script says what it needs is answered apart (decision 2026-12-07-needs-declared-once-made-true-by-their-owners), not by a scripting Lisp.

Why
: The author asked that the decision rest on the whole field, grouped by what matters (his turn of 2026-12-07). The census counted 113 Lisps: only six run inside a Rust process, four alive, and only Steel has a user of note - Helix's plugin PR, open since 2023-10-31 and waiting on a Helix release (none since 2025-07-18); it has no sandbox and values cross by clone. Carp, the brief's first candidate, had 3 commits a year from 2023 to 2025 and an ownership-checker hole open since 2020; Metacarp is one author's work. Guix's leavers name maintenance time, drivers and slow pulls; NixOS keeps flakes experimental and lost its core team (2026-08-07). The only Lisp in production inside Rust's world is ISLE, a build-time DSL. Nothing in one needs a Lisp yet; the one place that might is crius' REPL, which does not exist.

Rejected
: - **Carp or Metacarp as one's systems language** - no production user, the C boundary, a second type system for Rust's values; learned, watched (lisp-look-again).
- **Guix and Guile as one's language and model** - replaces pacman and systemd instead of joining them; Shepherd, nonguix for firmware, slow pulls; the model is learned.
- **Clojure with Datomic** - the JVM and a closed product; the data model (datoms, history) is taken into tad and Rust (question a-store-of-facts-for-one).
- **A scripting Lisp (Janet, Fennel, Babashka, Gauche, Zuo)** - a script's trouble is that it cannot declare its needs, which no language fixes; answered by declared needs and their owners.
- **schemesh or scsh as crius' shell** - a Chez or Scheme 48 runtime under the shell; read as prior art for the REPL.
- **A Lisp compiled into Rust (rlisp, ISLE's way)** - rlisp is a weekend project, ISLE made for one job; noted for when a DSL is wanted.
- **S-expressions as one's data notation (lexpr, canonical s-expressions, EDN)** - tad's rows and JSON already carry our data; no gain found.
- **Yes, a Lisp now** - nothing in one needs it yet, and a second language splits code, tools and reviewers (practice 21).

About
: a-lisp-for-one

Research
: lisp-field-2026-12-07

Supersedes
: 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one

Scope
: one-research; crius when it starts; any tool of ours tempted by an embedded language

Tracked by
: lisp-measure-repl-in-crius-shell


<a id="2026-12-07-needs-declared-once-made-true-by-their-owners"></a>
### 2026-12-07-needs-declared-once-made-true-by-their-owners

Date
: 2026-12-07

Brief
: A program declares its needs once, in Rust (argenv grown); each is made true by its fact's owner - distro package, systemd drop-ins - and checked by asking; no setup scripts; cargo stays crates-only

Decision
: A program of ours says what it needs **once, in Rust**: argenv grows from what a program is given (arguments, environment) to what it needs - commands, libraries, users, files, services, setup steps. Each need is **made true by the owner of that fact**, never by a script and never by a new owner:

- commands and libraries become the depends of the program's own distro package (the conveyor: PKGBUILD, apk), named by capability where the distro can resolve it (a command, a library's pkg-config name, a file), else by package;
- users, files and setup steps become systemd drop-ins shipped in that package - sysusers.d, tmpfiles.d, and units that ask the fact's owner before they act (osctrl-arch PR #6's shape);
- `PROGRAM needs --check` asks each owner (pacman -Qo, pkg-config, systemd) and names what is unmet, before the program runs.

Cargo stays the owner of crates and nothing else: OS-wide package management through cargo is rejected. Nix stays on the lab machine for one-off tools, never as the owner of the system. The failing test lives in argenv's repository (backlog argenv-declares-needs, raised to the Top); a machine's setup as units, not scripts, is proposed to the Top and ideal-agent (setup-is-units-not-scripts).

Why
: The author's turn (2026-12-07): most of an OS's setup is done by scripts, yet no script can require and satisfy what it calls, because no shell is at home in its distro; would cargo as the OS's package manager make sense, and has someone done it. The census of 136 tools shows only the tools with a store of their own make a script at home - Nix and Guix shebangs, pkgx, uv, JBang, Deno - each by being a second owner of programs beside the distro, so "is X installed" gets two answers. Nobody has made cargo the OS's package manager: a 2019 internals thread ended with no outcome; cargo script declares crates only and is still nightly; rust-script accepts a system need and ignores it (measured); system-deps only checks; Ansible "will not translate" names, and every cross-distro tool writes them per manager by hand. What keeps one owner is already here: the distro package (cargo-deb, cargo-generate-rpm, our conveyor), systemd's sysusers and tmpfiles (which Arch's devblog of 2026-08-09 prefers to install scriptlets), and asking the owner (pacman -Qo answered 8 of 9 of osctrl's needs). Our own setup - osctrl's first start, conveyor init-repo, the lab machine's idempotent scripts - reinvents a reconciler three times by hand. RPM's pkgconfig() and file provides show needs can be named by capability.

Rejected
: - **OS-wide package management through cargo** (a crate that is a system package, cargo installing them) - a second owner of what is installed, unknown to pacman; nobody has done it, the one discussion ended without an outcome, and cargo's own vision (2026-08) does not mention it.
- **Nix or Guix shebangs as how our scripts run** - the most finished way, but a second store and owner beside the distro; kept for one-off tools on the lab machine.
- **A store of our own** (pkgx-, conda- or Homebrew-like, or rattler from Rust) - the same second owner, built by us.
- **A table of names per distro** (comtrya, metapac, system_env, Ansible, Salt) - keeps the distro as owner but names written by hand per manager; read for what each distro calls a thing, not adopted as the declaration.
- **Configuration management pushing state** (Ansible, Puppet, Chef, mgmt) - a third party converging the machine; deleting a declaration removes nothing, so the machine drifts from what was said.
- **Containers or images for the machine's state** (bootc, mkosi, Distrobox) - right for a separate world, not for the machine itself; /var stays outside.
- **A scripting language that is "at home"** (a better shell, a Lisp) - no language owns the facts; the need must reach the owner.
- **Keep setup scripts, made idempotent** - what we do now: each script re-asks what an owner already answers, three reconcilers by hand.

About
: a-script-that-declares-its-needs

Research
: needs-field-2026-12-07

Scope
: argenv, the conveyor, osctrl-arch, the lab machine's setup, one-research - proposals to their owners through the Top

Tracked by
: argenv-declares-needs


<a id="2026-12-07-the-os-is-described-in-tad-which-grows-five-edges"></a>
### 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Date
: 2026-12-07

Brief
: The OS is described in tad rows, rendered by one Rust generator per owner, observed live through one adapter per owner, drift a query; tad grows five edges, no new format or engine

Decision
: The OS is described as data in tad, and tad grows - no new format, no Datalog engine under it, no copy of observed state. The Top's proposal holds, with its gaps named:

- **Declared: typed rows in tad.** What a person chooses about a machine - units, users, folders, explicit packages, a kernel config fragment, argenv surfaces - are rows with ids, fields and reference rules, in git, checked by tad check. A row is an entity, its fields its attributes, a reference rule a typed edge: the model the author was shown in EDN, without a second syntax. A desktop declares a few hundred rows; tad checks 100k in 0.54 s.
- **Rendered: one Rust generator per owner.** The rows become the owner's native files (systemd units, drop-ins, presets, sysusers.d, tmpfiles.d; PKGBUILD; kernel config fragments; argenv surfaces). Files are renderings, never read back to learn what the system is (decision 2026-12-02-one-is-the-join-among-owners).
- **Observed: read live through one adapter per owner, never copied.** systemd, pacman and the kernel keep their state; a Rust adapter per owner answers it as rows in a declared shape, over the owner's own interface (D-Bus or varlink, libalpm, /proc and /sys), never by parsing its text output. To tad it is a table that is its owner's answer.
- **Checked: drift is a query.** Declared joined with observed, both ways; ascent (Rust, rules fixed at compile time, facts at run time) only where a check needs a fixpoint SQL says badly.
- **One crate per owner, three faces:** render, read, check - the same owner answers for its files, its live state and its rules.

**One view across all data.** ikb's bases, the OS description and later stores become one graph by references between bases and tables answered by their owners, read along declared references: nested (pull) and backwards (inbound). tad must grow five edges for this (research what-tad-lacks-for-one-view-2026-12-07), carried by tad-engine's backlog in this order: tad-joins-another-owners-answer (references into another base; a table that is an owner's answer), tad-reference-in-a-list, tad-pull-and-inbound, tad-declared-views. Recursion is already there (DuckDB WITH RECURSIVE, USING KEY).

**The failing tests.** research/the-os-described-as-data/2026-12-07/probe/joins (tad check must say all is well; 5 problems today) and probe/dangling-list (must refuse exactly u-missing; today it refuses the wrong thing). They are the proofs of the first two items, for tad-engine's suite.

**For the author's question of names.** What he called the "graph databases, EDN, Lisp thingies" are entity-attribute-value facts (datoms), references by identity, Datalog rules and pull reads. The graph is a property of the data - stable ids and declared references - not of the query language: tad's rows have it, and SQL over them is only the way a question is spelled. A Datalog notation over tad stays open for later as a way of writing questions, compiled to the same SQL - never a second store.

Why
: The author's turns of 2026-12-07 (2026-12-07-os-description-what-to-settle-on, 2026-12-07-os-description-one-way-with-all-data): one way of working across ikb, configs, OS state and future stores, as graphs and references, without translators or reparsers. The field (research os-description-field-2026-12-07, 23 candidates with rulings by how Rust holds them): every format adds a language, every engine beside Rust adds a runtime, the one Rust Datalog store is dormant, and every live-state system keeps state with its owner. The measure (research tad-scale-and-a-desktops-facts-2026-12-07): declared rows are few and tad is fast enough by two orders; observed facts are many and change by themselves. The probe (research what-tad-lacks-for-one-view-2026-12-07): what is missing is five edges of tad, not a store. It rests on this base's decisions of 2026-12-02 (one is the join among owners) and 2026-12-07 (no Lisp for logic; needs declared once and made true by their owners).

Rejected
: - **EDN, KDL, Jsonnet as the source format**: a second syntax for the same rows, nothing of owners or live state; EDN's references are a convention; to keep both is the translator the author wants gone.
- **CUE, Pkl** (Go, JVM) and **Dhall** (crate behind its spec): checkers of declared values in a second language and runtime; tad's declaration already checks. **Nickel**: learned, the one Rust-native choice if rows ever need Nix-style defaults and merging - not now.
- **NixOS modules, Guix System as the model**: the best prior art for a typed whole system, each with its own language and store - a second owner of what is installed (research of a-script-that-declares-its-needs). Their typed options and service graph are learned.
- **A Datalog engine under tad - CozoDB**: the right shape in Rust, but no commit since 2024-12-04 and unanswered issues; a second store for data tad and git already hold. **Souffle**: C++, through C; **DDlog**: archived.
- **ascent or crepe as the query layer**: rules are fixed at compile time, so a new question needs a rebuild; kept for owners' fixed checks only.
- **Datomic, XTDB, DataScript, Datahike**: the reference model, on the JVM or ClojureScript - beside Rust (ruling with_rust beside).
- **RDF with Oxigraph, TerminusDB**: a URI and an ontology per thing (NEPOMUK's lesson), or a server to run.
- **DuckPGQ** for graph patterns: research-grade; learned, for when a path pattern says what a recursive view cannot.
- **Copying observed state into tad** (snapshots of systemd, pacman, the file lists): 14k facts, 549k with file lists, 3 s a check and 3.7 s a write at that size, stale the moment the owner changes - a second owner.
- **osquery or Steampipe as the adapter layer**: the right pattern (a table per owner, filled when asked) on C++ with Thrift and no Rust SDK, or on Postgres under AGPL; no references between rows.

About
: the-os-described-as-data

Research
: os-description-field-2026-12-07

Scope
: tad-engine (four backlog items), lab-tools (generator, adapter, drift), one-research, the Top Coordinator who passes them

Tracked by
: tad-joins-another-owners-answer


<a id="2026-12-07-osquery-is-the-first-reader"></a>
### 2026-12-07-osquery-is-the-first-reader

Date
: 2026-12-07

Brief
: The read side starts with osquery where it has the owner's table, answering tad tables with no code of ours; Rust adapters only where it lacks: pacman deps and files, argenv, kernel config

Decision
: The read side starts with osquery, where it has the owner's table. A table answered by its owner (tad-joins-another-owners-answer) may name an osqueryi --json select as its answer: systemd_units, users, groups, user_groups, kernel_info, kernel_modules, mounts, file and hash are read through the osquery already installed and enrolled here through osctrl, with no code of ours. The select is where osquery's names become our declared shape, written once in the table's declaration. Our own Rust adapter, over the owner's interface, is written only where osquery has no table or not the fact needed: pacman's dependencies and file lists (libalpm), argenv surfaces, a kernel config fragment, and pacman's packages until Arch ships osquery 5.24 or later. Questions are still joined in tad on DuckDB, never in osquery. History over time - osquery's scheduled differential queries - stays in osctrl, read when asked, not copied into tad.

This amends the point "Observed: read live through one adapter per owner" only; the rest stands.

Why
: The author asked how osquery could be used (through the Top, 2026-12-07). Research osquery-as-the-read-side-2026-12-07: its table per owner, filled when asked and read-only, is the adapter pattern itself; 153 tables here, systemd's 410 units in 0.69 s; it holds none of our values, so the ruling against runtimes beside Rust does not bite; pacman_packages exists upstream since 5.24.0 but not in Arch's 5.23.1.

Rejected
: osquery as the place questions are joined: no references between rows, comma strings for lists, and a second SQL beside DuckDB. osquery extensions written in Rust: osquery-rust-ng is alive but barely used (5 recent downloads); the official SDKs are Go and Python. A Rust adapter for every owner first: code for facts osquery already answers. Copying osctrl's differential history into tad: a second owner of it.

About
: the-os-described-as-data

Research
: osquery-as-the-read-side-2026-12-07

Amends
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

Scope
: lab-tools (the adapters), osctrl-arch, tad-engine (owner-answered tables)

Tracked by
: systemd-answers-as-a-table


<a id="2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd"></a>
### 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd

Date
: 2026-12-07

Brief
: Every program becomes an actor by its needs bound to providers - real, mock, pinned, another actor - and its view rendered by systemd from the bindings; no runtime, store or VM of ours

Decision
: Yes to the author's idea, as one more face of what is already decided - not as a container system of its own:

- **An actor is a program with its needs bound.** Its needs are the ones it declares once in Rust (argenv grown). Each need gets a **binding row**: (actor, need, provider), the provider being the real one, a mock, a pinned version, or another actor. Swapping is changing the row. An unbound need fails a check before the program starts.
- **Its view is rendered by the owner of running programs, systemd,** from the bindings: an ordinary FHS made of read-only binds of the host's own files, TemporaryFileSystem over what it may not see, ExtensionImages for a pinned version, DynamicUser for its user, sockets for the services it takes. It is the systemd crate's render face, read back by its read face (a new table: what a running actor sees at a path), and drift is the same query.
- **Live change goes through the owner:** systemctl bind for a file into a running unit; socket activation for a service provider (the caller waits on the socket while the provider changes); anything else on the next start.
- **Where an input is typed data**, the binding names an interface (varlink now, crius' channel later), and a mock is any provider answering it.

Order: the table that answers what a running actor sees (actor-view-is-a-table) and the binding row (needs-bound-to-providers) first; then the systemd crate renders and rebinds (systemd-renders-the-actor-view), proven by research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs, which fails today; walleye's kernel config is read before actors are planned there (walleye-kernel-has-actor-views).

Why
: The author's turn (2026-12-07) asked whether every actor could be an isolated container seeing an ordinary FHS, declaring what it takes from other actors, fed mocks, pinned versions or changed live - and whether someone did it. On 25 systems (actors-field-2026-12-07): nobody wraps any unmodified program this way. The systems that hold the idea whole - Fuchsia, Genode, Plan 9, the Hurd, Sandstorm, WASI components - require every program to be rewritten or ported, and none runs on Qualcomm; the Linux pieces that wrap any program - bubblewrap, nspawn, systemd's sandboxing - have no declaration of inputs; Snap and Flatpak declare inputs, each through a store of its own. Android shows on walleye's own hardware that every program can run isolated with declared needs, matched to declared provisions (VINTF). Measured on the lab machine (actors-cost-arch-walleye-2026-12-07): a view costs +3.4 ms (bubblewrap) to +10 ms (systemd) a start and copies nothing. Fit (actors-fit-with-one-2026-12-07): the needs declaration already lists an actor's inputs and systemd is already the owner we render units for; the only new thing is the binding row - and a mock and a pinned version are two values of it. systemd already changes a running unit's view (systemctl bind).

Rejected
: A container runtime or manager of our own (Podman, a new one): a second owner of programs and of their views, beside systemd. Snap or Flatpak as the way to wrap everything: each brings its own store and update policy - rejected for the same reason as own stores in 2026-12-07-needs-declared-once-made-true-by-their-owners; Snap's live connect is learned. Nix buildFHSEnv or guix shell --emulate-fhs: closest to "ordinary FHS, pinned versions", but Nix or Guix becomes the owner of programs. A VM per actor (Qubes, Spectrum): gigabytes of memory, and walleye has 4 GB and no EL2 for KVM (reported). Fuchsia, Genode or Sandstorm as the base: every program ported or rewritten, no Qualcomm - their routing model is learned. WASI components: typed and swappable, only for code compiled to wasm - learned for crius. A new manifest format for actors: the needs are declared in Rust and the OS in tad rows already. Landlock alone: it narrows and never swaps; it stays a fence a program adds inside its view.

About
: every-program-an-actor-with-declared-inputs

Research
: actors-fit-with-one-2026-12-07

Scope
: one-research; argenv (the binding beside each need); lab-tools (the systemd crate's view face and actor_view table); the walleye lane (a kernel config read); crius (the typed input a binding names)

Tracked by
: systemd-renders-the-actor-view


<a id="2026-12-07-a-surface-is-declared-doors-transport-a-binding"></a>
### 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Date
: 2026-12-07

Brief
: Declared once in Rust as doors of argenv's inputs - value, stream or capability, with semantics; locally a sealed region by a typed call; the network an explicit binding, never transparent

Decision
: Yes to the author's thesis where it holds, and a narrower form where it breaks:

- **A surface is declared, once, in Rust, as a door.** argenv's input already has a transport-free key and doors (arg, env; cfg designed). It grows a door a program *offers* beside the ones it is *given*. Each door says its **kind** - a value (bounded, sealed, readable in place), a stream (ordered, with backpressure and an end) or a capability (a live reference whose use is a call) - and its **semantics**: what order it keeps, what a reader sees when the provider fails, who releases it, who may read it. The contract document carries it all, so any language and the OS description can check it.
- **Locally, the region is the plug the kernel already has.** A value is a sealed memfd handed over a unix socket by a typed varlink call (zlink emits the IDL from the Rust declaration); a capability is a descriptor passed; a stream is a varlink call with more replies or a socket. No broker, no new transport, no runtime of ours. Who may read is the actors decision's binding row: an offered door is a provider.
- **The network is a binding of its own, never transparent.** A remote door must say what failure looks like or it does not pass check. Which plug serves it - zenoh, varlink over ssh, nothing - is decided by a measure, after our own programs' surfaces are counted.
- **What is not data stays out of the region.** Events, synchronisation, ambient context and loaded code (21 of 62 surfaces) are declared as needs (the needs decision) or bound (the actors decision), not as regions.
- **crius' channel is a stream door,** its values value doors: the shell reads the same declaration.

Order: argenv's offered door with its failing test (research/a-programs-surface/2026-12-07/surface_doors.rs); the surfaces a running program holds, as a table (lab-tools, osquery first); the count of our programs' surfaces; then, only if the count asks, the remote measure.

Why
: Measured on the author's machine: 3,635 shared mappings and 672 memfds held, almost none contracted - the region is already the common case, the contract missing (a-desktop-holds-regions-uncontracted). Of 62 surfaces, 12 are a region plus a schema whole, 29 partly, 21 not at all (surfaces-of-a-linux-program). Every OS that made the network transparent pulled back or kept to trusted machines: Fuchsia replaced Overnet with an explicit remote end, Qnet does not authenticate, Erlang trusts its nodes fully; Waldo's partial failure is the decisive break (the-region-thesis-tested, systems-that-tried-the-surface). argenv already has the shape - key and doors, parsing in adapters - so growing it keeps one artifact (argenv-is-the-thesis-in-small). The author's words, 2026-12-07T13:17Z.

Rejected
: - **A transparent network plug for every surface** (the thesis whole): partial failure, latency, authority and lifetime cannot be hidden - Waldo 1994, CORBA, Overnet, Qnet; mmap over NFS gives SIGBUS.
- **A memory-centric OS of our own** (Twizzler, Multics, Singularity): no new kernel, store or language (2026-12-02-one-is-the-join-among-owners); each needs ported programs.
- **Zenoh as the OS transport now**: the nearest working form, but a library and a router, no schema, shared memory unstable; learned, measured later for the remote door.
- **iceoryx2 for every local door**: zero-copy only for fixed-size self-contained types, a runtime beside systemd's; a sealed memfd covers values with what the kernel has.
- **An IDL written first** (Cap'n Proto, FlatBuffers, protobuf, FIDL): a second artifact beside the code; argenv's rule is one, so an IDL is emitted from Rust, never written.
- **A broker in every path** (sidecars, Dapr, a bus): 1.4-2.1 ms a call, up to 185% latency.
- **Shared mutable regions between programs**: torn reads and TOCTOU (Varda, MMCaps); DSM lost to message passing. Only sealed values are shared.
- **Waiting for HTTP/OpenAPI-style contracts to spread**: contracts already exist for D-Bus, varlink, gRPC, AsyncAPI; what none states is failure, order, lifetime and authority - the gap this closes.

About
: a-programs-surface

Research
: the-region-thesis-tested

Scope
: one-research; argenv (offered doors, raised to its owner through the Top); lab-tools (surfaces held as a table); crius when it starts (its channel is a stream door); the actors decision's binding row (an offered door is a provider)

Tracked by
: argenv-declares-offered-doors


<a id="2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured"></a>
### 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Date
: 2026-12-07

Brief
: One holds a program at its top layer - rust-analyzer's lossless tree and model; lower layers are views asked of rustc; a syntax skin over Rust's one semantics waits on a round-trip measure

Decision
: 1. The structure one's tools (rust-ide-one, crius, tad) hold and query for a Rust program is its top layer: rust-analyzer's lossless syntax tree and the semantic model over it (ra_ap_syntax, ra_ap_hir; candidate ra-ap-and-rustdoc-json, already adopt) - the only layer from which the program as written comes back exactly. 2. Every lower layer - HIR, THIR, MIR, LLVM IR, machine code, object, ELF - is a derived view, asked of rustc on demand (-Z unpretty, --emit, as this research did) and never stored as the program (layer-views-asked-of-rustc). 3. Syntax as a switchable view is taken only as a skin: a printer and a parser over that tree, Rust's semantics untouched, obeying the round-trip law; Lisp-like and Haskell-like mean notation, never their semantics. Whether to carry skins at all is not yet decided: the measure is skin-round-trip-measured, its failing test research/a-program-composition/2026-12-07/skin_round_trip.rs. 4. Below syntax, the one door watched is rustc_public, once it is on crates.io (rustc-public-read-on-stable).

Why
: Measured on one function through 21 layers (rust-to-bytes-followed): Rust's meaning ends at MIR, and from LLVM IR down C and Rust are the same IR - the shared structure is real but holds neither names, types, ownership, macros nor comments, and nothing reverses from it (the-front-end-thesis-tested). Thirty systems (syntax-as-a-view-systems): every working switchable view is over one semantics and a lossless or typed tree (Reason, camlp5, Scala 3, Lean, MPS, Roslyn); every attempt at one structure under different semantics stayed read-only or died (Babelfish, Semantic, Intentional, Isomorf). The author asked for syntax as a view for comfort and fun with the structure coherent: one semantics, many notations, is the part the world has proven.

Rejected
: MIR or LLVM IR as the structure held: names, types and comments are gone, MIR is internal (rustc_private, nightly), and nothing reverses from them. A universal AST under several languages: their semantics do not line up; Babelfish folded, Semantic archived. Views carrying other semantics (a truly Haskell-like or Lisp-like program over the same structure): not notation but a different language; nobody has shown it. A projectional editor of our own: Intentional, Darklang, Fleet and Isomorf paid for off-text tooling and stopped; text, git and grep stay. A Unison-like own language and code store: one keeps Rust and cargo. A Rust dialect of MLIR: research-sized, with no owner and no stable MIR to lower from.

About
: a-program-composition

Research
: the-front-end-thesis-tested

Scope
: one-research; rust-ide-one, crius and tad when they hold or show code; the author's thesis of syntax as a view

Tracked by
: skin-round-trip-measured


<a id="2026-12-07-the-command-line-is-a-rendering"></a>
### 2026-12-07-the-command-line-is-a-rendering

Date
: 2026-12-07

Brief
: The command line stops being first: it is one rendering of the declared surface, beside a varlink door and an agent's per-door reading - kept, rendered well, never the source

Decision
: The author's second point, amending 2026-12-07-a-surface-is-declared-doors-transport-a-binding in part:

- **The declaration is the surface; the command line is rendered from it.** argenv keeps arg and env as doors, but no longer as the first or the defining ones. From the one Rust declaration are rendered: the argument and the variable, --help, the man page, completions, a varlink interface of the same keys (the typed door systemd's own tools moved to), and a description of each door an agent can read alone. Printed text is a rendering for people and is never the contract; a script or another program takes the typed door.
- **The command line is kept, and rendered well.** It is what strangers, scripts, CI, thin remote links and agents use; dropping it repeats what Smalltalk images and notebooks had to undo. A program may add hand-written verbs over the generated ones (the AWS lesson); a verb passes check only over declared doors.
- **Precedence is declared once.** Which of flag, variable, file or a live call wins for a key is part of the declaration, no longer re-coded by each program.
- **crius calls doors, not command lines.** Its shell reads the declarations, calls a program's typed doors directly and passes typed values between them; text is its last rendering, and argv only the way it reaches a program that declares nothing.

Order: argenv's offered doors first (argenv-declares-offered-doors), then the renderings (argenv-renders-its-doors, failing test research/a-programs-surface/2026-12-07/render_doors.rs).

Why
: The CLI's form was made by teletypes and small memory, but what keeps it - composition, automation, a record, thin links, agents - is not weakness (the-cli-claim-tested). Its friction comes from being the only declared contract: printed text depended on by scripts, machine twins bolted on, precedence re-coded per program; on the author's machine 39% of executables have no man page and none declares its arguments checkably (a-machines-cli-is-undeclared). What lasted made a typed surface first and the command line one rendered client - systemd's ctl over varlink, PowerShell, CLIM, App Intents, the AWS CLI (typed-surface-first-cli-rendered). The author's words, 2026-12-07T14:00Z.

Rejected
: - **The command line stays first, the rest derived from it** (today's practice): keeps the drift - printed text as contract, a --json twin per tool, precedence per program.
- **No command line at all, typed calls only** (varlink, MCP): Smalltalk images, Genera and notebooks lived only in closed worlds and each added files or a command line back; it loses strangers, scripts, CI and thin links; exec still needs a start value.
- **A typed surface declared beside the command line** (AppleScript dictionaries, COM type libraries, MCP servers written apart): two declarations drift.
- **A fully generated command line with nothing hand-written**: complete but not humane (AWS s3api needed s3 on top).
- **One schema of the whole surface loaded at once for agents**: costs context; read door by door instead (Anthropic code execution, 150k to 2k tokens).

About
: a-programs-surface

Research
: the-cli-claim-tested

Amends
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Scope
: one-research; argenv (renders its doors, raised to its owner through the Top); crius when it starts (calls doors, renders text last); every program of ours with a command line

Tracked by
: argenv-renders-its-doors


<a id="2026-12-07-an-idea-is-held-as-typed-rows-realised-by-code-checked"></a>
### 2026-12-07-an-idea-is-held-as-typed-rows-realised-by-code-checked

Date
: 2026-12-07

Brief
: Above the lossless tree, an idea is held as typed rows - 20 parts, typed relations - rendered by queries; it reaches code by a realised-by link checked against the code, never written twice

Decision
: Amends the composition decision upward. 1. An idea is held as typed rows, not as prose: its parts and their relations, in the vocabulary of idea_parts and idea_relations (20 parts on four sides, 29 relations), each named from the traditions that name it - OSLC's implementedBy and validatedBy, Toulmin's and AIF's supports and attacks, KAOS's refines and achieves - not invented. Prose, a page, a diagram, an interactive view are renderings: queries over the rows, as every page of this base already is. 2. Most idea layers already exist as tad tables (questions, notions, examples, sources, decisions, teachings, turns, backlog); the base is extended where a measure shows need, not by a new idea store. 3. The first gap filled is the downward link: an idea row names the Rust items that realise it, and a check reading the code through rust-analyzer says whether each exists and is done, and works out the uses between ideas from the calls - as the Lean blueprints do (realised-by-rust-checked, failing test research/a-program-composition/2026-12-07/idea_realised_by.rs). 4. The other gaps - assumption, consequence, objection as rows; assumes, uses, is-a-kind-of as links - wait on ideas-encoded-measured, then go to ideal-knowledge-base as a proposal. 5. The one drawing from idea to bytes is drawn with its seams marked: idea to code made by people and checked, code to bytes computed, the reasons not travelling below source text.

Why
: Thirty-four systems (ideas-as-structure-systems): reasoning, goals and meaning are well modelled apart from words, but only the Lean blueprints link an idea to code with a machine check, and LeanArchitect learned that what is written twice drifts. The traditions (the-parts-of-an-idea) share a core of 20 parts and none claims completeness, so the set stays open and measured. This base already holds 9 parts as rows and 9 relations as fields (the-base-as-idea-layers) - it is an idea layer already, missing the link down.

Rejected
: Prose-only records (ADRs as files): one rendering, and rationale vaporises or rots apart from what it explains. OWL as the carrier: an outside tool, open-world reasoning fits attack and preference poorly, heavy for agents to write. AIF verbatim, every relation a node: the right rule, but heavier than a relation row; kept as the reason relations are rows. Untyped graph notes (Roam, Obsidian, Logseq): links without kinds cannot be asked. Literate programming: the idea as prose in one reading order. Comment-marker traceability (Sphinx-Needs, StrictDoc): checks only that a link exists. SysML v2 or ReqIF: a model of systems, not of our code, and heavy. A 3D or new interactive idea editor now: no evidence it shows a relation a graph does not; the rows come first, renderings are queries. A closed, 'complete' set of parts: no tradition has one.

About
: a-program-composition

Research
: the-base-as-idea-layers

Amends
: 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Scope
: one-research; tad and rust-ide-one when they link an idea to code; ideal-knowledge-base's standing tables, by proposal only; the author's idea layers

Tracked by
: realised-by-rust-checked


<a id="2026-12-07-no-one-offs-on-what-others-can-reach"></a>
### 2026-12-07-no-one-offs-on-what-others-can-reach

Date
: 2026-12-07

Brief
: No one-offs on what others can reach: what a run makes that outlives it names its owner and its end when it is made, by the tool that makes it; scratch that dies with the session stays free

Decision
: One takes the author's claim restated by its evidence. (1) A one-off is an act whose effect outlives it with no owner, no end and no record (what-a-one-off-is). (2) Anything a run makes that another can reach - a worktree, a unit or timer, a file in a shared place, a mount or loop device, a pinned value, a route in an instruction - names its owner and its end at the moment it is made, and the tool that makes it asks for them: branch for a worktree, systemd-run --collect with RuntimeMaxSec for a try, a WORKAROUND(item) marker for a workaround, a bump job for a pin, ikb for a record. (3) A check counts what names none, or whose owner has ended, as a sign for that owner; nothing is deleted blind. (4) Scratch that dies with its session - a command, a scratchpad file, a first rough script - stays free; when it is kept, it becomes a tool with an owner (practice 21's line). (5) An emergency act is allowed and becomes a record after, like a postmortem trigger. The first step is the reading that lets the check exist: a-made-thing-names-its-owner-and-end, proved by one_off_has_an_owner.rs.

Why
: 27 cases in our records (one-offs-in-our-records): 22 with a counted cost, paid by someone other than the maker in 17 of the 22 whose payer is known; the costly ones all touched something shared. Where only a practice stood they came back (/tmp full twice, shell logic after practice 21, Zed windows after practice 48, the stuck check); where a hook refused the act they did not. The world agrees on the conditions of a safe one-off - owned, time-boxed, recorded (Hodgson's expiring toggles, Piranha mailing the flag's author, logged break-glass, postmortem triggers) - and its costliest case, Knight Capital, was a flag nobody owned and a hand deploy nobody recorded. The author, 2026-12-07: one-offs are a destructive habit of shooting yourself and others in the foot.

Rejected
: A ban on all one-offs: the 735 scratch scripts mostly cost nothing, exploration needs a rough first pass (Brooks, Slimmon), and a ban pushes the act out of sight, which is the record lost. Another written practice alone: practices 10, 21, 24 and 48 already say it, and the record shows recurrence after each. Deleting leftovers automatically: Chesterton's fence - 13 worktrees hold uncommitted work that may be the only copy; removal waits on the owner (2026-12-02-a-run-leaves-nothing-of-its-own). A one-offs register people fill in by hand: that is state kept as text, typed after the fact by the one who forgot; the owner and end are known to the tool at the moment of making, so the tool records them. Time bombs on everything: only things with an end can expire; a bomb on a value that has an owner and a mover (a pin with its bump job) is noise.

About
: there-is-no-one-offs

Research
: the-no-one-offs-claim-weighed

Scope
: ideal-agent (branch, the patrol's reading, practice 48's wording), linux-phone-oco/docs (a try ends by itself, already), ikb (its open item ikb-in-shared-clone), every role that makes something another can reach

Tracked by
: a-made-thing-names-its-owner-and-end


<a id="2026-12-07-the-mess-is-the-split-without-a-contract"></a>
### 2026-12-07-the-mess-is-the-split-without-a-contract

Date
: 2026-12-07

Brief
: The mess is the split without a contract at its seam: keep the division of labour, make each seam declare and answer, tastes as options over one declaration - no distro of ours

Decision
: 1. The cause, as one holds it: the split of responsibilities is real and needed - nobody holds thirty million lines - and praising ignorance of the ground is harmful, because it removes the people who would notice a contract is missing. But the mess comes from the split without a contract at its seam: between a program and the OS or distro nothing declares what the program needs, writes, starts or reads, and nothing answers or refuses. 8 of 13 symptoms point there, 3 to incentive, 1 to ignorance, 1 to real need (symptoms-of-the-mess-2026-12-07). One answers by contracts at the seams, not by asking every developer to know every layer.
2. The contract is what one already decided, joined: a program's needs declared once in Rust (2026-12-07-needs-declared-once-made-true-by-their-owners), each bound to a provider (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd), its doors declared with their semantics (2026-12-07-a-surface-is-declared-doors-transport-a-binding), the OS's state read live from its owners and drift a query (2026-12-07-the-os-is-described-in-tad-which-grows-five-edges). Nothing of those is redone here.
3. What this adds - a distro speaks for itself when it answers before a developer acts: for each declared need, the provider the distro has; and of the software on the machine, the copies it carries of what the distro provides, with carrier, provider and how it is known (soname, identical content, a packager's bundled()) - observed, never kept by hand. First step: bundled copies as a drift query in the os-data reader (bundled-copies-are-a-query, failing test bundled_copy_is_drift.rs); then argenv asks it for a program's needs (what-would-i-duplicate).
4. One system, preferences as options: a taste is an option over one declaration rendered by each owner - the skins over one semantics of a-program-composition, at the scale of a machine - never a contract of its own. Distros stay as experiments and as providers a need can be bound to; one makes no distro of its own.
5. The developer's part: one layer down, asked rather than memorised - the query answers what the developer would otherwise have to know.

Why
: 8 of 13 symptoms point to a missing contract and only 1 to ignorance (symptoms-of-the-mess-2026-12-07); every cure that worked was a contract made checkable - systemd units, PEP 668, Bazel, Nix, semver checkers - and the author's own allies cure by contract (the-split-or-the-missing-contract-2026-12-07); thin contracts spread and thick ones died, options of one base cost upkeep but keep tastes (one-system-with-options-and-who-tried-2026-12-07); nobody answers what a program duplicates, and one's earlier decisions join into it (a-distro-that-speaks-for-itself-2026-12-07). The author's turn 2026-12-07-160105-idea-koyaanisqatsi.

Rejected
: Every developer learns every layer (the author's thesis read literally): not feasible at thirty million lines (Muratori), knowledge is dispersed and coordinated by signals (Hayek), and Oberon reached a knowable whole only by refusing hardware and features; kept instead as one layer down, asked. One distribution for all: a monoculture is one failure mode for all (Geer 2003), forks are how communities leave failed governance, and experiments fed back. A distro of ours: one more contract, the waste itself. A thick cross-distro standard: the LSB died because nobody shipped against it; only thin declared files spread (os-release, AppStream). Bundled copies declared by hand (Fedora's bundled(), Debian's embedded-code-copies list): a declaration nobody checks drifts; observed instead. Teaching campaigns and prose guides alone (Debian's UpstreamGuide): advice no tool checks; every cure found was a contract made checkable. One option per setting for all tastes (NixOS modules' growth to 26,194): the option layer becomes a language of its own; tastes as typed settings per program, rendered by the owner.

About
: idea-koyaanisqatsi

Research
: symptoms-of-the-mess-2026-12-07

Scope
: one-research; lab-tools (the os-data reader: bundled copies); argenv (what a program would duplicate); the Top; the author's thesis amended

Tracked by
: bundled-copies-are-a-query


<a id="2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default"></a>
### 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default

Date
: 2026-12-07

Brief
: The split's harm is structural: the cure is one shared view of every seam's contract and owner; the rhizome eliminates waiting, moves acceptance and review, leaves licences

Decision
: Amends 2026-12-07-the-mess-is-the-split-without-a-contract after the author's two later turns (2026-12-07-161054 and 2026-12-07-161726-idea-koyaanisqatsi).
1. The verdict changes: the split's harm is structural, not only a matter of culture. That no one can hold the whole is a sign that nothing holds it in one place; the view people ask for first is who owns what, who needs what, where things live (a-shared-view-across-layers-2026-12-07). The contract and the view are one thing seen twice: a contract says what crosses one seam; the shared view is every seam's contract and owner joined, askable from anywhere - one as the join among owners (2026-12-02-one-is-the-join-among-owners), now named as the cure of the split. The division of labour stays; moving across it becomes cheap.
2. Contributing by default: inside the commons that shares the view and the review, work accumulates by default - every step a record, every change a topic - and it worked (8 of 11 items landed in our own tools). Toward the world, the default is that every change is offered: carried as a topic in an owned fork with an upstream item, a state and an end, never forgotten - and accepted at the owner's gate.
3. The rhizome against the three blockers (rhizome-and-the-three-blockers-2026-12-07): it eliminates waiting on upstream (22 topics carried, the phone built from them); it moves acceptance and review to their own time, at the cost of every rebase (lowered by assemble and rerere, not removed); it leaves licences and a project's terms (SourceHut's and Nura's bans on AI-made work), declared once instead of discovered late.
4. The narrowest gate measured is ours: 20 of 31 unsent items wait on the author's word or sign-off (linux-phone-oco-as-a-case-2026-12-07). It is made seen first (the-narrowest-gate-is-seen); give-back is measured against Debian's 9% forwarded (give-back-measured-against-debian).

Why
: Views people ask for are about owners and needs (Codebook: 83% who, 64% where); a view made work flow back by default only under one owner (Google) and not where the owner's gate stays (Debian 9% forwarded, kernel about a third accepted, Wikipedia's reverts) - a-shared-view-across-layers-2026-12-07. In the author's own case one base let work cross six layers and twenty places; 8 of 11 landed in our tools, 1 of 34 in the world's; 22 topics carried; 20 unsent wait on the author - linux-phone-oco-as-a-case-2026-12-07. Each blocker read against git-rhizoid's concepts and measured - rhizome-and-the-three-blockers-2026-12-07. The author's turns 2026-12-07-161054 and 2026-12-07-161726-idea-koyaanisqatsi.

Rejected
: Keeping the verdict 'a culture claim, not a structural cause': the author's sharpening holds - the missing view is structural, and the contract and the view are one. 'The rhizome eliminates all three': it eliminates waiting, not acceptance, review or licences; a carried topic costs at every rebase (Android's out-of-tree half until GKI), and a project's terms closed sxmo to us whatever we carry. Making accumulation into others' projects the default: Wikipedia shows the gate moves to reverting after the fact and drives newcomers away; offered by default, accepted at the owner's gate. A view alone as the cure: awareness showed no relation to bugs or churn in 25 open projects (Mauerer 2021); the view is the contracts joined, not a dashboard beside them.

About
: idea-koyaanisqatsi

Research
: a-shared-view-across-layers-2026-12-07

Amends
: 2026-12-07-the-mess-is-the-split-without-a-contract

Scope
: one-research; linux-phone-oco (its upstream items and the author's gate, offered through the Top); git-rhizoid (carried topics); the author's thesis

Tracked by
: the-narrowest-gate-is-seen


<a id="2026-12-07-rhizoid-now-the-rhizome-the-vision-0bsd-until-the-law-turns"></a>
### 2026-12-07-rhizoid-now-the-rhizome-the-vision-0bsd-until-the-law-turns

Date
: 2026-12-07

Brief
: Rhizoid is the present-day tool, the rhizome the vision; licences: 0BSD now, as one line or one row, because the law makes code all-rights-reserved; none in the vision

Decision
: Amends 2026-12-07-the-mess-is-the-split-without-a-contract, after the author's turns 2026-12-07-162520 and 2026-12-07-162714-idea-koyaanisqatsi.
1. Names: rhizoid is the git tool that carries topics today, a lesser, present-day moment of the rhizome; the rhizome is what its own texts say (the gist, rhizome-oco/rhizome); the author's soup over DHT or torrent and the end of licences are his speculations and are labelled so. The amendment 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default measured rhizoid where it says the rhizome.
2. The rhizome reads the same symptoms and names the cause as identity by name (the-rhizome-reads-the-same-cause-2026-12-07): a fingerprint computed from content is a contract nobody writes or keeps. One holds both: a declared need is the contract with the distro, a computed closure would be its proof; which owns what is open (question needs-declared-or-computed).
3. Licences, now and the vision (rhizome-and-licences-2026-12-07): now, the law makes code all-rights-reserved by default, so one keeps 0BSD - the vision's nearest present-day form, a grant with no conditions that waives nothing - and keeps it as little text as the law allows: one SPDX line per file or one row of data per base, never boilerplate propagated through files. In the vision there are no licences; nothing one builds puts a licence inside the content, so nothing has to be taken out when the law allows it.

Why
: The author's turns 2026-12-07-162520 and 2026-12-07-162714-idea-koyaanisqatsi; the rhizome's own texts say nothing of licences, DHT or torrents (the-rhizome-reads-the-same-cause-2026-12-07); Berne makes code all-rights-reserved without formality, 0BSD waives nothing so it holds everywhere, licence text already shrinks to one SPDX line (84% of Linux 7.3's files) or to data beside content (Software Heritage, Unison) - rhizome-and-licences-2026-12-07.

Rejected
: Dropping licence lines now, as the vision would: under Berne the code would become all-rights-reserved, the opposite of what the author chose 0BSD for. A public-domain dedication or CC0 instead of 0BSD: they depend on a waiver some countries refuse, and CC0 keeps patents. Arguing the vision away: it is his, labelled as speculation, and nothing one builds stands in its way. Treating the vision's DHT and soup as the rhizome's definition: its own texts do not say them.

About
: idea-koyaanisqatsi

Research
: rhizome-and-licences-2026-12-07

Amends
: 2026-12-07-the-mess-is-the-split-without-a-contract

Scope
: one-research; the author's vision of the rhizome, kept apart from rhizoid; every base's licence lines


<a id="2026-12-07-a-layer-is-made-only-with-a-transparent-seam"></a>
### 2026-12-07-a-layer-is-made-only-with-a-transparent-seam

Date
: 2026-12-07

Brief
: The layers above the OS moved the cause up; a layer is natural only if its seam can be printed, asked, stepped through and adds a contract - one makes no other

Decision
: Amends 2026-12-07-the-mess-is-the-split-without-a-contract, after the author's turns 2026-12-07-172118 and 2026-12-07-172443-idea-koyaanisqatsi.
1. The layers above the OS: browsers, the JVM and CLR, Electron and containers each made a strong contract at the seam below and left their own new seam open; the cause moved up, it did not pass through unchanged (browsers-and-vms-moved-the-cause-up-2026-12-07). The web platform escaped - its standards and back-compat are among the strongest contracts known; npm's package seam, one runtime per Electron app, the classpath until 2017 and a container's image carried it. The one symptom in every layer that carried it is the bundled copy with no identity; bundled-copies-are-a-query is widened to find it there too, by content.
2. A layer is natural when its seam passes four checks - print, ask, step, and add a contract rather than hide one - and bloat when it fails the last, however much it simplifies (a-natural-layer-has-a-transparent-seam-2026-12-07). A fault is cured at the layer where it occurs; a layer that works around it is not made.
3. One applies the four checks to its own layers before they are built (the-four-checks-on-ones-layers), so that one is not the next layer carrying the disease.

Why
: Java, the CLR and Docker named an OS fault and contracted that seam, then left their own open (classpath until JPMS; strong names' pain moved to developers; opaque images); npm: 4.33 million packages, 44% of client-hitting breaks in minor or patch releases, duplicates in 21% of resolutions; 558 KB of JavaScript per mobile page, 44% unused; eight browser engines on the author's machine; the web platform's contract held (Interop 97%) - browsers-and-vms-moved-the-cause-up-2026-12-07. The four checks agree with Spolsky, Kiczales, Gabriel, Wirth, the end-to-end argument and Muratori, and the later cleanup is measured in the world (SPDX batches, 22 years to JPMS, GKI, log4shell) and in our one-offs - a-natural-layer-has-a-transparent-seam-2026-12-07. The author's turns 2026-12-07-172118 and 2026-12-07-172443-idea-koyaanisqatsi.

Rejected
: The thesis as first said - the same disease passed through every layer unchanged: each layer cured the seam below with a contract; the disease moved to its own seam, and the web platform is counter-evidence. No layers at all: the composition layers pass all four checks and are what make a program askable. Judging a layer by whether it simplifies: every bloat layer was added to simplify; the check is whether it adds a contract or hides one.

About
: idea-koyaanisqatsi

Research
: a-natural-layer-has-a-transparent-seam-2026-12-07

Amends
: 2026-12-07-the-mess-is-the-split-without-a-contract

Scope
: one-research; every layer one proposes (tad, the owner crates, argenv, the actor view, the os-data reader); lab-tools (bundled-copies-are-a-query widened)

Tracked by
: the-four-checks-on-ones-layers


<a id="2026-12-07-state-and-action-the-floor-sending-the-default"></a>
### 2026-12-07-state-and-action-the-floor-sending-the-default

Date
: 2026-12-07

Brief
: State and action is one's floor; the cause is a seam without a contract crossed opt-in; sending the default where receiving is cheap; first join: trust keyed by content

Decision
: Amends 2026-12-07-the-mess-is-the-split-without-a-contract, after the author's turn 2026-12-07-174755-idea-koyaanisqatsi.
1. The floor: one takes state and action as its floor - rows are state, programs are actions over them, each layer a state machine refining the one above (Gurevich), down to the CPU's. It is one of two equivalent floors (the lambda calculus the other); one chooses it because it fits a typed system of related data (state-and-action-is-the-floor-2026-12-07). The idea part procedure is the action and is held nowhere as a row yet.
2. The cause, restated in two halves of one: the seam has no contract, and crossing it is opt-in. Defaults decide what is sent, not what lands (communication-opt-in-and-the-flow-2026-12-07). One makes sending the default where receiving is cheap - inside one's commons, and toward the world as an offer that costs nothing to keep untaken - and leaves the gate where the receiver's attention is.
3. The author's pictured flow exists in pieces under different identities; the narrowest join is trust attached to a content identity (a-review-is-keyed-by-content). The smallest test of opt-out needs nothing new: forwarding the default in our forks (forwarding-is-the-default-in-our-forks).

Why
: Turing, actors, Lamport, Gurevich, event sourcing (state-and-action-is-the-floor-2026-12-07); defaults raise what is sent (82% against 42%; automatic enrolment), not what lands (donations; SKS poisoned; Hacktoberfest); Debian's optional Forwarded field and 9%; Go's module mirror shared by default and held; of the author's flow, search, graph and trust exist apart under different identities, and trust on content joins them (communication-opt-in-and-the-flow-2026-12-07). The author's turn 2026-12-07-174755-idea-koyaanisqatsi.

Rejected
: State and action as the only floor: the lambda calculus computes the same and each describes the other; chosen as fitting, not as the one truth. Opt-in as the whole cause: defaults raise sending, and with no gate on receiving it swamps or poisons (SKS, Hacktoberfest); it is half the cause, beside the missing contract. Building the whole flow: each step exists somewhere; one joins, it does not rebuild. Fuzzy search by embeddings first: search by type and declared need comes first, and whether embeddings add to it is not known yet.

About
: idea-koyaanisqatsi

Research
: communication-opt-in-and-the-flow-2026-12-07

Amends
: 2026-12-07-the-mess-is-the-split-without-a-contract

Scope
: one-research; tad-engine or ikb (a review keyed by content); linux-phone-oco (forwarding by default, offered through the Top); the idea layer (procedure as a row)

Tracked by
: a-review-is-keyed-by-content


<a id="2026-12-07-needs-are-rows-providers-are-asked"></a>
### 2026-12-07-needs-are-rows-providers-are-asked

Date
: 2026-12-07

Brief
: A program's needs are one tree of rows; what provides each is asked of its owners, never typed or parsed; duplicates are counted; a representation is composed, not data

Decision
: 1. The tree of a program's needs is held as rows in one's base (program_needs: each need under the need it is a case of, from the floor act-on-state - every program is state and the action that changes it - to the most specific), small enough to read - 76 needs today - and grown by counting against the world's lists, never by copying one of them.
2. What provides a need here is never typed and never parsed: it is asked of the owners that already declare provision - the kernel, the compositor's Wayland globals, the portals, the packages' databases and pkg-config files, systemd's units - by the os-data reader, as one query: providers(need). Until it answers, provided_here is an observation with its day and command, as every observed value is.
3. Duplicates are shown, not forbidden: each need's providers are counted beside it, so the hundredth way to lay out 2D is chosen knowingly, as an option of one system (idea-koyaanisqatsi), or not made.
4. A representation is composed on demand from data and is not a source of truth: one reads the composing layer wherever it can be reached; a representation that is kept says which it is - a cache that can be rebuilt, or a record of what was shown. Parsing a representation is right only where its composing layer is gone or not ours, and then it is a marked workaround with an upstream item asking for the data. The page of this question is composed by a query from the rows, as every page of this base is.
5. A program's declared needs (argenv, 2026-12-07-needs-declared-once-made-true-by-their-owners) name the tree's needs, so the declaration, the question "what provides it" and the answer "what would I duplicate" share one vocabulary.

Why
: The author's turn 2026-12-07-190334-the-tree-of-needs. Found (needs-tree-2026-12-07): the twelve lists each see a program from one seat and none covers it; the tree drawn from them has 76 needs; on the author's desktop the floor has one provider and the needs near the person have many - 2D layout 14, sound reached 15 ways, widgets 9, 412 copies of 22 libraries on disk - while needs with an owner at the seam (kernel, PipeWire's server, kwin's globals, portals, systemd) count one. Found (needs-not-findable-2026-12-07): no index here is keyed by a need; apropos returns nothing for "screen resolution"; debtags, the one vocabulary of needs, died of hand curation - so the vocabulary is kept small and the providers are read, not tagged. Found (representation-not-data-2026-12-07): the line was drawn by Engelbart, Reenskaug and Codd; crossing it costs F1 0.47 on PDF tables, 37 breaks in 27 scrapers a year, 20-31% of gene lists corrupted; it breaks where the composing layer is gone, where "what was shown" is the question, and where the text is its own source, so the rule is a direction with named exceptions. It extends 2026-12-02-one-is-the-join-among-owners (ask each owner in a declared shape) and the needs, actors and koyaanisqatsi decisions rather than replacing them.

Rejected
: Taking one of the world's lists as the tree (the portals, WASI, Android's groups, MDN's index): each covers one seat - the gatekeeper, the sandbox, the device, the web - and MDN's 149 are ungrouped. Reviving debtags as hand tags: it ended in 2023 because nobody would keep them; providers read from owners need no keeping. Growing AppStream's provides first: worth an upstream item later, but AppStream describes apps, not what a program can call. A Hoogle-style search by type over Rust crates: right where a need is a type, not yet - "lay out 2D" is not one. Forbidding duplicates or choosing one layout engine for all: diversity has its reasons (resilience, experiment); seeing the count is the cure, the choice stays the person's. Filling providers by parsing tools' output (jc's way): it is the mistake the author names, and six of the twelve hardware tools here already give their own JSON - still twelve schemas where the owner has one. A tree by what rests on what: needs form a graph (layout, documents and widgets all rest on text; everything on the screen rests on the hardware), so the tree is drawn by "is a case of", and what a need rests on is a second relation - drawn for the screen branch on the page, kept as rows when a query needs it. The claim "a representation is never data" as absolute: the evidence names where it breaks, so it is held as a direction.

About
: the-tree-of-needs

Research
: needs-tree-2026-12-07

Scope
: one-research; lab-tools (the os-data reader); argenv; every page of a tad base

Tracked by
: providers-of-a-need


<a id="2026-12-07-no-event-lisp-the-cpu-first"></a>
### 2026-12-07-no-event-lisp-the-cpu-first

Date
: 2026-12-07

Brief
: No Lisp is taken for events or layers: none is event-based below its runtime and the readable shared layer is rustc's; no hardware now - the CPU's own events first, an FPGA before any PCB

Decision
: 1. No Lisp is taken for its events. None is event-based below its runtime, and each one measured polls in its compiled code (event-lisps-field-2026-12-07). One's event model stays event-based-model's: a change told by whoever writes it, with who, when and why; sharing chosen from a view of all actors. From the Lisps one learns three things: Concurrent ML's composable events with a negative acknowledgement (Racket, Guile Fibers), BEAM's view of its actors (registry, links, monitors, trace - through LFE), and core.async.flow's process graph held as one value.

2. No Lisp is taken for its layers. The shared layer one reads is rustc's, as a-program-composition decided. jank and Clasp reach LLVM IR, but their runtime's generic arithmetic fills it: one add became 3904 lines in jank. SBCL and Racket print every layer, but share none (lisp-layers-measured-2026-12-07). No Lisp with both is made. Adding CML events to jank or Clasp would still poll on epoll. The Lisp decision 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius stands unchanged: Steel inside crius' shell is the one opening.

3. Nothing is bought or made now. The order is: (1) the CPU's own events, measured - cpu-told-measured, the failing test told_by_the_cpu.rs; (2) a bought FPGA board, only when one task that crosses the link once per batch is named and its CPU baseline leaves room (fpga-batch-task-named; a LiteFury at 109 USD); (3) a custom board from JLCPCB, only after the FPGA proof measured a gain. Any board is the author's decision and his purchase.

Why
: Measured on the author's desktop on 2026-12-07: a tag check, the Lisp Machine's chief work in hardware, is 2-3 instructions on a stock CPU, and SBCL's fixnum add is one ADD. A PCIe round trip is about 1 us (Neugebauer 2018; Rethinking PIO 2024), so offloading such fine-grained work loses about a thousand to one. Reduceron on an FPGA was 4.1x slower than GHC -O2. The one modern gain for Lisp hardware, a GC unit, sits beside the memory controller, on the chip (Maas et al. 2018). The CPU already has event hardware: MONITORX/MWAITX is on this Ryzen; UMWAIT wakes in 0.2-1 us on Intel. The author asked for the research (turns 2026-12-07-193648 and its follow-up); the Top's leads held, except that the Lisp Machine reached hardware only with an interrupt bit and store checks, and still polled its waiters.

Rejected
: jank or Clasp plus a CML event library: an event model at the runtime level, still polling on epoll, over an LLVM IR its runtime fills. LFE: BEAM sees its actors best, but it is a second runtime beside Rust, ruled out in the Lisp field (lisp-field-2026-12-07). Steel as an event Lisp: it borrows tokio and has no async run of its own. Reviving the Lisp Machine on an FPGA (cpus-caddr): a whole machine, a museum piece, no help to a modern CPU. A custom JLCPCB PCIe board first: months of layout and re-spins that prove only that a board can be made, which a 109 USD board already shows. An Alveo card or a CXL kit: 4747 USD, a server, and no consumer CXL board found. A Reduceron-style reduction core: measured slower than a PC.

About
: event-lisps-and-layers

Research
: lisp-hardware-paths-2026-12-07

Scope
: one-research; the author (any board is his decision and purchase); crius' shell (Steel stays the one Lisp opening)

Tracked by
: cpu-told-measured


<a id="2026-12-07-a-change-is-told-by-its-owner"></a>
### 2026-12-07-a-change-is-told-by-its-owner

Date
: 2026-12-07

Brief
: A shared state has one owner; a change goes through it and is told by it - who, when and why, the why in the writer's words; locks stay inside one owner; first, ask who acts on a state now

Decision
: 1. Who acts on a state is a question one answers now, from what the kernel already keeps: each open with its mode, each lock and waiter, each watch and mapping of a path, with pid and program, read from /proc - never from lsof's printout; since and why said not known (who-acts-on, its failing test who_acts_on.rs).
2. Shared state has one owner (practice 47; 2026-12-02-one-is-the-join-among-owners). Every change goes through it as a declared action - a door - and the owner records it as a change row: who made it, when, and why in the writer's words, because only the writer can state why. Our base does it first (a-change-says-who-and-why).
3. The owner tells: a change is sent to those who subscribed, with who, when and the action's name, and a subscriber that falls behind is told it lost changes - never silently dropped. Asked instead of told only where volume is high, as the hardware does (owners-tell-by-default; 2026-12-07-state-and-action-the-floor-sending-the-default).
4. Locks stay, inside one owner, as how it orders its own work; between parties the contract is the owner's queue, which has a name, a holder and an order that can be shown. A lock with no owner to ask is a finding.
5. The kernel's watchers are the check, not the contract: fanotify with the writer named, or audit, shows a write that went around the owner, as drift (bypass-seen-by-fanotify).
6. Within one program, Rust's borrow checker stays the model - a static exclusion proof; across programs, ownership moves with a message (Singularity's exchange heap and contracts), not a new language or kernel.

Why
: The author's turn 2026-12-07-190112, tested claim by claim. Changes are mostly told (29 of 40 ways), but who is carried by 13 and why by 6, each time stated by the writer; no observer recovers why (PASS, 2006); only logs a writer keeps carry all three - event sourcing, Automerge, git (changes-told-who-why-lost-2026-12-07). Locks keep who in places, never why, and rarely show it; 'file in use' is Windows share modes (locks-know-who-never-why-2026-12-07). The borrow checker is a proof that makes telling unnecessary within a process and stops at its edge (borrow-checker-is-a-proof-2026-12-07). Hardware tells where receiving is cheap and polls at volume (hardware-tells-on-clocks-2026-12-07). One owner moves the lock to one named place, and our keeper and practice 47 work so, measured; our gap is that owners are asked, not told (one-owner-moves-the-lock-2026-12-07).

Rejected
: A kernel that tells everyone every change with why: why is not observable from outside the writer (PASS needed provenance-aware applications), and whole-system attempts stalled on breadth - TxOS 150 of 303 calls, TxF deprecated, WinFS never shipped. Mandatory locks everywhere: that is Windows' share modes, the very 'file in use' the author names; Linux removed mandatory locking in 5.15. File watchers (inotify, fanotify) as the sharing contract: inotify gives no who, fanotify gives it only to privileged listeners, every queue overflows into a rescan, and mmap and io_uring writes pass around them - kept as the drift check only. Telling everything always: at volume being told loses to asking (receive livelock, NAPI, SPDK). A new language or OS where shared change cannot be written (Pony, Singularity, Erlang-only): one is the join among owners on mainline Linux, not a new kernel or language (2026-12-02-one-is-the-join-among-owners). 'No locks are needed': an owner's queue is a lock with a name; RCU writers, MVCC retries and STM aborts show coordination remains.

About
: event-based-model

Research
: changes-told-who-why-lost-2026-12-07

Scope
: one-research's ways for one; the os-data reader (lab-tools), argenv's doors, tad-engine and ikb; binds no program or kernel outside ours

Tracked by
: who-acts-on


<a id="2026-12-07-sharing-is-chosen-from-a-view-of-all"></a>
### 2026-12-07-sharing-is-chosen-from-a-view-of-all

Date
: 2026-12-07

Brief
: No owner by ultimatum: every actor on a state is seen, and each one's way of sharing is chosen from that view - none, subscribe, a hold window - a single writer only where writes conflict, for a term

Decision
: Amends 2026-12-07-a-change-is-told-by-its-owner after the author's turn 2026-12-07-202032; points 1 (ask who acts on a state now), 5 (the kernel's watchers are the check) and 6 (the borrow checker within a program) stand.
2'. The ground is a view of every actor on a state: each one, with how it acts on it - read or write, how often, how fresh it must be, how long it may wait - declared with its needs (accesses-declared) and observed running (who-acts-on). Nothing is given to one party in advance.
3'. Each actor's way is chosen from that view, and the choice is the record: no dependence on the state (a snapshot) for one that needs speed, a subscription for one that must follow it, a hold window (a lease, with its term) for one that must act on it whole, and a single writer only where writes conflict - chosen, bounded to a term, chosen again; monotonic operations first, with no coordination at all (sharing-chosen-from-the-view).
4'. Whoever writes tells: each change goes to those subscribed with who, when and why in the writer's words, and a subscriber that falls behind is told what it missed (owners-tell-by-default, a-change-says-who-and-why stand, read as 'the writer' for 'the owner').
4''. The choice is made by one protocol every actor follows, and the kernel enforces it - an access outside what was chosen is refused or reported (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd; bypass-seen-by-fanotify). On one host we control this is a closed world and holds fully; across machines it meets FLP, CAP and faults, and is said so where it is used.
Our own owners - practice 47 and the keeper - are an open question to the author (our-owners-workarounds).

Why
: The author's turn 2026-12-07-202032: ownership is a workaround for not seeing the whole; with all actors visible, their sharing is chosen by consensus, not by one owner's ultimatum. Tested (sharing-chosen-from-all-2026-12-07): choreographies are deadlock-free by construction when every participant is seen; Calvin agrees first and then needs no distributed commit; RCU, leases and CALM are his modes - none, a hold window, no coordination for monotonic work; closed worlds are certified (Liu and Layland, priority ceiling, the time-triggered architecture). Corrected: where writes conflict every such system still has one writer at a time - coherence, Rust, Calvin's ordered locks, Raft's leader per term - so the single writer stays, but as the outcome of the choice, bounded, never an owner fixed by one party.

Rejected
: Keeping one owner per state fixed in advance (the decision as first written): it is the ultimatum the author names - those waiting do not know what or when - and the evidence shows a view of all often chooses no coordination, a subscription or a lease instead. No single writer ever: wrong wherever writes conflict - every system that sees the whole keeps one writer at a time. Consensus without a protocol all follow: no source achieves it; the protocol is the one sharing system nobody bypasses. Choreographies as the whole answer: roles must be known in advance, projection is restrictive and failures are handled poorly; kept as the model for protocols among known actors. Claiming it for the open world as for one host: FLP, CAP and Byzantine faults bound it there.

About
: event-based-model

Research
: sharing-chosen-from-all-2026-12-07

Amends
: 2026-12-07-a-change-is-told-by-its-owner

Scope
: one-research's ways for one; the os-data reader (lab-tools), argenv's declarations and doors, tad-engine and ikb; replaces points 2 to 4 of the decision it amends; binds no program or kernel outside ours

Tracked by
: sharing-chosen-from-the-view


<a id="2026-12-07-hardware-order-beyond-pcs"></a>
### 2026-12-07-hardware-order-beyond-pcs

Date
: 2026-12-07

Brief
: Hardware beyond PCs: the core's own events first (x86 and ARM), then fabric on the SoC telling the core (a 129 USD PYNQ-Z2), a PCIe FPGA only for a named batch task, a custom board last

Decision
: Part 3 of 2026-12-07-no-event-lisp-the-cpu-first is widened beyond PCs, so the answer stays general. Parts 1 and 2 (no Lisp taken for its events or its layers) stand.

The order is now:
(1) The core's own events, measured on x86 (MONITORX/MWAITX here, UMWAIT on Intel) and on an ARM board or phone we already hold (LDXR then WFE). This is cpu-told-measured, and the failing test told_by_the_cpu.rs now names both. On a phone this is the only event hardware within reach.
(2) Fabric on the same chip as the cores, telling them of a change: it writes into the line a core sleeps on, over the coherent port. This is soc-fabric-tells-core. A PYNQ-Z2 (Zynq-7020, 129 USD) comes first because openXC7 builds its fabric. A Kria (Zynq UltraScale+, 249 USD, Vivado only) comes instead only if published latencies matter more than open tools. RISC-V SoCs with fabric (PolarFire, Gowin GW5AST) are kept for when their tools open.
(3) A PCIe FPGA board, in a PC or an ARM board with PCIe (Rock 5B, Pi 5), only for a named batch task (fpga-batch-task-named).
(4) A custom JLCPCB board, only after an FPGA proof has measured a gain.

Each board is the author's decision and his purchase.

Why
: The author asked that the answer not be locked to PCs (turn 2026-12-07-195019). On a SoC the link to the fabric is not a single number. A core asking the fabric costs 590 ns, little better than PCIe. The fabric telling the core is an ACP write into L2 in under 100 ns (Zynq UltraScale+, CERN, 29 May 2026). That is the one place where hardware beside the cores tells them of a change faster than PCIe allows, and it is still about 30 times a tag check. So it serves event delivery, not Lisp's per-object work. ARM's LDXR-then-WFE is the core's own event instruction, as MWAITX is on x86 (lisp-hardware-beyond-pcs-2026-12-07).

Rejected
: An ARM board with an FPGA over PCIe as a path of its own: it repeats the PC path on a cheaper host, and it stays only under step 3. iCE40 and ECP5 on SPI or USB as the event path: fully open tools, but slower than PCIe; kept for learning. A phone-sized event or Lisp fabric: the devices that carry an FPGA make it the whole system (Precursor) or a fixed camera bridge, and neither of our phones has a reachable link. Kria before the PYNQ-Z2: it has published latencies but vendor tools only. PolarFire or Gowin now: RISC-V beside the fabric, but vendor tools only today.

About
: event-lisps-and-layers

Research
: lisp-hardware-beyond-pcs-2026-12-07

Amends
: 2026-12-07-no-event-lisp-the-cpu-first

Scope
: one-research; the author (any board is his decision and purchase); the phone work (google-walleye, xiaomi-surya) for the ARM measure

Tracked by
: cpu-told-measured


<a id="2026-12-07-capabilities-are-needs-adapters-asked"></a>
### 2026-12-07-capabilities-are-needs-adapters-asked

Date
: 2026-12-07

Brief
: A hardware capability is a need with providers; Rust's own mechanisms pick the adapter; we add only the asking and the told choice; a program reaches its layers by stable means; Linux stays

Decision
: 1. A hardware capability is a need of the tree, and an adapter is a provider of it. The CPU's capabilities stand under run-instructions (compute-in-vectors, cipher-in-hardware, bit-instructions, wait-on-a-write), each with a fallback every machine has. The core of a program is written against the fallback; an adapter is a function or crate for one provider; a missing capability is never a refusal, only a slower provider.
2. Rust's own mechanisms are taken as they are, nothing beside them: ports as traits, adapters as impls or #[target_feature] functions; the choice at run time by std::arch detection with multiversion or pulp where one function is cloned per target; at compile time by cfg, Cargo features and -C target-cpu where a whole build is made for one machine; at load time by the distro's per-level builds (glibc-hwcaps, CachyOS's v3 repositories). No JIT and no program that recompiles itself: Cranelift and dynasm stay for code that is data (wasm, a query plan), not for our own functions.
3. The one gap we fill: the ports a program has, the providers each has here, their order and the fallback are asked of their owners - the CPU through cpuid (auxv HWCAP on ARM), the kernel for a device - by the os-data reader, as providers(need) already does for the tree; and the choice is told, with who said the capability is there and why the better ones were passed over (capability-providers-asked; failing test capability_ports.rs). A program declares its ports as needs once, in Rust, as the needs and doors decisions say.
4. A program reaches its own layers only through what is stable: its tokens (proc_macro), a syntax tree (syn; rust-analyzer's ra_ap_* as rust-ide-one already does), rustc run as a tool for the text of HIR, MIR and LLVM IR (asked, never stored), objects and DWARF (object, gimli), linking (build.rs), what execve handed over (rustix: HWCAP), the loader (libloading), the CPU (std::arch). Nothing of ours depends on rustc_private; MIR as data waits on rustc_public on crates.io (rustc-public-read-on-stable).
5. Linux stays the floor and is not consumed. An instruction-set extension needs no bypass - no kernel stands between a program and cpuid. A device is taken past the kernel only where a measure asks for it, and then by AF_XDP or io_uring, which keep the kernel's driver and its sharing; never DPDK or VFIO for a shared device. The recipe per machine and per outlet is the os-data rows rendered per target - MirageOS's config.ml shape over mainline Linux and our crates - not one address space holding every program: programs stay actors with their own boundaries.
6. The words. The whole of a-program-composition's layers is the lowering chain: each layer lowers the one above into a form nearer the machine, down to the CPU lowering instructions into micro-operations; when each is fixed is its binding time (compile, link, load, run). A program acting on its own layers is reflection (reading is introspection, changing is intercession); choosing how its own lower layers are made, per machine, is an open implementation (Kiczales). a-program-composition adopts the lowering chain (lowering-chain-named).

Why
: Measured on the author's desktop: a default Rust build uses 3 of the 28 CPU features rustc knows here, and the right adapter for one sum is worth 16.8x over the fallback - and must be written, since the compiler may not reorder a float sum (hw-rust-measured-2026-12-07). Rust already chooses at compile, load and run time, and every Rust ecosystem has ports and adapters; what none has is the ports and providers as data that can be asked, and a told choice (rust-hw-ways-2026-12-07) - the same gap the tree of needs found for all needs (2026-12-07-needs-are-rows-providers-are-asked). Nobody stands on Linux until consuming it; everyone who replaced it stopped at drivers (5172 modules here), and bypass takes a device from every other program (os-from-parts-2026-12-07). The layers below syntax are nightly-only as data, and Arch's rustc cannot link rustc_private at all (lowering-chain-2026-12-07). The author's turns 2026-12-07-220615 and 2026-12-07-221112.

Rejected
: A program that recompiles its own functions per machine at run time (rustc as a library or Cranelift over our own code): no precedent (evcxr and Dioxus subsecond rebuild for a person's edit, not for a machine; subsecond crashes on a changed struct layout), a compiler carried on every machine, and multiversion already gives the same choice with no compiler at run time.
Depending on rustc_private and rustc_driver for the middle layers: nightly only, internal APIs promised to stay unstable, and the rustc on the author's machine cannot link it.
One composed program consuming Linux, kernel included: drivers are the wall every Rust kernel stops at (Asterinas: virtio, USB, HID, DRM; moss: AArch64 only, hardening a non-goal), against 5172 driver modules and 605 MB of firmware here; and it contradicts 2026-12-02-one-is-the-join-among-owners (not a new kernel). Asterinas and moss are watched as later targets: our programs stay ordinary Linux binaries so they could move.
UKL-style linking of our program into the kernel: dormant since 2025-08, carried against every kernel version, and it removes the isolation the actors decision keeps.
Kernel bypass by DPDK or VFIO: the device leaves every other program and a second driver is carried per device family; AF_XDP and io_uring keep most of the gain.
All programs as parts of one address space: Theseus showed it can be done and is dormant; it removes the boundaries 2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd decided to keep. The recipe is composed from rows and rendered per target instead.
A table of ports of our own beside each ecosystem's (multiversion's targets, wgpu's Backends): it would be one more list; the ports are needs of the tree, already rows, and the providers are asked of their owners.
Names rejected: toolchain and compiler pipeline (stop at the linker), IR stack (files, mappings and the CPU are not IRs), reflective tower (its levels are interpreters), composition for the chain (in this question it already means the recipe of parts; one meaning per word), a new coined word (lowering is the world's own word, extended by one step it already fits).

About
: hardware-aware-rust

Research
: os-from-parts-2026-12-07

Scope
: one-research; lab-tools (the os-data reader); rust-ide-one and every Rust tool of ours that dispatches on the CPU; a-program-composition's words

Tracked by
: capability-providers-asked


<a id="2026-12-07-a-dialect-is-a-notation-over-rusts-meaning"></a>
### 2026-12-07-a-dialect-is-a-notation-over-rusts-meaning

Date
: 2026-12-07

Brief
: A dialect is a notation over Rust's one meaning, entering at the lossless tree or tokens, never HIR or MIR; ownership, strictness, types stay; the skin round-trip decides

Decision
: Amends point 4 and adds a seventh, from the author's turn 2026-12-07-222042: one Rust that shapes itself as the ground on which any language is a dialect, syntax a matter of taste.
7. Yes, within one meaning: Rust's semantics are the ground, and a dialect is a notation over them - not a second language. A dialect lowers at the top of the lowering chain, where nothing has been lost yet: a reader of its own over rust-analyzer's lossless tree, printing and parsing Rust (the skin of 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured), or, inside a file, a proc macro over Rust's tokens. It never lowers into HIR, THIR or MIR: they are closed to a program, and a dialect entering below them would skip the type and borrow checks that make Rust's meaning. Rust's layers below the tree are the self-shaping part - per machine, as points 1 to 3 say - not the place dialects enter.
What a dialect may not change, because it is meaning, not syntax: ownership and borrows, strict evaluation, static types, Result and panic, monomorphisation. A Haskell-like dialect has Haskell's look, not its laziness; a Lisp-like one has s-expressions and macros over Rust, not a GC or dynamic types. A dialect that needs those is another language, and the JVM's and Truffle's languages show such languages meet only by interop - which the author ruled out as the aim.
The honest test stays a-program-composition's skin-round-trip-measured (its failing test skin_round_trip.rs), run first against Oxur, which already turns s-expressions into Rust (oxur-weighed): whether a program comes back byte for byte, comments included, and what cannot be spelled. Until it counts, carrying skins is not decided.

Why
: dialects-over-rust-2026-12-07: every system that kept one meaning under many notations joined at the reader or the source text (Hy, Fennel, Wisp, Reason, LFE, Oxur over Rust); the one that let dialects change meaning, Racket's #lang, pays at every module edge (forcing promises, contracts at typed-untyped boundaries) and opens its expander - which rustc does not. layer_reach (lowering-chain-2026-12-07): HIR to MIR are nightly-only to read and take nothing in. the-front-end-thesis-tested and syntax-as-a-view-systems had already found that one structure under semantically different languages nobody has shown. The author's turn 2026-12-07-222042.

Rejected
: Dialects lowered into HIR or MIR (a Rust with another front end): closed to programs, nightly-only even to read, and below type and borrow checking - a dialect there would have to redo both or bypass Rust's meaning.
A Racket-style #lang for Rust that changes evaluation or typing: rustc has no open expander, and Racket shows the price at every module edge; that is a new language, not taste.
Proc macros as the general ground: inside Rust's lexer (balanced delimiters, Rust literals, split operators), blind to types - good for a dialect inside one file (html!, query!), too narrow for a whole notation.
A shared VM or IR as the ground (the JVM, Truffle, MLIR, LLVM): each language keeps its own meaning and they meet by interop, which the author said is not the aim.
Writing our own skin before trying Oxur: practice 13, build on what exists first.

About
: hardware-aware-rust

Research
: dialects-over-rust-2026-12-07

Amends
: 2026-12-07-capabilities-are-needs-adapters-asked

Scope
: one-research; a-program-composition's skin (skin-round-trip-measured); rust-ide-one, where a skin would live

Tracked by
: oxur-weighed


<a id="2026-12-07-composed-pages-are-rows-and-checked"></a>
### 2026-12-07-composed-pages-are-rows-and-checked

Date
: 2026-12-07

Brief
: Composed pages live in docs/composed/, each a row of composed_pages, written by bin/compose-pages.sh and refused by CI when stale; table pages stay where tad renders them

Decision
: A page written whole by one query is a composed page: it lives in docs/composed/NAME.md (OVERVIEW.md, the front page, stays at the top), is a row of composed_pages (page, query, about, brief; ikb composed-page), and bin/compose-pages.sh writes every one. CI runs it after tad render, and the diff check refuses a page that is not what its query writes. docs/composed/README.md is itself a composed page, the index of the others. The pages tad renders one per table stay in docs/, as ikb renders them. A composed query must give the same page on every run (every string_agg ordered). The README's map names the folder, not each page.

Why
: The author, 2026-12-07: organise docs/ so its structure shows the composed docs, and keep the whole repository well organised. Measured (one-research-structure): the two kinds lay flat, told apart by the case of a name; 3 of 14 composed pages were stale on main and one query was unstable, because the README renewed them by hand and no check read them. Generated pages elsewhere (tfplugindocs, Kubernetes hack/verify) sit apart, are listed by their generator and are diffed in CI.

Rejected
: Table pages moved to docs/tables/ with the composed pages at docs/: ikb runs tad render into docs/ after every record, so it would change ikb's convention for one base, and every table-page link in rows and pages would move. Keeping the pages flat and telling them apart by name case: the sign the author named. The list kept in the README or a plain file: a second hand-kept copy of what is a row; as a row tad renders it and the index is a query. A pages section in ikb for every base: one-research is the only base with composed pages today; it stays ours until a second base has one - ikb's owner, 2026-12-07: not an ikb concept, one-research's own; ikb owns only the table pages tad renders, and becomes the home of a generic query-to-page list when a second base composes pages. Stubs at the old paths: clutter that keeps two homes; nothing outside the repository links to them, and the dated rows keep the paths of their day.

About
: one

Research
: one-research-structure

Scope
: one-research: every research lead that adds a composed page; the steward; CI

Tracked by
: composed-pages-checked
