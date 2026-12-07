# The OS described as data

**The question.** A machine's setup is spread over many stores - the package database, systemd's units, the kernel's config, files under /etc - and our own knowledge sits in yet other bases. Each speaks its own shape, so seeing them together means writing translators and parsers between them. The author asked what one way of describing a whole OS as data should be, and its stack: one where configs, live state and ikb's records are read together as a graph of references, not through layers of conversion.

**The answer.** Keep what a person decides about a machine as typed rows in tad, the database our knowledge bases already use: each row has an id and points at others by id, which is the graph. Each owner of a part of the system - systemd, pacman, the kernel - gets one small Rust program that writes its native files from those rows. What the machine is doing is read back as rows when asked, never copied: first through osquery, already installed here, which has a table for systemd's units, users, the kernel and mounts; our own Rust reader only where osquery has none. Comparing the two is a query. We read 23 formats and engines; each would have added a second language or runtime. tad needs to grow five small abilities - mainly pointing into another database and reading a live answer as a table - not to be replaced.

**What comes next.** First, tad learns to point a row at a row of another database and to treat an owner's live answer as a table; a prepared test fails until it does. Then a reference may hold a list, and any row can be read with what it points to, or with what points at it. Then one lab machine's systemd units and users are written as rows and turned into real files by a Rust generator, checked against the files they replace.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q os-data`, 2026-12-07) - 23 formats and engines in 3 groups, 46 sources each read on the day it names. It builds on [a Lisp for one](lisp.md) and [what a script needs](needs.md).*

## 1. The stack

What a person decides about a machine is written once, as rows. What the machine is doing stays with the program that owns it, and is read when asked. One Rust crate per owner does three things: it writes the owner's files from the rows, reads the owner's live state back as rows, and holds the owner's checks.

```mermaid
flowchart LR
    subgraph tad["tad: one graph of typed rows, references by id"]
        decl[("declared rows<br/>units, users, folders,<br/>packages, kernel fragment")]
        ikb[("ikb bases<br/>decisions, research, backlog")]
        live[["tables answered by their owner<br/>read when asked, never stored"]]
        decl -- "reference into another base" --> ikb
        drift{{"drift: a named query<br/>declared vs observed"}}
        decl --> drift
        live --> drift
    end
    subgraph crate["one Rust crate per owner"]
        render["render"]
        read["read (adapter)"]
        check["fixed checks<br/>(ascent where a fixpoint is needed)"]
    end
    decl --> render
    render --> files["native files<br/>units, drop-ins, sysusers.d,<br/>tmpfiles.d, PKGBUILD, .config"]
    files --> owners[("the owners<br/>systemd, pacman, the kernel")]
    owners -- "osquery tables first:<br/>systemd_units, users, kernel, mounts" --> osq[["osqueryi --json<br/>(installed, enrolled via osctrl)"]]
    osq --> live
    owners -- "where osquery lacks: libalpm,<br/>argenv, kernel .config" --> read
    read --> live
    check -.-> drift
    classDef edge fill:#fef3c7,stroke:#b45309,color:#111827
    class live edge
```

*What to see: one store for what is decided, none for what is observed. The amber box and the reference into another base are what tad does not do yet - the first two steps.*

## 2. The names for the "graph, EDN, Lisp" world

The names the author asked for. Entity-attribute-value facts, or datoms (Datomic's word): each fact is one thing's id, an attribute, and a value. A reference: a value that is another thing's id, so a change to that thing is seen everywhere. Datalog: a language of rules over such facts, where a rule may build on itself (everything that depends on X, through others). Pull: reading a thing with what it refers to nested inside, built when read. Property graph and RDF: two other ways to store the same nodes and edges. All of these are one model; it is a property of the data - stable ids and declared references - and SQL or Datalog is only the spelling of a question over it.

```mermaid
flowchart LR
    row["a tad row<br/>{id: sshd, host: walleye,<br/>wants: [network-online]}"]
    row -- "unfolded" --> f1["sshd · host · walleye"]
    row -- "unfolded" --> f2["sshd · wants · network-online"]
    f1 -- "reference: an id" --> n["walleye<br/>{arch: arm64}"]
    p["pull: sshd read with<br/>walleye nested inside"] -.-> row
    i["inbound: what points at walleye?<br/>sshd, network-online"] -.-> n
```

*What to see: the EDN map the author was shown and a tad row are the same thing - an id, attributes, and ids of other things. The facts (datoms) are the row unfolded; pull and inbound are two ways of reading it.*

## 3. The field, by how a Rust program would hold it

The same ruling as for a Lisp: what lives beside Rust owns our values in a second runtime, so every fact crosses a boundary and gets a second shape - the translator the author wants gone.

```mermaid
flowchart LR
    inside["Inside our Rust process<br/>10 formats and engines<br/><i>adopt</i>"]
    through_c["Through C<br/>2 formats and engines<br/><i>learn</i>"]
    beside["Beside Rust<br/>11 formats and engines<br/><i>leave</i>"]
    classDef adopt fill:#dcfce7,stroke:#15803d,color:#111827
    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827
    class inside adopt
    class through_c learn
    class beside leave
