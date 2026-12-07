<!-- Generated from data/ by tad. Do not edit by hand. -->

# Research

<a id="retrospective-pains-2026-11-10-to-12-02"></a>
### retrospective-pains-2026-11-10-to-12-02

Date
: 2026-12-02

Brief
: 47 pains of three weeks, read off our bases, fall under 7 roots; 39 share one nature (a fact that exists but cannot be asked, so a string or copy stands in), 8 do not

Question
: Which gaps, signs, drifts and workarounds did our own records raise between 2026-11-10 and 2026-12-02, what roots do they grow from, and does one nature lie behind them?

Found
: 47 pains, each a row of pains with where our records show it (tad q pains), read from origin/main of docs, google-walleye-lab, lab-tools, ideal-agent, ideal-knowledge-base, tad-engine, rhizoid and rust-ide-one and the sessions' reflections. Seven roots (notions of kind root): model-not-askable 9, fact-kept-as-copies 16, place-assumed 5, state-as-text 6, once-per-variant 3, limits-nobody-owns 5, nearest-instruction-wins 3.

The hypothesis - our facts and relations exist, but not as one typed, queryable whole; each tool holds its piece and the joins are strings, copies and conventions - is confirmed for the first five roots (39 of 47), and refined in three ways. (1) The strongest cases all sit at a join between two tools, not inside one: osfact and walleye's tests, osfact and the device manifest, the kernel's proven list and the root's mark, releases and pins, rhizoid's graph and idealkb's consumers list. Inside a tool the facts are typed already. (2) A typed model alone does not cure: osfact's model was a public Rust library and agents still grepped its TOML (ideal-agent research agents-route-around-the-model). Asking must be nearer than re-deriving. (3) "One whole" need not mean one store: twice on 2026-12-02 a copy or a separate home was chosen on purpose (devlab's notify writer; the base key in tad.toml, not idealkb.toml). What is wanted is one owner per fact, askable in a typed way, and typed references between owners.

It is rejected for two roots (8 of 47): limits and lifetimes nobody owns (the RAM disk, tokens, leftovers, idle waits), and the nearer instruction winning (imitation, retired routes, stored prompts). Those are a second nature; a typed whole would make them visible, not cure them. Also against: churn (osfact released 0.28.0 to 0.31.1 in one day, so any copy stales within hours), and the kernel and device-tree host tests (about 125) have no model to ask at all.

Seen on main today and raised by no record: the tools table, made this day to end copied specifics, already carries a stale copy (its osfact row says tag osfact-v0.30.2; the latest is osfact-v0.31.1); docs pins idealkb 0.25.0 while the others are at 0.31.1; idealkb's followers are listed twice (its consumers file, and docs' rhizoid graph).

The measure we have: ideal-agent shell-logic counts .sh files whose commands open with for, while, until, a function, sed, awk or jq. Whole tree at origin/main, run 2026-12-02 by the reader (a run, not a record): google-walleye-lab 202 of 223, docs 35 of 37, surya-lab 28 of 33, lab-tools 24 of 30, ideal-knowledge-base 20 of 24, device-template 3 of 5, tad-engine 2 of 4, rhizoid 2 of 4, ideal-agent 1 of 3, rust-ide-one 1 of 3. No script carries the phone-side mark, and no drift round is recorded yet. The whole reading, pain by pain, with what we already have toward the cure and where each tool still meets the others by strings: retrospective.md in the material folder.

About
: one

Material
: research/one/2026-12-02/


<a id="our-own-thinking-toward-one"></a>
### our-own-thinking-toward-one

Date
: 2026-12-02

Brief
: Rhizome already imagined one for code (a graph of fingerprinted definitions, views, values in the graph); our tools hold typed pieces; the joins between them are the gap

Question
: What did our own earlier thinking already decide or imagine toward one, and what do we already have toward the cure?

Found
: Rhizome (rhizome-oco/rhizome, September 2026; idea whole, nothing built, kept on the periphery on purpose) is "one" for code. Its one move: replace a guess with a calculation. Already decided there: identity by a fingerprint of structure plus everything beneath (blake3 over a hash form with local names as positions, cycles hashed as one unit); the graph is the source of truth and text appears once on the way in and once on the way out; no files but views over the graph; a value (a setting) is an item in the graph, so no configuration files; secrets as handles outside the graph; evidence attached to the exact value it concerns; the program is a receipt recomputed from the graph; absent, not forbidden (a program sees only what built it); live change computed beforehand; no new language (Rust's types, structure extracted with rust-analyzer's ra_ap_hir); one store per machine; the kernel is not in the prototype. Its prior art: Unison (structural identity), the whole-tree-visible stores of Google, Microsoft and Meta, josh (reversible slicing), the kernel's Kconfig, Rust's API descriptions and editions, Android's zygote, live patching. Its own named risk is adoption, not engineering: the first user must come out ahead on day one, alone. That bar binds "one" too.

What rhizome does not cover is what our pains are made of: not code definitions but system facts - which part is in which image, which init reads which file, which run proved which part, which pin follows which release, who owns which fact. Rhizome's move applies to them unchanged (each of our 39 pains of the first five roots is a guess that could be a calculation), but its mechanism (hashing Rust definitions) does not reach them.

git-rhizoid is rhizome's working part for the world of files as it is: a typed graph of edges (slice, layer, tool, reference), each pin in one place with a named mover. The canon (creation-guidelines/software-engineering-canon) already states the principles "one" follows: derive, don't verify; parse, don't validate; make illegal states unrepresentable; the why needs a carrier that cannot drift. essence-oco gives the four questions; text-as-data-template is retired into tad init and idealkb; open-smartphone-commons only points to linux-phone-oco.

What we have toward the cure, and where each still meets the others by strings (read off main, 2026-12-02): tad/ikb type rows, keys and references inside a base - but --project, --about across bases, pull-request numbers, versions inside prose fields and free-text notes are strings, and there is no reference from one base to another. osfact types parts, composition, the init adapter, package formats and, since 0.31.0, which run proved a part - but until osfact-model-askable lands there is no compose --format json or verify --root, paths are compared as text, and the device manifest carries osfact's tables unread. git-rhizoid types the edges between repositories - but followers are named again in idealkb's consumers file. The tools table (docs) says what each tool models and how to ask it - one row so far, its models and ask fields prose, already carrying a stale version. rust-ide-one makes Rust's own typed graph (rust-analyzer) the way agents and the author work on code - decided, not built. The patrol's drift round and ideal-agent shell-logic count where logic still lives in shell - rough by its own word. So: the typed pieces exist, each inside its own tool; nothing yet lets one piece refer to another by anything but a name.

Sources
: rhizome-manifesto, software-engineering-canon

About
: one


<a id="world-operating-systems"></a>
### world-operating-systems

Date
: 2026-12-02

Brief
: No OS is one typed queryable whole on an ARM64 phone; 29 systems hold pieces (static description, typed IPC, capability routing, facts as tables); none runs on Qualcomm

Question
: Which operating systems treat the whole machine as one typed, related structure, on what hardware, and what could we adopt, contribute to or learn from?

Found
: 29 candidates (tad q candidates), every claim read from a primary source on 2026-12-02; the whole reading is world-operating-systems.md in the material folder. Nothing found is one typed, queryable structure for the whole machine on a real ARM64 phone. Five mechanisms recur. (1) The whole declared and known before it runs: Hubris app.toml ("the set of tasks the application has, period"), seL4 Microkit's system description, MirageOS config.ml, Guix's operating-system, Genode's init configuration. (2) Typed IPC from an interface language: Fuchsia FIDL, Midori's async interfaces, Singularity's contract channels, Limbo's chan of T, varlink. (3) Capability routing along a tree, recorded as data: Genode sessions, Fuchsia use/offer/expose, Redox moving that way in 2026. (4) The language as the isolation boundary with a real dependency graph: Theseus (per-section dependencies from ELF relocations - the other AI's claim is true), RedLeaf, Tock, Singularity, Mezzano. (5) System state as facts to ask: Barrelfish's System Knowledge Base (hardware facts in constraint Prolog; project inactive since 2020), DBOS ("everything is a table" - the research ended, the company now ships a workflow library), osquery (the running OS as SQL tables, with Linux aarch64 builds), Urbit (state as a pure function of an event log). Plan 9, 9front and Redox unify naming, but what is behind a name is untyped bytes by their own papers.

Phones: only Genode/Sculpt has a verified story - PinePhone (Allwinner), with calls, mobile data, browser and camera in 2023 and a Sculpt 25.10 PinePhone release in 2025 - reached by reusing Linux drivers (DDE-Linux). No page read shows any of these systems on a Qualcomm SoC; seL4, Microkit and Fuchsia list boards, none Qualcomm; Hubris and Tock are microcontroller systems. The cost that kept every component and language OS off phones is its own kernel and drivers - the very work our lanes do on mainline.

The other AI's claims: Midori did serve Bing speech recognition traffic (Duffy, first-hand); FreeBSD aarch64 is Tier 1 and pkg keeps /var/db/pkg/local.sqlite; a volunteer PinePhone Pro port is in FreeBSD's own status reports; "Tock is used in OpenTitan" is only verified as a Tock board port. Not read today, so not known: Oberon/A2 beyond an index page, Genera, IBM i from IBM's own documentation, 9front's state.

Stance: learn from all, adopt none as a base. What transfers without a new kernel: the whole declared before it runs (Hubris, Microkit), provided-and-required routing as data (Genode, Fuchsia), facts as tables (Barrelfish SKB, osquery), and Theseus's graph read from our own Rust binaries.

About
: one

Material
: research/one/2026-12-02/


<a id="world-on-linux"></a>
### world-on-linux

Date
: 2026-12-02

Brief
: On Linux every system is typed inside and strings at its edge; the join between tools is missing everywhere. Nearest to us: NixOS modular services, varlink, Talos, Nura's deviceinfo schema

Question
: What on or around Linux treats a system as typed, related data, what works on our phones, and what is nearest to osfact, tad and rhizoid?

Found
: 35 candidates, read from primary sources on 2026-12-02; the whole reading is world-on-linux.md. Four mechanisms recur: a typed declaration evaluated into a graph and rendered to files (NixOS modules, Guix service extensions, Talos resources and controllers, osbuild manifests); a schema over data that already exists (dt-schema over devicetree, YAML netlink specs, BTF, Android VINTF, apk v3's ADB, Nura's deviceinfo_schema.toml); a typed interface with introspection on the running system (systemd varlink - 52 io.systemd.* interface definitions, string fields turned into enums in 261, networkctl preferring it over D-Bus; Talos talosctl get -o json; osquery tables); and a content-addressed store beneath (Nix, Guix, ostree/composefs, AerynOS's moss).

Each is typed inside its own boundary and falls back to strings at the edge: Nix's builders and its activation script are bash; BitBake tasks are shell and Python; deviceinfo is a file shell scripts source; systemd Exec lines are strings. Nothing read lets one tool refer to another tool's facts by identity. That join is the piece nobody has.

Phones: Mobile NixOS lists 12 devices, Qualcomm among them only sdm845, sc7180 and a broken msm8953 - neither of ours. postmarketOS was renamed Nura on 2026-09-27 (verified: postmarketos.org redirects to nura.eco); it carries a generic device-qcom-sm7150; no msm8998 package was found at the paths probed. The kernel's own typed data - dt-schema, YNL, BTF - applies to Qualcomm as to any mainline target.

Nearest to our tools. osfact's init adapter is the same move as NixOS "modular services" (a portable service - process.argv - plus a module per service manager; in development since 25.11), with finix, NixNG and sixos rendering one module tree for other inits; Guix's extension graph is the cleanest model of one part contributing to several others. No service description neutral across inits is shared by distributions: Alpine and Nura hand-write two files per service; Debian's utrans translates systemd units to OpenRC one way, lossily. tad is nearest to osquery (facts as SQL tables from declared table specs) and to recutils. Talos is the nearest working OS with no shell: state is typed resources, each kind written by one controller. git-rhizoid has no close relative.

Stance: adopt as fact sources what is already on our images and kernel (varlink and systemd-analyze verify on systemd images, udevadm's JSON export, apk v3's typed dump, dt-schema, cargo metadata); contribute, if the author says so, to Nura's deviceinfo schema; learn from NixOS modular services, Guix extensions, Talos, s6-rc's compiled service database, VINTF's provided-and-required pairing. Leave Nix or Guix as a base: neither covers our SoCs, and either would replace Alpine and Debian under osfact.

About
: one

Material
: research/one/2026-12-02/


<a id="world-code-and-data"></a>
### world-code-and-data

Date
: 2026-12-02

Brief
: Unison proves code as a typed content-addressed database by owning the language; from Rust: DuckDB recursion, Trustfall, ra_ap_hir, salsa. The dead substrates all asked everyone to move first

Question
: How do others keep code, facts and shared state as one typed, related, queryable, evolvable whole, what works from Rust, and why did the dead attempts die?

Found
: 45 candidates, read from primary sources on 2026-12-02; the whole reading is world-code-and-data.md. Seven mechanisms recur: identity by content (Unison, git, IPLD, Dolt's Prolly trees); immutable facts with time (Datomic, XTDB, jj's operation log, Automerge); schema as data, checked (Datomic, TypeDB, recutils, Glean - tad's own move); derived relations by rule (Datalog; DuckDB's WITH RECURSIVE ... USING KEY); views kept true (salsa, differential dataflow, DBSP/Feldera); adapters instead of import (Trustfall, Steampipe); translation on read (Cambria's lenses, Unison's update).

Unison is the only system read that carries the whole idea for code: every definition named by a SHA3 hash of its syntax tree with its dependencies' hashes, names as metadata, the codebase a SQLite database, a change opening every affected dependent. 1.0 in November 2025, 2.0 in November 2026. It does this by owning the language and the runtime and giving up the text-tool world, by its own word - a design to learn from, not a library to embed. No tool was found that computes such a structural fingerprint for Rust definitions: rhizome's core is still unbuilt in the world (absence not proven).

What works from Rust today: DuckDB's recursion (already under tad) answers "everything that depends on X"; ascent, crepe and datafrog run fixed Datalog rules in process; Trustfall puts one schema over sources left where they are, each behind a four-method adapter, and cargo-semver-checks runs on it over rustdoc; ra_ap_hir and rust-analyzer's SCIP export give Rust code as typed facts (0.0.x versions); salsa is the model of programs as functions over one database, inside one process; wasmtime and WIT type calls between components, not stored facts. Cozo, the one embeddable Rust Datalog store, has been quiet since 2023; DDlog, Kuzu, stack-graphs and Adapton are archived.

Why the dead died, from their own words: WinFS - the relational engine had to behave and perform like the filesystem, and the user parts were not ready; NEPOMUK - one general RDF store as both index and data raised the cost of contributing and duplicated what specific stores did better; OpenDoc - cut in a restructuring; Eve - found no home; Dark Inc - ran out of money; Subtext - "trying to invent too many things at the same time". In common: each asked every program onto a new general substrate before any single user was better off, and each hung on a patron.

Not found anywhere: one identity joining code facts, system facts and knowledge rows across stores; schema evolution for checked rows kept as text in git; incremental views that outlive a process without a server.

About
: one

Material
: research/one/2026-12-02/


<a id="how-the-pieces-fit"></a>
### how-the-pieces-fit

Date
: 2026-12-02

Brief
: The world holds every mechanism of one, each inside one system's boundary; the piece nobody has is the typed join between owners - which is also what our own pains are made of

Question
: How do the scattered pieces - ours and the world's - fit into one picture; which exist and work; what is genuinely missing?

Found
: Three readings (106 systems, 202 sources, all read 2026-12-02: research world-operating-systems, world-on-linux, world-code-and-data) and our own retrospective (47 pains) meet in one picture.

The same nine mechanisms recur across operating systems, Linux tooling and code-and-data systems that never coordinated (notions of kind mechanism): identity by content; a schema laid over what already exists; a typed interface that can be introspected; system state as facts you can ask; adapters, not import; views kept true; translation on read; one code path for text and data; provided and required, paired and checked. Each of the author's sentences has a working instance somewhere. "One machine, one program": Hubris, Microkit and Guix declare the whole before it runs; Talos runs a Linux with no shell where state is typed resources. "Cohesive typed data with real relations": Unison for code, Datomic for facts, dt-schema, BTF and YNL inside the very kernel we build. "Programs are just different views": salsa in rust-analyzer, Glamorous Toolkit's view per object, DBSP's maintained views. "It can produce files but does not run on files": NixOS and Guix render unit files from a typed graph; libxo renders text and JSON from one call.

What works today on our ground - mainline Linux on Qualcomm, in Rust - is the half that needs no new kernel: the kernel's own typed data, varlink on systemd images, apk v3's typed database, cargo metadata, DuckDB's recursion under tad, rust-analyzer's graph. What does not exist on our ground: any component or language OS (none on Qualcomm; only Genode reached telephony on any phone, by reusing Linux drivers), and Nix or Guix for our SoCs.

What is missing everywhere is one thing, found independently by all three readings: every system is typed inside its own boundary and meets the next by strings. Nix's builders are bash; systemd's Exec lines are strings; Unison gave up the text-tool world to stay typed; nothing lets one tool refer to another's facts by identity. And that is exactly where our own pains sit: the strongest of the 47 are all at a join between two of our tools, each of which is typed inside. The world's gap and ours are the same gap. So "one" is not chiefly a new kernel, store or language - those exist in pieces and in plenty. It is the join: owners of facts that answer in a declared shape and refer to each other by identity, with programs as questions over their union.

The dead substrates say how not to get there. WinFS, NEPOMUK, OpenDoc, Eve and Subtext each asked every program onto one general substrate before any single user was better off; NEPOMUK's one store for everything duplicated what specific stores did better. Rhizome named the same bar: the first user ahead on day one. This agrees with the refinement our own evidence forced (one owner per fact, not one store) and with what the living systems do (adapters over sources left where they are: Trustfall, osquery, Talos's one controller per resource type).

Genuinely unbuilt in the world, as far as a day's reading shows: a structural fingerprint for Rust definitions (rhizome's core); one identity across code facts, system facts and knowledge rows; schema evolution for checked rows kept as text in git; a service description neutral across inits that distributions share; a typed fact base of one phone's hardware. We hold a beginning of each: rhizome and rust-ide-one, tad and ikb, idealkb's follow-by-pin, osfact's init adapter, the device bases.

Two limits of this picture. 8 of our 47 pains are another nature - limits and lifetimes nobody owns, the nearer instruction winning - and no typed whole cures them (question limits-and-lifetimes-second-nature). And a typed model alone was not enough even for us: osfact's was public and agents still grepped; the join must be nearer to hand than grep.

Sources
: rhizome-manifesto, unison-big-idea, hubris-reference, talos-resources, nixos-modular-services, guix-manual-src, systemd-news, trustfall-adapter-docs, cambria-essay, libxo-intro, barrelfish-asplos11, winfs-update-to-update, nepomuk-4-13-list, subtext-retrospective

About
: one

Material
: research/one/2026-12-02/


<a id="one-how-it-stands"></a>
### one-how-it-stands

Date
: 2026-12-02

Brief
: Where the probing toward one stands: direction decided (the join among owners), five steps with their lanes, a measure with its baseline, eight open questions

Question
: How does the probing toward one stand, what are the dead ends, and what must not be done again?

Found
: 2026-12-02, first probe. Stands: the direction is decision 2026-12-02-one-is-the-join-among-owners; its evidence is five research rows (retrospective-pains-2026-11-10-to-12-02, our-own-thinking-toward-one, world-operating-systems, world-on-linux, world-code-and-data) drawn together in how-the-pieces-fit; 47 pains under 7 roots, 28 notions, 106 candidates, 202 sources, the author's words as 2 turns. Next: the five backlog steps wait on the Top Coordinator passing each to its lane; the measure's second row comes from the patrol's drift round. Dead ends, with their reasons in the decision's rejected: a kernel of our own, Nix or Guix as base, Hypha first, one general store. Never again: a claim about a system taken from memory or another AI's summary - every candidate field was read from a source on a named day, and what was not read is left empty; the readers' reports are whole in research/one/2026-12-02/. Not read from a primary source and so not known: Oberon/A2, Genera, IBM i, 9front (question oberon-ibm-i-genera-unread). The candidates' rows were entered from three readers' reports by one-off glue, not typed one by one: a field that reads wrong is corrected from its source, with ikb candidate.

About
: one


<a id="natures-of-things-and-their-questions"></a>
### natures-of-things-and-their-questions

Date
: 2026-12-02

Brief
: A machine holds seven natures of thing; each must answer the same eleven questions; the answers are other things. Linux today: 16 of 77 answers can be asked; origin, purpose and reach nobody holds

Question
: Beyond the natures of our hurdles: what are the basic natures of the things a system holds - information, processes, inputs - what does every one of them need, and how do they come together?

Found
: The author's notion (turn 2026-12-02-the-natures-of-things-and-what-all-need): every thing needs to say where it is, to have a source of truth, a transparent way to ask it and an intelligible answer; a process its id, its executable, what it touches, who brought it up and why; a file what produced it, why and how; an input where to get it and what it means. Worked through against everything read in this research, that notion is two lists and one rule.

Seven natures of thing (notions of kind nature). A thing at rest (a file, a package, an image, a setting's value). A thing that runs (a process, a service, a job, a build). A thing that arrives (a key press, a packet, a sensor reading, a message - and what leaves the same way). Someone who acts (a person, an account, a service's identity, an agent). A place (a device, a disk, a folder, an address). A wish written down (a configuration, a declaration, a rule, a decision). Something observed (a test result, a measurement, a log entry). The first, second and fourth are exactly the three kinds of the W3C provenance model - entity, activity, agent; the last is what telemetry standards describe; place, arrival and intent are what operating systems add. Nothing we met in 47 pains or 106 systems fell outside the seven.

Eleven questions every one of them must be able to answer (notions of kind question). Which one are you (identity). What are you (kind, shape, units). Where are you (place). Who answers for you (the source of truth). How do I ask you (a plain way to ask, an answer that can be understood). Where did you come from (what produced it, from what, who started that). Why are you here (the wish it serves). What do you touch and what touches you (reach). Are you still true and who ends you (state and lifetime). Who may use or change you (authority). How do we know (evidence, or that nobody has looked). The author's four - where, source of truth, way to ask, intelligible answer - are the third, fourth and fifth; his examples supplied the sixth, seventh and eighth. Zachman's old grid asks six of them (what, how, where, who, when, why); provenance standards answer the sixth; the DMTF's Common Information Model tried the eighth for every managed element.

The rule that joins them: the answer to a question is another thing. Asked where it came from, a file names a thing that ran; asked why, a running service names a wish written down; asked who answers for it, anything names an actor; asked how we know, it names something observed; asked where, a place. So the seven natures are the kinds of node and the eleven questions the kinds of link, and "the machine as one typed system of related data" is nothing more exotic than this: every thing can be asked the same questions, and its answers lead to other things that can be asked in turn. A program is a walk along those links.

How Linux answers today (table answers: 7 natures by 11 questions, 77 cells, each with who answers and in what form; the cells marked run were tried on the lab machine on 2026-12-02, the rest are the tools' documented use). 16 can be asked for and come back typed; 9 exist only as text laid out for people; 35 are scattered - in pieces, each asked a different way; 17 are held by nobody. What is well answered is place (disks, mounts, addresses, devices: lsblk, findmnt, ip, udev all speak JSON) and who wrote a log entry (the journal's trusted fields). What nobody holds is origin, purpose and reach: nothing records which program wrote a file, why a setting is set, which program reads which file, or what version a test result was observed on. A file made at run time - /etc/hostname - answered with an owner, a time and a size, and no more.

This re-reads the retrospective. Each of the seven roots of our pains is one question left unanswered (notions.lacks): copies - who answers for you; a model that cannot be asked - how do I ask you; a place assumed - where are you; state as text - are you still true; written once per variant - where did you come from (the two files had no common origin); limits nobody owns - who ends you; the nearer instruction wins - why are you here (the rule was not carried with the thing). The two roots first set aside as a second nature that types do not cure are questions of this same list - lifetime and purpose. They are not cured by typing alone, but they belong to the one picture: a thing with no answer to "who ends you" is a leak waiting, and one with no answer to "why" will be copied without understanding. That corrects the earlier finding's "second nature" from outside the picture to inside it.

Limits of this finding. The seven and the eleven are a reading, checked against what we collected, not a proof that no eighth nature exists; time and change are treated as part of origin and lifetime rather than as a nature of their own, which may prove wrong. The grid describes one ordinary systemd-based Linux (the lab machine, CachyOS, systemd 262); an OpenRC or Android system answers fewer cells. Cells marked standard were not run.

Sources
: w3c-prov-dm, w3c-prov-overview, wikipedia-zachman, wikipedia-dmtf-cim, opentelemetry-resources

About
: one


<a id="a-wider-view-things-relations-processes"></a>
### a-wider-view-things-relations-processes

Date
: 2026-12-02

Brief
: Hegel, Heidegger, the Buddhist texts and the wolves confirm our rule from outside computing and add three things: a level to every thing, how each relation is known, and that undoing is not reversing

Question
: What do philosophies of things as inseparable from relations and processes - Hegel's Logic, Heidegger, the Buddha, Zen - and the wolves-and-rivers finding give our picture, and how is that best approached?

Found
: The author asked (turn 2026-12-02-philosophy-and-the-wolves) for inspiration from philosophy that takes things as inseparable from their relations and processes - Hegel's Science of Logic with its actual notions, Heidegger, the Buddha and Zen - and from the finding that wolves shaped rivers; and for the best way to approach it. The approach taken: read each from its own text (Hegel's two Logics on marxists.org, the suttas in translation; Heidegger only through encyclopedia entries, his books being in copyright), keep each notion as a row with how it stands to its neighbours (table teachings, 33 rows, tad q teachings), and ask of each one thing only: what does it sharpen, correct or warn of in our picture. Decoration was left out. Ten insights came of it (notions of kind insight); three change the picture, the rest confirm or caution.

What confirms. That a thing is where its relations meet is said, independently, by Hegel (something and other share a limit through which each is what it is; the thing dissolves into its properties), by the Buddhist formula of dependent origination and Nagarjuna's emptiness (what arises dependently has no being of its own - which is exactly why it can change and relate), by Huayan's rafter that is a rafter only in the building, by Heidegger's hammer defined by what it is for, and as a theorem by the Yoneda lemma. That is our rule - the answer to a question is another thing - reached from five directions, none of them about computers. That what holds a thing up shows only in what it does (Hegel: essence is not behind appearance; a person is the series of their acts) says where the answers to where from, why and what do you touch must be looked for: in observed behaviour. That we see the web only where it tears (Heidegger's breakdown) says the retrospective of pains was the right first instrument, and that a cure which must be stopped for and consulted is itself a broken tool. That things are slow processes (becoming; finitude; impermanence) says lifetime belongs to every thing as much as its name.

What changes the picture. First, a third side: the kind, the variant and this one (Hegel's universal, particular and individual, each understood only through the other two, the kind not a common feature but what produces its instances). Our grid has kinds of thing and questions; every cell also has a level. Two of our seven troubles are level mistakes - the service written once per variant is variants without their kind; the version copied into a test is a fact about this one stated as if about the kind. Second, every relation is a claim that carries how it is known. The wolves teach this best, because the famous story is disputed: that removing wolves let elk strip the streamsides and that the channels changed is measured (Gallatin: willow cover 85 percent above the elk range, 26 and 5 within; the channel-filling flood every 3.1 years against 32.4 and 10.6); that restoring wolves restored the rivers is contested (a twenty-year experiment found a weak, patchy response; a 2025 claim of a very strong one was answered as circular - a volume computed from height, then regressed on height). So a link in our picture should say declared, observed or tested, and under what conditions. Third, causes loop and undoing is not reversing (Hegel's causality passing into reciprocity, which he says explains nothing until both sides are grasped as moments of a third; the valley that did not return when the wolves did, because beavers were gone, streams had cut down and the water table had fallen). Our picture of origin cannot be a family tree, and removing or rolling back is an event of its own.

