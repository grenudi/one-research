<!-- Generated from data/ by tad. Do not edit by hand. -->

# Notions

<a id="one"></a>
### one

What
: The machine treated as what it is: one machine, one typed system of related data; programs are views, states and functions over it; it can produce files but does not run on files (the author, 2026-12-02).

Kind
: property

Noted
: 2026-12-02


<a id="model-not-askable"></a>
### A model exists but cannot be asked

What
: A tool holds the facts and relations typed, but the next tool or agent cannot ask it, so the relations are re-derived from its text with grep, sed and copies of its logic.

Kind
: root

Noted
: 2026-12-02

Explained
: The costliest trouble. A tool already holds the facts typed - osfact knows every part, service and file of an image - but there is no way to ask it, so the next tool or agent re-derives the same relations from its text with grep and sed. 15 walleye tests parse osfact's files; a 60-line script found a gap osfact's own check called ok; agents rename Rust by text search (20 hits where 4 were real) with a language server one call away. The model exists and is routed around, because parsing looks nearer than asking. Cure: every owner answers in a declared shape, by one command - and that is the easiest thing to reach.


<a id="fact-kept-as-copies"></a>
### One fact kept as several copies

What
: A version, pin, list, patch or sentence lives in more than one place with nothing deriving one from the other, so one moves and the others go stale.

Kind
: root

Noted
: 2026-12-02

Explained
: The most frequent trouble. A version, a pin, a list of parts or a sentence is written down in several places, and nothing derives one from the other - so when one moves, the others silently stay behind. Two image tests asserted the osfact pin was exactly 0.26.4 and blocked the tool that moves pins; the tools table, made to end copied specifics, held a stale version within hours; a pack script typed its own parts list, missed two, and cost a run on the phone; labs sat two turns behind a pin moved by hand. The fact itself was never in doubt - only which of its copies to believe. Cure: one owner holds it; everyone else asks or refers to it.


<a id="place-assumed"></a>
### Where a thing lives is assumed, not declared

What
: A tool or a person assumes a path, a home or a checkout instead of asking the thing that knows where it is.

Kind
: root

Noted
: 2026-12-02

Explained
: A tool or a person assumes where something lives - a path, a home, a checkout - instead of asking the thing that knows. Five tools each assumed a knowledge base sits at the repository root and all had to change in one day; nine of thirteen shared clones were off main and read as if they were main; one outgoing patch series lived in three homes and the author could not find it. Cure: a place is declared once and asked for.


<a id="state-as-text"></a>
### State kept as free text, where it could be a record or read off

What
: A status, a go, an expectation or a result is typed by hand into prose or a script, instead of being a typed record or read from what happened.

Kind
: root

Noted
: 2026-12-02

Explained
: A status, a go, an expectation or a result is typed by hand into prose or a script, where it could be a typed record or simply read off what happened. Re-entering a backlog item erased the author's go and cost an attended window; a coordinator reported done when a builder had only started; a review counted 2,138 branches where there were 68; a run took a stale image file. Cure: state is a record with its own shape, or is read from the thing itself - never retyped.


<a id="once-per-variant"></a>
### Written once per variant

What
: A service, package or step is written for one init system, package format or device, with no neutral form the variants derive from.

Kind
: root

Noted
: 2026-12-02

Explained
: A service or package is written for one init system or one package format, with no neutral form the others derive from. lpoco-awake existed only as a systemd unit, so walleye's OpenRC root failed both awake checks on two runs; three packages had only Alpine build files when Debian was chosen. No distribution has solved this either - Alpine and Nura hand-write two files per service. Cure: declare the service once; render each form.


<a id="limits-nobody-owns"></a>
### Limits and lifetimes nobody owns

What
: RAM disk, tokens, leftovers of ended runs, idle waits: a resource or a lifetime with no owner that ends or frees it. A second nature, not a matter of types.

Kind
: root

Noted
: 2026-12-02

Explained
: A second nature, not a matter of types. A resource or a lifetime has no owner that ends or frees it: builds filled the 16 GB RAM disk to 100 percent from ended runs; 91 GB of old build output nobody empties; lanes idle 35 percent of the time waiting on an hourly waker; tokens short enough to allow one agent at a time. A typed whole would make each of these visible as a row with an owner; it would not cure them.


<a id="nearest-instruction-wins"></a>
### The nearer instruction wins

What
: What an agent imitates is what is nearest - the existing files, a retired route in an item, a stored prompt - not the rule; a model no nearer than grep is routed around.

Kind
: root

Noted
: 2026-12-02

Explained
: Also a second nature. An agent imitates what is nearest - the 177 shell files already there, a retired route still named in an item, a stored prompt - not the rule written further away. Keepers followed a dead job route for 15 hours; half of one agent folder restated another. It is also why a typed model alone is not enough: if grep is nearer than the question, grep wins.


<a id="one-owner-per-fact"></a>
### One owner per fact

What
: Every fact has exactly one place that holds it and answers for it; everywhere else it is asked for or derived, never written again. One whole does not mean one store.

Kind
: property

Noted
: 2026-12-02


<a id="asking-nearer-than-deriving"></a>
### Asking is nearer than re-deriving

What
: The owner's answer is the easiest thing to reach and to imitate - one command, typed output - so that nobody greps its files. A model that is harder to ask than to parse is routed around.

Kind
: property

Noted
: 2026-12-02


<a id="reference-by-identity"></a>
### Owners refer to each other by identity

