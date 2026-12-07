<!-- Generated from data/ by tad. Do not edit by hand. -->

# Questions

<a id="nura-deviceinfo-contribution"></a>
### nura-deviceinfo-contribution

Question
: Does the author want our device facts and a typed export offered to Nura's (formerly postmarketOS) deviceinfo_schema.toml? It is the smallest shared vocabulary found; nothing goes upstream without his word.

Status
: open

About
: schema-over-what-exists

Asked
: 2026-12-02


<a id="trustfall-as-the-query-surface"></a>
### trustfall-as-the-query-surface

Question
: Should the join layer be Trustfall (one schema over tad, osfact, cargo metadata, rustdoc, each behind an adapter; a tad adapter could go upstream) rather than DuckDB foreign tables? Open: whether it expresses transitive closure, its cost on 10^5 rows, one main maintainer.

Status
: open

About
: adapters-not-import

Asked
: 2026-12-02


<a id="rust-definition-fingerprint"></a>
### rust-definition-fingerprint

Question
: No tool was found that fingerprints Rust definitions by structure and dependencies (rhizome's Hypha phase 3). When rust-ide-one runs rust-analyzer for every agent, is its graph the place to compute it - rhizome's first step delivered as rows?

Status
: open

About
: identity-by-content

Asked
: 2026-12-02


<a id="schema-change-for-checked-rows"></a>
### schema-change-for-checked-rows

Question
: How does a tad table change shape without editing every row and every reader at once? Cambria's translate-on-read lenses and a buf-breaking style check on tables.toml are the two leads; idealkb's followers already feel it at every release.

Status
: open

About
: schema-change-of-live-data

Asked
: 2026-12-02


<a id="a-running-phone-asked-typed"></a>
### a-running-phone-asked-typed

Question
: On the running phone, what answers typed? On systemd images varlink (io.systemd.*) and udevadm's JSON export exist; on OpenRC images nothing does. Is a small resident answerer (Talos's resources, osquery's tables) wanted, or is asking at composition enough?

Status
: open

About
: facts-as-tables

Asked
: 2026-12-02


<a id="limits-and-lifetimes-second-nature"></a>
### limits-and-lifetimes-second-nature

Question
: 8 of 47 pains are limits and lifetimes nobody owns and the nearer instruction winning - not a matter of types. Does one make them visible enough (every run, lease and leftover a row with an owner), or do they need their own direction?

Status
: open

About
: limits-nobody-owns

Asked
: 2026-12-02


<a id="theseus-graph-of-our-binaries"></a>
### theseus-graph-of-our-binaries

Question
: Is a dependency graph read from our own Rust binaries' relocations (Theseus's per-section graph) worth having on Linux, outside a single address space? Cheap to try; value unknown.

Status
: open

About
: identity-by-content

Asked
: 2026-12-02


<a id="oberon-ibm-i-genera-unread"></a>
### oberon-ibm-i-genera-unread