What cautions. Enough of a little becomes something else (Hegel's measure and nodal line; the stream that tipped): 'are you still true' needs the creeping amounts and their tipping points, not a yes or no. The gap between wish and what is does the work (limitation and ought; end, means, realised end): three of our seven kinds are this sequence, and a wish never compared with what is observed stays a wish for ever. And the model is a raft: the simile of the raft and of the snake grasped wrongly, the finger that is not what it points at, Nagarjuna's emptiness that is itself not to be held, Heidegger's warning that a way of revealing which shows everything as stock on call presents itself as the only way. Our seven kinds and eleven questions are a convention for getting across. They must stay easy to change, say not-known where nothing is known, never be read back as the system, and never turn people into inventory. Indra's net - every jewel reflecting all the others, no jewel in the middle - is the shape our direction already chose: owners, each reflecting the rest from its place, and no central store.

Beyond computing. The seven kinds and eleven questions were found in machines, but nothing in them is about machines. A valley has things at rest, things that run, things that arrive, actors, places; ecology's questions about it are ours - where from, what does it touch, is it still so, how do we know. That is an analogy that held in every tradition read, not a proven general law; general systems theory claims such laws and was read only through a secondary page.

Limits. Heidegger was read only through the Stanford and Internet encyclopedias. Hegel's shorter Logic was read where the larger one was not reached (the thing's dissolution, reciprocity, teleology, the absolute idea), through a tool that summarises long pages. Nagarjuna's verses were read as cited in secondary sources; of Dogen one passage. Of the wolves, Hobbs's study and Ripple's 2025 paper were read only through a press release and through their critics. Bateson could not be opened. Each teaching row names what it rests on; what could not be read is listed in the material file. The application to our picture is mine and is offered to consider, not decided.

Sources
: hegel-sol-contents, hegel-el-being, hegel-el-essence, hegel-el-appearance, hegel-el-actuality, hegel-el-notion, hegel-el-object, sep-heidegger-2020, ud-1-3, mn-22, sep-nagarjuna, sep-huayan, sep-japanese-zen, beschta-ripple-2006, esa-hobbs-release, macnulty-2025, nlab-yoneda

About
: one

Material
: research/one/2026-12-02/


<a id="who-grasps-each-notion-best"></a>
### who-grasps-each-notion-best

Date
: 2026-12-02

Brief
: Fifteen notions searched across practice, science and traditions: the best grasp is nearly always a practice that had to work or a proved result; Hegel, Heidegger and the wolves are never first

Question
: Stated on their own, who in the world grasps each of our notions best - in practice, science, mathematics and other traditions - where may the notions be wrong, and are our lists of kinds and questions complete?

Found
: The author corrected the last round (turn 2026-12-02-notions-not-names-who-grasps-them-best): Hegel, Heidegger and the wolves were pointers to notions, not the assignment; the task is to state the notions on their own and look for who in the world grasps each best. So the notions were stated without their examples (15 notions of kind insight, five of them new from two texts he pasted), and two readers searched for them: one in working practice and standards - aviation, metrology, navigation, archives, libraries, museums, trade, law, accounting, industry, medicine - one in the sciences, mathematics, linguistics and the world's other traditions, asked also for the strongest counter-positions. 170 ways of grasping a notion are now rows (teachings, tad q teachings), each with how it holds the notion - practised, standardised, tested, stated - and since when; 73 are ranked, with the reason (tad q best).

Who grasps each best, by our judgment (rank 1). A thing is where its relations meet: the Yoneda lemma, a proved theorem; then Saussure, then seven centuries of double-entry bookkeeping. What holds a thing up does not show: Darwin; then Star on infrastructure. We see the web only where it tears: Star, from field study of infrastructure; Heidegger second. Things are slow processes: aircraft parts with a counted life someone must end. Every thing answers for itself: the trade standard in which every event answers what, when, where, why and in what condition; the rhetoricians' circumstances, in use for two thousand years. The answers exist at birth and are lost at each handover: drug batch records, made as the batch is made; aircraft part records that must travel with the part; hallmarks struck into the metal. The kind, the variant, this one: the libraries' work, expression, edition and copy. A hidden relation is a claim until tested: metrological traceability, an unbroken documented chain; Pearl's three grades; whole languages whose grammar will not let a sentence pass without saying how it is known. Undoing is not reversing: hysteresis, measured in magnets and cells. There is no up: the celestial reference frame, which is a published list of objects; Einstein; Caroline Islands navigators who hold the canoe still in thought. What is known has an age and a width: the metrologists' rule that a result without its uncertainty is not a result; the Kalman filter. The name is not the thing: the library model in which the naming is itself a record with an assigner; type specimens. Enough of a little: lakes that tip and stay tipped. The gap between wish and what is: the body's own regulation; the factory line that stops and shows the fault. The model is a raft: Hayek, that no centre can hold the whole; Ostrom, tested; world time, which no clock shows.

What this says about the three first read. Hegel is never first: third on tipping, fourth on levels and on loops, fifth elsewhere. Heidegger is second on breakdown. The wolves are second on undoing and fourth on hidden ground. They were fair pointers; the best grasp is almost always a practice that has had to work, or a result that was proved or measured. That is itself a finding: these notions are not waiting to be discovered - aviation, medicine, trade, libraries and metrology have each built one or two of them into law and daily habit, at a known cost. What nobody has is all of them together for one system, which is the same thing the first search found for computing.

The pasted texts, checked. The deep-space account holds: Sun sensor, Canopus tracker and gyros; range from round-trip light time; line-of-sight speed from Doppler; sideways position against quasars; observations fused weighted by their uncertainty; the solution worked on Earth. Not confirmed: Kalman filtering for Voyager's trajectory (the source describes weighted least squares), and Voyager-specific optical navigation. Its notions are among the strongest found: there is no position without a named reference, and knowledge has an age and a width. The other text's notion - the answers exist when a thing is made and are thrown away at each handover - turned out to be what the best-regulated trades are organised around.

Where the notions may be wrong. The readers were asked for counter-positions and found real ones (rows whose text opens with AGAINST). Against 'a thing is its relations': Aristotle's primary substance, which stays one while its relations change; the objection that relations need things to relate, accepted even by friends of the view; two things in the same relations that are still two (i and -i); Kripke's point that a name holds its thing through every change of description. Against 'there is no up': Newton's two spheres - rotation is not relative. Against combining weak observations: it fails when they are dependent, heavy-tailed or selected. Against the raft: 'every view is one side' undercuts itself, and a centre that can read everything is also what makes vaccination possible. The honest form of our rule is therefore weaker than last round's: things and relations are on a par, and a thing needs an anchor that is not a relation - which the practices supply the same way every time: its origin. A part's birth record, a specimen, a registered birth. Identity is where from, held fast; the rest is relations.

The completeness test. Our seven kinds and eleven questions were set against the entity lists of archives, libraries, museums, trade, provenance and sensor standards, and against Aristotle's categories and causes, the rhetoricians' circumstances, the Indian lists and the roles of grammar. Kinds several of them have and we lack: a time-span or date as a thing of its own (four standards); the name as a thing of its own (two standards); the carrier or copy as distinct from the content; a past happening as distinct from a thing that runs; quantity with its unit; a group or role; and, in the old lists, absence. Questions they ask and we do not: when (and in two senses - when it was so, and when that was learned); how much, in what unit; out of what; what is it called; in what condition; who holds it now as distinct from who made it; where it goes next; what it is a copy of. Our why is one question where Aristotle has four. What ours has that almost none of theirs do: is it still valid and who ends it, who may change it, how to ask - and, outside the sensor standard and the evidential languages, how do we know. So the lists of part 2 are not complete, and the question an-eighth-nature-or-a-twelfth-question is answered: yes to both, with candidates named. They are not yet changed; that is for the author.

Limits. Much was read through encyclopedia pages, marked secondary in each source's title; several official pages refused (the aviation release form, the 1966 keystone paper, Star's own paper). Ranking is this session's judgment on three tests - how exactly the notion is held, how long it has had to work, whether it was proved or measured - and another reader could order the top three differently. Uptake of the industrial self-description standard was not measured. Fields not read at all are listed in the two material files.

Sources
: nlab-yoneda, vim-2-41, jcgm-100-gum, ifla-lrm-2017, ica-ric-cm-1-0, gs1-epcis-2-0, cfr-14-43-10, cfr-21-211-188, icrf3-charlot-2020, pearl-r481, wals-78-evidentiality, hayek-1945-econlib, descanso-monograph-1, aristotle-categories-mit, sep-structural-realism

About
: one

Material
: research/one/2026-12-02/


<a id="stages-and-machines"></a>
### stages-and-machines

Date
: 2026-12-03

Brief
: Baked is a chain of bindings; most machine boundaries are conventions kept by mechanisms, a few are in matter

Question
: What are the natures of machines and of the stages a thing passes through, and which boundaries are physical?

Found
: Asked by the author on 2026-12-03: what are the natures of actual machines, and of the change a program undergoes when it is built ('baked'); which boundaries between layers are physical. Read on 2026-12-03 by one reader from 66 sources (material: research/one/2026-12-03/stages-and-machines-reader.md), then drawn together here.

1. Baked is a chain, not a line. Each stage binds what the one before left open (Cardelli: compile time and run time are phases a language design enforces; partial evaluation: the built program is the 'residual' once part of the input is fixed; Futamura: a compiled program is an interpreter specialised to its source). Table stages holds sixteen stages in two tracks with what each settles, drops, adds and carries; rows marked 'known' are general craft knowledge, not read that day.

2. The source is already baked. Naur: the theory of a program 'could not conceivably be expressed' and lives in its people; Parnas: the rationale is reconstructed, not recorded. Law meets the same gap between enacted text and intent.

3. Baking also adds. Thompson's compiler carries behaviour 'with no trace in source anywhere'; a dopant change exists only in silicon; a build keeps paths to what it was built against. Biology states the general form: between origin and result lies a development, and the map is many-to-many.

4. The earlier stage can ride along, as a second artifact that drifts: debug information (24 confirmed toolchain bugs in one study), type tables in the kernel, source maps, statements of origin ('completeness is best effort').

5. Unbaking is possible where prepared: Self turns optimised code back on demand at prepared points; Erlang keeps two versions; kernel live patching moves tasks one by one and can hang; CO-RE records intent and re-binds on the target.

6. A thing answers for itself, or is described from outside. USB and PCI devices carry their identity; I2C and SPI parts carry nothing, hence Devicetree and ACPI. Descriptions written by a party who does not test them fail (the DMI table 'more often than not' wrong); once read they become contract (Devicetree ABI; Linux claiming to be Windows to ACPI).

7. Layers are weak coupling, not walls (Simon: nearly decomposable). Convention kept by mechanism: written/baked, hardware/software (Moor: pragmatic, not ontological), code/data in main memory, isolation between programs (Rowhammer, Spectre), 'the machine' the OS sees (an ensemble of firmware and co-processors).

8. Physical: what is fixed in matter (mask, dopant, blown fuse); per-unit variation and silent faults; ageing; metastability between clocks; the heat cost of erasing (Landauer; measured on one bit; contested as a general proof); the probe disturbing what it measures. Table boundaries holds thirteen lines with what each is made of.

For one: the working carriers put the answer in the thing or derive it from the one origin; the failing ones are written beside it and untested. Ten notions were added (kind insight) and 56 findings feed them. Not covered: see plain row open.

Sources
: naur-theory-building, cardelli-phase, wikipedia-partial-evaluation, thompson-trust, simon-architecture-complexity, fiedler-dumpster-fire, landauer-1961, dt-spec, dmidecode-man, hochschild-cores

Material
: research/one/2026-12-03/


<a id="findings-ranked-by-pains-prevented"></a>
### findings-ranked-by-pains-prevented

Date
: 2026-12-03

Brief
: Ten practical findings ranked by pains prevented: one owner per fact 17, askable models 9, answers from the thing 8, state as records 6

Question
: Which findings of this research change how someone designs or builds tomorrow, by how often they would have prevented our recorded pains?

Found
: For whoever carries this research into the texts agents learn from: the ten practical findings, ranked by how many of our 47 recorded pains each would have prevented (pains: tad q pains; the roots are notions of kind root). Counted on 2026-12-03 from the pains table; a pain may count for more than one finding.

F1 (17) One owner per fact; everyone else asks the owner or refers by identity; no copies. Pains: all 16 under root fact-kept-as-copies, and briefs-restate-and-carry-specifics. Property: one-owner-per-fact, reference-by-identity.
F2 (9) A model must be askable in a declared shape; a join goes through the owner's answer, never around it. Pains: the 9 under model-not-askable. Property: asking-nearer-than-deriving. Backlog: osfact-answers-in-a-declared-shape, tad-joins-another-owners-answer.
F7 (8) An answer comes from the thing or from its one origin; never type a value a thing can be asked; each fact names the stage that knows it. Pains: checks-expect-typed-values, recording-fails-on-typed-values, run-took-a-stale-build-file, health-run-on-the-wrong-system, versions-copied-into-tests, apk-version-bumped-by-hand, proven-parts-typed-per-pack-script, device-data-says-nothing-of-the-display. Decision: 2026-12-03-an-answer-comes-from-the-thing-or-its-one-origin; tables stages and boundaries.
F3 (6) State is a record or read off the work; free text is a rendering. Pains: the 6 under state-as-text. Property: text-is-a-rendering.
F5 (6) Every limit and lifetime has an owner. Pains: the 5 under limits-nobody-owns, and retired-route-followed.
F4 (5) Where a thing lives is declared and asked, never assumed. Pains: the 5 under place-assumed.
F8 (5) What is known has an age and a source; nothing reported from memory. Pains: report-written-from-memory, stale-shared-clones-read-as-main, retired-route-followed, tools-row-carries-a-version, release-timing-and-renames-ripple. Notion: what-is-known-has-an-age-and-a-width.
F10 (4) Every new thing answers the same eleven questions. Pains: no-record-of-what-tools-model, device-cannot-name-the-proving-run, manifest-has-no-key-for-the-fact, device-data-says-nothing-of-the-display. Decision: 2026-12-02-every-thing-answers-the-same-questions; table answers.
F6 (3) Written once, variants as data. Pains: the 3 under once-per-variant.
F9 (0) The reasons are in no artifact; record why with the work. No recorded pain of ours; already practices 1, 19 and 34.

Not done here: where each finding already stands in the canon, the playbook, the practices and skills was not read. Everyday examples for most of these exist as rows: tad q row on table examples (about the root or property).

About
: one


<a id="ways-from-one-research"></a>
### ways-from-one-research

Date
: 2026-12-03

Brief
: Six of ten findings carried as 18 exact proposed changes in the canon, playbook, practices, skills, cards and idealkb; awaiting the author

Question
: Which findings of one-research change how someone designs or builds tomorrow, and what exact change does each ask of the places agents and people learn from?

Found
: Six of the ten practical findings are proposed for the ways, ranked by pains prevented: F1 one owner per fact (17), F2 ask the owner in a declared shape (9), F7 an answer comes from the thing or its one origin, the stage named (8), F3 state is a record and text a rendering (6), F5 every limit and lifetime has an owner (6), F8 what is known has an age and a source (5). Eighteen exact changes, one per place, in four repositories (canon: two principles amended, three new; playbook: three concepts amended, one new; ideal-agent: five practices (three amended, two new), two skills, one card; idealkb: one sentence of the generic block). Nothing is changed in any of them: each is a row of proposals and proposal_changes, with the text now (verbatim from the place's main on the day read) and the text proposed, and WAYS.md renders them for the author's approval. Not proposed: F4 (5, where a thing lives is declared - handed to the design as a requirement), F10 (4, the eleven questions - the design's checklist), F6 (3, once per variant - osfact's own design), F9 (0 pains; already practices 1, 19, 34). Already in the ways before this: DRY and derive-dont-verify (canon), one-fact-one-place and check-the-property (playbook), practices 25, 28, 31, 46, and the 'Ask the model' section of look-around-first - so most proposals sharpen what is there, three add a new principle or practice. The whole canon, playbook, skills and cards were not re-read end to end: only the places the findings touch, found by asking each base's ids.

About
: one


<a id="lisp-landscape-2026-12-07"></a>
### lisp-landscape-2026-12-07

Date
: 2026-12-07

Brief
: Of ten Lisps, only Steel lives inside a Rust program; Carp and Metacarp reach Rust through C, the rest bring their own GC runtime

Question
: Which Lisps exist that could serve one, how does each run, how would a Rust program of ours hold it, and how alive is it (2026-12-07)?

Found
: Ten Lisps read on 2026-12-07 (landscape.md). By how a Rust program would hold them: inside the Rust process - Steel (alive: steel-core 0.8.3, last push 2026-11-21; its Helix plugin PR open, not merged) and small interpreters (tulisp, scheme-rs alive but little used; Ketos, rust_lisp, glisp dormant). Through C - Carp (no GC, inferred static types, ownership tracking; v0.6.0 2026-03-28 after four years without a release; its README: a research project, not for anything important yet), Metacarp (Carp's self-hosting compiler in Carp, ~42,000 lines, v0.0.3, one author, Veit Heller; it answers its model as data: --annotate types, --ownership plan as JSON), Pre-Scheme (state not known), Janet and Guile (each a GC runtime in C). Beside, as a runtime of its own - Clojure (JVM), Babashka, jank (alpha), Racket, SBCL with Coalton (static types, pre-1.0). The author's lead, Carp, is the closest to Rust's ground but the farthest from Rust's process: every typed value crossing into it goes through a C ABI and is rebuilt, which is the copy crius exists to remove. Only an embedded Lisp keeps one runtime and one owner of each value.

Sources
: carp-readme, carp-release-0-6-0, metacarp-readme, metacarp-announcement, steel-repo, helix-steel-pr, rust-lisp-crates, janet-repo, guile-releases, repology-guix-nix-gentoo, clojure-special-forms, babashka-jank, racket-coalton, prescheme-site

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="lisp-themes-answered"></a>
### lisp-themes-answered

Date
: 2026-12-07

Brief
: Of the author's six themes, five are answered by a model or store that can be asked; only a REPL over live values asks for a Lisp, and it is crius' question

Question
: For each theme the author raised - code as data, a REPL, a fact store, references, structural versioning, ids and hashing - does a Lisp answer it, or something else, measured against one's notions and practices?

Found
: themes.md. Code as data and asking code without grep: a Lisp makes the shape of code data, but what a name means, its type, who refers to it and what owns what only the compiler knows - even Metacarp answers those through its compiler as JSON. For Rust that model is rust-analyzer, asked through rust-ide-one; argenv already makes one Rust declaration its own contract. A store of facts instead of an ORM, and references between records: the Datomic model (datoms, Datalog, pull) is about the store, not the language; tad keeps our knowledge as typed tables with keys and named queries, and in Rust ascent and differential-dataflow are alive (Cozo dormant since 2024-12, Mentat archived). Versioning by structure: no maintained s-expression VCS exists; Unison stores code by the hash of its tree, difftastic diffs trees, our rows diff per fact. Ids: a content hash for immutable values (Nix: SHA-256 compressed to 160 bits; Unison: SHA3-512), a sequence or chosen key for an entity that stays itself while it changes. A REPL over live values is the one theme where a Lisp is strongest and Rust weakest; in one it belongs to crius' shell, and there an embedded Lisp (Steel) or a typed shell language in Rust (Nushell's model) are the two ways.

Sources
: metacarp-readme, steel-repo, datomic-free, xtdb-what-is, rust-datalog-crates, cozo-mentat-state, datascript-datahike, unison-big-idea, unison-release-2-0-2, difftastic-repo, nix-store-path-spec, argenv-readme, nushell-plugin-protocol

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="lisp-pasted-claims-checked"></a>
### lisp-pasted-claims-checked

Date
: 2026-12-07

Brief
: The pasted talk was right on Carp and Metacarp's existence and size, wrong on package counts (Guix 33.7k, Nixpkgs 151k), and named a co-author Metacarp does not show

Question
: Do the claims of the talk the author pasted, which this research leans on, hold against their sources?

Found
: checks.md, twelve claims. True: Carp compiles to C with no GC, inferred types, ownership tracking; Metacarp exists, self-hosts, ~42,000 lines, split into phase libraries; Gentoo ~19k packages with official binaries since 2023-12; Clojure has no guaranteed tail calls, recur loops; no mainstream Lisp-native version control. Partly: Metacarp is Veit Heller's (407 of ~430 commits), Erik Svedäng is not among its contributors; Nix compresses (not truncates, per its manual) SHA-256 to 160 bits in 32 Nix32 characters; ecosyste.ms now shows 19.06M packages and 204.2M versions, not 16.08M/191.8M. False, too low: Guix ~20k (Repology 33,659), Nixpkgs ~80k (151,193). The talk is a fair map of the ground; its numbers age, and it adds people.

Sources
: carp-readme, metacarp-readme, metacarp-announcement, repology-guix-nix-gentoo, nix-store-path-spec, ecosystems-packages, gentoo-binary-packages, clojure-special-forms

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="lisp-in-practice-2026-12-07"></a>
### lisp-in-practice-2026-12-07

Date
: 2026-12-07

Brief
: In practice no Lisp near Rust has a production user: Steel's main user is an unmerged Helix PR, Carp never shipped a program; Guix and NixOS break on drivers, speed, governance and /var

Question
: Past versions and stars: what does each candidate take in practice, who runs it, and where did it break for its users?

Found
: practice.md. Steel: its main user is Helix PR #8675, open since 2023-10-31 (338 comments) and waiting for a Helix release that has not come since 2025-07-18; beyond it gantz and a few small crates (32 reverse dependencies). No sandbox yet; Rust values cross by clone; the dylib path rests on abi_stable, quiet since 2023. Carp: no production user (Svedäng, 2022: no finished game); commits per year 36, 3, 3, 3, 98 (2022-2026); an ownership-checker hole open since 2020. Metacarp was written for phases as libraries and a fast persistent session, not because the old compiler failed. Guix: run by HPC clusters (UTHSC, Inria); its survey's leavers name maintenance time, missing drivers, slow guix pull, and a core not reliable enough for servers. NixOS: Replit, Mercury, MSF; flakes still experimental upstream, governance shaken three times in two years (core team disbanded 2026-08-07), forks (Lix, Determinate). Datomic at Nubank is the one large production Lisp-family fact store (2,300 databases in 2020; Jepsen 2024: safety holds, in-transaction operations act concurrently). Coalton: a small part of a quantum compiler. Every declared-OS model hands /var - databases, users' data - back to imperative steps.

Sources
: helix-steel-pr, helix-releases, helix-plugin-language-choice, steel-embedding-docs, serokell-carp-svedang, carp-commits-per-year, metacarp-announcement, guix-hpc-report-2025, guix-survey-2024, nixpkgs-core-team-disbanded, nix-flakes-experimental, voit-end-of-nixos, replit-tvix-store, jepsen-datomic, nubank-cognitect, coalton-quilc, hn-arc-to-sbcl

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="declared-value-and-live-values"></a>
### declared-value-and-live-values

Date
: 2026-12-07

Brief
: Guix and Nix declare what should be; crius would carry what is; one needs both and a reconciler between them, and none of the three needs a second language for logic

Question
: Weighed seriously: does the Guix/Nix model - the OS as one declared value, Guix in a Lisp - or crius overturn 'logic stays in Rust'?

Found
: Guix and NixOS make the whole OS one declared value, evaluated once and built into a store; crius would make the running machine's data live typed values passed between programs. They are two halves: what should be, and what is - and between them a reconciler that asks each owner what is, and acts only where it differs from what should be. Our osctrl units already do this by hand (a condition asked of the fact's owner, an action only when it says no). Guix and Nix put the declared half in one language and make their store the single owner of programs and configuration; the live half - /var, databases, running services - they leave to imperative steps (stateVersion, pg upgrades, herd restart: their own docs). One's direction is a join among owners over mainline Linux: the distro keeps owning packages, systemd the units, each program its data. The strongest case for a Lisp in one is therefore Guile as the language of a Guix-owned system - and it comes only with adopting Guix as the owner, which the join rejects (phone drivers through nonguix, Shepherd instead of systemd, slow pulls; and Nix as owner brings experimental flakes and unsettled governance). Rust-native attempts at the model (Snix, Tvix, Organist, system-manager) are unfinished or still configured in Nix. The declared half can be Rust values checked at compile time (argenv's way), data files read by Rust (lab.toml, conveyor.toml) or systemd drop-ins; the composition Guix does in Scheme is ordinary Rust. What Rust lacks is a live prompt to ask and try the declared value - crius' REPL again. What would overturn it: one choosing to own the whole system as one value, an OS of its own instead of a join; then Guix's model, and its Lisp, is the strongest prior art.

Sources
: guix-config, nixos-state-outside-store, bootc-filesystem, snix-about, system-manager-repo, osctrl-arch-first-start, argenv-readme, guix-survey-2024, nixpkgs-core-team-disbanded

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="nobody-made-cargo-an-os-package-manager"></a>
### nobody-made-cargo-an-os-package-manager

Date
: 2026-12-07

Brief
: Nobody made cargo an OS package manager: cargo tools check (system-deps), install on CI only (cargo-dist) or become a distro package (cargo-deb); no table maps a need to each distro's name

Question
: Has anyone made OS-wide package management through cargo, or let a script or program declare and satisfy the programs and system state it needs - and in how many ways?

Found
: world.md. No. Cargo's own script support is still nightly (cargo#12207, rust#148051 open) and declares crates only; a 2019 internals thread asking for system dependencies in Cargo.toml closed with no outcome. Around cargo: system-deps checks libraries through pkg-config and can build or download one, never calling apt, dnf or pacman; cargo-dist installs apt, Homebrew or Chocolatey packages, but on CI build machines; cargo-deb and cargo-generate-rpm turn the crate into a distro package whose dependencies the distro satisfies (cargo-deb also carries units, sysusers and tmpfiles). Programs that do install declared state - comtrya (Rust), metapac (Rust), Ansible - write each package name per distro by hand: Ansible's docs say it 'will not translate them'. Scripts are truly at home only where a store owns their programs: Nix and Guix shebangs, pkgx, pixi, Homebrew - each a second owner of programs beside the distro. The distro itself can resolve a need by capability (dnf5: binaries, files, pkgconfig(); apt-get satisfy; Gentoo virtuals; PackageKit WhatProvides; AppStream provides; pacman -Qo/-F), but no published table maps a command or library to each distro's package. Five ways, by who makes the need true: an own store, the distro's manager driven by name, a distro package built from the declaration, a container or image, or a check alone. Arch will not enable or set up anything at install ('does not add automation features').

Sources
: cargo-script-tracking, system-deps-docs, cargo-deb-readme, cargo-generate-rpm, cargo-dist-dependencies, rust-internals-external-deps, comtrya-repo, metapac-repo, pkgx-scripting, system-manager-repo, nix-shell-shebang, nix-env-shell-experimental, guix-shell-manual, pixi-homebrew-distrobox, sysusers-tmpfiles, arch-no-automation, ansible-package-no-translate, distro-provides, packagekit-appstream-provides

About
: a-script-that-declares-its-needs

Material
: research/scripts-and-os-state/2026-12-07/


<a id="our-setup-reinvents-the-reconciler"></a>
### our-setup-reinvents-the-reconciler

Date
: 2026-12-07

Brief
: Our setup reinvents desired state three times by hand - osctrl's units, conveyor init-repo, the lab's idempotent scripts; argenv stops at the program's edge; pacman named 8 of 9 needs

Question
: Where does the tension live in our own work, and what does our machine already answer?

Found
: ours.md and measures.md. osctrl's first start on main is eleven hand-run commands (Arch sets nothing up at install); this is where Guile slipped in. Its open PR #6 turns each step into a systemd oneshot that asks the fact's owner whether it is done (ConditionPathExists on PG_VERSION; ExecCondition asking osctrl-cli-db) and acts only if not, with osctrl.target as one switch - declared state, no script, no new language; the checks are still CLI exit codes. The conveyor's init-repo is a plan-check-apply engine written in Rust for one purpose; the lab machine's setup is idempotent scripts and lab.toml. Three reconcilers by hand. argenv declares what a program is given (arguments, environment), not what it needs (commands, libraries, users, files, services). Measured on the lab machine: cargo script refused on stable cargo 1.100.1; rust-script 0.36 accepted a declared system need and ignored it; pacman, the owner of installed files, named the package for 8 of 9 of osctrl's needs (pacman -Qo), the ninth unanswerable without the files database, which needs root to fetch.