```

### 1. Inside our Rust process (10)

*a Rust crate, or a text format read by one: its values are Rust values.* **Ruled: adopt.** the only group whose values stay Rust's own, in our process, with no second runtime: the stack is chosen from here - tad on DuckDB for rows and queries, ascent for the fixed recursive checks; within it, a dormant engine (CozoDB) or a second store (IndraDB, Oxigraph) is still left by its own row

| Name | Kind | Maturity | Seen | What it holds | Stance, and why |
|---|---|---|---|---|---|
| CozoDB | facts or graph |  | last release 0.7.6 2023-12-11, last commit 2024-12-04; issues 309, 310 and 312 unanswered (seen 2026-12-07) | stored relations with recursive Datalog, graph algorithms, time travel | **leave**: right shape, activity too low to build on |
| Datalog in Rust: ascent, datafrog, crepe, differential-dataflow | facts or graph |  | ascent push 2026-11-26, differential-dataflow push 2026-12-07, datafrog 2.0.1 2026-10, crepe 0.2.0 2025-12 (seen 2026-12-07); Cozo dormant since 2024-12, Mentat archived | relations and recursive rules over facts, as Rust crates; differential-dataflow incrementally | **learn**: Datomic's query model without a JVM or a Lisp: the store of facts the author asks for, in Rust |
| DuckDB recursive CTEs and DuckPGQ | facts or graph |  | DuckDB v2.0.1 2026-11-20; DuckPGQ pushed 2026-12-02 (seen 2026-12-02) | SQL tables; WITH RECURSIVE with USING KEY; SQL/PGQ property graphs via extension | **adopt**: answers 'everything that depends on X' with what we already run |
| [IndraDB](https://github.com/indradb/indradb) | facts or graph | stable | 5.0.0, 2025-08-16; quiet (seen 2026-12-07) | property graph of vertices and edges with UUIDs; traversal, no rules | **leave**: a second store with less than tad already has: no rules, no schema of fields |
| Oxigraph | facts or graph |  | 0.5.13 2026-10-22 (seen 2026-12-02) | RDF triples, SPARQL 1.1 | **leave**: NEPOMUK's lesson on RDF applies |
| ascent, crepe, datafrog | facts or graph |  | ascent 0.8.1 2026-08-29, crepe 0.2.0 2025-12-14, datafrog 2.0.1 2026-10-12 (seen 2026-12-02) | Datalog rules as Rust macros or library calls over in-memory relations | **adopt**: small way to run fixed recursive rules over rows read from tad |
| [EDN (Extensible Data Notation)](https://github.com/edn-format/edn) | format | production | spec last commit 2014-01-08 (seen 2026-12-07) | Clojure's data syntax with tagged literals; spec frozen, readers in many languages | **leave**: by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime |
| Dhall | format |  | standard v23.1.0 and Haskell 1.42.2 both January 2025; serde_dhall 0.13.0 in 2025-09 (seen 2026-12-02) | total, non-Turing-complete typed configuration with a formal standard | **leave**: low activity |
| [KDL](https://kdl.dev) | format | stable | spec 2.0.0, 2024-12; kdl crate 6.7.1, 2026-05 (seen 2026-12-07) | node trees with arguments and properties; no references, no types | **leave**: a nicer syntax, not a model: nothing of references, rules or owners |
| Nickel | format |  | 1.18.0 on 2026-09-19; crate nickel-lang 2.2.0 (seen 2026-12-02) | gradual static types, contracts as schemas, record merge | **learn**: written in Rust with a library crate, so the one candidate if TOML plus Rust types stops sufficing |

### 2. Through C (2)

*a C or C++ library linked in, or an extension of DuckDB, which tad already runs.* **Ruled: learn.** held through C inside DuckDB or linked in: DuckPGQ would give graph patterns over tad's own tables, Souffle full Datalog; both wait until a question needs them that a recursive query or ascent cannot answer plainly

| Name | Kind | Maturity | Seen | What it holds | Stance, and why |
|---|---|---|---|---|---|
| DDlog, Souffle, egglog, Mangle | facts or graph |  | DDlog archived 2023-07-07; Souffle 2.5 2025-03-24; egglog 3.0.0 2026-08-19; Mangle pushed 2026-11-04 (seen 2026-12-02) | Datalog dialects: incremental (DDlog), compiled to C++ (Souffle), with equality saturation (egglog), with aggregation (Mangle) | **learn**: DDlog's line continues in DBSP; none is a fit to embed |
| [DuckPGQ](https://github.com/cwida/duckpgq-extension) | facts or graph | young | commit 2026-12-03, no tagged release; built for DuckDB 1.5.5 to 2.0.1 (seen 2026-12-07) | SQL/PGQ property graphs declared over existing tables: vertex and edge tables, path patterns | **learn**: the graph reading the author asks for, over tad's own tables with no copy - but research-grade; revisit when a path pattern is needed that a recursive query cannot say plainly |

### 3. Beside Rust (11)

*its own runtime or server - a JVM, Go, Guile, Nix, Postgres - reached over a boundary.* **Ruled: leave.** a JVM, a Go runtime, a server or another language's evaluator owns the values beside Rust's, so every fact crosses a boundary and gets a second shape - the translator the author wants gone (the same reason as the Lisp decision). Their ideas are taken without the runtime: Datomic's facts and pull, Nix's typed options, Guix's service graph, osquery's table per owner, mgmt's watching

| Name | Kind | Maturity | Seen | What it holds | Stance, and why |
|---|---|---|---|---|---|
| [mgmt](https://github.com/purpleidea/mgmt) | whole-OS model | young | 1.1.0 2026-06-23 (seen 2026-12-07) | Reactive graph in its typed mcl language: pkg (via PackageKit), file, svc, user, converged continuously; small community | **learn**: by its group (satisfied_by: distro-manager): Driving the host's own manager keeps one owner of what is installed, but every tool writes names per distro by hand (comtrya, metapac, Ansible: 'will not translate them'); the missing piece is a need named by capability - a command, a library, a file - that each distro resolves |
| Datomic, Datalevin, DataScript, Datahike | facts or graph |  | Datalevin 1.2.11 2026-11-21, Datahike pushed 2026-12-02 (seen 2026-12-02) | datoms (entity, attribute, value, transaction, op), schema as attributes, immutable db values, Datalog | **learn**: the reference model for facts with time and schema as data |
| [Steampipe](https://steampipe.io) | facts or graph | production | v2.5.5, 2026-12-02 (seen 2026-12-07) | APIs as Postgres foreign tables, one plugin per API | **learn**: the adapter pattern again - one plugin per owner, read at query time - on Postgres and Go |
| TerminusDB | facts or graph |  | v12.0.9 2026-10-28 (seen 2026-12-02) | schema-checked JSON-LD documents in a graph with commits, diff/patch, WOQL datalog | **leave**: same idea as tad plus git but as a server; nothing to embed |
| XTDB v2 | facts or graph |  | v2.2.1 2026-11-26 (seen 2026-12-02) | SQL rows with system time and valid time, dynamic tables, Arrow storage | **leave**: bitemporality is worth knowing; the runtime does not fit |
| [osquery](https://github.com/osquery/osquery) | facts or graph | production | 5.25.0 of 2026-12-03 upstream; Arch packages 5.23.1; pacman_packages since 5.24.0 (seen 2026-12-07) | system state as SQL tables declared in .table specs (46 Linux, 57 POSIX, 56 cross-platform); extensions add tables over Thrift | **adopt**: its table per owner, filled when asked and read-only, is the adapter pattern the OS description needs; used as the first reader of the owners it has tables for, never as the place questions are joined (research osquery-as-the-read-side-2026-12-07) |
| CUE | format |  | v0.18.0 on 2026-11-24 (seen 2026-12-02) | types and values in one lattice; order-independent unification; converts JSON Schema, OpenAPI, Protobuf | **learn**: strongest merge guarantees, but not native to our Rust tools |
| [Jsonnet](https://jsonnet.org) | format | stable | v0.22.0, 2026-03-24 (seen 2026-12-07) | JSON with functions, imports and inheritance | **leave**: no gain over Nickel; templates of text-like data, no references |
| Pkl | format |  | 0.33.1 on 2026-11-18 (seen 2026-12-02) | configuration as code with validation | **leave**: JVM toolchain does not fit our stack |
| [GNU Guix and Guix System](https://codeberg.org/guix/guix) | whole-OS model | production | master commit 2026-12-02; tag v1.5.0 dated 2026-01-21 (seen 2026-12-02) | operating-system declaration; service types connected by extensions into a DAG; G-expressions stage build code; extension-graph and shepherd-graph in Dot, queries in recutils | **learn**: cleanest model of one part contributing typed data to several others |
| [NixOS module system and modular services](https://github.com/NixOS/nixpkgs) | whole-OS model | production | NixOS manual 26.05; nixpkgs pushed 2026-12-02 (seen 2026-12-02) | declared options with types, merged definitions, nixos-option; system.services.<name> with portable process.argv plus a systemd-specific module | **learn**: the only typed init-neutral service core found; matches osfact's init adapter |

Ask: `tad q candidates --family fact-database`, `tad q candidates --family other`, `tad q rulings --question the-os-described-as-data`

## 4. What was found

1. **The graph the author wants is a model (identity, references, pull), not a syntax or a store: formats add a language, engines a runtime; tad on DuckDB already has the model**
2. **osquery's table-per-owner is the adapter pattern itself: use it as the first reader of systemd, users, kernel and mounts, Rust adapters only where it lacks; pacman_packages is in 5.24, Arch has 5.23.1**
3. **tad checks 100k rows in 0.54 s, linear; a desktop declares a few hundred rows and its owners hold ~14k facts, 549k with file lists: declared fits tad, observed stays live**
4. **tad lacks five edges for one view: references into another base, a table that is its owner's live answer, references in a list, pull and inbound reads, declared views**

<details><summary>The graph the author wants is a model (identity, references, pull), not a syntax or a store: formats add a language, engines a runtime; tad on DuckDB already has the model</summary>

*Asked:* Which formats and fact or graph engines fit a whole OS described as data, read as one graph with ikb's data, from Rust?

What the author was shown (an entity with an id, attributes, references by id, the map unfolded into datoms, nested only when read) is one model with four names: entity-attribute-value (EAV) or datoms for the facts, a reference for an attribute whose value is another entity's id, Datalog for the rules and questions over them, pull for the nested read. The world holds it in three families, and none is a syntax question:

- Formats (EDN, CUE, Nickel, Dhall, Pkl, KDL, Jsonnet): ways to write values down. EDN has no references beyond convention; CUE, Nickel and Pkl check and merge values but know nothing of owners or live state; KDL is syntax only. Only Nickel and KDL live inside Rust. Each would be a second language over rows tad already declares and checks.
- Facts and rules (Datomic, XTDB, DataScript, Datahike, CozoDB, Souffle, DDlog, ascent, crepe, datafrog): Datomic is the reference model but JVM and closed source; XTDB, DataScript and Datahike are JVM or Clojure; CozoDB is the right shape in Rust but has had no commit since 2024-12-04 and its issues go unanswered; DDlog is archived. ascent and crepe take facts at run time but rules only at compile time: good for fixed checks written by an owner, not for asking new questions.
- Graphs (Oxigraph/RDF, TerminusDB, IndraDB, DuckPGQ): RDF needs a URI and an ontology per thing (NEPOMUK's lesson); TerminusDB is a server; IndraDB has less than tad; DuckPGQ puts SQL/PGQ graph patterns over existing DuckDB tables, but is research-grade.
- Live state (osquery, Steampipe, mgmt, Puppet's Facter): every working system keeps observed state with its owner and reads it at query time, one adapter (table plugin, foreign table) per owner. osquery is the nearest: one table per subsystem filled by generate() when asked, read-only, point-in-time, joins but no references, no Rust SDK.
- Whole-OS models (NixOS modules, Guix System): the best prior art for a typed declaration of a whole system, each bringing its own language and store.

What follows: the graph the author wants is a property of the data - identity and declared references - not of the query language. tad rows already are entities (a row's key is its id, its fields its attributes, a reference rule makes a field a typed edge), and DuckDB under tad already walks them recursively (WITH RECURSIVE, USING KEY). What is missing is not a store or a syntax but four abilities at the edges of one base: refer into another base, read an owner's answer as a table, hold references in a list, and read nested or backwards along declared references.

*Material:* [research/the-os-described-as-data/2026-12-07/](../../research/the-os-described-as-data/2026-12-07/)

Ask: `tad q row --id os-description-field-2026-12-07`

</details>

<details><summary>osquery's table-per-owner is the adapter pattern itself: use it as the first reader of systemd, users, kernel and mounts, Rust adapters only where it lacks; pacman_packages is in 5.24, Arch has 5.23.1</summary>

*Asked:* How can we use osquery, installed and enrolled here through osctrl, as the read side of the OS description?

Asked by the author through the Top: how can we use osquery, installed and enrolled here through osctrl (grenudi/osctrl-arch)? Weighed as the read side of decision 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges, on the lab machine, read-only (material osquery.txt).

What it is. One SQLite virtual table per subsystem, declared in a .table spec and filled by a generate() function when a query asks; read-only, point-in-time; scheduled queries run by osqueryd, with differential results (rows added and removed since the last run) sent to osctrl, which keeps the history; extensions add tables as separate processes over Thrift.

What it gives here. 153 tables in osquery 5.23.1, among them the owners the OS description needs first: systemd_units (systemd's own D-Bus names in its columns), users, groups, user_groups, kernel_info, kernel_modules, mounts, file and hash, startup_items. It is already installed, running (osctrl-osqueryd.service) and enrolled. One answer of systemd's 410 units as JSON takes 0.69 s with the process start. Scheduled differential queries give drift over time without our code, kept by osctrl - not in tad.

pacman. The Top's belief was right for this machine and is wrong upstream: osquery merged a pacman_packages table on 2026-08-13 (PR 9035, closing an issue open since 2020) and ships it in 5.24.0, 5.24.1 and 5.25.0; Arch and CachyOS still package 5.23.1, so it is absent here. The table reads pacman's own database files and gives name, version, source, install reason and more, but no dependencies and no file list.

What it costs. (1) It is a runtime beside Rust, in C++; but it holds none of our values - it answers a question and is gone, like systemctl - so the ruling against runtimes beside Rust does not bite. (2) Its own names (systemd_units.id, not unit; lists as comma strings) and no references between rows: our declared shape is written once, in the select that answers a tad table, which is a mapping declared in one place, not a parser. (3) A second SQL (SQLite) beside DuckDB: only as the question a table asks its owner, never as the place questions are joined. (4) A Rust SDK barely lives (osquery-rust-ng, 5 recent downloads); extensions are Go first. (5) Arch's package lags upstream by two releases.

Verdict. Its virtual-table model is exactly the adapter pattern the decision needs - one table per owner, declared, filled when asked, read-only - so it is used, not only learned from: osquery is the first reader. A tad table answered by its owner can name an osqueryi --json select as its answer, so systemd, users, groups, the kernel and mounts are read through osquery with no code of ours, as soon as tad-joins-another-owners-answer lands. A Rust adapter of ours is written only where osquery has no table or not the fact we need: pacman's dependencies and file lists (libalpm), argenv surfaces, a kernel config fragment, and pacman_packages itself until Arch ships osquery 5.24. Not taken: osquery as the place where questions are joined (no references, a second SQL), and osquery extensions in Rust (the SDK is too thin to build on).

*Material:* [research/the-os-described-as-data/2026-12-07/](../../research/the-os-described-as-data/2026-12-07/)

Ask: `tad q row --id osquery-as-the-read-side-2026-12-07`

</details>

<details><summary>tad checks 100k rows in 0.54 s, linear; a desktop declares a few hundred rows and its owners hold ~14k facts, 549k with file lists: declared fits tad, observed stays live</summary>

*Asked:* Does tad hold a whole OS's description, and how many facts does a desktop declare and observe?

tad 0.8.0 (DuckDB 1.5.5) was timed on one declaration - nodes, packages, units naming their host, package and the unit they want - at five sizes, three runs each (material scale/times.txt): tad check 0.01 s at 1k rows, 0.06 s at 10k, 0.27 s at 50k, 0.54 s and 54 MB at 100k, 2.75 s and 260 MB at 500k - linear, about 5.4 microseconds a row. A named recursive query (every unit that wants a unit, through others, joined to host and package) takes 0.05, 0.10, 0.33, 0.63 and 2.6 s: mostly loading the JSON. tad set of one row rewrites the table: 0.75 s at 100k, 3.7 s at 500k. A dangling reference among 100k rows is found and named. The data is 5.5 MB at 100k rows, 29 MB at 500k.

How many facts a desktop has, counted read-only on the lab machine (Arch, systemd 262; material machine-counts.txt). Declared by a person: 262 explicit packages, 33 enabled unit files, 15 files under /etc/systemd - a few hundred rows, plus a kernel config fragment not counted. Held by owners: 1798 packages, 650 unit files, 415 loaded units, 113 sysusers lines, 219 tmpfiles lines, 50 users, 9905 kernel config symbols, 1229 files under /etc - about 14k facts; and 549241 package files.

So the Top's guess holds in direction and is generous in size: what is declared is hundreds to a few thousand rows, where tad checks in tens of milliseconds; what is observed is about 14k facts without file lists, not 50k, and over half a million with them. Copying observed state into tad would cost 3 s a check and 3.7 s a write at the file-list size, and every copy would be stale the moment the owner changes - the second owner one-owner-per-fact forbids. Read live, it costs nothing at rest.

*Material:* [research/the-os-described-as-data/2026-12-07/](../../research/the-os-described-as-data/2026-12-07/)

Ask: `tad q row --id tad-scale-and-a-desktops-facts-2026-12-07`

</details>

<details><summary>tad lacks five edges for one view: references into another base, a table that is its owner's live answer, references in a list, pull and inbound reads, declared views</summary>

*Asked:* What must tad grow to hold the OS description and ikb's data as one graph, and is a Datalog engine under it needed?

Read in tad-engine's source (tad/src/lib.rs, check_rules) and tried in two probe bases (material probe/). A reference rule today names tables of the same base, compares one field's text with the target's key, and is checked by tad check. What an OS description joined with ikb's data needs, and how tad 0.8.0 answers:

1. A reference into another base (a unit carrying out a decision of one-research): to = ["one-research:decisions"] is read as a table of this base that does not exist, so every value "names nothing". Not supported.
2. A table that is its owner's answer, read when asked and never stored (systemd's units, pacman's packages): an unknown key in a table's declaration is ignored without a word, and the table reads as empty. Not supported, and not refused either.
3. A reference held in a list (a unit wants several units): the field's type list is accepted, but the rule compares the whole list's JSON text, so ["network-online"] and even [] are refused while an element naming nothing is never named. Wrong today.
4. Reading along references: a named query can walk them (WITH RECURSIVE runs, timed in research tad-scale-and-a-desktops-facts-2026-12-07), but each query writes its joins by hand; nothing reads a row nested with what it refers to (pull), or lists what refers to a row (the inbound edges), although tad knows every reference from its rules. Not supported generically.
5. A view other queries and references can use (a declared, named, possibly recursive view, like a Datalog rule): a named query cannot be used by another. Not supported.

Recursion itself is not missing: DuckDB's recursive queries run under tad today, and ascent can run fixed rules over rows read from tad in Rust. So the answer is to grow tad at these five edges rather than put a Datalog engine under it: the store, the checks, the git history and ikb's records all stay, and each addition pays on its first use. Items 1 and 2 are the open backlog item tad-joins-another-owners-answer; 3 to 5 are new.

*Material:* [research/the-os-described-as-data/2026-12-07/](../../research/the-os-described-as-data/2026-12-07/)

Ask: `tad q row --id what-tad-lacks-for-one-view-2026-12-07`

</details>

## 5. The decision

**The OS is described in tad rows, rendered by one Rust generator per owner, observed live through one adapter per owner, drift a query; tad grows five edges, no new format or engine** (`2026-12-07-the-os-is-described-in-tad-which-grows-five-edges`, 2026-12-07)

The OS is described as data in tad, and tad grows - no new format, no Datalog engine under it, no copy of observed state. The Top's proposal holds, with its gaps named:

- **Declared: typed rows in tad.** What a person chooses about a machine - units, users, folders, explicit packages, a kernel config fragment, argenv surfaces - are rows with ids, fields and reference rules, in git, checked by tad check. A row is an entity, its fields its attributes, a reference rule a typed edge: the model the author was shown in EDN, without a second syntax. A desktop declares a few hundred rows; tad checks 100k in 0.54 s.
- **Rendered: one Rust generator per owner.** The rows become the owner's native files (systemd units, drop-ins, presets, sysusers.d, tmpfiles.d; PKGBUILD; kernel config fragments; argenv surfaces). Files are renderings, never read back to learn what the system is (decision 2026-12-02-one-is-the-join-among-owners).
- **Observed: read live through one adapter per owner, never copied.** systemd, pacman and the kernel keep their state; a Rust adapter per owner answers it as rows in a declared shape, over the owner's own interface (D-Bus or varlink, libalpm, /proc and /sys), never by parsing its text output. To tad it is a table that is its owner's answer.
- **Checked: drift is a query.** Declared joined with observed, both ways; ascent (Rust, rules fixed at compile time, facts at run time) only where a check needs a fixpoint SQL says badly.
- **One crate per owner, three faces:** render, read, check - the same owner answers for its files, its live state and its rules.

**One view across all data.** ikb's bases, the OS description and later stores become one graph by references between bases and tables answered by their owners, read along declared references: nested (pull) and backwards (inbound). tad must grow five edges for this (research what-tad-lacks-for-one-view-2026-12-07), carried by tad-engine's backlog in this order: tad-joins-another-owners-answer (references into another base; a table that is an owner's answer), tad-reference-in-a-list, tad-pull-and-inbound, tad-declared-views. Recursion is already there (DuckDB WITH RECURSIVE, USING KEY).

**The failing tests.** research/the-os-described-as-data/2026-12-07/probe/joins (tad check must say all is well; 5 problems today) and probe/dangling-list (must refuse exactly u-missing; today it refuses the wrong thing). They are the proofs of the first two items, for tad-engine's suite.

**For the author's question of names.** What he called the "graph databases, EDN, Lisp thingies" are entity-attribute-value facts (datoms), references by identity, Datalog rules and pull reads. The graph is a property of the data - stable ids and declared references - not of the query language: tad's rows have it, and SQL over them is only the way a question is spelled. A Datalog notation over tad stays open for later as a way of writing questions, compiled to the same SQL - never a second store.

*Why.* The author's turns of 2026-12-07 (2026-12-07-os-description-what-to-settle-on, 2026-12-07-os-description-one-way-with-all-data): one way of working across ikb, configs, OS state and future stores, as graphs and references, without translators or reparsers. The field (research os-description-field-2026-12-07, 23 candidates with rulings by how Rust holds them): every format adds a language, every engine beside Rust adds a runtime, the one Rust Datalog store is dormant, and every live-state system keeps state with its owner. The measure (research tad-scale-and-a-desktops-facts-2026-12-07): declared rows are few and tad is fast enough by two orders; observed facts are many and change by themselves. The probe (research what-tad-lacks-for-one-view-2026-12-07): what is missing is five edges of tad, not a store. It rests on this base's decisions of 2026-12-02 (one is the join among owners) and 2026-12-07 (no Lisp for logic; needs declared once and made true by their owners).

<details><summary>What was weighed and not chosen</summary>

- **EDN, KDL, Jsonnet as the source format**: a second syntax for the same rows, nothing of owners or live state; EDN's references are a convention; to keep both is the translator the author wants gone.
- **CUE, Pkl** (Go, JVM) and **Dhall** (crate behind its spec): checkers of declared values in a second language and runtime; tad's declaration already checks. **Nickel**: learned, the one Rust-native choice if rows ever need Nix-style defaults and merging - not now.
- **NixOS modules, Guix System as the model**: the best prior art for a typed whole system, each with its own language and store - a second owner of what is installed (research of a-script-that-declares-its-needs). Their typed options and service graph are learned.
- **A Datalog engine under tad - CozoDB**: the right shape in Rust, but no commit since 2024-12-04 and unanswered issues; a second store for data tad and git already hold. **Souffle**: C++, through C; **DDlog**: archived.
- **ascent or crepe as the query layer**: rules are fixed at compile time, so a new question needs a rebuild; kept for owners' fixed checks only.
- **Datomic, XTDB, DataScript, Datahike**: the reference model, on the JVM or ClojureScript - beside Rust (ruling with_rust beside).
- **RDF with Oxigraph, TerminusDB**: a URI and an ontology per thing (NEPOMUK's lesson), or a server to run.
- **DuckPGQ** for graph patterns: research-grade; learned, for when a path pattern says what a recursive view cannot.
- **Copying observed state into tad** (snapshots of systemd, pacman, the file lists): 14k facts, 549k with file lists, 3 s a check and 3.7 s a write at that size, stale the moment the owner changes - a second owner.
- **osquery or Steampipe as the adapter layer**: the right pattern (a table per owner, filled when asked) on C++ with Thrift and no Rust SDK, or on Postgres under AGPL; no references between rows.

</details>

*Binds:* tad-engine (four backlog items), lab-tools (generator, adapter, drift), one-research, the Top Coordinator who passes them.

*Not now.* A Datalog notation for asking questions over tad, compiled to the same SQL, stays open for later; so do graph patterns (DuckPGQ) and Nickel for defaults and merging. None is a second store, and none is needed for the first steps.

### Amended: 2026-12-07-the-os-is-described-in-tad-which-grows-five-edges

**The read side starts with osquery where it has the owner's table, answering tad tables with no code of ours; Rust adapters only where it lacks: pacman deps and files, argenv, kernel config** (`2026-12-07-osquery-is-the-first-reader`, 2026-12-07)

The read side starts with osquery, where it has the owner's table. A table answered by its owner (tad-joins-another-owners-answer) may name an osqueryi --json select as its answer: systemd_units, users, groups, user_groups, kernel_info, kernel_modules, mounts, file and hash are read through the osquery already installed and enrolled here through osctrl, with no code of ours. The select is where osquery's names become our declared shape, written once in the table's declaration. Our own Rust adapter, over the owner's interface, is written only where osquery has no table or not the fact needed: pacman's dependencies and file lists (libalpm), argenv surfaces, a kernel config fragment, and pacman's packages until Arch ships osquery 5.24 or later. Questions are still joined in tad on DuckDB, never in osquery. History over time - osquery's scheduled differential queries - stays in osctrl, read when asked, not copied into tad.

This amends the point "Observed: read live through one adapter per owner" only; the rest stands.

*Why.* The author asked how osquery could be used (through the Top, 2026-12-07). Research osquery-as-the-read-side-2026-12-07: its table per owner, filled when asked and read-only, is the adapter pattern itself; 153 tables here, systemd's 410 units in 0.69 s; it holds none of our values, so the ruling against runtimes beside Rust does not bite; pacman_packages exists upstream since 5.24.0 but not in Arch's 5.23.1.

<details><summary>What was weighed and not chosen</summary>

osquery as the place questions are joined: no references between rows, comma strings for lists, and a second SQL beside DuckDB. osquery extensions written in Rust: osquery-rust-ng is alive but barely used (5 recent downloads); the official SDKs are Go and Python. A Rust adapter for every owner first: code for facts osquery already answers. Copying osctrl's differential history into tad: a second owner of it.

</details>

*Binds:* lab-tools (the adapters), osctrl-arch, tad-engine (owner-answered tables).

*Not now.* A Datalog notation for asking questions over tad, compiled to the same SQL, stays open for later; so do graph patterns (DuckPGQ) and Nickel for defaults and merging. None is a second store, and none is needed for the first steps.

## 6. Next, and what proves each done

```mermaid
flowchart LR
    tad_joins_another_owners_answer["tad joins another owners answer"]
    tad_reference_in_a_list["tad reference in a list"]
    tad_pull_and_inbound["tad pull and inbound"]
    tad_declared_views["tad declared views"]
    os_declared_rows_rendered_by_their_owner["os declared rows rendered by their owner"]
    systemd_answers_as_a_table["systemd answers as a table"]
    osquery_5_24_on_arch["osquery 5 24 on arch"]
    os_drift_is_a_query["os drift is a query"]
    os_declared_rows_rendered_by_their_owner --> os_drift_is_a_query
    systemd_answers_as_a_table --> os_drift_is_a_query
    tad_joins_another_owners_answer --> os_drift_is_a_query
    tad_joins_another_owners_answer --> systemd_answers_as_a_table
    tad_reference_in_a_list --> tad_pull_and_inbound