Question
: Oberon/A2, Genera, IBM i (from IBM's own documentation) and 9front were not read from a primary source on 2026-12-02. What do they add to the picture, if anything beyond the mechanisms already named?

Status
: open

About
: one

Asked
: 2026-12-02


<a id="an-eighth-nature-or-a-twelfth-question"></a>
### an-eighth-nature-or-a-twelfth-question

Question
: Is the list complete? Time and change are folded into origin and lifetime, and money, energy and attention into places and limits. Does any system or pain show a thing that is none of the seven natures, or a need that is none of the eleven questions?

Status
: answered

Answer
: Yes to both. Several independent standards have kinds we lack - a time-span, the name as its own thing, carrier as distinct from content, a past happening, quantity with unit - and ask questions we do not: when (in two senses), how much, out of what, what is it called, in what condition, who holds it now. The lists are not yet changed; see question which-kinds-and-questions-to-add.

Answered by
: who-grasps-each-notion-best

About
: one

Asked
: 2026-12-02


<a id="a-level-for-every-thing"></a>
### a-level-for-every-thing

Question
: Should the picture get its third side - the kind, the variant, this one - so that every answer says which level it speaks of? It would name two of our troubles exactly (variants without their kind; a fact about this one stated of the kind) and it is what osfact already half does with a part, its form per init, and the installed file.

Status
: open

About
: kind-variant-and-this-one

Asked
: 2026-12-02


<a id="how-each-relation-is-known"></a>
### how-each-relation-is-known

Question
: Should every connection between things carry how it is known - declared, observed or tested, and under what conditions? Most dependencies in our tools are only declared; a device run that proved a part is the one tested kind we already record.

Status
: open

About
: a-hidden-relation-is-a-claim-until-tested

Asked
: 2026-12-02


<a id="undoing-as-its-own-event"></a>
### undoing-as-its-own-event

Question
: Where in our work is removing or rolling back treated as installing played backwards - package removal, a pin moved back, a schema change undone - and what did the ground already change in between?

Status
: open

About
: causes-loop-and-undoing-is-not-reversing

Asked
: 2026-12-02


<a id="general-systems-and-bateson-unread"></a>
### general-systems-and-bateson-unread

Question
: General systems theory claims laws that hold for systems of any kind, and Bateson wrote of the pattern which connects; neither was read from its own text. Do they state the seven kinds or the eleven questions already, or contradict them?

Status
: open

About
: the-model-is-a-raft

Asked
: 2026-12-02


<a id="which-kinds-and-questions-to-add"></a>
### which-kinds-and-questions-to-add

Question
: The completeness test found kinds and questions that archives, libraries, museums, trade standards and the old lists have and ours lack. Which belong in ours? Strongest candidates: a time-span and a name as kinds of thing; when (and when learned), how much in what unit, and what is it called as questions.

Status
: open

About
: every-thing-answers-for-itself

Asked
: 2026-12-02


<a id="identity-needs-an-anchor"></a>
### identity-needs-an-anchor

Question
: The counter-positions say a thing cannot be only its relations: something must anchor it. The practices anchor it in its origin - a birth record, a specimen, a registration. Should 'which one are you' be answered by origin held fast, with names as labels, for every kind of thing we model?

Status
: open

About
: relations-make-the-thing

Asked
: 2026-12-02


<a id="which-stage-knows-each-fact"></a>
### which-stage-knows-each-fact

Question
: For the facts our tools ask today (which kernel, which init, which panel, which run proved a part): at which stage is each known, and which of them do we now type by hand at a later stage?

Status
: open

About
: a-chain-of-bindings

Asked
: 2026-12-03


<a id="what-is-under-our-machines"></a>
### what-is-under-our-machines

Question
: What does each of our phones consist of beneath what Linux is shown - which processors, which fixed code, which per-unit values - and which of it can be asked at all?

Status
: open

About
: layers-are-weak-coupling-not-walls

Asked
: 2026-12-03


<a id="where-to-keep-the-reasons"></a>
### where-to-keep-the-reasons

Question
: The reasons are in no artifact. Is recording the author's turns and decisions with the work (as now) enough to answer 'why' for a part later, or does each part need its reasons attached where it is made?

Status
: open

About
: the-reasons-stay-in-people

Asked
: 2026-12-03


<a id="a-lisp-for-one"></a>
### a-lisp-for-one

Question
: Should one have a Lisp, and if so which, for what, and how does it sit beside Rust - code as data, querying code without grep or sed, a REPL to talk to the code, a store of facts instead of an ORM, references between records, structural versioning, ids and hashing?

Status
: answered

Answer
: Not yet, on the whole field of 113 Lisps: gc-native, own-vm, host-runtime and interpreter Lisps ruled out as second runtimes; no-GC learned; only a Lisp inside crius' Rust shell stays open, Steel first, decided by a measure

Answered by
: 2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius

Asked
: 2026-12-07


<a id="a-store-of-facts-for-one"></a>
### a-store-of-facts-for-one

Question
: Is the join among owners of facts a Datalog over facts in Rust (ascent, differential-dataflow) - Datomic's model without its JVM - or do tad's typed tables and named queries already hold it; and what does an owner's live state look like as facts?

Status
: open

About
: one-owner-per-fact

Asked
: 2026-12-07


<a id="a-script-that-declares-its-needs"></a>
### a-script-that-declares-its-needs

Question
: Scripts set up most of a system, yet none can declare the programs, libraries and system state it needs and have them made true - the shell is never at home in its distro, and rust-script and cargo stop at crates. How should a program or script of ours say what it needs, who makes each need true, and would OS-wide package management through cargo make sense?

Status
: answered

Answer
: Declared once in Rust (argenv grown), made true by each fact's owner - the distro package, systemd drop-ins - and checked by asking them; cargo stays crates-only, no setup scripts

Answered by
: 2026-12-07-needs-declared-once-made-true-by-their-owners

About
: one-owner-per-fact

Asked
: 2026-12-07


<a id="the-os-described-as-data"></a>
### the-os-described-as-data

Question
: What should the description of a whole OS as data be, and what is its stack - so that databases, configs and OS state are intelligible in one way with ikb's data, as a graph of references, without translators or reparsers?

Status
: answered

Answer
: tad rows for what is declared, one Rust crate per owner that renders, reads live and checks, drift as a query; tad grows five edges (references across bases, owner-answered tables, list references, pull and inbound, declared views) - no new format, no Datalog engine under it

Answered by
: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

About
: one

Asked
: 2026-12-07


<a id="every-program-an-actor-with-declared-inputs"></a>
### every-program-an-actor-with-declared-inputs

Question
: Should every program run as an isolated actor that sees an ordinary FHS and declares what it takes from other actors - each input real, a mock, a pinned version, or changed live - so the OS manages all software one way; and has someone built it already?

Status
: open

About
: one

Asked
: 2026-12-07


<a id="a-programs-surface"></a>
### a-programs-surface

Question
: What are all the surfaces of a program - every way bytes enter, leave or are shared with it - and is each one a region of memory plus a statement of how to read it, with network transport a pluggable piece of the OS rather than of each program?

Status
: answered

Answer
: Partly: surfaces mostly move memory and most is uncontracted, but 21 of 62 are not data and the network cannot be hidden; declare doors with semantics, the network an explicit binding, the command line one rendering (2026-12-07-the-command-line-is-a-rendering)

Answered by
: 2026-12-07-a-surface-is-declared-doors-transport-a-binding

Asked
: 2026-12-07


<a id="a-program-composition"></a>
### a-program-composition

Question
: How is a program composed from source to running bytes - Rust followed layer by layer, other languages laid beside it, shared backend or not - and is a language only a front end over shared structures, so that syntax could be a switchable view over one coherent program?

Status
: answered

Answer
: Partly: languages are front ends over shared structures (LLVM IR, GIMPLE, bytecode), but those sit below meaning and do not reverse; syntax can be a view only at the lossless tree, over one semantics - one holds that layer, and a skin waits on a round-trip measure

Answered by
: 2026-12-07-a-program-is-held-at-its-lossless-tree-a-skin-is-measured

Asked
: 2026-12-07


<a id="there-is-no-one-offs"></a>
### there-is-no-one-offs

Question
: Is a one-off - a change or act with no owner, no end and no record - a destructive habit that costs its maker and others soon after, as our own records show; what separates it from a legitimate try; and what does one already do against it and what is missing?

Status
: open

Asked
: 2026-12-07


<a id="idea-koyaanisqatsi"></a>
### idea-koyaanisqatsi

Question
: Is most software bloat and mess - duplicated libraries, language package managers beside the distro, curl-pipe-sh, containers around the distro, drift, one-off scripts - caused by one split in how people think, the separation of responsibilities that lets a developer ignore the OS, distro and stack beneath; or is that split a necessary division of labour whose fault is missing contracts between layers; and what would make one system with preferences as options, and a distro that speaks for itself to developers?

Status
: open

About
: one

Asked
: 2026-12-07


<a id="needs-declared-or-computed"></a>
### needs-declared-or-computed

Question
: Should a program's needs be declared once (one's decision 2026-12-07-needs-declared-once-made-true-by-their-owners) or computed from what it actually uses (the rhizome's calculation, raised in idea-koyaanisqatsi) - or the declaration checked against the computed closure, and who owns each?

Status
: open

About
: one

Asked
: 2026-12-07


<a id="the-tree-of-needs"></a>
### the-tree-of-needs

Question
: What does a computer program need, every need bottom up as one tree, with what provides each on this machine and how many duplicate it; is a representation data; and what should one do? (The author gave no name; the Top named it the-tree-of-needs - renamed if he names it.)

Status
: answered

Answer
: A program's needs are one tree of 76 rows under act-on-state; what provides each here is asked of its owners, never typed or parsed, and duplicates are counted beside it; a representation is composed on demand, never read back for data where its composing layer can be asked

Answered by
: 2026-12-07-needs-are-rows-providers-are-asked

Asked
: 2026-12-07


<a id="event-based-model"></a>
### event-based-model

Question
: Should a change to machine state - a file, a record, a memory region - be told to everyone it affects, with who changed it, when and why, instead of being discovered after behind locks; is Rust's borrow checker that model applied locally; what exists in hardware, OS and software, and what should one do? (The author's name for it.)

