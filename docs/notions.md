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


<a id="fact-kept-as-copies"></a>
### One fact kept as several copies

What
: A version, pin, list, patch or sentence lives in more than one place with nothing deriving one from the other, so one moves and the others go stale.

Kind
: root

Noted
: 2026-12-02


<a id="place-assumed"></a>
### Where a thing lives is assumed, not declared

What
: A tool or a person assumes a path, a home or a checkout instead of asking the thing that knows where it is.

Kind
: root

Noted
: 2026-12-02


<a id="state-as-text"></a>
### State kept as free text, where it could be a record or read off

What
: A status, a go, an expectation or a result is typed by hand into prose or a script, instead of being a typed record or read from what happened.

Kind
: root

Noted
: 2026-12-02


<a id="once-per-variant"></a>
### Written once per variant

What
: A service, package or step is written for one init system, package format or device, with no neutral form the variants derive from.

Kind
: root

Noted
: 2026-12-02


<a id="limits-nobody-owns"></a>
### Limits and lifetimes nobody owns

What
: RAM disk, tokens, leftovers of ended runs, idle waits: a resource or a lifetime with no owner that ends or frees it. A second nature, not a matter of types.

Kind
: root

Noted
: 2026-12-02


<a id="nearest-instruction-wins"></a>
### The nearer instruction wins

What
: What an agent imitates is what is nearest - the existing files, a retired route in an item, a stored prompt - not the rule; a model no nearer than grep is routed around.

Kind
: root

Noted
: 2026-12-02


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