Sources
: osctrl-arch-first-start, conveyor-init-repo, argenv-readme, arch-no-automation

About
: a-script-that-declares-its-needs

Material
: research/scripts-and-os-state/2026-12-07/


<a id="lisp-field-2026-12-07"></a>
### lisp-field-2026-12-07

Date
: 2026-12-07

Brief
: The whole field, 113 Lisps by how they hold memory: four groups are second runtimes; only ISLE (a DSL compiled into Rust) and Steel (a VM inside Rust) live in Rust's world

Question
: Every Lisp and Lisp-like system: which groups exist, what each takes, who runs it, and which could sit with Rust

Found
: 113 Lisps and Lisp-like systems read on 2026-12-07 (the census, research/lisp/2026-12-07/census.jsonl; 110 from the survey, 3 weighed together by hand), grouped by how each holds memory - the dimension that decides whether a Lisp can share Rust's values:

- **gc-native** (30; 23 production or stable): SBCL, Chez, Racket, Gambit, CHICKEN, Clasp, jank... Mature and fast, each a second runtime with its own collector.
- **host-runtime** (28; 21): Clojure, ClojureScript, Fennel, Hy, LFE, Basilisp... Their gift is a data model (Clojure's immutable values, EDN, Datomic's facts), taken without the runtime.
- **own-vm** (23; 17): Guile (and Guix), Emacs Lisp, Janet, Gauche, Chibi, Steel. Only Steel's VM lives inside a Rust process.
- **interpreter** (20; 12): s7, Zuo, Babashka, SCI, LispBM, PicoLisp; in Rust: scheme-rs (young), tulisp, rust_lisp (no crate since 2022), GameLisp (dormant).
- **no-gc** (12; 7): Carp (experimental), Metacarp (young, one author), Pre-Scheme (restoration, state not known), rlisp (a weekend project, s-expressions to Rust), Scopes, Cakelisp, Dale, Extempore's xtlang, GOAL/OpenGOAL and ISLE.