Status
: answered

Answer
: Changes are mostly told (29 of 40 ways); who (13) and why (6) are lost, and only the writer can state why. No owner by ultimatum: every actor on a state is seen and each one's way chosen from that view - none, subscribe, a hold window - a single writer only where writes conflict, for a term, under one protocol all follow. The borrow checker is a static exclusion proof. First step: who-acts-on.

Answered by
: 2026-12-07-sharing-is-chosen-from-a-view-of-all

About
: one

Asked
: 2026-12-07


<a id="our-owners-workarounds"></a>
### our-owners-workarounds

Question
: (event-based-model) Are our own owners - practice 47 (one owner per fact, others ask it) and the keeper (the only session that changes a device, serving its queue under a lease) - the workaround the author names, made because no one could see the whole, or the outcome a view of all would choose? Weighed 2026-12-07 (sharing-chosen-from-all-2026-12-07): the keeper is a single writer where writes conflict (a reboot, a flash), bounded by a lease and with a visible queue - closer to a chosen outcome - but fixed in advance, never re-chosen, and those waiting are not told when their turn comes; practice 47 guards against copies that drift (17 of 47 pains), which is about one truth, not about who may act, yet others ask the owner rather than being told. Not settled: the author's word on whether he means these too.

Status
: open

About
: one