```

| Step | For | Proof |
|---|---|---|
| tad-engine: a table may be another owner's answer, and a reference may point into another base (the join nobody has) | tad-engine | research/the-os-described-as-data/2026-12-07/probe/joins: tad check says all is well there (2026-12-07 with tad 0.8.0: 5 problems - decided_by names nothing in one-research:decisions, observed_as names nothing in running); the probe belongs in tad-engine's suite as a fixture |
| tad-engine: a reference rule over a list field checks each element and names the one that names nothing | tad-engine | research/the-os-described-as-data/2026-12-07/probe/dangling-list: tad check exits 1 with exactly one problem, naming u-missing (2026-12-07, tad 0.8.0: 2 problems, comparing the lists' whole text, neither naming u-missing); and in research/the-os-described-as-data/2026-12-07/probe/joins the wants lists pass |
| tad-engine: read a row nested with what it refers to (pull), and list what refers to it (inbound), from the declared reference rules alone | tad-engine | a test to write in tad-engine over research/the-os-described-as-data/2026-12-07/probe/joins: tad pull --id sshd --depth 2 gives sshd with its host walleye and its wanted units nested; tad pull --id walleye --inbound lists sshd and network-online - with no query written for either |
| tad-engine: a declared view - a named, possibly recursive SQL view that queries and reference rules use like a table | tad-engine | a test to write in tad-engine: a view wanted_by (recursive) declared beside the tables; a named query selects from it, and a reference rule may point into it; tad check fails when the view's SQL fails |
| lab-tools: one lab machine's declared units and users as tad rows, rendered to native files by a Rust generator of their owner (systemd: units, drop-ins, presets, sysusers.d, tmpfiles.d) | lab-tools | a test to write in lab-tools: the generator's output for the rows of the lab machine is byte-equal to the files it replaces, and systemd-analyze verify passes on it |
| lab-tools: systemd's units, users, groups, the kernel and mounts read live as rows in a declared shape - first through osquery's tables (osqueryi --json), never parsed from text and never stored | lab-tools | the table running of research/the-os-described-as-data/2026-12-07/probe/joins answered on the lab machine by osqueryi --json select id as unit, active_state as active from systemd_units, and tad check there passes |
| osctrl-arch: osquery 5.24 or later on Arch, so pacman_packages answers what is installed and why (explicit or dependency) | osctrl-arch | on the lab machine osqueryi --json "select count(*) from pacman_packages where install_reason = 'explicit'" equals pacman -Qqe / wc -l (262 on 2026-12-07) |
| lab-tools: drift is a named query - what is declared and not observed, and what is observed and not declared - over declared rows joined to the owners' live answers | lab-tools | on the lab machine the query lists nothing once the generator's files are in place, and lists exactly a unit disabled by hand |

Ask: `tad q next --about the-os-described-as-data`

## 7. Where it came from

*The author, 2026-12-07T07:14:13+01:00:* "so about the OS description as data, what can we settle on ? what are best candidats and whats the stack ?" (`tad q row --id 2026-12-07-os-description-what-to-settle-on`)

*The author, 2026-12-07T07:14:13+01:00:* "about the research, the conversation with gemini that i shared mentioned 
"

In data-oriented Lisp / EDN / graph models, you don't embed a copy of the other record or create a SQL foreign-key table. Instead, you give each record an identity (such as an entity ID, UUID, or tagged ID) and store that reference inside an attribute of the new record.
1. Referencing Another Record in EDN / Graph Data
Suppose you already have a node record (say :walleye with ID 101), and you want to add a service record that references it:
;; Existing entity (e.g., ID 101)
{:db/id     101
 :node/name "walleye"
 :node/arch :arm64}

;; New service record referencing node 101 via :service/host
{:db/id         205
 :service/name  "the-one-indexer"
 :service/port  7474
 :service/host  101          ;; Direct entity reference (or #ref/node 101)
 :service/deps  [102 108]}    ;; Vector of references to other entities

In a triple/datom (EAV) representation, that single service map expands into flat facts:
 * [205 :service/name "the-one-indexer"]
 * [205 :service/port 7474]
 * [205 :service/host 101]   ← points to entity 101
 * [205 :service/deps 102]   ← multi-valued reference
 * [205 :service/deps 108]
2. Why Ref ..." (`tad q row --id 2026-12-07-os-description-one-way-with-all-data`)

<details><summary>The 46 sources, each with what was taken and the day it was read</summary>

- [ascent: logic programming in Rust](https://github.com/s-arash/ascent) - read 2026-12-07: Datalog rules as a Rust macro, recursive, stratified negation, aggregation, lattices, parallel; facts set at run time as the program's relation fields before run(); rules fixed when compiled
- [awesome-lisp-languages](https://github.com/dundalek/awesome-lisp-languages) - Read 2026-12-07 (last push 2026-06-25): the list of Lisp dialects the census started from
- [awesome-sysadmin](https://github.com/awesome-foss/awesome-sysadmin) - Read 2026-12-07: configuration management, build and packaging sections; gave CINC, OpenVox, Rudder, Lmod, EasyBuild
- [crates.io API: versions, dates and licences of Rust crates](https://crates.io/api/v1/crates/trustfall) - read 2026-12-02: ra_ap_hir 0.0.369 (2026-11-30), salsa 0.28.7, trustfall 0.8.2, rustdoc-types 0.61.0, cozo 0.7.6 (2023-12-11), ascent 0.8.1, crepe 0.2.0, datafrog 2.0.1, dbsp 0.394.0, automerge 0.12.0, loro 1.19.1, yrs 0.28.2, wasmtime 51.0.0, capnp 0.28.3, adapton 0.3.31 (2019).
- [GitHub REST API: repository, release, licence, language and issue metadata for about 95 repositories](https://api.github.com/repos/unisonweb/unison) - read 2026-12-02: licence id, last push date, archived flag and latest release tag for each system; e.g. Unison 2.0.2 on 2026-11-22, DDlog/Noms/Adapton/stack-graphs/Kuzu archived, Cozo last release 2023-12-11, unison issue 4443 'remove patches from UCM' closed.
- [README files of the studied repositories read through the GitHub API](https://api.github.com/repos/obi1kenobi/trustfall/readme) - read 2026-12-02: project self-descriptions and status lines, e.g. Cozo pre-1.0 no stability promise, stack-graphs no longer supported, CodeQL CLI needs a commercial licence for closed code, dark-next not production ready, rustdoc JSON unstable per cargo-semver-checks.
- [READMEs of Pkl, KCL, Dhall, Nickel and CUE](https://github.com/nickel-lang/nickel) - read 2026-12-02: Pkl is configuration as code with validation; KCL is a constraint-based record and functional language in Rust with a Rust SDK; Dhall is programmable but not Turing-complete with a formal standard; Nickel has sound gradual typing and contracts; CUE converts to and from JSON Schema, YAML, OpenAPI, Protobuf.
- [CozoDB and Mozilla Mentat repositories](https://github.com/cozodb/cozo) - Read 2026-12-07: Cozo's last commit 2024-12-04 (dormant); mozilla/mentat archived, last push 2018
- [crates.io API: nickel-lang, nickel-lang-core, serde_dhall, osquery-rust-ng, cargo_metadata](https://crates.io/) - read 2026-12-02: nickel-lang 2.2.0 described as stable library interface (2026-06), nickel-lang-core 0.19.0, serde_dhall 0.13.0 (2025-09), osquery-rust-ng 2.0.0 (2025-12), cargo_metadata 0.23.1.
- [crates.io API: ascent, crepe, datafrog, cozo, oxigraph, nickel-lang-core, kdl, indradb-lib, pkl-rs, duckdb, dhall](https://crates.io/api/v1/crates/) - read 2026-12-07: nickel-lang-core 0.19.0, kdl 6.7.1, dhall 0.13.0 (behind the spec), pkl-rs an empty 0.0.0, duckdb crate 1.20001.0
- [crepe: Datalog in Rust procedural macros](https://github.com/ekzhang/crepe) - read 2026-12-07: rules compiled from a macro; facts given at run time with extend(); stratified negation
- [CUE documentation: Introduction](https://cuelang.org/docs/introduction/) - read 2026-12-02: types and values share one lattice; combining values is associative, commutative and idempotent; constraints may not contradict; definitions can be extracted from Go and Protobuf.
- [Datomic data model](https://docs.datomic.com/whatis/data-model.html) - read 2026-12-02: a database is a set of immutable datoms (entity, attribute, value, transaction, add/retract); universal schema of attributes; a db is an immutable point-in-time value.
- [Datomic is Free](https://blog.datomic.com/2023/04/datomic-is-free.html) - read 2026-12-02: on 2023-04-27 Datomic binaries were released under Apache 2.0 without fees; the source is not open; development continues at Nubank.
- [Datomic Pro releases](https://docs.datomic.com/releases-pro.html) - read 2026-12-07: 1.0.7745 of 2026-10-16; binaries Apache-2.0, source closed; JVM
- [DuckDB: USING KEY in recursive CTEs](https://duckdb.org/2025/05/23/using-key.html) - read 2026-12-07: since 1.3 a recursive CTE can update rows by key instead of appending, so graph walks and fixpoints stay small
- [DuckDB docs 2.0: WITH clause](https://duckdb.org/docs/2.0/sql/query_syntax/with.html) - read 2026-12-02: recursive CTEs with USING KEY keyed union tables and aggregates, graph traversal and shortest-path examples; cycle detection is manual; mutually recursive CTEs are not supported.
- [DuckPGQ: DuckDB community extension for SQL/PGQ](https://duckdb.org/community_extensions/extensions/duckpgq) - read 2026-12-07: INSTALL duckpgq FROM community, built for DuckDB 1.5.5 to 2.0.1; from 2.0 also SET active_grammar_extensions; a CWI research project where some features may still be under development
- [DuckPGQ](https://duckpgq.org/) - read 2026-12-02: community extension adding SQL/PGQ (CREATE PROPERTY GRAPH, MATCH, ANY SHORTEST); a research project and work in progress; on DuckDB 2.0 needs SET active_grammar_extensions.
- [GitHub API: releases, commits and issues of the OS-as-data candidates](https://api.github.com) - read 2026-12-07: latest release, last commit and licence of CUE (v0.18.0, 2026-11-24), Nickel (1.18.0, 2026-09), Dhall (1.42.2, 2025-01), Pkl (0.33.1, 2026-11-18), Jsonnet (v0.22.0), Datomic Pro (2026-10), XTDB (v2.2.1, 2026-11-26), DataScript (1.8.1), Datahike (2026-12-07), CozoDB (0.7.6 of 2023-12, last commit 2024-12-04, issues #309 #310 #312 unanswered), Oxigraph (0.5.13, 2026-10-22), crepe (0.2.0, 2025-12), ascent (0.8.1, commit 2026-11-26), datafrog (2.0.1), DDlog (archived), TerminusDB (v12.0.9), Souffle (2.5), IndraDB (5.0.0, 2025-08), DuckDB (v2.0.1, 2026-11-20), DuckPGQ (commit 2026-12-03, no tagged release), osquery (5.24.1, 2026-10-29), Steampipe (v2.5.5, AGPL-3.0), mgmt (1.1.0, 2026-06)
- [GitHub API: releases, tags, commits and licence fields for the listed repositories](https://api.github.com/) - read 2026-12-02: latest release or commit dates and SPDX licence labels for nix, nixpkgs, mobile-nixos, systemd, osbuild, bootc, osquery, talos, os-tools, cue, nickel, kcl, pkl, dhall, dt-schema, composefs, ostree, mkosi, buck2, bazel, drgn, steampipe, ignition, snapd, dinit, s6-rc, finix, NixNG, fleet, zephyr, libcamera and others.
- [GNU Guix 1.5 released](https://phoronix.com/news/gnu-guix-1.5-released) - read 2026-12-07: Guix System 1.5.0, early 2026; the system declared as Scheme records whose service types extend each other in a graph
- [Codeberg API: guix/guix repository, tags and commits](https://codeberg.org/api/v1/repos/guix/guix) - read 2026-12-02: non-mirror repository on Codeberg, latest commit 2026-12-02, latest tag v1.5.0 dated 2026-01-21.
- [Guix Consensus Documents 001 (GCD process) and 002 (Codeberg migration)](https://codeberg.org/guix/guix-consensus-documents) - read 2026-12-02: GCD 001 accepted (deliberation 2025-01-22) defines the decision process; GCD 002 accepted 2025-05-07 moves repositories, issues and patches to Codeberg; documents 001-008 are listed.
- [GNU Guix Reference Manual source (doc/guix.texi, master)](https://codeberg.org/guix/guix/raw/branch/master/doc/guix.texi) - read 2026-12-02: services are connected by extensions forming a DAG; guix system extension-graph and shepherd-graph emit Dot or other backends; G-expressions stage build code; aarch64-linux supported; image types include pine64, pinebook-pro, rock64, novena.
- [Census of every Lisp and Lisp-like system (110 rows, JSON Lines)](https://github.com/grenudi/one-research/blob/main/research/lisp/2026-12-07/census.jsonl) - Read 2026-12-07: 110 Lisps with lineage, memory, host, typing, purpose, maturity, last release or commit, named users; dates from the GitHub, GitLab, Codeberg, crates.io APIs and GNU ftp listings; 'not read' where none was read
- [mgmt: next generation config management](https://mgmtconfig.com/) - read 2026-12-07: a resource graph applied reactively, watching live resources instead of polling; Go, GPL-3.0; its language mcl is functional, not Datalog
- [Census of tools that let a script or a machine declare what it needs (133 rows, JSON Lines)](https://github.com/grenudi/one-research/blob/main/research/scripts-and-os-state/2026-12-07/census.jsonl) - Read 2026-12-07: 133 tools with who satisfies the need (own store, distro manager, distro package, image, checks only, reads only), purpose, maturity, last release; from the GitHub, Codeberg, salsa, gitlab.archlinux, Alpine GitLab, Hackage APIs
- [[Nepomuk] Nepomuk in 4.13 and beyond](https://mail.kde.org/pipermail/nepomuk/2013-December/004858.html) - read 2026-12-02: RDF raises the knowledge needed to contribute, Virtuoso is not designed for the desktop and uses hundreds of megabytes, one store as index and data store caused duplication; Baloo splits the needs without RDF.
- [Nickel language site](https://nickel-lang.org/) - read 2026-12-02: opt-in static typing, contracts to validate data against a schema, merge of modular blocks into a configuration.
- [NixOS manual source: Activation script](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/doc/manual/development/activation-script.section.md) - read 2026-12-02: the activation script is a bash script built from string snippets with deps ordering, executed on every boot and switch.
- [NixOS Manual (26.05)](https://nixos.org/manual/nixos/stable/) - read 2026-12-02 (first 100k characters only): definitions without a declaration are errors, list definitions merge, mkForce resolves conflicts, nixos-option reports the merged value.
- [NixOS manual source: Modular Services](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/doc/manual/development/modular-services.md) - read 2026-12-02: status in development since 25.11; system.services.<name> is attrsOf submodule with a portable module (process.argv) and a systemd-specific module; other service managers can declare their own options.
- [nixpkgs nixos/modules/system/service/README.md (design decision log)](https://raw.githubusercontent.com/NixOS/nixpkgs/master/nixos/modules/system/service/README.md) - read 2026-12-02: records the naming choices, no enable option for now, all process options under a process tree; portable directory holds service.nix and config-data modules.
- [osctrl-arch: osctrl for Arch Linux](https://github.com/grenudi/osctrl-arch) - read 2026-12-07: osctrl and osquery from a signed pacman repository, one machine watching itself on 127.0.0.1; osqueryd enrolled as osctrl-osqueryd.service
- [osquery: creating tables and the SDK](https://osquery.readthedocs.io/en/stable/development/creating-tables/) - read 2026-12-07: one table plugin per OS subsystem whose generate() builds rows at query time from the query's constraints; required columns; extensions as separate processes over Thrift; no Rust SDK; read-only, point-in-time, joins but no references
- [osquery PR 9035: Add a pacman_packages table](https://github.com/osquery/osquery/pull/9035) - read 2026-12-07: merged 2026-08-13, in 5.24.0 and later; reads pacman's local desc files, no libalpm; columns name, version, source, install_reason and others; no depends, no file list. Closes issue 6477 (open since 2020)
- [osquery-rust-ng: osquery extensions in Rust](https://github.com/withzombies/osquery-rust) - read 2026-12-07: crate 2.0.0, last push 2026-01-15, 9 stars, 5 recent downloads - alive but barely used; the official SDKs are Go (pushed 2026-06-30) and Python (pushed 2024-07)
- [osquery docs: SDK and extensions](https://osquery.readthedocs.io/en/stable/development/osquery-sdk/) - read 2026-12-02: extensions are separate processes registering tables, config and logger plugins over Thrift on a UNIX socket; Python and Go bindings linked, any Thrift language possible.
- [osquery repository: specs directory, LICENSE, foundation repository](https://github.com/osquery/osquery/tree/master/specs) - read 2026-12-02: 56 cross-platform, 46 Linux and 57 POSIX .table specs; licence Apache-2.0 OR GPL-2.0-only; AArch64 CI badge; an osquery/foundation repository holds a charter.
- [r7rs-benchmarks (ecraven)](https://github.com/ecraven/r7rs-benchmarks) - Read 2026-12-07 (last push 2026-02-03): the Scheme implementations benchmarked
- [Datalog in Rust: ascent, datafrog, crepe, differential-dataflow](https://github.com/s-arash/ascent) - Read 2026-12-07: ascent push 2026-11-26 (0.8.1); datafrog 2.0.1 2026-10; crepe 0.2.0 2025-12; differential-dataflow push 2026-12-07
- [schemedoc implementation-metadata](https://github.com/schemedoc/implementation-metadata) - Read 2026-12-07 (last push 2024-11-29): about 150 Scheme implementation names
- [Comparison of open-source configuration management software](https://en.wikipedia.org/wiki/Comparison_of_open-source_configuration_management_software) - Read 2026-12-07: gave cdist, Consfigurator, Rex, Bcfg2 and others
- [List of Lisp-family programming languages](https://en.wikipedia.org/wiki/List_of_Lisp-family_programming_languages) - Read 2026-12-07 via the API: Lisp dialects, historical ones included
- [What is XTDB](https://docs.xtdb.com/intro/what-is-xtdb.html) - read 2026-12-02: SQL database with automatic system-time and valid-time versioning, dynamic tables, Arrow columnar storage on object stores, JVM, single-writer transaction processing.

</details>