What
: A fact in one owner points at a fact in another through a checked reference - an id that must exist there, or a fingerprint of the thing - not through a name, a path or a version typed as text.

Kind
: property

Noted
: 2026-12-02


<a id="text-is-a-rendering"></a>
### Text is a rendering

What
: Unit files, images, pages, patches and command output are produced from the typed whole, from the same code path as its data form; nothing reads them back to learn what the system is.

Kind
: property

Noted
: 2026-12-02


<a id="programs-are-views"></a>
### Programs are views

What
: A test, a report, a check, a build step is a question asked of the whole and kept true as it changes - the author's 'different views, different states, and functions that relate in the same one'.

Kind
: property

Noted
: 2026-12-02


<a id="whole-known-before-it-runs"></a>
### The whole is known before it runs

What
: What is in the system - parts, services, who reads what, what was proven - is declared and checked in one place before anything boots, so that a gap is refused at composition, not found on the device.

Kind
: property

Noted
: 2026-12-02


<a id="pays-on-day-one"></a>
### Each step pays on day one

What
: Every step toward one must leave its first user better off at once, alone - rhizome's bar. No step asks everything to move first.

Kind
: property

Noted
: 2026-12-02


<a id="identity-by-content"></a>
### Identity by content

What
: A thing is named by a hash of what it is and what it rests on; names are labels. Unison definitions, the Nix and Guix stores, git objects, IPLD, Prolly trees, ostree, rhizome's fingerprint.

Kind
: mechanism

Noted
: 2026-12-02


<a id="schema-over-what-exists"></a>
### A schema laid over what already exists

What
: The data stays where it is; a declared schema checks it. dt-schema over devicetree, YAML netlink specs, BTF, Android VINTF, apk v3's ADB, Nura's deviceinfo_schema.toml, recutils, tad's tables.toml.

Kind
: mechanism

Noted
: 2026-12-02


<a id="typed-interface-askable"></a>
### A typed interface that can be introspected

What
: Programs talk through declared, discoverable interfaces: systemd varlink (io.systemd.*), Fuchsia FIDL, WIT and the component model, Cap'n Proto, Midori's async interfaces, Limbo channels, Nushell's plugin protocol.

Kind
: mechanism

Noted
: 2026-12-02


<a id="facts-as-tables"></a>
### System state as facts you can ask

What
: The running or composed system as tables or facts with a query language: osquery, Barrelfish's System Knowledge Base, DBOS's claim, Talos resources, Datomic's datoms, ROSI.

Kind
: mechanism

Noted
: 2026-12-02


<a id="adapters-not-import"></a>
### Adapters, not import

What
: One question spans sources that stay where they are, each behind a small adapter: Trustfall's four-method Adapter, osquery extensions, Steampipe, Glean indexers. The federation that lets each fact keep one owner.

Kind
: mechanism

Noted
: 2026-12-02


<a id="views-kept-true"></a>
### Views kept true

What
: The system tracks what an answer read and recomputes only that when facts change: salsa's red-green in rust-analyzer, differential dataflow, DBSP/Feldera, Talos controllers.

Kind
: mechanism

Noted
: 2026-12-02


<a id="translate-on-read"></a>
### Translation on read

What
: Old and new shapes of data live together and are converted when read, not migrated in one stroke: Cambria's lenses, Unison's update and upgrade, Baseline's operation-based evolution.

Kind
: mechanism

Noted
: 2026-12-02


<a id="same-path-text-and-data"></a>
### One code path for text and data

What
: A tool's human output and its typed output come from the same emit calls, so they cannot disagree: FreeBSD's libxo, bootc status ('never parse the human form'), systemd's --json verbs.

Kind
: mechanism

Noted
: 2026-12-02


<a id="provided-and-required"></a>
### Provided and required, paired and checked

What
: Each part says what it provides and what it needs, and the pairing is checked before running: Android VINTF manifest and matrix, Guix service extensions, Fuchsia use/offer/expose, Genode session routing, Hubris app.toml.

Kind
: mechanism

Noted
: 2026-12-02


<a id="substrate-first"></a>
### The general substrate first

What
: WinFS, NEPOMUK, OpenDoc, Eve and Subtext each asked every program and user onto one new general substrate before any one of them was better off, and each fell with its patron or its performance bar. Rhizome named the same risk.

Kind
: risk

Noted
: 2026-12-02


<a id="own-kernel-cost"></a>
### A kernel of one's own

What
: Every component or language OS (Genode, seL4, Fuchsia, Redox, Theseus, Hubris) needs its own drivers per SoC; none was found on a Qualcomm phone, and only Genode reached telephony on any phone (PinePhone), by reusing Linux drivers.

Kind
: risk

Noted
: 2026-12-02


<a id="typed-inside-strings-at-the-edge"></a>
### Typed inside, strings at the edge

What
: Every system read is typed within its own boundary and falls back to strings where it meets another: Nix's bash builders and activation script, systemd Exec lines, deviceinfo sourced by shell, 9P's bytes. The join between owners is absent everywhere - it is the piece nobody has.

Kind
: risk

Noted
: 2026-12-02


<a id="schema-change-of-live-data"></a>
### Changing the shape of living data

What
: Typed, long-lived state must change shape without a stop-the-world migration; local-first research calls it open, and tad's checked rows in git have no answer yet beyond editing every row.

Kind
: risk

Noted
: 2026-12-02