Asked
: 2026-12-07


<a id="event-lisps-and-layers"></a>
### event-lisps-and-layers

Question
: Which Lisps are event-based, and how deep - language, runtime, OS, hardware; which have a transparent part in the shared composition layers (HIR, MIR, LLVM IR, machine code), measured; is there one with both or a path to one; and could the missing hardware be made - a PCB from JLCPCB in a PCIe slot - or does a plug-in exist? (The author proposed the name lisps-event-based-hir-thir-ir-llvm; a purpose's name is capped at 24 characters, so the Top named it event-lisps-and-layers.)

Status
: answered

Answer
: No Lisp alive has events below its runtime, and none has such events together with a readable shared layer; no plug-in card helps across PCIe. Beyond PCs, fabric on a SoC can tell a core of a change in under 100 ns - so: the cores' own events measured first (x86 and ARM), then a SoC with fabric (PYNQ-Z2), a PCIe FPGA only for a named batch task, a custom JLCPCB board last

Answered by
: 2026-12-07-hardware-order-beyond-pcs

Asked
: 2026-12-07


<a id="hardware-aware-rust"></a>
### hardware-aware-rust

Question
: Does Rust's toolset let a program be written as ports and adapters over hardware capabilities - a core on what all hardware has, adapters for the best a machine offers, a slower fallback where a capability is missing - chosen per machine, even by code that writes code; where does that sit bottom up (hardware, kernel, OS, Rust's layers); is bypassing the OS easier this way; and can one program be composed on demand per hardware and per wanted outlets, other Rust programs its parts, standing on Linux until it consumes it - and has anyone done it? (The author's name.)

Status
: answered

Answer
: Yes for ports and adapters: Rust picks at compile, load and run time (an adapter worth 16.8x here); missing is only the asking and a told choice, added to the os-data reader. A program reaches its layers stably except HIR to MIR (nightly). Nobody stands on Linux until consuming it; all stop at drivers, so Linux stays. The chain is the lowering chain.

Answered by
: 2026-12-07-capabilities-are-needs-adapters-asked

About
: one

Asked
: 2026-12-07