What the whole field shows, beyond the ten weighed before:
1. Of the no-gc Lisps only two have production users: OpenGOAL (a 2001 game's language, revived) and ISLE - a typed s-expression language compiled into Rust at build time for Cranelift's instruction selection. The one Lisp in production inside the Rust world is a build-time DSL, not a runtime.
2. Six Lisps run inside a Rust process; four are alive (Steel, scheme-rs, tulisp, rust_lisp), and only Steel has a user of note (Helix's plugin PR, open since 2023-10-31).
3. Two Lisp shells exist: schemesh (shell and Chez REPL fused, v1.0.3 2026-11-28) is alive, scsh dormant - the prior art for crius' REPL, read before it is built.
4. S-expressions as data with no Lisp: EDN (spec frozen 2014), canonical s-expressions (SPKI, libgcrypt), lexpr in Rust (last release 2023-03).
5. This year: Rhombus 1.0 (2026-06-21), Larceny 2.0.1 and Loko 0.13.1 (2026-11-29); Steel and jank still below 1.0.

Ruled by group: gc-native, host-runtime, own-vm and interpreter left (a second runtime owning our values, or a foreign dependency for one feature); no-gc learned. By purpose: embedded-in-host, configuration-and-os, data-and-facts, systems, proof-and-types learned; general, scripting, teaching-and-research left. Not read today: Scopes, Cakelisp and newLISP (sites did not answer), Stalin, Genera, AutoLISP, SKILL; licences left empty were not read.

Sources
: lisp-census-2026-12-07,awesome-lisp-languages,wikipedia-lisp-family-list,schemedoc-implementation-metadata,r7rs-benchmarks,cranelift-isle,schemesh-repo

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="needs-field-2026-12-07"></a>
### needs-field-2026-12-07

Date
: 2026-12-07

Brief
: The whole field, 136 tools by who makes a need true: only own stores make a script at home, as a second owner; capability names exist only in RPM; nobody made cargo the OS manager

Question
: Every tool that lets a script, program or machine declare what it needs: who satisfies the need, and does any keep one owner per fact

Found
: 136 tools that let a script, a program or a machine say what it needs, read on 2026-12-07 (the census, research/scripts-and-os-state/2026-12-07/census.jsonl; 133 from the survey, 3 weighed by hand), grouped by who makes the need true:

- **own-store** (44): Nix and Guix shebangs, pkgx, pixi and rattler, conda, Homebrew, mise, asdf, uv with PEP 723, JBang, Deno, Spack, NixOS, Guix System, Home Manager, Habitat.
- **distro-manager** (43): comtrya, metapac, decman, aconfmgr, rebos, system_env, rust-apt, alpm.rs, makepkg -s, dnf builddep, apt-get satisfy, Alpine's world file, Portage @world, dpkg selections, cloud-init, Kickstart, Ansible, Salt, Puppet/OpenVox, Chef/Cinc, CFEngine, mgmt, pyinfra, Propellor, Consfigurator.
- **container-or-image** (16): bootc, BlueBuild, mkosi, sysext, rpm-ostree, Image Builder, KIWI, Distrobox, Toolbx, Flatpak, Snap, AppImage, Apptainer.
- **distro-package** (14): cargo-deb, cargo-generate-rpm, cargo-aur, fpm, nFPM, equivs, RPM Requires, Debian Depends, PKGBUILD depends with ALPM hooks, systemd sysusers and tmpfiles shipped in a package.
- **checks-only** (14): system-deps, pkg-config, autoconf, CMake, Meson, which, command -v, scriptisto, Spack externals, Ignition.
- **reads-only** (5): osquery, pkgfile, nix-locate, AppStream what-provides, pacman -Qo.

What the whole field shows:
1. Only the own-store tools make a script truly at home (a shebang that names its programs and gets them) - each by being a second owner of programs beside the distro.
2. A need named by capability, not by package, exists widely only in the RPM family (pkgconfig(foo), /usr/bin/x, resolved by dnf5 and dnf builddep); elsewhere narrowly: Gentoo virtuals, AppStream provides, PackageKit WhatProvides. Every cross-distro tool writes names per manager by hand.
3. The machine's declared package list already exists inside distros: Alpine's /etc/apk/world (apk reconciles to it), Portage @world, dpkg selections.
4. In Rust, only rattler (conda), rust-apt and alpm.rs (bindings, no declaration format) and moonrepo's system_env (names per manager, by hand) satisfy anything; cargo script declares crates only and is nightly; rust-script accepts a system declaration and ignores it; system-deps only checks. Nobody has made cargo the OS's package manager.
5. Arch's own devblog (2026-08-09) prefers ALPM hooks that apply sysusers and tmpfiles over install scriptlets: the distro itself moving setup from scripts to declared drop-ins.
6. This year Butane was archived into Ignition, and pacdef archived in favour of metapac.

Ruled by group: distro-package, checks-only and reads-only adopted; own-store, distro-manager and container-or-image learned. Not read: dcli's and cfgd's scope, cdist's primary repository, release dates of the RPM, Debian policy and preseed manuals; whether any tool maps one command or library to every distro's package (Repology not tried).

Sources
: needs-census-2026-12-07,awesome-sysadmin,wikipedia-config-management-comparison,arch-devblog-scripts-and-hooks,system-env-crate

About
: a-script-that-declares-its-needs

Material
: research/scripts-and-os-state/2026-12-07/


<a id="a-lisp-for-one-how-it-stands"></a>
### a-lisp-for-one-how-it-stands

Date
: 2026-12-07

Brief
: A Lisp for one stands at 'not yet' on the whole field of 113 Lisps: logic in Rust; a Lisp inside crius' shell, Steel first, is the one door, opened only by the measure (rank 1)

Question
: How does the question of a Lisp for one stand, for whoever takes it next?

Found
: Hand-over, 2026-12-07 (second pass, after the author found the first shallow). Decided: 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius, replacing 2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one - one takes no Lisp now; logic stays in Rust; the decision rests on the whole field. Resting on: lisp-field-2026-12-07 (113 Lisps as candidate rows, by memory, lineage, typing, purpose, maturity; rulings per group in `tad q rulings --question a-lisp-for-one`), lisp-in-practice-2026-12-07 (who runs Steel, Carp, Guix, NixOS, Datomic, and where they broke), declared-value-and-live-values (Guix/Nix declare what should be, crius would carry what is), lisp-landscape-2026-12-07, lisp-themes-answered, lisp-pasted-claims-checked. Next, in order: lisp-measure-repl-in-crius-shell (waits for crius' first shell; read schemesh and scsh first; the Rust test is still to write there), lisp-look-again (by 2027-06). The script tension that grew out of this question is its own: a-script-that-declares-its-needs. Page for people: docs/lisp.md (`tad q lisp`). No failing test is written here: one-research holds no code, and crius' repository does not exist.

Sources
: lisp-census-2026-12-07,helix-steel-pr,carp-commits-per-year

About
: a-lisp-for-one

Material
: research/lisp/2026-12-07/


<a id="a-script-that-declares-its-needs-how-it-stands"></a>
### a-script-that-declares-its-needs-how-it-stands

Date
: 2026-12-07

Brief
: A script's needs stand decided: declared once in Rust, made true by each fact's owner; the first step, argenv declaring needs with its failing test, waits on argenv's owner

Question
: How does the question of a script that declares its needs stand, for whoever takes it next?

Found
: Hand-over, 2026-12-07. Decided: 2026-12-07-needs-declared-once-made-true-by-their-owners - a program declares its needs once, in Rust (argenv grown), each made true by its fact's owner (distro package depends via the conveyor; sysusers.d, tmpfiles.d, units that ask before they act) and checked by asking them; cargo stays crates-only; Nix only for one-off tools. Resting on: needs-field-2026-12-07 (136 tools as candidate rows by who makes a need true; rulings in `tad q rulings --question a-script-that-declares-its-needs`), nobody-made-cargo-an-os-package-manager, our-setup-reinvents-the-reconciler; material and measures in research/scripts-and-os-state/2026-12-07/. Next, in order: argenv-declares-needs (its failing test belongs in argenv's repository; raised to the Top for argenv's owner), setup-is-units-not-scripts (a proposal to the Top and ideal-agent), needs-by-capability-measure (needs root for pacman -Fy, on the author's go). Page for people: docs/needs.md (`tad q needs`).

Sources
: needs-census-2026-12-07,osctrl-arch-first-start,argenv-readme

About
: a-script-that-declares-its-needs

Material
: research/scripts-and-os-state/2026-12-07/


<a id="os-description-field-2026-12-07"></a>
### os-description-field-2026-12-07

Date
: 2026-12-07

Brief
: The graph the author wants is a model (identity, references, pull), not a syntax or a store: formats add a language, engines a runtime; tad on DuckDB already has the model

Question
: Which formats and fact or graph engines fit a whole OS described as data, read as one graph with ikb's data, from Rust?

Found
: What the author was shown (an entity with an id, attributes, references by id, the map unfolded into datoms, nested only when read) is one model with four names: entity-attribute-value (EAV) or datoms for the facts, a reference for an attribute whose value is another entity's id, Datalog for the rules and questions over them, pull for the nested read. The world holds it in three families, and none is a syntax question:

- Formats (EDN, CUE, Nickel, Dhall, Pkl, KDL, Jsonnet): ways to write values down. EDN has no references beyond convention; CUE, Nickel and Pkl check and merge values but know nothing of owners or live state; KDL is syntax only. Only Nickel and KDL live inside Rust. Each would be a second language over rows tad already declares and checks.
- Facts and rules (Datomic, XTDB, DataScript, Datahike, CozoDB, Souffle, DDlog, ascent, crepe, datafrog): Datomic is the reference model but JVM and closed source; XTDB, DataScript and Datahike are JVM or Clojure; CozoDB is the right shape in Rust but has had no commit since 2024-12-04 and its issues go unanswered; DDlog is archived. ascent and crepe take facts at run time but rules only at compile time: good for fixed checks written by an owner, not for asking new questions.
- Graphs (Oxigraph/RDF, TerminusDB, IndraDB, DuckPGQ): RDF needs a URI and an ontology per thing (NEPOMUK's lesson); TerminusDB is a server; IndraDB has less than tad; DuckPGQ puts SQL/PGQ graph patterns over existing DuckDB tables, but is research-grade.
- Live state (osquery, Steampipe, mgmt, Puppet's Facter): every working system keeps observed state with its owner and reads it at query time, one adapter (table plugin, foreign table) per owner. osquery is the nearest: one table per subsystem filled by generate() when asked, read-only, point-in-time, joins but no references, no Rust SDK.
- Whole-OS models (NixOS modules, Guix System): the best prior art for a typed declaration of a whole system, each bringing its own language and store.

What follows: the graph the author wants is a property of the data - identity and declared references - not of the query language. tad rows already are entities (a row's key is its id, its fields its attributes, a reference rule makes a field a typed edge), and DuckDB under tad already walks them recursively (WITH RECURSIVE, USING KEY). What is missing is not a store or a syntax but four abilities at the edges of one base: refer into another base, read an owner's answer as a table, hold references in a list, and read nested or backwards along declared references.

Sources
: gh-api-2026-12-07,crates-io-2026-12-07,duckpgq-extension,duckdb-using-key,ascent-readme,crepe-readme,osquery-creating-tables,datomic-pro-releases,mgmt-home,guix-1-5-release,config-lang-readmes

About
: the-os-described-as-data

Material
: research/the-os-described-as-data/2026-12-07/


<a id="tad-scale-and-a-desktops-facts-2026-12-07"></a>
### tad-scale-and-a-desktops-facts-2026-12-07

Date
: 2026-12-07

Brief
: tad checks 100k rows in 0.54 s, linear; a desktop declares a few hundred rows and its owners hold ~14k facts, 549k with file lists: declared fits tad, observed stays live

Question
: Does tad hold a whole OS's description, and how many facts does a desktop declare and observe?

Found
: tad 0.8.0 (DuckDB 1.5.5) was timed on one declaration - nodes, packages, units naming their host, package and the unit they want - at five sizes, three runs each (material scale/times.txt): tad check 0.01 s at 1k rows, 0.06 s at 10k, 0.27 s at 50k, 0.54 s and 54 MB at 100k, 2.75 s and 260 MB at 500k - linear, about 5.4 microseconds a row. A named recursive query (every unit that wants a unit, through others, joined to host and package) takes 0.05, 0.10, 0.33, 0.63 and 2.6 s: mostly loading the JSON. tad set of one row rewrites the table: 0.75 s at 100k, 3.7 s at 500k. A dangling reference among 100k rows is found and named. The data is 5.5 MB at 100k rows, 29 MB at 500k.

How many facts a desktop has, counted read-only on the lab machine (Arch, systemd 262; material machine-counts.txt). Declared by a person: 262 explicit packages, 33 enabled unit files, 15 files under /etc/systemd - a few hundred rows, plus a kernel config fragment not counted. Held by owners: 1798 packages, 650 unit files, 415 loaded units, 113 sysusers lines, 219 tmpfiles lines, 50 users, 9905 kernel config symbols, 1229 files under /etc - about 14k facts; and 549241 package files.

So the Top's guess holds in direction and is generous in size: what is declared is hundreds to a few thousand rows, where tad checks in tens of milliseconds; what is observed is about 14k facts without file lists, not 50k, and over half a million with them. Copying observed state into tad would cost 3 s a check and 3.7 s a write at the file-list size, and every copy would be stale the moment the owner changes - the second owner one-owner-per-fact forbids. Read live, it costs nothing at rest.

About
: the-os-described-as-data

Material
: research/the-os-described-as-data/2026-12-07/


<a id="what-tad-lacks-for-one-view-2026-12-07"></a>
### what-tad-lacks-for-one-view-2026-12-07

Date
: 2026-12-07

Brief
: tad lacks five edges for one view: references into another base, a table that is its owner's live answer, references in a list, pull and inbound reads, declared views

Question
: What must tad grow to hold the OS description and ikb's data as one graph, and is a Datalog engine under it needed?

Found
: Read in tad-engine's source (tad/src/lib.rs, check_rules) and tried in two probe bases (material probe/). A reference rule today names tables of the same base, compares one field's text with the target's key, and is checked by tad check. What an OS description joined with ikb's data needs, and how tad 0.8.0 answers:

1. A reference into another base (a unit carrying out a decision of one-research): to = ["one-research:decisions"] is read as a table of this base that does not exist, so every value "names nothing". Not supported.
2. A table that is its owner's answer, read when asked and never stored (systemd's units, pacman's packages): an unknown key in a table's declaration is ignored without a word, and the table reads as empty. Not supported, and not refused either.
3. A reference held in a list (a unit wants several units): the field's type list is accepted, but the rule compares the whole list's JSON text, so ["network-online"] and even [] are refused while an element naming nothing is never named. Wrong today.
4. Reading along references: a named query can walk them (WITH RECURSIVE runs, timed in research tad-scale-and-a-desktops-facts-2026-12-07), but each query writes its joins by hand; nothing reads a row nested with what it refers to (pull), or lists what refers to a row (the inbound edges), although tad knows every reference from its rules. Not supported generically.
5. A view other queries and references can use (a declared, named, possibly recursive view, like a Datalog rule): a named query cannot be used by another. Not supported.

Recursion itself is not missing: DuckDB's recursive queries run under tad today, and ascent can run fixed rules over rows read from tad in Rust. So the answer is to grow tad at these five edges rather than put a Datalog engine under it: the store, the checks, the git history and ikb's records all stay, and each addition pays on its first use. Items 1 and 2 are the open backlog item tad-joins-another-owners-answer; 3 to 5 are new.

About
: the-os-described-as-data

Material
: research/the-os-described-as-data/2026-12-07/


<a id="the-os-described-as-data-how-it-stands"></a>
### the-os-described-as-data-how-it-stands

Date
: 2026-12-07

Brief
: The OS described as data stands decided: tad rows, one Rust crate per owner (render, read live, check), drift a query; tad-engine's two edges first, with failing probes

Question
: How does the question of the OS described as data stand, for whoever takes it next?

Found
: Hand-over, 2026-12-07. Decided: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges - declared state as tad rows; one Rust crate per owner that renders the owner's native files, reads its live state as rows (never copied) and holds its fixed checks; drift a query; tad grows five edges instead of a new format or a Datalog engine. Resting on: os-description-field-2026-12-07 (23 formats and engines as candidate rows, ruled by how Rust holds them: `tad q rulings --question the-os-described-as-data`), tad-scale-and-a-desktops-facts-2026-12-07 (tad linear, 0.54 s at 100k rows; a desktop declares a few hundred rows, owners hold ~14k facts, 549k with file lists), what-tad-lacks-for-one-view-2026-12-07 (the five edges, read in tad-engine's source and tried). The page: docs/os-data.md, `tad q os-data`. The failing tests: research/the-os-described-as-data/2026-12-07/probe/joins and probe/dangling-list (`tad check` in each; their expected outcome is written at the top of each tables.toml). Next, in order, each for its owner and passed by the Top Coordinator: tad-joins-another-owners-answer, tad-reference-in-a-list, tad-pull-and-inbound, tad-declared-views (tad-engine); os-declared-rows-rendered-by-their-owner, systemd-answers-as-a-table, os-drift-is-a-query (lab-tools). Not known yet: how many rows a kernel config fragment and argenv surfaces add; whether DuckDB 2.x (tad pins 1.5.5) changes the timings.

About
: the-os-described-as-data


<a id="osquery-as-the-read-side-2026-12-07"></a>
### osquery-as-the-read-side-2026-12-07

Date
: 2026-12-07

Brief
: osquery's table-per-owner is the adapter pattern itself: use it as the first reader of systemd, users, kernel and mounts, Rust adapters only where it lacks; pacman_packages is in 5.24, Arch has 5.23.1

Question
: How can we use osquery, installed and enrolled here through osctrl, as the read side of the OS description?

Found
: Asked by the author through the Top: how can we use osquery, installed and enrolled here through osctrl (grenudi/osctrl-arch)? Weighed as the read side of decision 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges, on the lab machine, read-only (material osquery.txt).

What it is. One SQLite virtual table per subsystem, declared in a .table spec and filled by a generate() function when a query asks; read-only, point-in-time; scheduled queries run by osqueryd, with differential results (rows added and removed since the last run) sent to osctrl, which keeps the history; extensions add tables as separate processes over Thrift.

What it gives here. 153 tables in osquery 5.23.1, among them the owners the OS description needs first: systemd_units (systemd's own D-Bus names in its columns), users, groups, user_groups, kernel_info, kernel_modules, mounts, file and hash, startup_items. It is already installed, running (osctrl-osqueryd.service) and enrolled. One answer of systemd's 410 units as JSON takes 0.69 s with the process start. Scheduled differential queries give drift over time without our code, kept by osctrl - not in tad.

pacman. The Top's belief was right for this machine and is wrong upstream: osquery merged a pacman_packages table on 2026-08-13 (PR 9035, closing an issue open since 2020) and ships it in 5.24.0, 5.24.1 and 5.25.0; Arch and CachyOS still package 5.23.1, so it is absent here. The table reads pacman's own database files and gives name, version, source, install reason and more, but no dependencies and no file list.

What it costs. (1) It is a runtime beside Rust, in C++; but it holds none of our values - it answers a question and is gone, like systemctl - so the ruling against runtimes beside Rust does not bite. (2) Its own names (systemd_units.id, not unit; lists as comma strings) and no references between rows: our declared shape is written once, in the select that answers a tad table, which is a mapping declared in one place, not a parser. (3) A second SQL (SQLite) beside DuckDB: only as the question a table asks its owner, never as the place questions are joined. (4) A Rust SDK barely lives (osquery-rust-ng, 5 recent downloads); extensions are Go first. (5) Arch's package lags upstream by two releases.

Verdict. Its virtual-table model is exactly the adapter pattern the decision needs - one table per owner, declared, filled when asked, read-only - so it is used, not only learned from: osquery is the first reader. A tad table answered by its owner can name an osqueryi --json select as its answer, so systemd, users, groups, the kernel and mounts are read through osquery with no code of ours, as soon as tad-joins-another-owners-answer lands. A Rust adapter of ours is written only where osquery has no table or not the fact we need: pacman's dependencies and file lists (libalpm), argenv surfaces, a kernel config fragment, and pacman_packages itself until Arch ships osquery 5.24. Not taken: osquery as the place where questions are joined (no references, a second SQL), and osquery extensions in Rust (the SDK is too thin to build on).

Sources
: osquery-creating-tables,osquery-pr-9035-pacman-packages,osquery-rust-ng,osctrl-arch-readme

About
: the-os-described-as-data

Material
: research/the-os-described-as-data/2026-12-07/


<a id="actors-field-2026-12-07"></a>
### actors-field-2026-12-07

Date
: 2026-12-07

Brief
: 25 systems by boundary and swap: nobody wraps any unmodified program with declared, swappable inputs; whole ideas need ported programs, Linux pieces lack the declaration

Question
: Has someone built every program as an isolated actor that sees an ordinary FHS and declares its inputs - real, mock, pinned or changed live?

Found
: Not as one system. The field splits two ways.

**The idea whole, for ported programs only.** Fuchsia (a component manifest uses, offers and exposes typed capabilities; the parent routes them; Realm Builder swaps in mocks, but only in tests - a running product's routes are fixed in manifests), Genode Sculpt (each component asks for sessions by name, the deploy configuration routes each to a provider; changing a route restarts the child), Plan 9 and the Hurd (a per-process namespace or a per-node translator, swapped live), Sandstorm (a grain asks the powerbox by type, a person picks the provider live), WASI components (typed imports in WIT, filled by composition at instantiation). Each asks every program to be rewritten, ported or compiled for it; none runs on Qualcomm.

**Any program, but no declaration of inputs.** bubblewrap, systemd-nspawn, portable services and systemd's unit sandboxing give each program its own view of an ordinary FHS from binds, at a few milliseconds; Landlock narrows from inside. Nix buildFHSEnv and guix shell --emulate-fhs come nearest to the author's picture - an ordinary FHS, every library pinned - by being a second owner of programs. Snap is the only Linux system with declared inputs (plugs and slots) connected and disconnected live, and Flatpak declares finish-args and asks portals - each through its own store. Qubes and Spectrum isolate by VM per domain, at gigabytes.

**On a phone, one success.** Android runs every app in its own UID and SELinux domain, its needs declared in a manifest, and VINTF matches the framework's declared needs (with version ranges) against the device's declared provisions both ways before an update - the needs-and-owners shape, inside Android's own userland.

**Swap.** live: 6 (systemctl bind, Snap hooks, Plan 9, Hurd, Sandstorm, Erlang); restart: 15; rebuild: 2; test-only: 1 (Fuchsia). A mock is the same mechanism as a pinned version or another provider everywhere it exists: a binding pointed elsewhere.

**Where it broke.** Rewriting the world (Fuchsia, Genode, Sandstorm); a second store with its own update policy (Snap's forced refresh, Flatpak's runtimes, Nix); declarations widened until nominal (Flatpak apps asking for the whole home); memory (Qubes: 6 GB official, 8 GB poor); and directives nobody uses (29 of 57 units UNSAFE on the lab machine).

Sources
: fuchsia-realm-builder,fuchsia-components,fuchsia-capabilities,genode-26-05,genode-23-08,sandstorm-powerbox,snap-interface-hooks,wasi-p3,component-model-intro,android-vintf,android-vintf-matrices,qubes-4-3,spectrum-git,systemctl-bind,systemd-exec-sandboxing

About
: every-program-an-actor-with-declared-inputs

Material
: research/every-program-an-actor-with-declared-inputs/2026-12-07/


<a id="actors-cost-arch-walleye-2026-12-07"></a>
### actors-cost-arch-walleye-2026-12-07

Date
: 2026-12-07

Brief
: On Arch an actor's view costs +3.4 ms (bubblewrap) or +10 ms (systemd) a start and no copies; on walleye VMs are out, namespaces and Landlock not known yet

Question
: What would every program as an actor cost on Arch, and on a phone like walleye?

Found
: Counted on the lab machine 2026-12-07 (measure.txt): systemd 262, bubblewrap 0.13.1, Landlock in the LSM list, user namespaces on, /dev/kvm present. A bubblewrap start costs 3.95 ms against 0.55 ms for the bare program (+3.4 ms); a transient systemd unit with PrivateTmp, ProtectSystem=strict and NoNewPrivileges 27.5 ms against 17.5 ms unsandboxed (+10 ms). Memory: a shell inside held 3 MB resident - the actor sees the host's files bound read-only, nothing is copied. A pinned version costs the disk of its image or extension (not measured). What a running unit sees is answered by nobody: osquery has process_namespaces (ids only) and the host's mounts, not one process's mount table.

walleye (Snapdragon 835, 4 GB): a VM per actor is out - memory, and Qualcomm's hypervisor holds EL2 on Snapdragon platforms (Qualcomm's guide and an HN report; not measured on walleye). Namespaces and Landlock cost the same few milliseconds where the kernel has them; whether our walleye kernel config enables user namespaces and Landlock is not known yet - a read for the walleye lane, no device change. Android on the same phone ran every app isolated, so the hardware is not the limit.

Sources
: systemd-exec-sandboxing,snapdragon-el2,qubes-4-3

About
: every-program-an-actor-with-declared-inputs

Material
: research/every-program-an-actor-with-declared-inputs/2026-12-07/


<a id="actors-fit-with-one-2026-12-07"></a>
### actors-fit-with-one-2026-12-07

Date
: 2026-12-07

Brief
: An actor with declared inputs is the needs declaration seen from the running side plus one row - the binding of each need to a provider; isolation enforces it

Question
: Does an actor with declared inputs fit what the base decided - the join among owners, needs declared once in Rust, the OS in tad with a crate per owner, crius - or is it another axis?

Found
: It is the same declaration, seen running, plus one relation nobody has yet:

- **Needs** (decision 2026-12-07-needs-declared-once-made-true-by-their-owners): a program says once, in Rust, what it takes - commands, libraries, files, users, services. That is the actor's input list.
- **Binding** (new): for each need, which provider answers it - the real one, a mock, a pinned version, another actor. One row per need: (actor, need, provider). Swapping is changing that row; a mock and a pinned version are not two features but two values of one field.
- **View** (the isolation): what the actor sees is rendered from its bindings by the owner of running programs - systemd: BindReadOnlyPaths and TemporaryFileSystem for files, ExtensionImages for pinned versions, DynamicUser for its user, sockets for services. That is one more face of the systemd crate the OS decision already has (render, read, check): render the view, read it back from the running process, check drift. An unbound need is a check failing before start.
- **Live change**: systemd already does it for files (systemctl bind into a running namespace) and for services through socket activation (the caller waits on the socket while the provider changes). Changing a binding row live is drift corrected by the owner.
- **crius**: where an input is typed live data rather than a file - a varlink interface, later crius' channel - the binding names an interface, and a mock is any provider answering it. crius is the content of an input; the actor's view is its wiring. Two axes that meet in the binding row.

What does not fit: a container runtime or store of our own (a second owner of programs and of their views); a VM per actor; a new manifest format beside the Rust declaration and the tad rows. Android's VINTF confirms the shape on a phone: needs with versions against provisions declared, matched both ways - a query, before an update.

Sources
: systemctl-bind,systemd-exec-sandboxing,android-vintf,android-vintf-matrices

About
: every-program-an-actor-with-declared-inputs


<a id="surfaces-of-a-linux-program"></a>
### surfaces-of-a-linux-program

Date
: 2026-12-07

Brief
: A Linux program has about 130 surfaces in six kinds by what crosses - bytes, pages, rights, events, context, code - placed by when; the kernel gives ~8 transports, schemas live only above them

Question
: What are all the surfaces of a program - every way bytes enter, leave or are shared with it - and how are they best presented?

Found
: Recorded as 62 rows of the surfaces table (families merged), each with what crosses, when, who mediates it, reach, how its shape is declared today and whether a region plus a schema describes it. Presented on two axes, what crosses by when, because each surface lands in about one cell and the cells say what can be bound before start (birth) and what needs another kind of check (events, rights, context, code); a second view by layer shows that schema lives almost only in userspace protocols (D-Bus, varlink, Wayland, netlink YAML, AIDL) riding on few kernel transports. Of 62: contract none 15, convention 15, abi 24 (a kernel C struct, fixed but not askable), schema 8 - argv, env, files, pipes, sockets and shared memory have none.

Sources
: man-execve,man-credentials,man-signal,man-pipe,man-unix,man-netlink,man-shm,man-memfd,man-mmap,man-futex,man-inotify,man-io-uring,man-proc,man-keyrings,man-pty,man-ld-so,man-pidfd-getfd,man-sd-notify,dbus-spec,wayland-protocol,kernel-dma-buf,kernel-netlink-specs

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="a-desktop-holds-regions-uncontracted"></a>
### a-desktop-holds-regions-uncontracted

Date
: 2026-12-07

Brief
: Measured: a running desktop holds more shared mappings (3,635) than sockets and pipes together (2,445), and almost none of what it holds carries a contract anyone can ask

Question
: What surfaces does a real machine's running software actually hold, and how much of it is contracted?

Found
: On the author's machine (CachyOS, kernel 7.3.7, systemd 262.2), 637 processes, the user's own readable: 7,341 descriptors - 1,715 sockets, 730 pipes, 672 memfds, 166 in /dev/shm (133 already unlinked, alive only by the descriptor), 849 device nodes, 454 eventfds, 118 pidfds, 21 io_urings; 3,635 shared mappings (1,341 memfd). Contracts that can be asked: 172 well-known D-Bus names (introspection), 30 varlink sockets and a 24-entry varlink registry. The author is right that the region is already the common case and that most of it is uncontracted; root's daemons and what flows through each socket were not counted.

Sources
: man-proc,man-memfd

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="the-region-thesis-tested"></a>
### the-region-thesis-tested

Date
: 2026-12-07

Brief
: The author's thesis holds for sealed values and breaks on partial failure, backpressure, authority and lifetime; contracts exist beyond HTTP but almost none states those semantics

Question
: Is every surface a region of memory plus how to read it, with network transport a pluggable piece of the OS - already so, only uncontracted?

Found
: Holds: the kernel moves buffers (splice, sendfile); the descriptor is already the uniform handle; transport has been an OS plug (Plan 9, QNX Qnet, Mach netmsgserver, Amoeba, Erlang) and is being pulled out of programs now (socket activation, kTLS, sidecars, Dapr); the end-to-end argument favours a dumb transport. Breaks, by dimension: order (a region has none), latency (3-6 orders; fixes change the interface), partial failure (decisive: mmap over NFS gives SIGBUS, Overnet lost its errors), backpressure (streams need it), authority (a descriptor is a capability only on one machine), lifetime (who releases), value vs stream, mutability (torn reads, TOCTOU), evolution. Already so, uncontracted: partly - contracts exist for D-Bus, varlink, gRPC, AsyncAPI, WIT, Wayland, not only HTTP; what lacks them is argv, env, files, pipes and shared memory, and what nearly every contract lacks is failure, order, lifetime and authority. Survives: a surface is a value, a stream or a capability, each with a schema and declared semantics; transport is a plug for what keeps those semantics; local made to behave like remote, never the reverse.

Sources
: waldo-note-distributed,fallacies-distributed,end-to-end-arguments,treadmarks,farm-nsdi14,cxl-sharing-measured,vinoski-convenience,mach-netmsgserver,qnx-qnet,plan9-aan,erlang-distributed,msg-zerocopy,kernel-ktls,envoy-intro,dapr-perf,asyncapi-3,reactive-streams,lamport-clocks,hardy-confused-deputy,man-memfd,man-mmap

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="systems-that-tried-the-surface"></a>
### systems-that-tried-the-surface

Date
: 2026-12-07

Brief
: 32 systems tried a piece; none made schema'd regions plus a network plug part of an OS: Zenoh comes nearest as a library, Fuchsia tried in an OS and pulled back to an explicit remote end

Question
: Who has already built 'these bytes, with this schema, served locally or remotely by the OS', and what did they learn?

Found
: Recorded as candidates (family ipc-and-transport, and the fields passes, contract, transport on those already here), ruled by group. Nearest: Zenoh with iceoryx2 (one API, no schema), Fuchsia (FIDL + VMOs; Overnet could not carry VMOs, replaced by FDomain), Arrow (schema travels with the bytes; metadata and body by separate transports, a draft), Android Binder + FMQ (typed call sets up a shared ring; local), Singularity (typed channels, zero-copy by single ownership; local). Lessons: a remote end must be explicit with its errors (Waldo, CORBA, FDomain); shared memory with untrusted peers is TOCTOU unless sealed or remapped (Varda, MMCaps); zero-copy wants self-contained layouts (ROS 2); transparency came with total trust (Qnet, Erlang); brokers cost 1.4-2.1 ms a call (Dapr).

Sources
: multics-daley-dennis,plan9-net,liedtke-ukernel,qnx-qnet,amoeba-experiences,twizzler-atc20,singularity-channels,fuchsia-fdomain,fuchsia-overnet,lionsos,genode-core-26-05,redox-everything-url,aosp-fmq-aidl,lpc-ashmem-memfd,lwn-kdbus,varlink-push-fd,capnp-shm-thread,flow-ipc,mmcaps,ipcz-readme,iceoryx2-tunnels,ros2-zero-copy,ros2-kilted-zenoh,zenoh-abstractions,zenoh-shm,arrow-dissociated-ipc,arrow-flight-shm-thread,grpc-inprocess-thread,erlang-distributed,henning-corba,pond-cxl,mesh-overheads

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="argenv-is-the-thesis-in-small"></a>
### argenv-is-the-thesis-in-small

Date
: 2026-12-07

Brief
: argenv already is the thesis in small - one transport-free key, independent doors, parsing in adapters; Rust has every piece to grow it except the declaration of offered doors with semantics

Question
: Can argenv grow into one declared surface for all of a program's surfaces, and what does Rust offer to build it?

Found
: argenv's input has a transport-free key and doors (Arg, Env; Cfg designed), and keeps locating and parsing in adapters - the author's 'memory is the adapter, transport the plug' at the scale of argv and env. Grown: each door gets a direction (given or offered), a kind (value, stream, capability) and semantics (order, failure, release, authority), emitted in the same contract document. Served by what exists: zlink emits varlink IDL from Rust and serves it; the memfd crate seals a region; iceoryx2 types shared-memory services by Rust payloads; zenoh carries values local or remote. Hardest: layout and evolution together (zero-copy layouts have no evolution, evolvable formats want an IDL first), a live region's life and trust, one naming rule across the transports.

Sources
: argenv-architecture,zlink-repo,facet-repo,rkyv-faq,iceoryx2-docs,iceoryx2-tunnels,zenoh-abstractions,man-memfd,nushell-plugin-protocol

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="a-programs-surface-how-it-stands"></a>
### a-programs-surface-how-it-stands

Date
: 2026-12-07

Brief
: A program's surface stands decided and amended: doors declared once in Rust with their semantics, the network an explicit binding, the command line one rendering of the declaration

Question
: Where does the question of a program's surface stand?

Found
: Decided 2026-12-07 (2026-12-07-a-surface-is-declared-doors-transport-a-binding), amended the same day (2026-12-07-the-command-line-is-a-rendering) on the author's second turn. 62 surfaces on two axes (surfaces-of-a-linux-program); the region thesis tested (the-region-thesis-tested); a desktop measured (a-desktop-holds-regions-uncontracted); 32 systems by transport (systems-that-tried-the-surface); argenv the thesis in small (argenv-is-the-thesis-in-small); the CLI claim tested (the-cli-claim-tested), the machine's command line measured (a-machines-cli-is-undeclared) and the systems that put a typed surface first (typed-surface-first-cli-rendered). Next: argenv-declares-offered-doors (surface_doors.rs), argenv-renders-its-doors (render_doors.rs), surfaces-held-is-a-table, our-programs-surfaces-counted, then remote-door-measured. Page: docs/a-programs-surface.md from tad q a-programs-surface.

Sources
: argenv-architecture,waldo-note-distributed,fuchsia-fdomain,systemd-news-varlink,monad-manifesto

About
: a-programs-surface


<a id="rust-to-bytes-followed"></a>
### rust-to-bytes-followed

Date
: 2026-12-07

Brief
: One Rust function followed through 21 layers on this machine: Rust's meaning ends at MIR, from LLVM IR on nothing says it was Rust, and every layer prints by a flag

Question
: How does a Rust program get from source to bytes the CPU runs - each layer, what it looks like, where it is defined, what makes it?

Found
: Run 2026-12-07 on grig (rustc 1.100.1, LLVM 23.1.5, x86_64 znver2) on sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() }; every artifact is in the material (layers/00 to 21). Front (rustc's own): tokens (28 token trees; no rustc flag prints them, a 15-line proc macro did), AST (755 lines of tree), expanded (vec! became box_assume_init_into_vec_unsafe(...)), HIR (desugared, lifetimes explicit, 1260 lines), THIR (each expression typed, methods resolved to one function, 908 lines). Middle: MIR built (105 lines of basic blocks; borrow checking here), MIR optimised (293: iter, map, sum inlined into one fold), then monomorphisation. Back (LLVM, shared): LLVM IR keeps the name (v0-mangled) and what references promise (noalias, readonly, a range on the length) but not Rust's types; default<O3> ran 1626 passes, 176 changed the IR, LoopVectorize made two <4 x i32> multiplies per step; SelectionDAG picked PMULUDQ+PSHUFD (SSE2 has no 32-bit vector multiply); GlobalISel shows the same as G_MUL <4 x s32>; 203 machine passes; MC encodes movl (%rdi,%rcx,4),%edx as 8b 14 8f. Object: 5,104 bytes, 28 relocations. Link: rustc runs cc with std's rlibs static and libc dynamic: 438,600 bytes, 1,079 symbols (334,000 and none when stripped). Load: execve maps 4 LOAD segments and ld.so (auxv); ld.so does 221+578 relocations in 68,763 cycles. Run: gdb shows rdi at the heap holding 1 2 3 4, rsi = 4, exit 30. Without black_box the whole program folded to mov $30,%edi; call exit - the heap allocation removed. Comments are in no tree: the pretty-printer re-reads them by position and put one on the wrong line. Cranelift and rustc_codegen_gcc were not run: Arch's rustc has neither (no codegen-backends folder; no libgccjit).

Sources
: composition-run-2026-12-07,rustc-dev-guide-overview,llvm-new-pm,llvm-codegen-doc,llvm-globalisel-doc,llvm-mir-langref,linux-binfmt-elf,glibc-rtld,rust-v0-mangling

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="languages-by-where-they-join"></a>
### languages-by-where-they-join

Date
: 2026-12-07

Brief
: 18 languages by the first layer they share: LLVM IR (C, Swift, Zig, Julia, Kotlin), MLIR, GCC, a VM's bytecode, Wasm, or none (Go, GHC, OCaml); C and Rust made the same vector IR

Question
: Which languages share Rust's backend and its optimisations, which do not, and why - what each gains and loses?

Found
: Laid side by side (tad q languages): each language keeps its own front layers - Swift's SIL, Zig's ZIR and AIR, Julia's typed IR, Kotlin's FIR, GHC's Core, STG and Cmm, OCaml's Lambda and Cmm - and joins a shared layer at some height. LLVM IR: Rust, C/C++, Swift, Zig (release), Julia, Kotlin/Native; measured 2026-12-07, clang -O2 on the same loop in C gave the same IR as Rust (mul <4 x i32>, llvm.vector.reduce.add) and near-identical x86. MLIR above LLVM IR: Flang (HLFIR, FIR) and now ClangIR - because one low IR loses each language's meaning (Lattner's 'one IR is not enough'). GCC's GENERIC and GIMPLE: C, C++, Fortran, Ada, Go (gccgo), D, Modula-2, COBOL (GCC 15), Rust (gccrs, rustc_codegen_gcc). A VM's bytecode: JVM and CLR languages, then a JIT. Wasm: any toolchain, then an engine (often Cranelift or LLVM again). None: Go (own SSA, assembler, linker; the same loop was one scalar imull per element, no vectorising), GHC by default (laziness, tail calls, its own stack and GC), OCaml (uniform values for its GC), and Rust through Cranelift. Leaving the shared backend buys compile speed (Go, Zig's 918 ms to 275 ms, Cranelift) or control of the runtime (GHC, Go); staying buys optimisation depth and targets.

Sources
: composition-run-2026-12-07,zig-devlog-2025,clangir-transition,clang-cir-docs,flang-overview,flang-hlfir,cg-clif-goal-2025h2,cg-clif-goal-2026,lwn-rust-gcc-2026,gccrs-aug-2026,gcc15-changes,gcc16,gcc-internals,kotlin-compiler-structure,swift-sil,mlir-paper,go-compiler-readme,ghc-pipeline,ocaml-flambda,graal-compiler,ryujit-overview,wasi-0-3

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="the-front-end-thesis-tested"></a>
### the-front-end-thesis-tested

Date
: 2026-12-07

Brief
: A language is a front end over shared structures only below its meaning: they converge at LLVM IR, where names, types and ownership are gone; source comes back exactly only from a lossless tree

Question
: Is a language only a front end, a dialect lowering into the same intelligible structures - and is that structure reversible, at which layer?

Found
: Holds: below each language's own layers there are shared structures, and they are real - LLVM IR, GIMPLE, JVM bytecode, Wasm; C and Rust were measured making the same IR for the same loop. Breaks, where the shared layer sits: it is below the language's meaning. Ownership and borrows are checked in MIR and reach LLVM only as noalias; laziness, tail calls, green threads and precise GC kept GHC, Go and OCaml off LLVM; Swift, Flang and ClangIR each added a layer above LLVM IR because the low one lost what they needed (MLIR's answer: share the infrastructure, not one IR). Lost going down, layer by layer (tad q layers, keeps and loses): comments at tokens (no tree holds them), macros at expansion, sugar at HIR, inference at THIR, expression trees at MIR, types, traits and generics at LLVM IR, names at strip. Reversible: exactly only at source, tokens with trivia, and a lossless syntax tree (Roslyn, rowan); partly from AST to MIR (a readable program, not the one written); not from LLVM IR down - decompilers (rev.ng, Ghidra) give C, never the program. So the author's two claims part: 'a language is a front end' is how compilers are built; 'syntax is a switchable view of one coherent program' can only live at the top, inside one semantics, where nothing has been lost yet.

Sources
: composition-run-2026-12-07,mlir-paper,clangir-transition,flang-hlfir,ghc-pipeline,go-compiler-readme,revng-defcon33,rust-v0-mangling,roslyn-overview

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="syntax-as-a-view-systems"></a>
### syntax-as-a-view-systems

Date
: 2026-12-07

Brief
: 30 systems tried syntax as a view: skins over one semantics, names as metadata, projection and lossless trees work; one structure under semantically different languages nobody has shown

Question
: Who has made syntax a switchable view over one program - each part scattered, or all together - what each proves, where it stopped and why?

Found
: Read 2026-12-07 (tad q candidates --family syntax-view and neighbours; rulings by views). Proven, round-trip, over ONE semantics: Reason over OCaml's Parsetree (refmt), camlp5's revised syntax, Scala 3's braces and indentation, Lean 4 notations with a delaborator, MPS's notations over a typed model, Enso's text and node views. One-way, many surfaces into one core: Racket's #lang, Rhombus, decompilers. Names and layout as metadata: Unison (1.0, Nov 2025), Lamdu. Exact text to tree to text: Roslyn, rowan (rust-analyzer), tree-sitter. Laws for an honest view: Boomerang's lenses. Read-only, across languages: Babelfish UAST, GitHub Semantic (archived 2025-04-01), Truffle, WIT - the semantics did not line up. The exact idea as a product: Intentional Programming (never shipped, absorbed by Microsoft 2017), Isomorf (~2017, gone), Dion Systems (demo); ProjecturEd is new (Sep 2026). Obstacles named by those who tried: a skin grows its own semantics and its own community (ReScript left Reason and dropped it in v11; Scala argued over two layouts); off-text tooling costs too much (Darklang called its editor bad and disjointed, half the code; Fleet ended Dec 2025; MPS diffs only in MPS); keeping views in sync is buggy (Enso); comments and layout get lost (camlp5, Scala rewrites); errors and macros must speak each view. Not shown anywhere: a Rust-like, a Haskell-like and a Lisp-like view of one program, all editable - because those are different semantics (ownership, laziness and purity, macros), not notations.

Sources
: rhombus-oopsla-2023,rescript-rebrand-2020,rescript-pr-5683,camlp5-revsynt,scala3-rewriting,scala-remove-rewrite,lean-beyond-notations,mps-faq,mps-2026-1,intentional-msft-2017,lamdu-activity,hazel-live-holes,pantograph-popl25,unison-1-0,darklang-status,enso-devblog-2020,eve-winding-down,cedalion-2011,structural-editors-list,projectured-2026,fleet-end,roslyn-overview,lippert-red-green,bblfsh-docs,github-semantic,graalvm-polyglot,wasi-0-3,revng-defcon33,boomerang-popl08

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="a-program-composition-how-it-stands"></a>
### a-program-composition-how-it-stands

Date
: 2026-12-07

Brief
: A program's composition stands decided: hold the program at its lossless tree, lower layers as views of rustc, a syntax skin over Rust's one semantics decided by a round-trip measure

Question
: How does a program's composition stand, and what do one's tools do with it?

Found
: Rust followed from text to the CPU through 21 layers with their real output (rust-to-bytes-followed; tad q layers); 18 languages laid beside it by the first layer they share (languages-by-where-they-join; tad q languages); the author's thesis tested - a language is a front end over shared structures, but they sit below its meaning and do not reverse (the-front-end-thesis-tested); 30 systems that made syntax a view, by how their views go back (syntax-as-a-view-systems; tad q candidates; tad q rulings --question a-program-composition). Decided (2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured): one holds rust-analyzer's lossless tree and model; lower layers are asked of rustc; skins wait on skin-round-trip-measured, failing test research/a-program-composition/2026-12-07/skin_round_trip.rs; rustc_public watched; the other backends run when a toolchain allows. The page: docs/a-program-composition.md from tad q a-program-composition.

Sources
: composition-run-2026-12-07,rustc-public-goal-2026,rustc-public-repo,ra-syntax-tree,mlir-paper,boomerang-popl08

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="the-cli-claim-tested"></a>
### the-cli-claim-tested

Date
: 2026-12-07

Brief
: The CLI's form was made by teletypes and kilobytes; what keeps it - composition, automation, a record, thin links, agents - is not weakness; the friction is argv being the only declared contract

Question
: Is putting the invocation surface (argv, env, the CLI) first a remnant of weak computers, adding more friction than benefit to modern software?

Found
: History right on the form: Unix was written when 150 baud was fast and terminals used paper, in 24K bytes of core (Ritchie, Pike & Kernighan); Snover: the text model reflects the technology of its time. Cause not all weakness: pipes, 'expect the output to become another program's input' and 'don't insist on interactive input' (McIlroy 1978) were design for composition, and hold on fast machines. What the CLI gives today: composition, automation, a record a command line is, thin remote links, CI and containers, and agents (Claude Code: CLIs are the most context-efficient; Scale 2026: frontier agents about equal through CLI or MCP, CLI 20-40% slower). Where it rubs, with evidence: printed text becomes a contract nobody signed (Hyrum, Snover), so machine twins get bolted on (git --porcelain, --json, jc's 200 parsers, libxo); precedence of flags, env and files re-coded by every program (clig.dev); secrets visible in ps and /proc; ARG_MAX; one sealed value at start, so no streams, live state or capabilities. Measured here: 4,002 executables, 39% without a man page, 87% without completion, none with a checkable declaration. Verdict: right that the CLI must not be first, wrong that it is friction to remove - the friction is its being the only declared contract.

Sources
: ritchie-unix-evolution,mcilroy-unix-foreword,pike-kernighan-program-design,stephenson-command-line,taoup-ch11,monad-manifesto,snover-text-not-contract,clig-dev,twelve-factor-config,git-status-porcelain,hyrums-law-site,jc-parsers,scale-mcp-vs-cli,man-execve

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="typed-surface-first-cli-rendered"></a>
### typed-surface-first-cli-rendered

Date
: 2026-12-07

Brief
: What lasted made a typed surface primary and the command line one rendered client - systemd's ctl tools over varlink, PowerShell, CLIM, App Intents, AWS; no-CLI worlds added one back

Question
: Who made something other than the command line a program's primary declared surface, and what did they learn?

Found
: Three patterns. (a) CLI first survives at the boundary between programs that know nothing of each other, and for agents, because it is cheap to discover lazily. (b) Typed surface first, CLI rendered: systemd's resolvectl, udevadm, networkctl moved onto their own varlink (261-263), PowerShell renders its parameters from the cmdlet's .NET type, Genera's CLIM generated its command line from typed commands also invoked by menu or click, Apple's App Intents are Swift types rendered by Shortcuts and Siri, the AWS CLI is generated from service models. (c) No CLI - Smalltalk images, Genera as a whole, notebooks - worked only in one closed world and lost text and reproducibility (about 4% of notebooks reproduce); each added a command line back. Lessons: a generated CLI is complete but not humane, so hand-written verbs go on top (AWS s3 over s3api); a typed surface declared beside the code drifts (AppleScript dictionaries); a typed surface loses for agents only when loaded all at once - lazily read, door by door, it wins (Anthropic code execution: 150k to 2k tokens).

Sources
: systemd-news-varlink,monad-manifesto,crescendo-readme,clim-commands,app-intents,aws-cli-botocore,clap-derive,gh-api-manual,lsp-implementors,anthropic-code-execution-mcp,pubnub-mcp-cli,nushell-externs,jupyter-reproducibility,plan9-acme

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="a-machines-cli-is-undeclared"></a>
### a-machines-cli-is-undeclared

Date
: 2026-12-07

Brief
: Measured: of 4,002 executables, 39% have no man page and 87% no completion, none declares its command line checkably; the typed surfaces (253 D-Bus, 24 varlink) are few and declared

Question
: How much of the installed command line is written down, beside the typed surfaces?

Found
: On the author's machine (1,798 packages): 4,002 executables in /usr/bin; 2,430 with a man page in sections 1 or 8, 1,572 (39%) with none; 525 (13%) with a completion for bash, zsh or fish, 12 of 295 bash completions naming a command not installed; none ships a checkable declaration of its arguments. Typed surfaces: 253 D-Bus interface descriptions, 108 activatable D-Bus services, 24 varlink interfaces, 202 desktop entries (14 with actions), 3 language servers. Not measured: drift between --help and the man page per program.

Sources
: man-execve,dbus-spec,systemd-varlink-style

About
: a-programs-surface

Material
: research/a-programs-surface/2026-12-07/


<a id="ideas-as-structure-systems"></a>
### ideas-as-structure-systems

Date
: 2026-12-07

Brief
: 34 systems held ideas as structure; only the Lean blueprints link an idea down to code with a machine check; the rest stop at reasoning, or link code by marker or prose

Question
: Who has modelled ideas, reasoning or design intent as structure apart from its words - and who follows it down to code?

Found
: Read 2026-12-07 (tad q candidates --family idea-model). Reasoning: IBIS (issue, position, argument), Toulmin (claim, data, warrant, backing, qualifier, rebuttal), AIF (statements joined only through typed inference, conflict and preference nodes - every relation a node), Argdown (text to maps), Kialo. Rationale: QOC, DRL, ADRs and MADR. Goals: KAOS (refinement, obstacles, agents, operations), i* (standard unfinished), GSN (goal to strategy to evidence - our failing-test convention). Meaning: concept maps, conceptual graphs, OWL and BFO, AMR (one graph for sentences that mean the same, one sentence at a time), FrameNet, RST. Down to code: literate programming and org-babel hold code inside one-order prose; traceability (OSLC RM's implementedBy, validatedBy; ReqIF; SysML v2; Sphinx-Needs and StrictDoc markers) links code but only checks the link exists; the Lean blueprints (leanblueprint 2020, Verso Blueprint, LeanArchitect 2026) keep a graph of statements with uses edges, each realised by a Lean declaration that the checker confirms, sorry marking not done, rendered as prose, PDF, an interactive graph and a progress page - and LeanArchitect now works the edges out of the code because writing them twice drifted. Renderings: Victor's explorable explanations make an idea something to move. Obstacles named by those who tried: capture costs now and pays later (Burge; Buckingham Shum and Hammond), decisions vaporise unrecorded (Jansen and Bosch), what is written twice diverges (LeanArchitect), formality fights adoption (iStar, Formal Abstracts, AMR's cost, RST's disagreement).

Sources
: leanblueprint-repo,verso-blueprint-repo,leanarchitect-2026,lean-fro-roadmap-y4,formal-abstracts,aif-wikipedia,ibis-wikipedia,argdown,kialo-wikipedia,madr,istar2-guide,gsn-v3,bfo-iso,novak-canas-cmap,amr-2013,rst-sfu,reqif-omg,oslc-rm-21,sysml-v2-release,sphinx-codelinks,strictdoc-guide,pide-2019,victor-ladder,victor-explorable,burge-dr-uncertainty,shum-hammond-1994,jansen-bosch-2005,knuth-literate

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="the-parts-of-an-idea"></a>
### the-parts-of-an-idea

Date
: 2026-12-07

Brief
: An idea is 20 kinds of part on four sides - why, what, whether, how - joined by 29 typed relations; the traditions share a core, and none claims the set is complete

Question
: What is the complete set of what makes an idea, and how do its parts relate?

Found
: Read 2026-12-07 across philosophy (Aristotle's four causes, Peirce's abduction-deduction-induction, Hempel), argument (Toulmin, Walton, AIF), knowledge representation (frames, conceptual graphs, OWL, AMR and PropBank, FrameNet, Schank, RST), learning (Bloom's knowledge types, Novak), design (Polya, IBIS, QOC, KAOS, Alexander's pattern form) and mathematics (definition, statement, proof, Hoare's specification). The 20 parts (tad q idea-parts): why - question, purpose, consequence; what - concept, definition, instance, part, analogy; whether - claim, reason, evidence, assumption, criterion, option, objection, decision; how - procedure, agent, specification, test. The 29 relations (tad q idea-relations): answers, supports, licenses, attacks, is preferred to, assesses, must hold for, is refined into, achieves, answers for, obstructs, resolves, is an instance of, is a kind of, defines, uses, is part of, verifies, is tested by, causes, is a perspective on, replaces, was said by, waits on - and, leaving the idea, is realised by (code) and is lowered to (bytes). Four rules recur: a relation is itself a thing that can be backed or attacked (AIF; Toulmin's warrant is a statement); status (hypothesis, proved, probable) is a property, not a part (Toulmin's qualifier, Peirce's modes, the blueprint's colours); purpose is disputed as an explanation (Aristotle's final cause against Hempel's laws); and no tradition gives the whole - each covers one side, so the set stays open, with Novak's free linking phrase as the fallback. The author's four - reasonings, purposes, concepts, algorithms - are reason, purpose, concept and procedure here; the traditions add sixteen.

Sources
: aristotle-causes,peirce-sep,hempel-dn,toulmin-model,walton-schemes,aif-wikipedia,sowa-thematic,owl2-primer,amr-guidelines,framenet-wikipedia,schank-cd,rst-sfu,bloom-revised,novak-canas-cmap,ibis-wikipedia,qoc-maclean,kaos-lamsweerde,alexandrian-form,leanblueprint-repo,hoare-1969,gsn-v3,oslc-rm-21

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="the-base-as-idea-layers"></a>
### the-base-as-idea-layers

Date
: 2026-12-07

Brief
: This base already holds 9 of an idea's 20 parts as rows and 9 of its relations as fields; assumption, procedure and consequence are nowhere, and nothing links an idea down to code

Question
: Which of tad's existing tables already are idea layers, what is missing, and can one drawing go from idea to bytes honestly?

Found
: Counted 2026-12-07 from idea_parts.held and idea_relations.held (tad q idea-parts, tad q idea-relations). Rows of their own: question (questions), concept and definition (notions), instance (examples), evidence (sources, measures, material), decision (decisions), analogy (teachings) and more. Inside other records' text only: purpose (turns, plain), claim (a research's brief holds one, found the rest), reason (decisions.why), criterion (rulings), option (candidates; decisions.rejected), objection (pains, risks), agent (decisions.scope), part, specification and test (backlog.proof names a test). Nowhere: assumption, procedure, consequence. Relations carried by a field: decisions.research (supports), questions.answered_by (answers), examples.notion (instance of), teachings.feeds (perspective on), decisions.supersedes and amends (replaces), turns.about (was said by), backlog.blocked_by (waits on), decisions.tracked_by (achieves, in part), pains.root (causes). Missing: assumes, is a kind of, uses, is part of - and the downward link, is realised by code. The base's own stages table already names the idea layer - stage 1, 'a wish, and an understanding in someone's head' (Naur's theory building) - and says what source text drops: the reasons, the ways rejected, what was taken for granted. So one drawing from idea to bytes can be drawn honestly only with its seams marked: idea to code is many-to-many and made by people (held nowhere today, checkable only as the blueprints check it); code to bytes is computed (the 21 layers); and below source text the idea does not travel - only names (as symbols, until stripped) and the code's own structure, never the reasons.

Sources
: naur-theory-building,jansen-bosch-2005,leanarchitect-2026,composition-run-2026-12-07

About
: a-program-composition

Material
: research/a-program-composition/2026-12-07/


<a id="one-offs-in-our-records"></a>
### one-offs-in-our-records

Date
: 2026-12-07

Brief
: 27 one-offs read off three bases: 22 with a counted cost, 17 of 22 paid by others than their maker; 12 have no guard today, 9 only a written practice, 3 a hook

Question
: Which acts in our records were one-offs - no owner, no end, no record - what did each cost later, who paid, what replaced it, and what stops it now?

Found
: Read at origin/main of ideal-agent, linux-phone-oco/docs and rust-ide-one, plus a live measure on grig (tad q one-offs). 27 cases from 2026-11-10 to 2026-12-07, by kind: experiment-left 9, manual-fix 7, hand-moved-value 4, copied-snippet 3, uncommitted-work 2, script 1, temporary-workaround 1. 22 have a cost the record counts: walleye #1416 stalled 122 minutes; twelve yes loops held every thread 4.5 hours; /tmp filled twice (98%, then 100% with 13.3 GB of five ended scratchpads); 91 GB of build dirs over 282 runs; 9 of 13 clones off main; 54 release runs failed unheard; 15 hours on a retired route lost z3 and z5b; nix gc freed 53.1 GiB after the GPU workaround; the author's turn stranded 4 days. Who paid is known for 22; in 17 of them it was someone other than the maker - another lane, the author's hands, the lab machine, the next reader - and in 5 the maker paid too (the builder, the session on duty). 15 are pain rows already (limits-nobody-owns 6, fact-kept-as-copies 5, model-not-askable 2, place-assumed 1, nearest-instruction-wins 1): a one-off is the act that plants those roots. Guards today: hook 3 (shared-clone git writes, stale reads), check 3, practice 9, none 12. Recurrence: where only a practice stood, the one-off came back - /tmp full on 11-19 and again on 12-02, shell logic after practice 21 (109 of 125 files), Zed windows a day after practice 48, the stuck check again on 12-07, the pin-move timer still failed in systemd on 12-07 after its file went. Where a hook stood, it held for what it covers; the stranded turn slipped past because ikb writes are not git writes. Live on 2026-12-07: 47 agent worktrees, 14 older than 3 days, 13 of those with uncommitted changes, 40 with no upstream branch - nobody can say whose they are or when they end.

About
: there-is-no-one-offs

Material
: research/there-is-no-one-offs/2026-12-07/


<a id="what-a-one-off-is"></a>
### what-a-one-off-is

Date
: 2026-12-07

Brief
: A one-off is an act whose effect outlives it with no owner, no end and no record; a try differs only in having all three, declared when it is made

Question
: What is a one-off, what are its kinds, and what separates it from a legitimate try?

Found
: Defined: a change or act whose effect lasts after the act, made with no owner who answers for it, no end at which it falls back or is removed, and no record another can find. It is defined by what reaches others, not by being done once: a scratch command whose effect dies with its session is not one. Eight kinds, as the one_offs table holds them: a script kept by chance, a manual fix to a running machine or clone, a temporary workaround with no end, an experiment left running, a hand edit of a generated or owned file, a value (pin, version, sum) typed by hand, a copied snippet, work left uncommitted where only one session sees it. A legitimate try has the same act and the three things declared at the moment it is made: practice 10's test kernel falls back by boot counting; docs' 2026-11-23-a-try-ends-by-itself runs a try as systemd-run --collect -p RuntimeMaxSec; a WORKAROUND(item) marker names its way out; an expiring feature flag (Hodgson) or a break-glass account (AWS) carries owner, expiry and log. The world agrees in other words: Fowler's snowflake is state reached by unrecorded hand changes; Google's toil is manual work with no enduring value; Cunningham's debt is code that no longer matches what was learned. The three missing things are not equal: no record makes the others unknowable, no end is what accrues the cost, no owner is why nobody pays it down.

Sources
: fowler-snowflake-server,sre-eliminating-toil,cunningham-debt-metaphor-2009,hodgson-feature-toggles

About
: there-is-no-one-offs

Material
: research/there-is-no-one-offs/2026-12-07/


<a id="one-offs-in-the-world"></a>
### one-offs-in-the-world

Date
: 2026-12-07

Brief
: The world measured marked shortcuts, not hand acts: TODOs live a median 18-173 days, many never removed; a forgotten flag and a hand deploy cost Knight 460 million dollars

Question
: How does the world name and measure one-offs, what do they cost, when are they right, and what is the strongest counter-view?

Found
: No field names the one-off itself; its neighbours do. Technical debt (Cunningham 1992, 2009; Fowler's quadrant): the gap between code and what is understood, prudent when deliberate and cheap to carry. Snowflake servers, pets and cattle, immutable infrastructure (Fowler 2012, Bias, Chad Fowler 2013): hand changes make a machine nobody can rebuild - replace, never mutate. Toil (Google SRE, 2016): manual, tactical work with no enduring value, capped at 50%; the automation chapter's ladder starts at a failover script in someone's home directory and calls free-form scripts a cholesterol of debt. Measured, for marked shortcuts in code: self-admitted debt sits in 2.4-31% of files and only 26-64% is ever removed (Potdar and Shihab 2014); removal 40.5-90.6%, 54.4% by its own author, median lifetime 18-173 days (Maldonado et al. 2017); 20-50% of removals were accidental and 8% were said in the commit (Zampetti et al. 2018); 17% of Uber's flags were stale (Piranha 2020). Knight Capital (SEC 2013): code unused since 2003, a reused flag and a hand deploy that missed one of eight servers with no second review - 4 million executions, over 460 million dollars in 45 minutes. Broken windows has qualified support (Leven et al. 2022, 29 developers; Spinellis et al. 2024). When a one-off is right: deliberate and prudent, time-boxed with an expiry (Hodgson's time bombs), owned (Piranha mails the flag's author), recorded (postmortem triggers, logged break-glass), a rung on the way to automation (Slimmon's do-nothing script), meant to be thrown away (Brooks). The counter-view: Chesterton's fence - a one-off may hold knowledge written nowhere else, so tearing it out blind is the same error; Hyrum's law - it gains dependents whatever it was meant to be. Both argue for making it legible, not for forbidding it. Not measured anywhere found: the lifetime of operational one-offs (hand fixes, run-once scripts).

Sources
: cunningham-wycash-1992,cunningham-debt-metaphor-2009,fowler-debt-quadrant,fowler-snowflake-server,bias-pets-vs-cattle,infoq-immutable-servers-2013,sre-eliminating-toil,sre-evolution-of-automation,sre-postmortem-culture,slimmon-do-nothing-scripting,leven-broken-windows-2022,spinellis-broken-windows-2024,chesterton-fence-fsblog,hyrums-law,potdar-shihab-satd-2014,maldonado-satd-removal-2017,zampetti-satd-removal-2018,sec-knight-capital-2013,piranha-uber-2020,hodgson-feature-toggles,aws-break-glass

About
: there-is-no-one-offs

Material
: research/there-is-no-one-offs/2026-12-07/


<a id="the-no-one-offs-claim-weighed"></a>
### the-no-one-offs-claim-weighed

Date
: 2026-12-07

Brief
: The claim holds for what others can reach and is too strong for scratch that dies with its session; and it is not a habit trained away - one-offs came back wherever only a practice stood

Question
: Is the author's claim - one-offs are a destructive habit that costs oneself and others soon after - right as stated, too strong, or too weak?

Found
: Right on cost, for one class: every costly case of the 27 touched something another can reach - a shared clone, the RAM disk, a unit or timer, a loop device, a pin or version others read, a route others follow, a worktree with the only copy of work. Too strong as a ban: docs' 2026-11-18 census counted 97 tracked one-off scripts and 735 loose scratch scripts in 60 scratchpads, most with no recorded cost - those died with their session or grew into tools (build-wdt.sh became the PMIC watchdog series; way-back.sh went into lpoco-health suspend); Slimmon's do-nothing script and Brooks' throw-one-away make the first rough pass a rung, not a sin; Chesterton's fence and Hyrum's law say a one-off can hold knowledge and gain dependents, so blind removal is the same error. Too weak in one word, habit: the record does not show people who would not learn - it shows one-offs recurring after the practice against them was written (/tmp twice, shell logic after practice 21, Zed windows after 48, the stuck check), and holding only where a tool refused them at the moment of the act (the guard on shared-clone git writes). The habit is the tools': nothing asks for an owner and an end when a worktree, a unit, a timer or a pinned value is made. Restated: there are no one-offs on what others can reach - what a run makes that outlives it names its owner and its end when it is made, by the tool that makes it; scratch that dies with the session stays free.

Sources
: chesterton-fence-fsblog,hyrums-law,fowler-debt-quadrant,slimmon-do-nothing-scripting

About
: there-is-no-one-offs

Material
: research/there-is-no-one-offs/2026-12-07/


<a id="there-is-no-one-offs-how-it-stands"></a>
### there-is-no-one-offs-how-it-stands

Date
: 2026-12-07

Brief
: There are no one-offs on what others can reach: decided 2026-12-07 from 27 of our cases and 21 sources; first step, a made worktree names its owner and end (one_off_has_an_owner.rs)

Question
: How does there-is-no-one-offs stand?

Found
: Decided (2026-12-07-no-one-offs-on-what-others-can-reach) on one-offs-in-our-records (27 cases, 22 counted costs, 17 of 22 paid by others than the maker, 12 with no guard, recurrence wherever only a practice stood), what-a-one-off-is (no owner, no end, no record; a try declares all three), one-offs-in-the-world (debt, snowflakes, toil, SATD lifetimes, Knight Capital, Chesterton) and the-no-one-offs-claim-weighed (right for what others can reach, too strong as a ban, and not a habit trained away). Next: a-made-thing-names-its-owner-and-end (rank 1, ideal-agent, failing test one_off_has_an_owner.rs), leftovers-of-2026-12-07-to-their-owners (rank 2). Page: docs/there-is-no-one-offs.md from tad q there-is-no-one-offs.

About
: there-is-no-one-offs


<a id="a-distro-that-speaks-for-itself-2026-12-07"></a>
### a-distro-that-speaks-for-itself-2026-12-07

Date
: 2026-12-07

Brief
: A distro answers by SQL and APIs to those who know where to ask, and in prose to developers; nobody answers what a program would duplicate - one's needs, bindings and drift join into it

Question
: What makes a distro speak for itself to developers, and how does it join one's earlier decisions (needs, actors, os-data, a program's surface)?

Found
: A distro speaks today mostly to those who already know where to ask: Debian's UDD (every package, bug and upload in a public PostgreSQL), sources.debian.org and codesearch, Fedora's packager dashboard, Bodhi and mdapi, Arch's pacman -Qi and JSON API, nixos-option with every option typed, systemd-analyze and its varlink interfaces, osquery (the OS as SQL tables), Repology across 300+ repositories. To a developer it speaks in prose: Debian's UpstreamGuide, DeVault's guides for upstreams, reproducible-builds docs - advice, not a contract a tool checks. What is missing is the question a developer would ask before acting: 'I need zlib, a user, a port, a config file - who on this machine provides each, and what will I duplicate if I bring my own?' Nobody answers it: Fedora's bundled() is declared by the packager, not observed; Debian keeps its embedded-code-copies list by hand; osquery has file and package tables but no relation from a file to a copy of what a package provides.

one already decided the pieces, and this question joins them rather than redoing them: a program declares its needs once, in Rust (2026-12-07-needs-declared-once-made-true-by-their-owners); each is made true by its owner and every need bound to a provider (2026-12-07-an-actor-is-its-needs-bound-and-viewed-by-systemd); the OS's own state is read live from its owners, first through osquery, and drift is a named query (2026-12-07-the-os-is-described-in-tad-which-grows-five-edges, item os-drift-is-a-query); a program's doors are declared with their semantics (2026-12-07-a-surface-is-declared-doors-transport-a-binding). A distro speaks for itself when these answer a developer: the needs the program declares, the provider the distro has for each, and the copies it carries of what the distro provides - the first symptom asked as a query. Measured on the author's machine (CachyOS, 2026-12-07): five Chromium copies, two of them the distro's electron42 and electron43, three carried by claude-desktop, vscodium and winboat (335 MB to 933 MB each).

Sources
: debian-udd,debian-upstream-guide,devault-downstreams-2021,osquery-readme,repology-api,fedora-bundling-policy,debian-policy-manual

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="one-system-with-options-and-who-tried-2026-12-07"></a>
### one-system-with-options-and-who-tried-2026-12-07

Date
: 2026-12-07

Brief
: Many saw it: whole systems (Nix, Guix, Plan 9, systemd) and contracts (Debian Policy, os-release); thin contracts spread, the LSB died; options of one base cost upkeep

Question
: Who saw this and what did they do; what does 'one system, preferences as options' look like where it exists and what does it cost; what is the case for diversity?

Found
: Many saw it; most answered by building one more whole system, fewer by a contract between systems. Whole systems: Nix and NixOS (Dolstra 2006, 2010: a package a pure function of its inputs, the OS one option tree), Guix (the Nix model in Scheme, built from a seed of a few hundred bytes), Plan 9 and Oberon (one coherent design, stopped by no ecosystem of applications and drivers), systemd (one plumbing layer to remove needless differences; its backlash: Debian's init votes, Devuan). Contracts: the Debian Policy Manual (FHS, maintainer scripts, 4.13 embedded code copies - use the system's copy), Fedora's bundling rule (forbidden 2006-2009, allowed since 2015 when the packager declares Provides: bundled(...)), the kernel's 'we do not break userspace', and the freedesktop files - os-release, XDG, Desktop Entry, AppStream. The thin contracts that ask little spread; the thick one, the LSB (binary compatibility around RPM), died in 2015 because nobody shipped against it. Torvalds at DebConf14: no binary can be built 'for Linux', only per distro release. The fight is live: Fedora's Go packages vendored by default from F43 (2025), Rust still one package per crate in Fedora and Debian; a Debian developer leaving over slow uploads and many parallel ways (Stapelberg 2019); DeVault asking developers to let distros do their job.

One system with preferences as options exists at four depths: NixOS modules (26,194 typed options on nixos-unstable, observed 2026-12-07; 25.11 added 1,778 and removed 807), Gentoo USE flags (options at build; the binary host covers defaults only), images layered on one base (Fedora Atomic, Universal Blue's Bluefin and Bazzite), and derivatives that rebuild a base (Ubuntu flavours, Fedora spins, CachyOS, EndeavourOS and Manjaro on Arch, at least 91 Debian derivatives in 2019). Each pays the same: someone keeps every option, combinations cannot all be tested, and the option layer becomes a language of its own (errors only at evaluation, poor messages - dream2nix 2022); NixOS moved to one typed settings per program (RFC 42) because one option per setting grows without end.

The case for diversity is real: one dominant system is one failure mode for all (Geer et al. 2003); experiments fed back (the Arch Wiki read by all, ChromeOS built with Portage, Clear Linux's tuning living on in CachyOS); a fork is how a community leaves when governance fails (LibreOffice, Devuan). The xz backdoor cut both ways: it came in through a distro-specific patch, and Arch's unpatched sshd was not open. The duplicated effort is real too: about 1,000 uploading Debian Developers, 22 Arch developers and 70 package maintainers (observed 2026-12-07), each team repackaging much the same upstreams. Resolution: diversity of tastes is worth keeping as options and experiments; diversity of contracts is the waste - the skins over one semantics of a-program-composition, at the scale of distros.

Sources
: dolstra-thesis,nixos-jfp-2010,guix-full-source-bootstrap,plan9-1995,project-oberon,poettering-biggest-myths,debian-policy-manual,fedora-bundling-policy,lwn-fedora-go-vendoring-2025,lwn-packaging-rust-fedora-2022,lwn-debian-vendoring-2021,stapelberg-debian-2019,devault-let-distros-2021,torvalds-no-userspace-break-2012,hertzog-distributing-apps-2014,freedesktop-os-release,lsb-wikipedia,appstream-docs,search-nixos-options-2026,dream2nix-module-problems-2022,gentoo-use-flags,universal-blue,debian-derivatives-census,geer-cyberinsecurity-2003,xz-backdoor-2024,debian-nm-stats,arch-people

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="symptoms-of-the-mess-2026-12-07"></a>
### symptoms-of-the-mess-2026-12-07

Date
: 2026-12-07

Brief
: 13 symptoms with evidence and measures: 8 point to a missing contract, 3 to incentive, 1 to ignorance, 1 to real need; who pays is almost never who chose

Question
: What are the symptoms of software bloat and mess, each explained with evidence and a measure on our machine where one can be taken; what does each cost, who pays, and which cause does its evidence point to?

Found
: Thirteen symptoms, each a row (tad q symptoms) with its evidence, a measure on the author's CachyOS machine where one could be taken (2026-12-07), its cost, who pays, and the cause its evidence points to, read per symptom: 8 point to a missing contract between layers (duplicated libraries, language managers beside the distro, containers around it, version drift, config formats, init scripts per distro, one program packaged N ways, copies invisible to tools), 3 to incentive (curl | sh, size growth, unowned critical dependencies), 1 to ignorance of the ground (one-off scripts writing /usr), 1 to a real need (the number of distributions: tastes and experiments are real; the waste is that each brings its own contract). In most symptoms the people who go around the distro know the ground well - Torvalds, PEP 668's distro authors, Flatpak's, Go's and Rust's - and go around it on purpose because no contract holds steady. The machine shows it plainly: five Chromium copies (two the distro's electron42 and electron43, three carried by applications, 335 to 933 MB each), 828 crates in 1,197 versions in one cargo registry (syn in 11), serde compiled 17 times across 47 target trees of 13 GB, nine config syntaxes in /etc plus 213 files with no extension, 662 systemd units against 1 init script - the one place a contract removed the duplication. Who pays is almost never who chose: security teams and users pay for copies and drift, distro maintainers for unbundling and N-way packaging, application developers for N targets. Not known yet: Repology's per-project counts (unreachable that day), the disk cost of duplicated Flatpak runtimes, a count of make install damage, the exact number of init scripts per daemon before systemd.

Sources
: debian-embedded-code-copies,cve-2002-0059-zlib,lwn-apt-rust-2025,pep-668,zimmermann-npm-2019,left-pad-2016,npm-event-stream-2018,varda-curl-bash-2015,flatpak-introduction,flatkill,shu-docker-hub-2017,cargo-resolver-docs,yin-config-errors-2011,fedora-devel-unit-files-2010,debian-initsystem-debate,distrowatch-2024,prokopov-disenchantment-2018,electron-size-issue-2003,wirth-lean-software-1995

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="the-split-or-the-missing-contract-2026-12-07"></a>
### the-split-or-the-missing-contract-2026-12-07

Date
: 2026-12-07

Brief
: The split of responsibilities is real but not the root: abstraction fails where the seam has no checked contract; every cure that worked was a contract, not teaching

Question
: Is the separation of responsibilities the cause of software's mess, or a necessary division of labour whose fault is missing contracts between layers? Where does abstraction help, and where does it become ignorance of the ground?

Found
: The split of responsibilities is real and it shapes the software: systems copy the talk of the people who make them (Conway 1968; tested by MacCormack, Rusnak and Baldwin 2012), and on Windows Vista where ownership was diluted across a seam predicted failures better than any code metric (Nagappan 2008). But the evidence fits the counter-thesis better as the root: abstraction works where the seam carries a declared, checked contract, and turns into ignorance of the ground where it carries none. Every author of abstraction meant a contract - Parnas 1972 hides a decision behind an exactly specified interface; Dijkstra: abstraction makes a level where one is absolutely precise, never vague; Kiczales: the choices clients need belong in a second interface. Where the contract is vague or tolerant, bugs harden into the specification (RFC 9413, Hyrum's law); where cost is hidden, it is paid unseen (Muratori 2023: 10-20x).

The test that decides it: in every case found, the cure that worked was a contract made checkable, not a teaching campaign - Bazel refusing undeclared deps (Seo 2014: 53-65% of Google's build failures were undeclared uses, caught because declared), Nix making undeclared dependencies unusable (Dolstra 2006), PEP 668 (the distro says the environment is its own and pip refuses), semver with API checkers (Ochoa 2022: non-major breaks fell from 67.7% to 16% in 13 years). Specialisation itself reduced harm where it had an owner: projects with build experts cut build upkeep from 27/44% to 22/24% (McIntosh 2011). Even the author's allies cure by contract: Muratori's thirty-million-line fix is a hardware interface; Kay's STEPS a language per layer; Wirth's a discipline and a cost signal. Copying code is common and developers say they would use a manager for it if offered (Jahanshahi 2025) - vendoring as a workaround of a missing tool. Dependency solving is NP-complete (Abate 2020): partly hard in itself.

Where the author is right: knowing nothing of the ground, and being praised for it, removes the people who would notice a contract is missing (Blow 2019, Spolsky: abstractions save working time, not learning time; Smith himself warned that a narrow trade makes a man ignorant and prescribed general education beside the division, not its end); 69% of developers did not know their dependencies were vulnerable (Kula 2018) - ignorance, but from no signal at the boundary. Every developer knowing every layer is not feasible at 30 million lines (Hayek: knowledge is dispersed and coordinated by signals that carry only what each needs); Oberon reached a whole one person can know by refusing hardware variety and features. The defensible demand is one layer down, well enough to read what leaks.

Verdict: the cause is the split without a contract at its seam - between a program and the OS or distro nothing declares what the program needs, which files it writes, which services, users and sockets it makes, which config it reads, and nothing refuses it when it does not. Not knowing the ground is how that gap shows. Who pays: without contracts, users, operators and distro packagers (who reverse-engineer what was never declared), the app developer least; with every developer knowing every layer, the developers; with declared contracts, the layer's owner once and forever (Hyrum), each developer a small declaration. Not known yet: no study measures developers' knowledge of Linux, packaging or services, nor ties a developer's breadth to packaging quality; Blow's thesis is untested in software.

Sources
: smith-wealth-of-nations-v,hayek-1945-econlib,conway-committees-1968,colfer-baldwin-mirroring-2016,nagappan-org-structure-2008,brooks-no-silver-bullet,parnas-criteria-1972,dijkstra-humble-programmer,spolsky-leaky,kiczales-open-implementation,ousterhout-philosophy,wirth-lean-software-1995,project-oberon,vpri-steps-2012,muratori-thirty-million-lines,muratori-clean-code-2023,blow-collapse-2019,hyrums-law,rfc-9413-robust-protocols,ochoa-semver-2022,lehman-laws-1980,mcintosh-build-maintenance-2011,seo-google-build-errors-2014,kula-dependency-updates-2018,jahanshahi-copy-reuse-2025,abate-dependency-solving-2020,dolstra-thesis,pep-668

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="a-shared-view-across-layers-2026-12-07"></a>
### a-shared-view-across-layers-2026-12-07

Date
: 2026-12-07

Brief
: A shared view is the need people name first and lets work cross layers; it made work flow back by default only under one owner - elsewhere acceptance stays at the owner's gate

Question
: Is 'no one can hold it all' a sign of a missing shared view of the whole and its relations; who built one, and did it let people move across layers and make their work accumulate into the whole by default?

Found
: The author's sharpened thesis (turn 2026-12-07-161054-idea-koyaanisqatsi): "no one can hold it all" is a sign of a missing shared view - one console of the whole knowledge and its relations - with which every actor sees the others' needs and responsibilities, moves across layers, and whose work along the way accumulates into the whole by default. Tested against those who built such a view.

The need is real and it is mostly about people: 1,000 Microsoft engineers asked for who the engineers of a feature are (83%), an expert (67%), where another team's code lives (64%), who their change affects (57%) (Codebook 2010); 45 of the 58 barriers newcomers meet are about finding their way - orientation, where to start, docs, environment - and 13 about how they are received (Steinmacher 2015). A view answers the 45. Views exist at scale: Google's one repository read by all (2 billion lines, visibility its users' main reason to prefer it), the kernel's MAINTAINERS (2,116 maintainers, 145 areas orphaned) with lore and Elixir, Debian's whole source searchable with each patch's forwarding status in UDD, nixpkgs as one repository for every ecosystem (83,527 pull requests merged in 2025), Software Heritage's graph of 27 billion files.

But a view alone did not make work flow back by default anywhere outside one owner. Google does it with one owner, one licence, one test system and global approvers who may skip a team's review. Debian, with its whole source one view, forwarded 9% of its 72,279 patches (64% not forwarded). Kernel acceptance is about a third, predicted by the sender's track record, slower the more subsystems a patch crosses (Jiang 2013). Awareness of dependencies helped coordination in firms but showed no relation to bugs or churn in 25 open projects (Mauerer 2021). Where accumulation was made the default - Wikipedia - the gate moved to reverting after the fact, and rejection drove newcomers away (Halfaker 2013). The jump in kernel newcomers (613 in 7.2) came with LLMs, not with a new view. Android's out-of-tree half of device kernels was cured by a contract at the seam (GKI's stable module interface) and upstream-first, not by visibility.

Verdict on the sharpened thesis: right that the view is missing and that its absence is structural, not cultural - knowledge of the ground is unequally held because nothing holds it in one place, and the first-order need people state is the view. And the view and the contract are one thing seen twice: a contract says what crosses one seam; the view is all the contracts and owners joined, so anyone can ask any seam. What the view does not give is acceptance into another's whole: that stays at the owner's gate - review attention, trust in the sender, one owner and one licence on both sides.

Sources
: begel-codebook-2010,steinmacher-barriers-2015,potvin-google-monorepo-2016,jaspan-monorepo-2018,linux-maintainers-file,debian-udd-patches,jiang-will-my-patch-2013,mauerer-stc-2021,halfaker-rise-decline-2013,lwn-7-2-stats,android-gki

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="linux-phone-oco-as-a-case-2026-12-07"></a>
### linux-phone-oco-as-a-case-2026-12-07

Date
: 2026-12-07

Brief
: linux-phone-oco: one base let work cross six layers and twenty places; 8 of 11 items landed in our tools, 1 of 34 in the world's; 20 unsent wait on the author

Question
: In the author's own case, linux-phone-oco, how many outside projects did the work touch, what accumulated back, what is carried, and what does the rest wait on?

Found
: linux-phone-oco, read through its own memory (repository docs, queries upstreaming-counts, upstreams, carried, at origin/main 053404b, 2026-12-07; material linux-phone-oco-upstreaming.txt). The case the author names: the goal is a working phone, and on the way the work touched 20 places - 9 kernel lists and trees (linux-arm-msm, dri-devel, linux-input, linux-pm, linux-scsi, linux-sound, linux-watchdog, sm7150-mainline, and the fork that carries them), alsa-ucm-conf, Alpine's aports, Nura's pmaports, kmscon, sxmo, and our own tools (ideal-agent, idealkb, git-rhizoid, device-template). Six layers: device tree and drivers in the kernel, sound configuration, distro packaging, the console, the phone shell, and the tools that hold it all. One base holds every record of every place, each upstream with its address and how it takes contributions, each item with what it waits on - a shared view of the whole, and agents did cross layers through it.

What accumulated where. Into the base: everything, by default - each step a record. Into our own tools: 8 of 11 items landed (ideal-agent, idealkb), where the review is ours and the view is shared. Into the world's projects: of 34 items, 2 were sent - one landed in sxmo-utils (2026-11-17), one is under review in kmscon (sent 2026-12-02); 26 are drafts never sent, 2 held, 3 withdrawn, 1 superseded. 22 topics are carried in our forks (fork-linux 18, fork-sxmo-utils 3, one held) and the phone is built from them: nothing waits on an upstream to work. What the unsent wait on: 20 of 31 name the author - his word, his authorship and sign-off, his go - and most of the rest a proven tag on the device. The closed doors are not technical: SourceHut's terms forbid LLM-written content since 2026-09-10, so sxmo's list took the 3 withdrawn patches off; Nura (postmarketOS until 2026-09-27) and Gentoo ban AI-made contributions; the kernel, Debian, Fedora and nixpkgs take AI-assisted work under a human's sign-off (giving-back-by-distro, 2026-11-19). Licences were decided once and are declared per path (2026-11-19-licences-for-our-repositories: code MIT OR Apache-2.0, device trees GPL-2.0-only OR BSD-2-Clause, data CC-BY-SA-4.0, third-party code its own).

So the measured case says: a shared view did let the work cross six layers and twenty places, and did make accumulation the default - inside the commons that shares the view. Toward projects outside it, accumulation is still opt-in at their gate, and the gate that holds most of our work today is our own: a person's sign-off.

Sources
: sourcehut-terms

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="rhizome-and-the-three-blockers-2026-12-07"></a>
### rhizome-and-the-three-blockers-2026-12-07

Date
: 2026-12-07

Brief
: Rhizoid, the rhizome's present-day moment, eliminates waiting on upstream (22 topics carried), moves acceptance and review (20 unsent wait on one sign-off), leaves licences

Question
: Does the rhizome's concept - topics carried in owned forks, tags, following upstream - eliminate, move or leave the blockers of contributing by default: upstream acceptance, licences, the cost of review?

Found
: Named apart after the author's turn 2026-12-07-162520-idea-koyaanisqatsi: rhizoid is the git tool that carries topics today, a lesser, present-day moment of the rhizome; the rhizome is his vision - one shared, mergeable soup of nodes inside ONE, shared over DHT or torrent. What follows measures rhizoid; the rhizome is weighed against licences in rhizome-and-licences-2026-12-07. The author's answer to the three blockers of contributing by default (turn 2026-12-07-161726-idea-koyaanisqatsi): the rhizome's concept eliminates them. Read from git-rhizoid's own base and measured on linux-phone-oco, each blocker plainly:

Upstream acceptance - eliminated as a wait, moved as a cost. A cutting is an owned fork; our changes are topics assembled onto each new base (rhizoid assemble, rerere shared), a topic upstream rejected stays carried and names its item, and the patch branch against the tracking branch is a clean patch any upstream can take (git-rhizoid design log; the author's 2026-12-03 turn in rust-ide-one: "why do we need to wait on anything?"). Measured: 22 topics carried in linux-phone-oco's forks and the phone is built from them; nothing waits on an upstream to work. What does not go away: the work reaches the world's whole only when the upstream takes it (1 of 34 so far), and each carried topic costs at every rebase - Android's device kernels carried up to half their code out of tree with fixes up to 18 months late until a stable interface and upstream-first cured it (GKI); Desaulniers 2023 models the cost as rebases times conflict. Rhizoid lowers that cost (assemble, rerere, carried apart from on-its-way in status), it does not remove it.

Licences - left, made declared. A licence travels with the code; carrying it changes nothing (Pfeiffer 2022: incompatibilities 2.3% of Cargo to 20.8% of PyPI). What linux-phone-oco did is declare them once per path (2026-11-19-licences-for-our-repositories) and per upstream how it takes work. The walls actually met were not licences but terms: SourceHut forbids LLM-written content since 2026-09-10, so sxmo's list took our 3 patches off; Nura and Gentoo ban AI-made work; the kernel, Debian, Fedora and nixpkgs take it under a human's sign-off. A fork carries such work for us; it does not make it the whole's.

Review - moved, and today it waits on us. Topics are small reviewable units, reviewed once and carried; within the commons that shares the view and the review (ideal-agent, idealkb) 8 of 11 items landed. Toward the world, review is done twice - ours, then the upstream's (Rigby and Bird 2013: about two reviewers a change; the kernel's about 1.3 responses a patch). Measured: 20 of the 31 unsent items in linux-phone-oco wait on the author's word, authorship or sign-off - the Developer Certificate of Origin and the AI policies put one human in the loop of every give-back, and that human is the narrowest gate.

So rhizoid eliminates waiting, and makes give-back a tracked default rather than a forgotten one (every carried topic an item with a state and an end); it moves acceptance and review to where they can be done in their own time; it leaves licences and terms, declared instead of discovered late. "Contributes by default" holds inside the commons; toward the world it becomes "offered by default, accepted at the owner's gate".

Sources
: git-rhizoid-design-log,android-gki,desaulniers-forking-not-free-2023,pfeiffer-licence-incompat-2022,sourcehut-terms,rigby-bird-review-2013,jiang-will-my-patch-2013,debian-udd-patches

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="the-rhizome-reads-the-same-cause-2026-12-07"></a>
### the-rhizome-reads-the-same-cause-2026-12-07

Date
: 2026-12-07

Brief
: The rhizome's own texts read the same symptoms and name the cause as identity by name: a computed fingerprint is a contract nobody writes; it challenges declared needs

Question
: What do the rhizome's own texts (the gist, rhizome-oco/rhizome) say of software's mess and its cause, and how does that meet this research's verdict and one's decisions?

Found
: The rhizome is what its own texts say - the author's gist (Rhizome-1.md, 2026-08-01) and the rhizome-oco/rhizome repository (manifesto, roadmap, 26 concepts); his later lines about a shared soup over DHT or torrent and the end of licences are, in his own words, speculations (turn 2026-12-07-162714-idea-koyaanisqatsi). Rhizoid is the present-day git tool, named in its own base as "resembles a rhizome, simpler" (git-rhizoid session log, name-chosen-rhizoid).

The rhizome reads the same symptoms this research counted - a private browser engine in each of five apps, 80% redundant by arithmetic; node_modules and Rust build folders per project; a gigabyte base image per service; registries re-serving near-identical bytes - and names its own cause: things are identified by a name a human chose, versions describe whole components too coarsely, boundaries are walls, and isolation is the default. Its history matches this research's finding that the duplication is not carelessness: shared libraries failed on name-identified versions (DLL hell), so the industry consciously chose bundling as the lesser evil. Its cure is one move - replace a guess with a calculation: identity by a fingerprint of a thing's structure and everything beneath it, the closure of what is used instead of the package, a change as a divergence that disturbs nobody, no version numbers.

Against this research's verdict: it agrees that the people who duplicate are not ignorant - they chose duplication because sharing had no safe identity. It sharpens "a missing contract" into "a missing identity": a content fingerprint is a contract nobody has to write or keep, because it is computed. It also challenges one of one's own decisions: needs declared once (2026-12-07-needs-declared-once-made-true-by-their-owners) is, in the rhizome's table, a guess from a declared list, where the rhizome computes what a thing needs by following actual use. The two meet where a declaration can be checked against the computed use - the declared need as the contract with the distro, the computed closure as its proof - and that meeting is open, not settled here.

Sources
: rhizome-gist,rhizome-manifesto,git-rhizoid-design-log

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="rhizome-and-licences-2026-12-07"></a>
### rhizome-and-licences-2026-12-07

Date
: 2026-12-07

Brief
: Now, code is all-rights-reserved by default and 0BSD is the vision's nearest form; licence lines already shrink to one SPDX line or one row of data; no licences needs the law changed

Question
: The author's vision: licences obsolete, dead weight in one shared mergeable system. What does the world know about licence-free sharing, licences in content-addressed systems, and what stands today?

Found
: The author's vision (turn 2026-12-07-162520-idea-koyaanisqatsi, his speculation by his own word, 2026-12-07-162714): licences are an obsolete remnant and bloat; in one shared system where any snapshot merges with any other on demand, licence lines do nothing and drop out as dead weight; he chose 0BSD only so that all-rights-reserved is not assumed by default. Recorded as his vision, not argued away; the world's knowledge set beside it, so the line between now and the vision is plain.

Now. Under the Berne Convention (181 states) protection needs no formality: code is all-rights-reserved the moment it is written, and without a licence others may only look (GitHub: view and fork). So today a licence line is the only thing that grants permission - which is exactly why 0BSD is needed now: it is the vision's nearest present-day form. 0BSD grants everything with no conditions, not even keeping the notice, and waives nothing, so it does not depend on whether a jurisdiction accepts a waiver. The waiving instruments fall short somewhere: public-domain dedication fails where copyright cannot be given up (German UrhG section 29, moral rights); CC0 falls back to a licence and keeps patents (so Fedora took it for content, not code, 2022); the Unlicense and the WTFPL carry no patent clause, the WTFPL no disclaimer; SQLite, public domain, sells a Warranty of Title for countries that do not recognise it. Copyleft is copyright turned around (Stallman 1998) - an answer to the default, not to sharing.

Licence lines as weight - the author's point, measured: the kernel replaced licence boilerplate (about 11-15 lines a file) by one SPDX line in reviewed batches from 2017; on Linux 7.3, 80,514 of 96,080 files carry the one line and 1,059 still the old text (counted 2026-12-07). In content-addressed wholes the licence already moves out of the content: Software Heritage keeps every licence file as data with its detected SPDX id, enforced nowhere; Unison, which addresses definitions by their content's hash, holds a licence as one term at a project's root, beside the definitions. That is the step between: the licence as one row of data beside the content, never a string propagated through files.

The vision would need: the default turned round in law (no jurisdiction found moving there - Berne binds 181 states); patents and trademarks waived or gone (no copyright instrument touches them); moral rights, which droit d'auteur countries do not let anyone waive. The rhizome's own texts (gist, manifesto) say nothing of licences; nothing in them needs one, and nothing in them removes the law around them.

Sources
: berne-convention-summary,choosealicense-no-permission,osi-0bsd-rename-2018,cc0-legalcode,lwn-fedora-cc0-2022,german-urhg,sqlite-copyright,fsf-pragmatic-idealism,lwn-kernel-spdx-2017,swh-license-dataset-2023,unison-author-license,rhizome-gist

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="browsers-and-vms-moved-the-cause-up-2026-12-07"></a>
### browsers-and-vms-moved-the-cause-up-2026-12-07

Date
: 2026-12-07

Brief
: Browsers, VMs, Electron, containers each contracted the seam below and left their own open: the cause moved up; the web platform escaped, npm and bundled runtimes carried it

Question
: Did browsers, VMs (JVM, CLR), Electron and containers reinvent the OS around its problems and carry the same cause - no contract at the seam - into new layers, so the web now pays the same symptoms?

Found
: The author's thesis (turn 2026-12-07-172118-idea-koyaanisqatsi): browsers, VMs, Electron and containers each reinvented the OS to go around its problems, kept the same cause - shared state and memory with no contract at the seam - and so postponed the debt, which the web now pays in countless frameworks, libraries and packages: the same disease in more layers.

Tested, it holds once narrowed: each layer made a strong contract at the seam below it and left its own new seam open; the disease moved up a layer, it did not pass through unchanged. Java named OS fragmentation and answered with a contract, portable bytecode - then left the classpath open (JAR hell, shading; log4shell: about 65% of log4j copies in Maven Central were classes copied into other JARs, 30% of those undeclared), contracted only in 2017 by the module system. The CLR named DLL hell exactly and answered with a contract on identity (strong names) - the pain moved to developers. Docker named environment drift and leaned on the one Linux promise that holds (the system call ABI) - then bundled the whole userland in an opaque image. Electron named the cost of three native toolkits and ships one Chromium per app. Netscape and ChromeOS named a market and a platform, not a fault.

One layer up, measured: npm holds about 4.33 million packages (October 2026); an average package trusts 79 others; 16.8% are trivial and is-number alone is downloaded 240 million times a week (week of 2026-11-30); the resolver duplicates where an optimal one would not in 21% of cases; 44% of breaks that hit clients came in minor or patch releases. The median mobile page carries 558 KB of JavaScript (+55% since 2019), 44% of it unused, core-js on 41% of pages and legacy JavaScript on 67%, flat since 2022; polyfill.io, a workaround for platform lag, injected malware into over 100,000 sites in 2024. On the author's machine (2026-12-07, measures-web-layer.txt): eight browser engines on disk - six Chromium (electron42, electron43, claude-desktop, vscodium, winboat, Qt WebEngine), one Gecko, one WebKit; one web frontend (osctrl's) pulls 520 packages in 478 MB with 10 names in two versions; one JDK, one .NET runtime.

The counter-evidence is the web platform itself: HTML, DOM and ECMAScript with 'support existing content' (W3C; flatten renamed flat rather than break MooTools sites) and Interop (29% to 97% passing in every engine in 2025) make one of the strongest compatibility contracts known, the peer of the kernel's userspace rule. So the browser is not a front end with no backend contract: it has a strong contract downward and none sideways, between application packages - no standard library, unchecked semver, no shared identity. The one symptom found in every layer that carried the cause is the bundled copy with no identity: a Chromium per app, shaded log4j, a container's libraries, duplicates in node_modules. WebAssembly's component model (WIT, capabilities, WASI 0.2 in 2024) is the first layer that starts with a contract at its own seam; not yet proven at scale.

Sources
: sun-java-platform-paper,dotnet-side-by-side,chromeos-2009,electron-docs,docker-what-container,wasi-0-2,socket-npm-count,zimmermann-npm-2019,abdalkareem-trivial-2017,maxnpm-2023,venturini-npm-breaks,web-almanac-2024-js,sansec-polyfill-2024,jep-261-modules,jfrog-log4shell,w3c-html-design-principles,interop-2026-launch,site-isolation-2019

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="a-natural-layer-has-a-transparent-seam-2026-12-07"></a>
### a-natural-layer-has-a-transparent-seam-2026-12-07

Date
: 2026-12-07

Brief
: A layer is natural when its seam can be printed, asked, stepped through and adds a contract; a layer that works around a fault below fails the last and is bloat

Question
: When is a layer natural and when is it bloat - as a check one can apply to the browser and VM layers and to a program's composition layers - and can the later cost of cleaning up be measured?

Found
: The author's test (turn 2026-12-07-172443-idea-koyaanisqatsi): some layers are natural, cured with a transparent seam; many are bloat - added to simplify, abstract, ease use - which turn into a delayed debt, and cleaning up later costs more than curing it at the layer where it occurred.

Made a criterion of four checks a layer passes or fails, each something one can do: (1) print - its form can be shown as it is (every layer of a-program-composition has a real output, from tokens to MIR to machine code); (2) ask - it answers questions in a declared shape, not by parsing text; (3) step - one can go down to the layer below and back (spans, debug info, source maps, the dependency below named); (4) add, not hide - it adds a contract at its seam and keeps the contract of the layer below reachable; a layer that works around a fault below leaves the fault there and hides it. A layer passing all four is natural; a layer failing the fourth is bloat however much it simplifies.

Applied: rustc's MIR, LLVM IR, ELF with ld.so, the JVM's bytecode, the CLR's strong names and the web platform pass all four (each printable - -Z unpretty=mir, --emit=llvm-ir, readelf, javap, the devtools; each with a specification; each steppable). npm's package layer fails ask and add (semver unchecked, duplicates, no standard library: is-number); Electron fails add (one runtime per app hides which Chromium and its fixes); a container image passes print but fails add (it freezes the userland's drift instead of curing it); polyfills were natural while the platform lagged and turn bloat once it closes (67% of pages still ship legacy JavaScript); the classpath failed add until the module system. The WebAssembly component model is built to pass all four; not yet measured.

The world's views agree on the line: Spolsky - every abstraction leaks, saving working time but not learning time (step fails where the leak is hidden); Kiczales - the choices clients need belong in a second interface (add, not hide); Gabriel's 'worse is better' - the layer that works around spreads first and its debt comes later; Wirth - features without a cost signal; the end-to-end argument (Saltzer, Reed, Clark 1984) - a function belongs where the knowledge to cure it is, a lower or higher layer only as a performance help; Muratori - the cost hidden by a layer is paid unseen (10-20x).

Cleaning up later, measured: in the world, the kernel's licence boilerplate took reviewed batches from 2017 to replace (1,059 files still hold it on Linux 7.3); Java's classpath took 22 years to get a module system; Android's out-of-tree half took GKI; log4shell sent the world hunting copies nobody had an inventory of. In our own records the one-offs research holds the cases (tad q one-offs; docs/there-is-no-one-offs.md): an organisation setting left by hand cost 54 failed release runs over two days, a watcher restarted by hand nine times in a day, nine of thirteen clones left off main - each a workaround at the wrong layer, paid later by someone else.

Sources
: spolsky-leaky,kiczales-open-implementation,gabriel-worse-is-better,wirth-lean-software-1995,saltzer-end-to-end-1984,muratori-clean-code-2023,lwn-kernel-spdx-2017,jep-261-modules,android-gki,jfrog-log4shell,web-almanac-2024-js

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="state-and-action-is-the-floor-2026-12-07"></a>
### state-and-action-is-the-floor-2026-12-07

Date
: 2026-12-07

Brief
: State and action is one of two equivalent floors (Turing, actors, Lamport, Gurevich; lambda calculus the other) and the fitting one for one: rows are state, programs actions

Question
: Is all computing state and action - an action alters state, state holds the next action, as in Turing's machine - the floor of everything above, and how does it tie to the composition and idea layers?

Found
: The author's claim (turn 2026-12-07-174755-idea-koyaanisqatsi): all computing comes down to state and action - an action alters state, state contains the next action - as in Turing's first machine; that is the bottom floor of all of it.

It holds as one of two equivalent floors. Turing 1936: a configuration (state and scanned symbol) is mapped by the table to an action and the next state; strictly the table holds the next action, and 'state holds the next action' is true of the universal machine and every stored-program computer, where the table is on the tape. The finite case is Mealy and Moore machines; the actor model (Hewitt 1973) says it in the author's own form - a message is an action and an actor's reply includes the behaviour it takes next. Lamport (2008) argues every programming language describes a state machine and TLA+ writes a behaviour as a sequence of states and an action as a relation between one and the next; Schneider (1990) makes it engineering - the same commands in the same order give the same state; Gurevich (2000) proves every sequential algorithm at any level of abstraction is an abstract state machine. Event sourcing stores the actions and derives the state as their fold; Elm and Redux build interfaces directly on (state, action) to state. The other floor is Church's lambda calculus - reduction with no state - which computes the same functions (Church-Turing), and each floor can describe the other (Plotkin: reduction is a transition system). What neither single machine says is who sends what to whom: the actor and process models add it, and for one that is the seams.

For one, state and action is the fitting floor: one is the machine as one typed system of related data - the rows are state, programs are actions over them. Gurevich gives the layering: each layer of a-program-composition is a state machine at its own level, refining the one above, down to the CPU's own. The idea parts map onto it: procedure is the action (held nowhere as a row today), instance and part are the state, specification and invariant the predicate on states, the test a check of a behaviour; realised-by links the action to the Rust that performs it.

Sources
: turing-1936,hewitt-actors-1973,lamport-clocks,schneider-state-machine-1990,lamport-computation-state-machines-2008,gurevich-asm-2000,fowler-event-sourcing,elm-architecture,church-1936

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="communication-opt-in-and-the-flow-2026-12-07"></a>
### communication-opt-in-and-the-flow-2026-12-07

Date
: 2026-12-07

Brief
: Defaults decide what is sent, not what lands: the cause is a seam without a contract crossed opt-in; of the author's flow, trust on a content hash is the narrowest missing join

Question
: Is opt-in communication, rather than default with opt-out, a cause of the mess; and which steps of the author's pictured flow - need, search, graph, review, absorb, serve back, branch - exist, joined or apart, and which is the narrowest gap?

Found
: The author's restated cause (turn 2026-12-07-174755-idea-koyaanisqatsi): the miscommunication and bloat come from communication being opt-in instead of the default with an opt-out. And his picture of the cure in the rhizome (his picture, as before): navigate one's needs as states and see a gap; one step away, fuzzy-search others' rhizomes for a similar need; see that need's graph from the idea layer down to bytes; review it, see who uses it and their signatures; absorb it and tweak it; serve back what belongs to the original's scope; what differs becomes a branch on the shared base, servable in turn.

Defaults decide what is sent. Opt-out consent was 82% against 42% opt-in in Johnson and Goldstein's experiment (2003); automatic enrolment raised pension participation and people kept the default rate (Madrian and Shea 2001). In software: Debian makes the Forwarded field optional (DEP-3) and 9% of its 72,279 patches are marked forwarded; popularity-contest defaults to no; Go's module mirror and checksum database share every public fetch by default and held; nixpkgs' update bot and the Debian Janitor open changes unasked; upstream-first policies make forwarding the rule. The rhizome's own gist says it in its words: connection should be the default, isolation the declared exception. But defaults move what is sent more than what lands - donations rose much less than consent (Johnson and Goldstein's follow-up); a send-by-default with no gate on the receiving side swamps or poisons it (Hacktoberfest's spam pull requests, 2020; the SKS keyservers, where anyone could append and nothing could be removed, poisoned in 2019); an opt-out of collecting draws backlash (Go's telemetry went opt-in, 2023). So the cause restated is two halves of one: the seam has no contract, and crossing it is opt-in. Sending by default works where receiving is cheap - one owner, or a content-addressed graph where an offer never taken costs nothing to keep.

The flow against what exists. Navigate needs and see a gap: Nix closures, nix why-depends; one's own what-would-i-duplicate (open) - a typed view of needs, not packages, is built nowhere. Search for a similar need: by name (crates.io, libraries.io), by text (Sourcegraph, grep.app), by content hash (Software Heritage), by type - a need stated formally - in one language (Hoogle, Loogle, Unison's find); across ecosystems by declared need, nowhere. The graph from idea to bytes: in pieces with different identities - deps.dev by package and version, Software Heritage's Merkle graph, Nix's derivation to store path, Unison's definition hash, Lean blueprints idea to code; one graph from idea to bytes, nowhere. Review, users, signatures: deps.dev and GitHub's used-by; sigstore signs digests into a transparency log, cargo-crev publishes signed reviews with a web of trust, cargo-vet shares audits by name; the PGP web of trust declined after the SKS poisoning; trust on a unit smaller than an artifact, nowhere. Absorb and tweak: Unison pull by hash, Nix overlays, cargo's [patch]. Serve back the original's scope: pull requests, patches, the update bots - telling what is in the original's scope from what is local, only a structural diff comes near. A branch on the shared base, servable: Unison branches share every unchanged hash, Git forks share objects, Nix substituters serve any path signed by a trusted key. Joined today: absorb and branch inside Unison; bytes, branch and trust inside Nix; review inside sigstore or crev. Apart: search, graph and trust, each under its own identity - a name, a version, a SWHID, a store path, a hash.

What one already holds: 14 tad bases on the author's machine, 11 with upstream, needs or idea tables (counted 2026-12-07); the idea layer (20 parts, 29 relations) with realised-by-rust-checked open; needs declared once and what-would-i-duplicate; os-data's live read; rhizoid's carried topics, each an upstream item. The narrowest gap that joins the existing parts: trust attached to a content identity - one record saying this content hash was reviewed by this key with this verdict, readable by Nix's substituter trust and by tad. With it, the graph, the review and the branch join without anything new beneath. Beside it, the smallest test of the opt-out claim needs nothing new: make every topic carried in our forks an upstream item unless marked local, and measure what lands.

Sources
: johnson-goldstein-defaults-2003,madrian-shea-2001,debian-dep3,debian-udd-patches,debian-popcon-default,cox-telemetry-opt-in-2023,sks-poisoning-2019,rhizome-gist,deps-dev,cargo-crev,cargo-vet,sigstore-docs,unison-pull,hoogle,nix-trusted-keys,swh-license-dataset-2023,halfaker-rise-decline-2013

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="idea-koyaanisqatsi-how-it-stands"></a>
### idea-koyaanisqatsi-how-it-stands

Date
: 2026-12-07

Brief
: Decided, amended four times 2026-12-07: a seam without a contract crossed opt-in; the shared view its join; a layer only with a transparent seam; trust keyed by content next

Question
: How does idea-koyaanisqatsi stand?

Found
: Answered 2026-12-07 by 2026-12-07-the-mess-is-the-split-without-a-contract, amended by 2026-12-07-a-shared-view-is-the-cure-the-rhizome-offers-by-default, 2026-12-07-rhizoid-now-the-rhizome-the-vision-0bsd-until-the-law-turns, 2026-12-07-a-layer-is-made-only-with-a-transparent-seam and 2026-12-07-state-and-action-the-floor-sending-the-default after the author's eight turns. 13 symptoms (tad q symptoms), 8 a missing contract. The shared view is the contracts joined (measured on linux-phone-oco). Rhizoid ends waiting; 0BSD now, no licences in the vision. The layers above the OS moved the cause up; a layer only with a transparent seam. State and action is one's floor (state-and-action-is-the-floor-2026-12-07); the cause in two halves - a seam without a contract, crossed opt-in; defaults decide what is sent, not what lands; of the author's pictured flow, trust keyed by content is the narrowest join (communication-opt-in-and-the-flow-2026-12-07). Next: the-narrowest-gate-is-seen, bundled-copies-are-a-query (failing test bundled_copy_is_drift.rs), a-review-is-keyed-by-content, forwarding-is-the-default-in-our-forks, the-four-checks-on-ones-layers, what-would-i-duplicate. Page: docs/idea-koyaanisqatsi.md.

Sources
: debian-embedded-code-copies,pep-668,parnas-criteria-1972,git-rhizoid-design-log,rhizome-gist,berne-convention-summary,w3c-html-design-principles,turing-1936,johnson-goldstein-defaults-2003

About
: idea-koyaanisqatsi

Material
: research/idea-koyaanisqatsi/2026-12-07/


<a id="needs-tree-2026-12-07"></a>
### needs-tree-2026-12-07

Date
: 2026-12-07

Brief
: A program's needs are one tree of 76 under act-on-state in ten branches; no world list covers it; duplication grows with height - 2D layout 14 providers here, the floor 1

Question
: Every need a computer program has, bottom up as one tree, with what provides each on this machine and how many duplicate it

Found
: A program's needs form one tree of 76 nodes under one floor, act on state (state and action, idea-koyaanisqatsi), in ten branches: compute, keep state, send and read, sense, express, know, be trusted, live, work with people, be watched (tad q program-needs). It was found from twelve of the world's lists, read as leads: strace's syscall classes (9 of 17 are needs), POSIX.1-2024's options, 33 XDG portals, 15 Android permission groups and about 50 HAL families, 30 WASI proposals, 272 Fuchsia FIDL libraries in about 98 families, MDN's 149 web APIs, systemd's unit types and resource groups, Wayland's protocols and freedesktop's 34 specs. No list covers the whole: each sees a program from where it sits - the kernel (run, memory, files, IPC, clocks), the gatekeeper (portals, permissions, systemd: what must be granted), the device maker (HAL, fuchsia.hardware), the web (closest to everything, ungrouped). Only Wayland splits showing into its lower needs (buffers, frame timing, colour, windows). The real hierarchies of needs (Google's SRE pyramid, Rogati's for AI) rank a team's maturity, not a program's needs; they gave only "bottom first" and the be-watched branch. The author's example holds and widens: show something on something -> on a screen -> know the screen, own the display, a window, GPU buffers, 2D, 3D, text, layout, widgets, interactive visuals, video, documents, frame timing, colour.
Measured on the author's CachyOS desktop 2026-12-07 (research/the-tree-of-needs/2026-12-07/measures-cachyos.txt): one kernel answers the floor; above it duplication grows with the need's height. Lay out in 2D has 14 providers (Blink carried 9 times - electron42, electron43, claude-desktop, vscodium, winboat, Steam's CEF, BeamNG's three, beside QtWebEngine - Gecko, WebKitGTK twice, GTK 2, 3 and 4, Qt Widgets and Quick, Pango, groff, md4c); widgets 9 toolkits; sound one server reached 15 ways; images 17 decoder packages under four layers; know the screen 11 ways to ask, know the hardware 12; JSON 11 parsers; TLS 6 and crypto 9 libraries; 5 package managers. 412 copies of 22 common libraries lie on disk (libSDL2 35, libgnutls 30, libssl 29, libfreetype 28, libcairo 28, libsqlite3 24, libharfbuzz 22). Where an owner sits at the seam the count is 1: the kernel, PipeWire's server, kwin's Wayland globals, the portals, systemd, journald.

Sources
: strace-classes, posix-2024-conformance, xdg-portals-api, android-permission-groups, android-hal-interfaces, wasi-proposals, wasi-0-3, fuchsia-fidl-reference, mdn-web-apis, systemd-resource-control, wayland-explorer, freedesktop-specs, sre-reliability-hierarchy, rogati-ai-hierarchy

About
: the-tree-of-needs

Material
: research/the-tree-of-needs/2026-12-07/


<a id="needs-not-findable-2026-12-07"></a>
### needs-not-findable-2026-12-07

Date
: 2026-12-07

Brief
: No index on the machine is keyed by a need: man, pkg-config, ldconfig, busctl, osquery, AppStream answer names; debtags had needs and died of hand-tagging

Question
: What exists to find, one step away on one's own machine, what provides a need - and why it fails; what searching and duplication cost

Found
: Nothing on a Linux machine answers "what here provides need X". Every index is keyed by something else: man -k by page names (29863 here; "screen resolution" returns 0, and of 31 pages for "resolution" none is about the screen; kscreen-doctor, the tool of the running compositor, has no page), pkg-config by library names (1541), ldconfig by sonames (4478), pacman -F and apt-file by file names, busctl by vendor-chosen bus names (105 system, 168 user), osquery by facts about the machine (153 tables), AppStream by apps and their file types (its provides answers "which app opens image/png", never an API), Nix search by attribute and option names, devdocs, Zeal and Dash by symbols of a library already chosen. Two came near: Debian's debtags had a vocabulary of needs (use::, works-with::, interface::) and was retired in November 2023 because no one would keep the hand tags; Hoogle searches by type, a need stated formally, inside Haskell only. The portals are the one place a need is named and a provider chosen for it, for 33 needs of sandboxed apps.
The cost is measured: 61% of professional developers search more than 30 minutes a day, 22% more than an hour (Stack Overflow 2024); half lose more than 10 hours a week to friction (Atlassian 2025); design intent and program behaviour are the needs most deferred (Ko 2007). The duplication the author names is counted in the world on 2026-12-07: 377 static site generators, 218 front-end frameworks in one benchmark, 49 CSS frameworks, 73 CommonMark implementations, 84 document markup languages, 120 to 130 widget toolkits, 7647 crates in crates.io's gui category, 24 JSON implementations for Java alone; 82% of files in non-fork GitHub projects appear in another (Lopes 2017). Whether the duplication is caused by not finding is not measured by anyone found: the studies count copying and searching, not a rebuild that a search would have prevented. The author's claim is therefore a hypothesis with strong circumstantial support, not a measured cause.

Sources
: appstream-docs, hoogle, debtags-sunset-2023, xdg-portals-api, osquery-specs, so-survey-2024, atlassian-devex-2025, ko-2007-info-needs, xia-2017-dev-web-search, lopes-2017-dejavu, jamstack-generators, js-framework-benchmark, awesome-css-frameworks, commonmark-impls, wp-doc-markup, wp-widget-toolkits, wp-browser-engines, json-org, crates-io-keywords, xkcd-927

About
: the-tree-of-needs

Material
: research/the-tree-of-needs/2026-12-07/


<a id="representation-not-data-2026-12-07"></a>
### representation-not-data-2026-12-07

Date
: 2026-12-07

Brief
: A representation is a position in a chain, not a kind: read the composing layer where it can be reached; parsing costs F1 0.47 on PDF tables, 37 breaks in 27 scrapers a year

Question
: Is a representation data? The history and evidence of mixing state and data with how they are shown, and where one holds the line

Found
: The author's claim - a representation is composed on demand when someone looks; it is not data and not a source of truth; parsing it for data instead of reading the layer that composes it is the mistake - was named early and holds as a rule of direction. Engelbart's viewspecs (1968) changed the view and never the file; Reenskaug's MVC (1979) made the model the knowledge and the views many and disposable; Codd (1970) protected users from the internal representation, so storage too is a representation of the logical data; Nelson called the WYSIWYG screen a simulation of paper; McIlroy (1978) wanted output to be input, which works only while output is near its data. The costs of the mistake are measured: the best table extraction from PDF scores F1 0.47 (Meuschke 2023); 52% of 25398 public PDFs carry no structure (Luxembourg 2023); 27 scrapers met 37 breaking changes in a year (Lerman 2003); a spreadsheet's display parsing corrupted gene names in 19.6% of papers, 30.9% in 2021 (Ziemann 2016). The cures go two ways: the composing layer emits data (libxo, PowerShell's objects, ip -json, systemd's JSON, nushell; the web's JSON-LD beside the page on 51% of 2.4 billion pages), or the output is parsed from outside (jc, about 200 parsers, a stopgap by its author's words) - the mistake made a tool.
Where the line breaks: when the composing layer is gone or not ours (an old PDF, a foreign site, a letter) the representation is the only data and parsing it is right; when the question is "what was shown" (contracts, evidence, archives) the frozen representation is the record; when nothing composes it (plain text, a Markdown source, a poem) it is the source; and one layer's representation is the next one's data (TeX's DVI, a server's HTML). So representation is a position in a chain, not a kind of thing. The rule, amended: read the composing layer where it can be reached; a stored representation is a rebuildable cache or a record of what was shown, and says which. tad already holds it - rows are data, pages are rendered by queries and never edited; the-cli-claim-tested, 2026-12-02-one-is-the-join-among-owners, systemd-answers-as-a-table and actor-view-is-a-table each say "never parsed from text output". It is half held here today: of the 12 ways to know the hardware, six emit a JSON or key-value form of their own when asked (lsblk, lscpu, fwupdmgr, fastfetch, udevadm, lspci -vmm), each in its own schema, the rest only text; of the 11 ways to know the screen, kscreen-doctor -j emits JSON, xrandr, xdpyinfo, wayland-info and hwinfo text - while their owners (sysfs, udev, wl_registry) answer typed, measured 2026-12-07.

Sources
: engelbart-viewspecs, reenskaug-mvc-1979, codd-1970, nelson-paper-simulation, mcilroy-unix-foreword, knuth-literate, meuschke-2023-pdf, lu-pdf-2023, lerman-2003, ziemann-2016, wdc-2024, zen-garden, libxo-intro, monad-manifesto, snover-text-not-contract, jc-parsers, brazil-2019-jc, wooledge-parsingls, elm-architecture, fowler-event-sourcing

About
: the-tree-of-needs

Material
: research/the-tree-of-needs/2026-12-07/


<a id="the-tree-of-needs-how-it-stands"></a>
### the-tree-of-needs-how-it-stands

Date
: 2026-12-07

Brief
: The tree of needs answered and decided 2026-12-07: 76 needs as rows, providers to be asked of owners (failing test handed on), representation composed not read back

Question
: How does the-tree-of-needs stand, for whoever takes it next?

Found
: Decided 2026-12-07 (2026-12-07-needs-are-rows-providers-are-asked), from the author's turn 2026-12-07-190334-the-tree-of-needs (he gave no name; the Top named it). A program's needs are one tree of 76 rows in ten branches under act-on-state (tad q program-needs; needs-tree-2026-12-07), found from twelve of the world's lists, none of which covers it. On the author's desktop the floor has one provider and the needs near the person many: 2D layout 14, sound reached 15 ways, widgets 9, 412 copies of 22 libraries on disk. Nothing on the machine finds a provider by need - every index is keyed by a name (needs-not-findable-2026-12-07). A representation is composed on demand; read the composing layer where it can be reached, keep a representation only as a cache or a record of what was shown (representation-not-data-2026-12-07). Next: providers-of-a-need (the failing test research/the-tree-of-needs/2026-12-07/providers_of_a_need.rs, in the os-data reader), needs-named-from-the-tree (argenv), the-tree-checked-by-count, representation-says-its-kind. Page: docs/the-tree-of-needs.md (tad q the-tree-of-needs). Hand-over: the-tree-of-needs-how-it-stands.

About
: the-tree-of-needs

Material
: research/the-tree-of-needs/2026-12-07/


<a id="event-lisps-field-2026-12-07"></a>
### event-lisps-field-2026-12-07

Date
: 2026-12-07

Brief
: No living Lisp is event-based below its runtime; each measured one polls in its compiled code; the Lisp Machines reached hardware only with an interrupt bit and GC store checks

Question
: Which Lisps are event-based in event-based-model's sense (a change told with who, when, why; sharing chosen from a view of all actors), and how deep does each go: language, runtime, OS, hardware?

Found
: Every living Lisp's events stop at its runtime or a borrowed one: Racket and Guile Fibers have Concurrent ML events (first-class, composable, a rendezvous - not a told change); Gambit+Termite and LFE have Erlang-style processes, and only LFE, on BEAM, sees its actors fully (registry, links, monitors, trace); Clojure's core.async.flow holds the whole graph as one value (alpha); Janet's supervisors report children's status; jank has none yet; SBCL, Clasp, ECL have OS threads; Carp none; Steel borrows tokio. At the bottom: epoll, kqueue, libuv or OS threads. Measured in their compiled output (lisp-layers-measured-2026-12-07), each notices an event by polling: Chez (Racket) decrements $trap at every procedure entry and jumps to event-detour, Guile emits handle-interrupts, CHICKEN C_check_for_interrupt, Gambit jump/poll; SBCL and ECL take signals. No Lisp records why. The Lisp Machines went deepest: the CADR's sequence-break bit tested by microcode, the 3600's hardware check of every stored word for the collector - where, not who or why - and a scheduler that polled each waiter's predicate. The stacks that put events in hardware are not Lisps: occam on the Transputer, XMOS xC. The leads given (Racket, Guile Fibers, LFE, core.async as event models) hold; 'none down to the hardware' holds, with the Lisp Machine as a partial exception.

Sources
: racket-events, racket-custodians, racket-rktio, guile-fibers-manual, chicken-srfi-18, gambit-manual, termite-scheme-2006, lfe-home, erlang-processes, core-async-flow, jank-issue-323, sbcl-manual, clasp-repo, steel-async, janet-event-loop, lisp-machine-manual-processes, cadr-memo-528, moon-gc-1984, xmos-prog-model, transputer

About
: event-lisps-and-layers

Material
: research/event-lisps-and-layers/2026-12-07/


<a id="lisp-layers-measured-2026-12-07"></a>
### lisp-layers-measured-2026-12-07

Date
: 2026-12-07

Brief
: Eight Lisps' layers printed for one add: Clasp and jank reach LLVM IR, CHICKEN, Gambit, ECL reach C; SBCL and Racket print every layer of their own native compilers

Question
: Which Lisps have a solid, transparent part in the shared composition layers (HIR, MIR, LLVM IR, machine code) - measured by printing each one's layers on the author's machine, as was done for Rust?

Found
: Printed on the author's CachyOS desktop for (add a b), Lisps from the Nix store (material per Lisp). Join LLVM IR: Clasp (bytecode on defun, LLVM IR after compile, 224 lines, 6 functions) and jank (C++ per fn, then LLVM IR from jank's own clang 23: one (+ a b) became 3904 lines with the runtime's add for integers, ratios and bignums inlined; 1870 lines of x86-64, 136 calls) - shared in name, not readable as one's own program. Join C, then GCC or clang: CHICKEN (canonical, CPS, C), Gambit (expansion, GVM, C), ECL (C), Carp (not measured: removed from nixpkgs). Own native compiler, every layer printable, none shared: SBCL (IR1, IR2 as VOPs, assembly; a generic add 61 bytes calling +, a fixnum add 12 bytes, one ADD) and Racket CS (expanded, schemified, Chez cp0, Chez assembly: a fixnum tag test, add, overflow branch). Guile: Tree-IL, CPS, bytecode printable; its JIT's machine code is not. Steel and Janet: bytecode VMs, Steel's VM goes through rustc. The most transparent stacks (SBCL, Racket) share nothing; the ones that share LLVM (jank, Clasp) bring a runtime whose generic arithmetic fills the shared layer. None has both an event model below its runtime and a shared readable layer.

Sources
: sbcl-manual, clasp-repo, jank-issue-323

About
: event-lisps-and-layers

Material
: research/event-lisps-and-layers/2026-12-07/


<a id="lisp-hardware-paths-2026-12-07"></a>
### lisp-hardware-paths-2026-12-07

Date
: 2026-12-07

Brief
: No plug-in Lisp or event coprocessor exists; a PCIe crossing costs about 1 us, a tag check 2-3 instructions; the CPU's own events first, an FPGA board before any JLCPCB board

Question
: What if the missing hardware were designed and made - a PCB from JLCPCB in a PCIe slot - or does a working plug-in already exist?

Found
: Nothing buyable does useful work: the CADR runs again on Spartan-6 boards (cpus-caddr) as a whole machine, not a coprocessor; Reduceron was 4.1x slower than GHC -O2; Portable Genera is software. A PCIe round trip is about 0.5-2 us (547-1213 ns median DMA read, 5.7 us at the 99th percentile; near 1 us for a decade), while what a Lisp machine did in hardware costs 2-3 instructions on a stock CPU, measured here (Chez's tag test, SBCL's 12-byte fixnum add): across the link it loses about a thousand to one. The one modern gain is a GC unit beside the memory controller (4.2x on marking, ISCA 2018) - on the chip, not across a link. The CPU already has event hardware: MONITOR/MWAIT, AMD MONITORX/MWAITX (present on the author's Ryzen 5 3600), Intel UMWAIT (0.2-1 us wake; absent here), MSI-X, DLB queues on Xeons. Costs: LiteFury M.2 FPGA board 109 USD (April 2026), Alveo U55C 4747 USD and 24 weeks, a custom JLCPCB 6-layer BGA board unquoted (FPGA alone 197 USD; 300-800 USD for five, an estimate) with months of layout; the one open PCIe FPGA board with a JLCPCB stackup found was never ordered. Sequence: the CPU's own events measured; a bought FPGA board only for a named batch task with a CPU baseline; a custom board only after an FPGA proof.

Sources
: reduceron-2012, maas-hwgc-2018, neugebauer-pcie-2018, pcie-pio-2024, umwait-c0x-2023, dlb-white-paper, litefury-board, litex-cores, openxc7, alveo-u55c, jlcpcb-6-layer, eggsampler-pciedma, cpus-caddr, portable-genera, xc7a100t-avnet, wikipedia-lisp-machine

About
: event-lisps-and-layers

Material
: research/event-lisps-and-layers/2026-12-07/


<a id="hardware-tells-on-clocks-2026-12-07"></a>
### hardware-tells-on-clocks-2026-12-07

Date
: 2026-12-07

Brief
: Hardware does tell - an interrupt is a memory write, a core can sleep until a store, coherence invalidates copies - but on clocks, polls at volume, and never says why

Question
: The author's claim 1: modern hardware supports an event model at a low level - propagated calls and subscribers, not loops and clocks. What is true?

Found
: Half right. What holds: an MSI interrupt is a write from the device to an address (MSI-X up to 2048 per device); MONITOR/MWAIT (and UMWAIT from user space, ARM WFE) put a core to sleep until a store to one address range - literally subscribing to a memory write; virtio and NVMe tell a device with a doorbell write and are told back by a completion entry; cache coherence (MESI, 1984) tells every other cache that a line changed by invalidating its copy; clockless circuits shipped (Sutherland's micropipelines 1989, Caltech 1989, ARM996HS at about 35% of the clocked core's power, Fulcrum's switches) and neuromorphic chips (Loihi, TrueNorth) are event-driven; every out-of-order core fires an instruction when its operands arrive (Tomasulo 1967).
What is wrong: 'not on clocks' - almost all logic is clocked, because the tools and schools assume it (Sutherland 2012), even Loihi advances synchronized time steps, and the common compromise is clocked islands talking asynchronously (GALS). At high rates being told loses to asking: interrupt-only kernels fall into receive livelock (Mogul 1996), so Linux NAPI masks interrupts and polls, and io_uring IOPOLL and SPDK busy-poll. Being told costs: false sharing reloads a line over and over. Dataflow machines lost on matching cost and locality; hardware transactional memory was withdrawn (TSX off by default, POWER10 removed it). Clocks stay where time is the point: a tick on one CPU at least (NO_HZ), DRAM refresh.
Who, when, why: who only as a bus address (the PCIe requester id) or a line's owner state; no hardware event carries a time; none carries a why. On this machine: NO_HZ_FULL=y, HZ=1000, 30 of 53 interrupt lines are MSI, NVMe poll queues 0, busy_poll 0, the CPU has monitor (measures-cachyos.txt).
So: hardware tells where receiving is cheap and asks where volume is high - the same rule the base already decided for sending (2026-12-07-state-and-action-the-floor-sending-the-default). Who and why are software's to add.

Sources
: kernel-msi-howto,x86-mwait,virtio-1-2,spdk-nvme,papamarcos-mesi,sutherland-micropipelines,sutherland-tyranny-clock,davies-loihi,tomasulo-1967,arvind-dataflow,mogul-livelock,kernel-napi,kernel-no-hz,kernel-tsx-taa

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="changes-told-who-why-lost-2026-12-07"></a>
### changes-told-who-why-lost-2026-12-07

Date
: 2026-12-07

Brief
: Of 40 ways a change reaches others, 29 tell; who is carried by 13, why by 6 - each time stated by the writer, never recovered by an observer; all three only in event logs

Question
: The author's claim 2: a change to machine state (a file, a record, a memory region) is ignored as information and investigated after, instead of everyone affected being told. Which systems tell, and which carry who, when and why?

Found
: 40 ways surveyed, from hardware to models (table change_channels, tad q change-channels). The claim needs a correction: changes are mostly not ignored - 29 of 40 tell those who subscribe (inotify, fanotify, FSEvents, ReadDirectoryChangesW, D-Bus signals, LISTEN/NOTIFY, logical replication, Endpoint Security, Fuchsia ports), 6 must be asked (file locks, USN journal, 9P, Restart Manager, provenance graphs, git), 5 prevent the conflict so nobody needs telling (Rust's borrow checker, Pony, RCU, MVCC, Windows share modes, which refuse).
What holds is the sharper half: what is thrown away is who and why. Who is carried by 13 of 40, and on Linux the common file watchers give it to nobody (inotify) or only to a privileged listener (fanotify's pid); when by 11; why by 6 - D-Bus signal names, NOTIFY payloads, Singularity's contracts, event sourcing, Automerge's change message, git's commit message - and in every one the writer states it. No observer recovers why afterwards: PASS (2006) recorded provenance at 1.65% overhead and still said a complete answer needs provenance-aware applications. Only 3 carry all three, all logs a writer keeps: event sourcing, CRDTs (Automerge), git.
And what tells still drops: every queue overflows (IN_Q_OVERFLOW, FAN_Q_OVERFLOW, a discarded buffer, MustScanSubDirs, lost eBPF events) and the documented remedy each time is to rescan - discovering after. mmap writes, network filesystems and io_uring pass around the watchers or system-call monitors. Whole-system attempts stalled on breadth: TxOS covered 150 of 303 calls, TxF was deprecated for complexity, WinFS never shipped.
On this desktop: 64 inotify instances with 192 watches among the user's processes, 0 fanotify, audit inactive (measures-cachyos.txt).

Sources
: man-inotify,man-fanotify,man-epoll,man-io-uring,bcc-opensnoop,linux-audit-events,ms-usn-record,ms-readdirectorychanges,apple-fsevents,apple-es-message,dbus-spec,pg-notify,pg-logical-messages,fowler-event-sourcing,young-cqrs,erlang-processes,automerge-format,harris-stm,pony-refcaps,singularity-channels,sel4-notifications,plan9-9p-intro,fuchsia-wait-async,haiku-node-monitor,kernel-watch-queue,pass-2006,camflow,txos-2009,ms-txf-deprecated

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="borrow-checker-is-a-proof-2026-12-07"></a>
### borrow-checker-is-a-proof-2026-12-07

Date
: 2026-12-07

Brief
: The borrow checker is a static exclusion proof, not an event model: one writer or many readers proved before running, so no one need be told; the event-shaped part is Tree Borrows, a spec

Question
: The author's claim 3: Rust's borrow checker is a local application of the event model, turned inside out; it works, but the state Rust runs in is left to the OS.

Found
: Right in substance, wrong in name. What holds: the borrow checker enforces one writer or many readers for each place (aliasing XOR mutation); a loan behaves like a subscription that a write invalidates - since NLL (RFC 2094) a lifetime is a set of points in the control-flow graph, and in Polonius a region is a set of loans and an error is a point that invalidates a loan still live (Matsakis 2018); RustBelt (2018) proves safe Rust sound. And it stops at the process: mapping a file is unsafe because another process may change it (memmap2), deadlocks are safe Rust (the Nomicon), a Mutex cannot say who holds it.
What is wrong: it is not an event model, and nothing is turned inside out. It is a proof made once, at compile time; the compiled program carries no loans and tells no one, because the proof made telling unnecessary. The event-shaped model exists, but as the specification: Tree Borrows (PLDI 2025) 'informs' every reference of every access, each reference a state machine over local and foreign reads and writes - run in Miri to judge unsafe code, never in shipped programs. The closest kin in hardware is cache coherence, whose invariant is the same single writer, many readers; DRust (2024) builds distributed shared memory on Rust ownership and drops explicit invalidation. No paper maps &mut and & onto MESI states line for line: folklore.
The better words: a static exclusion proof (aliasing XOR mutation, ownership). Its run-time twin across parties is ownership passed with a message - Singularity's exchange heap and channel contracts (2006), session types - which is the form one can carry across processes.

Sources
: rfc-2094-nll,matsakis-polonius,rustbelt,tree-borrows,drust-2024,nomicon-races,memmap2-mmap,singularity-channels

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="locks-know-who-never-why-2026-12-07"></a>
### locks-know-who-never-why-2026-12-07

Date
: 2026-12-07

Brief
: No lock records why it was taken, few when; who is often kept (/proc/locks, Restart Manager, xmin) but rarely shown; 'file in use' is Windows share modes; here 77 locks, 0 waiting

Question
: The author's claim 4: the OS offers locks that say nothing of who reads or writes, when or why, causing deadlocks, stalls and 'file in use' with nothing the user can do. And what replaced locks where they were replaced?

Found
: Locks exist for mutual exclusion (Dijkstra, EWD123, with the 'deadly embrace'); their costs are named: deadlock needs four conditions (Coffman 1971), convoys (1979), priority inversion (Mars Pathfinder 1997, inheritance off by default).
Who, when, why: no lock anywhere records why. When is kept only as a holder's process start time (Windows Restart Manager). Who is kept more than the claim says: /proc/locks and lslocks give each holder's pid and the waiters; a priority-inheritance futex keeps its owner's thread id; Restart Manager's RmGetList names every process holding a file; kernel lockdep keeps the order locks are taken in and reports a deadlock before it happens, in debug builds only. So the corrected claim: who is often known and rarely shown to the person who needs it; why is never kept.
'File is in use' is Windows: a file opened with share mode 0 refuses every later open (ERROR_SHARING_VIOLATION) without naming the holder, though Restart Manager could. Linux locks are advisory - mandatory locking was removed in 5.15 - and a file unlinked while open lives on, so Linux rarely refuses; the program that ignores a lock is the risk there.
Measured on the author's desktop (measures-cachyos.txt, read-only): 77 file locks (61 POSIX, 16 flock), every one named by lslocks with its holder, 31 on SQLite files; 0 processes waiting on a lock; 0 in uninterruptible sleep; 10670 regular files held open by the user's processes, 679 of them for writing - none of which tells anyone of its writes.
What replaced locks moved them, not removed them: RCU readers never block but writers still lock among themselves; MVCC keeps who as transaction ids (xmin, xmax) and makes writers retry on conflict (40001); STM aborts and re-runs; CRDTs converge without coordination only for types designed to merge; Go moves ownership by convention and still advises a mutex in places; lock-free structures rest on compare-and-swap (Herlihy 1991), coordination done in hardware.

Sources
: ewd123,coffman-deadlock,reeves-pathfinder,herlihy-waitfree,man-proc-locks,mandatory-locking-removed,man-futex,kernel-lockdep,ms-createfile-share,ms-restart-manager,man-unlink,kernel-rcu,pg-system-columns,pg-isolation,go-share-by-communicating,harris-stm,shapiro-crdts

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="one-owner-moves-the-lock-2026-12-07"></a>
### one-owner-moves-the-lock-2026-12-07

Date
: 2026-12-07

Brief
: One owner per shared state, changes through it in order, moves the lock inside one place where it has a name; our keeper and practice 47 measure it - but owners are asked, not told

Question
: The author's claim 6: the need is one - shared state acted on in order; with one sharing system nobody bypasses, no locks are needed. Does it hold, and does our own work show it?

Found
: It holds in part. Where one owner holds a state and every change goes through it in order - an actor (Hewitt 1973, Erlang), Pony's isolated values, Singularity's channels with ownership moved in the message - there is no lock between parties, and the owner can tell others with who and why because it made the change. But the lock does not vanish: the owner's mailbox serialises, which is a lock with a queue and a name; RCU writers, MVCC retries and STM aborts show coordination remains wherever two act on one thing. Corrected: no lock between parties; one place that orders, which can be named, shown and asked.
Our own work measures it (our-own-case.md). Practice 47 - one owner per fact, others ask it - and the keeper role - the only session that changes a shared resource, serving its queue under a lease, enforced by a guard hook - are the actor model applied to agents: across many sessions on one device and one base there is no lock between sessions, a lease names who holds the queue and until when, and nothing bypasses it. Our records as a log: 32 of 33 commits on main carry Landed-by, with time and a message saying why; 12 of 24 decisions are changed only by later decisions (1 superseded, 11 amended) - event sourcing for decisions; 35 turns are appended, 20 linked to the one before. Where we are weaker: an owner's change is not told to those who depend on it - they ask again, and git, which carries who, when and why on every change, is fetched, not pushed; backlog rows are replaced in place (8 earlier versions gone but in git).

Sources
: pony-refcaps,singularity-channels,erlang-processes,fowler-event-sourcing,young-cqrs,automerge-format,kernel-rcu,pg-isolation,harris-stm

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="the-split-at-sharing-2026-12-07"></a>
### the-split-at-sharing-2026-12-07

Date
: 2026-12-07

Brief
: Each kernel picks a sharing default - Windows refuses, Linux advises - and neither fits all; but the one contract that would replace them stalled on breadth: a missing contract, not only who decides

Question
: The author's claim 5: kernel developers guess default sharing policies that cannot fit everyone; developers are excused from 'low level stuff', write unstable software and work around it with containers.

Found
: The first half holds: the default is chosen per kernel and differs. Windows opens with share modes that refuse later openers ('file is in use'); Linux makes locks advisory - a program that does not ask ignores them - removed mandatory locking in 5.15, and lets a file unlinked while open live on. Neither fits every program: refusing stalls the person, advising trusts every program to ask.
But the evidence does not point only at who decides. Each attempt to give one contract for sharing across the whole system stalled on breadth: TxOS made system calls transactional and covered 150 of 303; Windows' TxF shipped and was deprecated for its complexity; PASS showed provenance can be recorded but needs provenance-aware applications to say why. That is the counter-thesis of idea-koyaanisqatsi again - a seam without a contract, crossed opt-in - rather than a split between kernel and application developers alone.
Not tested here: that developers are excused from syscalls and locks and so write unstable software, and that containers are a workaround for sharing. Containers isolate a file tree and a set of processes; whether that is chosen to avoid sharing state is not known yet.

Sources
: mandatory-locking-removed,ms-createfile-share,man-unlink,txos-2009,ms-txf-deprecated,pass-2006

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="sharing-chosen-from-all-2026-12-07"></a>
### sharing-chosen-from-all-2026-12-07

Date
: 2026-12-07

Brief
: Seeing every actor lets each one's way of sharing be chosen - none, subscribe, a hold window - but where writes conflict one writes at a time: chosen and bounded, not owned; all follow one protocol

Question
: The author's turn 2026-12-07-202032: ownership (actors, one owner, passing ownership) is itself a workaround for not seeing the whole; with every actor on a state visible, at design time and running, their way of sharing is chosen by consensus among all - no dependence for one that needs speed, a subscription for another, a hold window for a third - no ultimatum by one of many. Does it hold?

Found
: Mostly it holds, with one correction and one condition.
What holds: seeing every participant is a known way to correctness. A choreography - one description of all participants' interactions, projected to each - is deadlock-free by construction (Carbone and Montesi 2013; HasChor, Choral). Agreeing first removes contention: Calvin orders every transaction before any lock and needs no distributed commit. The modes he names exist and are chosen per actor today: no dependence (RCU readers use no synchronisation), a subscription, a hold window (a lease: write control for a term, Gray and Cheriton 1989). And the whole view shows where no coordination is needed at all: monotonic programs need none (CALM, 2020); 10 of TPC-C's 12 invariants need none, run 25 times faster (Bailis 2015). In a closed world it is certified practice: schedulability with every task known (Liu and Layland 1973), the priority ceiling protocol, the time-triggered architecture.
The correction: where two actors' writes conflict, every system that sees everything still has one writer at a time - one owner of a cache block at any moment, moving on demand; one mutable reference in Rust; Calvin's exclusive locks in the agreed order; one Raft leader per term. Seeing the whole changes who chooses the writer and for how long; it does not remove the single writer. So the author is right against an owner fixed in advance and for good by one party - that is a workaround, and it is the ultimatum he names - and wrong that a single writer disappears: it becomes an outcome of the choice, bounded to a block, a term or a lease, and chosen again.
Ownership also has reasons other than not seeing: local reasoning keeps proofs small though the whole is visible (O'Hearn, Reynolds, Yang 2001), failure isolation (Armstrong 2003), authority against untrusted parts (Miller 2006), and code that arrives later (an analysis cannot assume it saw the whole program).
The condition: the choice needs a protocol every actor follows - Raft, coherence, the priority ceiling, the time-triggered guardian that cuts off a node sending outside its slot. That protocol is the 'one sharing system nobody bypasses' he asked for. It holds fully in a closed world: one host we control, where the kernel sees every process and knows when one dies, so FLP's premise fails there. Across machines FLP (consensus may not terminate), CAP and Byzantine faults bound it; and roles must be known in advance - choreographies handle failures and newcomers poorly (Scalas and Yoshida 2019; Graversen et al.).

Sources
: carbone-montesi-choreo,haschor,scalas-yoshida-mpst,choreo-failures,calvin-2012,kernel-rcu,gray-cheriton-leases,calm-2020,bailis-coordination-avoidance,liu-layland,priority-ceiling,kopetz-tta,flp-1985,gilbert-lynch-cap,byzantine-generals,raft-2014,coherence-primer,local-reasoning,armstrong-thesis,miller-robust-composition,hirzel-online-analysis

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="event-based-model-how-it-stands"></a>
### event-based-model-how-it-stands

Date
: 2026-12-07

Brief
: Answered 2026-12-07 and amended: every actor on a state seen, each one's way of sharing chosen from that view, the writer tells who, when, why; first step who-acts-on, its test failing

Question
: How does the question event-based-model stand, for whoever takes it next?

Found
: Decided 2026-12-07-a-change-is-told-by-its-owner from six findings on the author's turn 2026-12-07-190112 - hardware-tells-on-clocks-2026-12-07, changes-told-who-why-lost-2026-12-07 (40 ways in change_channels: 29 tell, who 13, why 6), borrow-checker-is-a-proof-2026-12-07, locks-know-who-never-why-2026-12-07, the-split-at-sharing-2026-12-07, one-owner-moves-the-lock-2026-12-07 - then amended by 2026-12-07-sharing-is-chosen-from-a-view-of-all after his turn 2026-12-07-202032 (ownership is a workaround for not seeing the whole), tested in sharing-chosen-from-all-2026-12-07: no owner fixed in advance; every actor on a state seen, each one's way chosen from that view (none, subscribe, a hold window), a single writer only where writes conflict, bounded and chosen again, under one protocol all follow - fully on one host, bounded by FLP and CAP across machines. Open: our-owners-workarounds (are practice 47 and the keeper the workaround he means). Next: who-acts-on (failing test who_acts_on.rs), accesses-declared, sharing-chosen-from-the-view, states-with-many-writers, a-change-says-who-and-why, owners-tell-by-default, bypass-seen-by-fanotify. The tree of needs gained share-state. Page: docs/event-based-model.md (tad q event-based-model).

About
: event-based-model

Material
: research/event-based-model/2026-12-07/


<a id="lisp-hardware-beyond-pcs-2026-12-07"></a>
### lisp-hardware-beyond-pcs-2026-12-07

Date
: 2026-12-07

Brief
: Beyond PCs: fabric on the SoC beside the cores tells them in under 100 ns (an ACP write into L2), though asking it still costs 590 ns; ARM's WFE is the core's own event; phones reach no fabric

Question
: Beyond PCs, as the author asked (turn 2026-12-07-195019): can ARM and RISC-V boards, compute modules and carriers, SoCs with an FPGA beside their cores, or small FPGA add-ons carry an event or Lisp fabric - at what cost, with which tools, over which link - and could it one day reach a phone-sized board?

Found
: The SoC with fabric on the chip changes the earlier conclusion in one direction only. Measured on Zynq UltraScale+ (CERN, 29 May 2026): the core reading a fabric register costs 590 ns for 93.7% of accesses, up to 1.07 us, little better than PCIe; the fabric writing into L2 over the coherent ACP port costs under 100 ns per 64 bytes; an interrupt reaches the core in at most about 800 ns. So the fabric telling the core - a result written into the line the core sleeps on - is 5-10x faster than PCIe, while still about 30x a tag check: event delivery and batches, not per-object work. ARM cores carry their own events: LDXR on a line, then WFE, wakes when the global monitor is cleared by another core or a coherent master; Linux lets user space run WFE and announces WFET (HWCAP2_WFXT); whether a fabric write clears the monitor is not known yet. Cheapest on-chip test: PYNQ-Z2 (Zynq-7020) at 129 USD, its fabric built by openXC7 (PCIe and transceivers still open); Kria KV260/KR260 249/349 USD with published latencies but Vivado only; DE10-Nano 225 USD (Mistral experimental); PolarFire SoC (BeagleV-Fire 149 USD) and Gowin GW5AST (Tang Mega 138K, about 195 USD) put RISC-V beside the fabric, vendor tools only. ARM boards with an FPGA over PCIe (Pi 5 PCIe 2.0 x1, about 400 MB/s measured; Rock 5B PCIe 3.0 x4 at 119.40 USD; CM4/CM5 on open KiCad carriers) only repeat the PC path. iCE40 and ECP5 on SPI or USB (35-235 USD) have fully open tools and are slower: for learning. Phone-sized: devices with an FPGA make it the system (Precursor) or a fixed camera bridge (CrossLink); neither of our phones has a reachable link - on a phone the core's WFE is the event hardware at hand.

Sources
: nappi-zynqmp-latency-2026, linux-arm64-sysreg, arm-wfe-monitor-lkml, pi5-fpga-accelerator, rpi-price-rises-2026, rock-5b-plus, pynq-z2, openxc7-zynq-fosdem25, kria-kv260, de10-nano, beaglev-fire, tang-mega-138k, icebreaker, ulx3s, precursor, msm8998-pcie

About
: event-lisps-and-layers

Material
: research/event-lisps-and-layers/2026-12-07/


<a id="event-lisps-and-layers-how-it-stands"></a>
### event-lisps-and-layers-how-it-stands

Date
: 2026-12-07

Brief
: Event Lisps and layers stands answered: no Lisp has events below its runtime or a readable shared layer with them; hardware in order - the core's own events, fabric on the SoC, PCIe FPGA, custom board

Question
: How does event-lisps-and-layers stand, for whoever takes it next?

Found
: Answered 2026-12-07 by decision 2026-12-07-no-event-lisp-the-cpu-first, amended by 2026-12-07-hardware-order-beyond-pcs, from the author's turns 2026-12-07-193648, -194345 and -195019 (he proposed lisps-event-based-hir-thir-ir-llvm; held to 24 characters as event-lisps-and-layers). Rows: 14 Lisps in lisp_stacks; 16 hardware paths in coprocessor_paths with cost, link (on-core, on-chip AXI, PCIe, SPI), toolchain and the decided order, on PCs and beyond. Findings: event-lisps-field-2026-12-07, lisp-layers-measured-2026-12-07, lisp-hardware-paths-2026-12-07, lisp-hardware-beyond-pcs-2026-12-07. Next: cpu-told-measured (failing test told_by_the_cpu.rs, on x86 and ARM), then soc-fabric-tells-core (a PYNQ-Z2, the author's word), fpga-batch-task-named. The Lisp decision 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius stands. Not known yet: the wake latencies here, whether a coherent fabric write wakes an ARM WFE, a JLCPCB quote, the phones' PCIe routing. Page: docs/event-lisps-and-layers.md (tad q event-lisps-and-layers).

About
: event-lisps-and-layers


<a id="hw-rust-measured-2026-12-07"></a>
### hw-rust-measured-2026-12-07

Date
: 2026-12-07

Brief
: Here a default Rust build uses 3 of 28 CPU features rustc knows; one sum runs 736 us scalar, 181 SSE2, 44 AVX2 - an adapter is worth 16.8x, and must be written, not only enabled

Question
: What does this machine offer, what does a Rust build take of it by default, and what is an adapter worth?

Found
: On the author's desktop (AMD Ryzen 5 3600, Zen 2; CachyOS; rustc 1.100.1, LLVM 23.1.5), 2026-12-07. The kernel lists 131 CPU flags; rustc enables 3 target features by default (fxsr, sse, sse2) and 28 with -C target-cpu=native - a default build uses the floor every x86-64 has. ld.so searches glibc-hwcaps x86-64-v3 and v2 here, not v4 (no AVX-512 on Zen 2). The distro already builds per CPU level: CachyOS offers 1134 of the 1821 installed package names built for x86-64-v3, glibc among them.
One port, three adapters (dispatch.rs): a sum of a million floats, chosen at run time from cpuid and told. Best of 50: AVX2+FMA 44 us, SSE2 181 us, scalar 736 us - the adapter is worth 16.8x over the fallback and 4.1x over the baseline. Built with -C target-cpu=native the scalar sum stays at 735 us: a float sum may not be reordered, so the compiler never vectorises it; the adapter has to be written, not only enabled.
The CPU's capabilities were missing from the tree of needs: run-instructions had no children. Four were added, each with its fallback - compute-in-vectors, cipher-in-hardware (aes, sha_ni, pclmulqdq, rdrand, rdseed), bit-instructions (popcnt, lzcnt, bmi1, bmi2, adx), wait-on-a-write (monitor, mwaitx; futex as the fallback).

Sources
: std-arch, ld-so-man

About
: hardware-aware-rust

Material
: research/hardware-aware-rust/2026-12-07/


<a id="rust-hw-ways-2026-12-07"></a>
### rust-hw-ways-2026-12-07

Date
: 2026-12-07

Brief
: Rust chooses adapters at compile, load and run time and every ecosystem has ports and adapters; none declares its ports, providers and fallbacks as data, or says why it chose

Question
: What does Rust's toolchain give for ports and adapters over hardware capabilities, when does each choose, and what is missing?

Found
: Rust picks an adapter at three moments of four. Compile time: cfg, #[target_feature] (safe functions since 1.86), -C target-cpu and the x86-64 levels, Cargo features, build.rs and proc macros as code that writes code. Run time: is_x86_feature_detected! and is_aarch64_feature_detected! (stable), with the dispatch in crates - multiversion clones a function per target behind an atomic pointer, pulp gives typed tokens that prove a level, cpufeatures serves RustCrypto, memchr swaps its own pointer from detect to AVX2, SSE2 or generic; Cranelift (cranelift-native sets the host ISA) and dynasm-rs generate code on the machine. Load time belongs to glibc: hwcaps directories per x86-64 level, ifunc resolvers, neither in Rust's hands. Link time gives nothing of its own.
Not settled in the toolchain: multiversioning in the language (RFC 3525 open), detection in core for no_std (RFC 2725 open), a std built for the chosen CPU (-Zbuild-std, nightly; RFCs 3874-3875 in progress), portable SIMD (std::simd, nightly). Nix's hostPlatform.gcc.arch does not reach buildRustPackage.
Ports and adapters over hardware are everywhere in Rust: embedded-hal 1.0 (traits per peripheral, a chip HAL per chip, chosen at compile time), Tock's HILs (every HIL virtualisable), wgpu (backends compiled by features, the adapter picked at run time, GL secondary, a software adapter on request), Demikernel (POSIX, DPDK, XDP backends behind one queue API, picked by LIBOS - it panics on one not compiled in rather than falling back), Hubris (app.toml as the recipe of one whole image).
What nobody gives: a declaration of capability ports as data a tool can ask - each port's providers, what each needs of the hardware, the order, the fallback, when the choice is made - and a word on why a provider was chosen on a run. Each system keeps that list inside its own boundary; every crate probes the CPU on its own.

Sources
: rust-ref-codegen, rust-1-86, rfc-2396, rfc-2725, rfc-3525, multiversion-docs, pulp-docs, cpufeatures-docs, memchr-repo, std-simd, cranelift-native-docs, wasmtime-config, dynasm-repo, embedded-hal-docs, tock-trd3, wgpu-backends, wgpu-adapter-options, demikernel-repo, hubris-repo, cargo-config, ld-so-man

About
: hardware-aware-rust

Material
: research/hardware-aware-rust/2026-12-07/


<a id="os-from-parts-2026-12-07"></a>
### os-from-parts-2026-12-07

Date
: 2026-12-07

Brief
: Nobody has one recipe that stands on Linux and later replaces it; MirageOS, Unikraft, Hubris compose per target, Asterinas runs Linux's programs, all stop at drivers - 5172 modules here

Question
: Has anyone composed one program with its OS per hardware and per outlet, standing on Linux until it consumes it, and what does taking over the kernel's work cost?

Found
: Nobody has the author's whole picture - one definition that is at once the build recipe per hardware and per output, parts linked only when needed, standing on Linux first and becoming the kernel later without a rewrite. Each piece is held by someone:
A recipe per target, only what is used: MirageOS (one typed config.ml rendered per target, from a Linux process to a bare hypervisor guest, only the libraries used linked), Unikraft (Kconfig over micro-libraries, scheduler and allocator included), Hubris (app.toml fixes a whole microcontroller image, nothing added at run time), Tock (a board's main.rs chooses its capsules), Hermit (cargo features of a unikernel crate).
Parts that change while running: only Theseus (cells - one crate, one object - relinked in memory, dependencies per ELF section), dormant since 2024-09.
Linux's programs on a Rust kernel: Asterinas (240+ syscalls, near Linux speed in LMbench, unsafe code held in OSTD, about 14%), moss (AArch64, 109 syscalls, an Arch Linux ARM userspace), Starnix (the Linux UAPI in Rust on Fuchsia), and gVisor (a Go kernel in user space that never left its host kernel).
The other road keeps Linux and folds the program into it: UKL links one application into vmlinuz (Redis up to 26% faster, every driver kept; dormant since 2025-08); LKL links Linux into a program as a library.
Bypass: DPDK and SPDK over VFIO give one program a device with no kernel on the path - and take it from every other program, add a second driver per device family, and need an IOMMU to stay safe. AF_XDP and io_uring keep most of the gain inside the kernel's own driver, the device still shared. Junction runs Linux binaries on a library OS per container, with ConnectX-5 NICs only.
The wall every replacement stops at is drivers: this kernel ships 6593 modules, 5172 of them drivers, beside 4184 firmware files (605 MB) - Asterinas has virtio, one USB controller, HID and a DRM subsystem; none reaches a phone's SoC. An instruction-set extension needs no bypass at all: the CPU answers cpuid and runs the instruction with no kernel between, so the cheapest adapters are the ones that need nothing taken from the OS.

Sources
: theseus-book-design, theseus-osdi20, hubris-repo, asterinas-repo, asterinas-atc25, moss-repo, redox-phoronix-2026-08, tock-repo, hermit-repo, rust-for-linux-site, rfl-experiment-concluded, mirage-hello, mirage-overview, unikraft-concepts, unikraft-compat, ukl-repo, lkl-repo, gvisor-docs, gvisor-platforms, starnix-rfc, demikernel-repo, junction-repo, junction-nsdi24, dpdk-linux-drivers, spdk-about, dpdk-af-xdp, redhat-hybrid-stack

About
: hardware-aware-rust

Material
: research/hardware-aware-rust/2026-12-07/


<a id="lowering-chain-2026-12-07"></a>
### lowering-chain-2026-12-07

Date
: 2026-12-07

Brief
: No word covers source to CPU; lowering and binding time come closest. A Rust program reaches its tokens, objects, link, loader and CPU stably; HIR, THIR, MIR only on nightly

Question
: What is the whole stack of 21 layers called, and can a Rust program act on its own layers, as a Rust program, with what exists - layer by layer, stable or not?

Found
: The name. No word in common use covers source text to the running CPU. Toolchain and compiler pipeline stop at the linker; lowering - the compiler world's word for each step that turns one representation into the next, progressive lowering in MLIR - stops at the object file; binding time (Scott's ladder: design, implementation, compile, link, load, run) is the one textbook ladder that reaches run time, but names times, not forms; LLVM's own paper aimed at "lifelong" analysis, compile to run. For a program acting on its own levels the words are reflection (introspection reads, intercession changes), Smith's reflective tower (3-Lisp, levels that are interpreters) and Kiczales' open implementation (a client given control over how its implementation is chosen - the exact word for choosing one's own lower layers per machine).
The reach, layer by layer (table layer_reach, 23 rows). Stable for a Rust program: its source and tokens (proc_macro), a parallel syntax tree (syn), LLVM IR as text (--emit=llvm-ir), assembly and objects (--emit, object, gimli), linking (build.rs: cargo::rustc-link-arg, linker scripts), PGO, what execve handed over (getauxval through rustix: HWCAP), the loader (libloading; glibc-hwcaps), the CPU (std::arch, safe #[target_feature], asm!). Stable crates with their own code generation: inkwell over a separate LLVM, Cranelift JIT, dynasm-rs, wasmtime. Published but unstable: rust-analyzer's ra_ap_* crates (0.0.370, weekly). Nightly only: expanded AST, HIR, THIR and MIR, as text (-Z unpretty) or as data (rustc_private with rustc_driver, as clippy, miri, Kani, Prusti, Creusot, Flux and Charon do); rustc_public, the stable MIR, is not on crates.io on 2026-12-07; other backends by -Z codegen-backend. Nobody: rustc's own instruction selection and register allocation. Measured here: on Arch's stable rustc, RUSTC_BOOTSTRAP=1 gives every -Z unpretty view (HIR 4 lines, THIR 139, MIR 19, stable MIR 16 for one add), but rustc_private cannot be linked at all - only a metadata stub ships without the rustc-dev component.
A program that rebuilds itself: evcxr calls rustc per snippet and loads the cdylib; Dioxus subsecond recompiles changed functions and swaps a jump table in the running process (a changed struct layout crashes it); cargo-multivers embeds one build per CPU-feature set and runs the matching one. None rebuilds itself for the machine it finds itself on.

Sources
: binding-time-scott, llvm-cgo-2004, mlir-toy-ch5, toolchain-wikipedia, smith-3lisp-popl84, kiczales-open-impl, proc-macro-docs, syn-docs, ra-ap-syntax, rustc-dev-guide-debugging, rustc-dev-guide-driver, rustc-public-goal-2026, kani-stable-mir, cg-clif-repo, cg-gcc-repo, inkwell-crate, cranelift-jit-crate, object-crate, cargo-build-scripts, rustc-pgo, rustix-param, libloading-crate, cargo-multivers-repo, evcxr-repo, subsecond-docs

About
: hardware-aware-rust

Material
: research/hardware-aware-rust/2026-12-07/


<a id="hardware-aware-rust-how-it-stands"></a>
### hardware-aware-rust-how-it-stands

Date
: 2026-12-07

Brief
: hardware-aware-rust answered: capabilities are needs, Rust's mechanisms pick adapters, the asking and the told choice are ours to add, Linux stays; four next steps

Question
: Where does hardware-aware-rust stand, for whoever takes it next?

Found
: Answered 2026-12-07 by 2026-12-07-capabilities-are-needs-adapters-asked, from the author's turns 2026-12-07-220615 and 2026-12-07-221112. Findings: hw-rust-measured-2026-12-07 (3 of 28 features in a default build; AVX2 44 us, SSE2 181, scalar 736), rust-hw-ways-2026-12-07 (14 Rust ways in hardware_ways; no declared, askable port list), os-from-parts-2026-12-07 (19 systems, distros and bypasses; all stop at drivers), lowering-chain-2026-12-07 (the name; layer_reach, 23 rows). Four needs added under run-instructions. Next: capability-providers-asked (failing test research/hardware-aware-rust/2026-12-07/capability_ports.rs; blocked by providers-of-a-need), cpu-probes-counted, per-level-build-measured, lowering-chain-named. Page: docs/hardware-aware-rust.md (tad q hardware-aware-rust). Not measured: nightly paths (no nightly here), whether a Rust global_asm! ifunc works, whether PGO profiles carry across CPUs.

About
: hardware-aware-rust


<a id="dialects-over-rust-2026-12-07"></a>
### dialects-over-rust-2026-12-07

Date
: 2026-12-07

Brief
: A dialect over Rust joins at source text or tokens; HIR and MIR are closed. Racket's #lang alone changes meaning, paid at module edges; ownership, strictness, static types stay

Question
: If Rust's layers were one self-shaping toolset, could any language be a dialect on it - which layer would a dialect lower into, who has done it, and what stays out of reach?

Found
: The author's turn 2026-12-07-222042: one Rust that shapes itself would be the ground on which any language is a dialect - syntax a matter of taste, not interop with existing code. Weighed against 20 systems where languages were built as dialects over one meaning.
Where a dialect joins decides what it may change. At the reader or source text, syntax only, and the host's meaning untouched in their own words: Hy ("at run time essentially Python code"), Fennel (Lua's semantics, a subset), Coconut, Wisp and sweet-expressions (a preprocessor that does not understand the code), Reason over OCaml's Parsetree, LFE over BEAM, and over Rust Oxur ("Rust semantics, Lisp syntax": s-expressions to Rust AST to Rust source, its two-way converter about 80% done) and rlisp (did not build as posted). At the expander, more: Racket's #lang swaps the reader and the expander's starting point, so a dialect may change evaluation order (Lazy Racket) and typing (Typed Racket) - paid where modules meet, strict code forcing promises, contracts at each typed-untyped boundary; Lean 4's elaborators may add notation and inference, never the kernel's type theory; Elixir and Template Haskell macros shape code, not special forms or Core. Sharing only a VM or an IR - Scala, Kotlin, Clojure on the JVM, Truffle, MLIR, LLVM - is not a skin: each is its own semantics, meeting by interop.
Over Rust, by layer (layer_reach): source text through a reader of our own is the most room - any token, comment and layout kept, rustc still checking everything - at the cost of mapping spans back for errors and rust-analyzer; proc macros give an in-file dialect inside Rust's lexer (balanced delimiters, Rust literals, operators split, no types); syn's AST the same room with structure; HIR, THIR and MIR are closed to dialects - no stable hook, nightly only to read, nothing takes MIR in from outside. Lowering a dialect into MIR would also skip type and borrow checking, which run before it.
What no skin changes, at any layer, because it is meaning: ownership and borrows (no GC), strict evaluation (laziness only as explicit thunks), static types, Result and panic rather than exceptions, no first-class continuations, monomorphisation - as the-front-end-thesis-tested and syntax-as-a-view-systems already found: one structure under semantically different languages nobody has shown.

Sources
: racket-guide-languages, lazy-racket, racket-manifesto, typed-racket-guide, lean-elaborators, rust-ref-proc-macros, hy-why, fennel-rationale, coconut-docs, srfi-119-wisp, srfi-110-sweet, elixir-macros, ghc-template-haskell, mlir-langref, truffle-framework, reason-what-and-why, oxur-crate, rlisp-show-hn, lfe-home, camlp5-revsynt, scala3-rewriting, graalvm-polyglot

About
: hardware-aware-rust


<a id="one-research-structure"></a>
### one-research-structure

Date
: 2026-12-07

Brief
: Composed pages sat flat beside table pages, hand-renewed: 3 of 14 stale, one query unstable; others list generated pages and fail CI on a diff

Question
: How is one-research laid out, does docs/ show its composed research pages, and how do others keep generated pages beside authored ones?

Found
: On main e2683ad docs/ held 43 table pages (tad render) and 12 composed pages (one query's md column each) flat, told apart only by the case of their names; OVERVIEW.md and WAYS.md were two more at the top. The README renewed the 14 by hand, unchecked: 3 were stale (actors, the-tree-of-needs - 77 needs said where 81 are held - idea-koyaanisqatsi) and idea-koyaanisqatsi's query gave 4 pages in 6 runs (an unordered string_agg). said was a stray of the pin job. GitHub held only main; locally 26 worktrees, all clean and merged, never ended. Others (tfplugindocs, Kubernetes hack/verify) keep generated pages apart, listed by the generator, regenerated and diffed in CI. Material: structure-review.md.

About
: one

Material
: research/one/2026-12-07/
