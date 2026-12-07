# A Lisp for one

**The question.** Lisp is the family of languages in which a program is written as nested lists - the same lists the program can build, read and change. People who love it point at three gifts: code that can be handled as data, a live conversation with the running program (a REPL), and one small notation for everything. Our own work is written in Rust, a language with strict types and no garbage collector, and the author asked whether one - our probing toward a machine as one typed system of related data - should also have a Lisp: which one, for what, and how it would sit beside Rust. His first lead was Carp, a Lisp that borrows Rust's way of owning memory.

**The answer.** Not yet. Most of what draws us to a Lisp is not the language but the model behind it: asking code what a name means needs the compiler's knowledge, not just the shape of the text; a store of facts with references and queries is a database design (Datomic's), not a syntax; versioning by structure and good ids are questions of how things are stored and named. Those we answer in Rust and in our knowledge base. One gift remains that a Lisp gives best: a live prompt that talks to running programs and their values. That belongs to crius, the shell that will pass typed data between running programs - and if it wants a Lisp, the Lisp should live inside the Rust program (Steel), not beside it with its own runtime, and not across a C boundary (Carp).

**What comes next.** Nothing is built for a Lisp now. When crius gets its first shell, one measure decides: can its prompt read and change a typed value that arrived live from another program, with no text in between and no second description of the type - once with Steel inside, once with a typed command language written in Rust. Meanwhile: look at Carp, Metacarp and Steel again by mid-2027, and ask whether the join among owners of facts is a Datalog in Rust.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q lisp`, 2026-12-07) - 10 Lisps and 7 neighbours weighed, 28 sources each read on the day it names. The evidence is folded under lines you can open.*

## 1. How each Lisp would sit beside Rust

Our programs are Rust. A Lisp can live *inside* a Rust program, sharing its values; it can be compiled to C and linked in, so every value crossing over is copied and rebuilt; or it can run *beside* it as a runtime of its own. crius - typed data passed live between running programs - exists to remove that copy, so where a Lisp lives matters more than which Lisp it is.

```mermaid
flowchart LR
    rust(["a Rust program of ours<br/>(crius' shell, a tool)"])
    subgraph inside["Inside the Rust program: its values are Rust values, one runtime"]
        rust_small_lisps["Small Lisps in Rust: tulisp, scheme-rs, Ketos, rust_lisp, glisp<br/><i>leave</i>"]
        steel["Steel<br/><i>learn</i>"]
    end
    rust === inside
    subgraph through_c["Through C: compiled to C or a C library, values rebuilt at the boundary"]
        carp["Carp<br/><i>learn</i>"]
        guile["GNU Guile<br/><i>leave</i>"]
        janet["Janet<br/><i>leave</i>"]
        metacarp["Metacarp<br/><i>learn</i>"]
        prescheme["Pre-Scheme restoration<br/><i>unknown</i>"]
    end
    rust -. C ABI, values rebuilt .- through_c
    subgraph beside["Beside it: a runtime of its own, reached over a process boundary"]
        clojure_edn["Clojure, EDN, Babashka, jank<br/><i>learn</i>"]
        racket["Racket<br/><i>leave</i>"]
        sbcl_coalton["SBCL with Coalton<br/><i>learn</i>"]
    end
    rust -. a process boundary .- beside
    classDef learn fill:#dbeafe,stroke:#1d4ed8
    classDef leave fill:#f3f4f6,stroke:#6b7280
    classDef unknown fill:#fef9c3,stroke:#a16207
    class carp,clojure_edn,metacarp,sbcl_coalton,steel learn
    class guile,janet,racket,rust_small_lisps leave
    class prescheme unknown
```

*What to see: only Steel lives inside a Rust program and is alive; Carp, the Lisp nearest to Rust's ideas, is reached only through C.*

## 2. Each Lisp, as read

```mermaid
pie showData title Our stance on 10 Lisps
    "learn" : 5
    "leave" : 4
    "unknown" : 1
```

*learn: take its ideas; leave: not for us; unknown: not read far enough. None is adopted.*

| Lisp | How it runs | Beside Rust | Alive (as seen) | Stance | Why |
|---|---|---|---|---|---|
| **Carp** | compiled to C; no garbage collector, no VM; compiler in Haskell | through-c | v0.6.0 2026-03-28, the first release since 2022-04; last commit 2026-11-04; a few commits a week (seen 2026-12-07) | learn | Closest Lisp to Rust's ground (no GC, ownership), and the author's lead. Learn: ownership inside a Lisp, and a compiler that answers as data. Not adopted: its own README calls it a research project not for anything important yet, it reaches Rust only through C, and logic stays in Rust (practice 21) |
| **Clojure, EDN, Babashka, jank** | the JVM; Babashka a GraalVM native binary; jank on LLVM with C++ interop (alpha) | beside | Babashka v1.13.230 2026-11-19; jank alpha since 2026-01, no releases, last commit 2026-11-27 (seen 2026-12-07) | learn | Learn its data: immutable values, EDN, facts with Datomic; leave the runtime |
| **Metacarp** | self-hosting; emits C, and in its metacarp binary LLVM with a JIT REPL | through-c | created 2026-07-22; v0.0.3 2026-10-24, v0.0.4 being prepared; last push 2026-11-18 (seen 2026-12-07) | learn | A compiler whose model - types, ownership - can be asked as data is exactly what one asks of every tool; learn that shape. Too young and single-authored to build on (its README: not a drop-in replacement) |
| **SBCL with Coalton** | native code with GC | beside | Coalton commits through 2026-12-03, no main release (seen 2026-12-07) | learn | Static types inside a live Lisp image is worth learning; a second runtime, pre-1.0 |
| **Steel** | bytecode VM written in Rust, inside the host process | inside | steel-core 0.8.3 2026-08-20, ~30k recent downloads; last push 2026-11-21; Helix plugin PR #8675 open, not merged (seen 2026-12-07) | learn | The only alive Lisp that lives inside a Rust program, its values Rust values: the first to try if crius' shell wants a Lisp REPL. Not adopted now: one has no shell yet to embed it in, and the measure is not run |
| **Pre-Scheme restoration** | compiled to C | through-c | only the announcement and a first report (2024); quiet in 2026 per a Guile IRC log of 2026-02-14 (seen 2026-12-07) | unknown | State not known yet |
| **GNU Guile** | bytecode VM with JIT, GC; written in C and Scheme | through-c | Guile 3.0.12 2026-12-01; Guix 1.5.0 2026-01-22, 33,659 packages on Repology (seen 2026-12-07) | leave | Learn from Guix (guix-system) how one language describes a whole system as values; leave Guile as a language for one: a GC runtime outside Rust |
| **Janet** | bytecode VM with GC, written in C | through-c | v1.43.1 2026-11-23, commit 2026-12-06 (seen 2026-12-07) | leave | Healthy and small, but it brings its own runtime and GC where Steel would live inside Rust |
| **Racket** | on Chez Scheme, native code with GC | beside | v9.3 2026-08-13 (seen 2026-12-07) | leave | Its own runtime; nothing it adds over Steel for the one place a Lisp might fit |
| **Small Lisps in Rust: tulisp, scheme-rs, Ketos, rust_lisp, glisp** | interpreters in the host process | inside | tulisp 0.32.0 2026-10-09, scheme-rs 0.2.0 2026-05-06, both little used; Ketos 2019, rust_lisp 2022, glisp 2019 dormant (seen 2026-12-07) | leave | Steel covers the same place and is far more used; the others are dormant or tiny |

Ask: `tad q candidates --family lisp`

<details><summary>The neighbours that answer the same wishes without a Lisp</summary>

| System | What it holds | Stance | Why |
|---|---|---|---|
| **Unison** | terms, types, abilities; identity = SHA3-512 of syntax tree with dependency hashes; names as metadata; SQLite codebase; update/upgrade/merge open affected dependents | learn | the working proof of code as a typed content-addressed database; take the hash form, names as metadata and the update flow |
| **CozoDB** | stored relations with recursive Datalog, graph algorithms, time travel | leave | right shape, activity too low to build on |
| **Datomic, Datalevin, DataScript, Datahike** | datoms (entity, attribute, value, transaction, op), schema as attributes, immutable db values, Datalog | learn | the reference model for facts with time and schema as data |
| **Datalog in Rust: ascent, datafrog, crepe, differential-dataflow** | relations and recursive rules over facts, as Rust crates; differential-dataflow incrementally | learn | Datomic's query model without a JVM or a Lisp: the store of facts the author asks for, in Rust |
| **XTDB v2** | SQL rows with system time and valid time, dynamic tables, Arrow storage | leave | bitemporality is worth knowing; the runtime does not fit |
| **GNU Guix and Guix System** | operating-system declaration; service types connected by extensions into a DAG; G-expressions stage build code; extension-graph and shepherd-graph in Dot, queries in recutils | learn | cleanest model of one part contributing typed data to several others |
| **Nushell** | typed values and tables in pipelines; plugin protocol with signatures over JSON or MsgPack | learn | its plugin protocol is a worked example of typed tool output |

</details>

## 3. What was found

1. **Of ten Lisps, only Steel lives inside a Rust program; Carp and Metacarp reach Rust through C, the rest bring their own GC runtime**
2. **The pasted talk was right on Carp and Metacarp's existence and size, wrong on package counts (Guix 33.7k, Nixpkgs 151k), and named a co-author Metacarp does not show**
3. **Of the author's six themes, five are answered by a model or store that can be asked; only a REPL over live values asks for a Lisp, and it is crius' question**

<details><summary>Of ten Lisps, only Steel lives inside a Rust program; Carp and Metacarp reach Rust through C, the rest bring their own GC runtime</summary>

*Asked:* Which Lisps exist that could serve one, how does each run, how would a Rust program of ours hold it, and how alive is it (2026-12-07)?

Ten Lisps read on 2026-12-07 (landscape.md). By how a Rust program would hold them: inside the Rust process - Steel (alive: steel-core 0.8.3, last push 2026-11-21; its Helix plugin PR open, not merged) and small interpreters (tulisp, scheme-rs alive but little used; Ketos, rust_lisp, glisp dormant). Through C - Carp (no GC, inferred static types, ownership tracking; v0.6.0 2026-03-28 after four years without a release; its README: a research project, not for anything important yet), Metacarp (Carp's self-hosting compiler in Carp, ~42,000 lines, v0.0.3, one author, Veit Heller; it answers its model as data: --annotate types, --ownership plan as JSON), Pre-Scheme (state not known), Janet and Guile (each a GC runtime in C). Beside, as a runtime of its own - Clojure (JVM), Babashka, jank (alpha), Racket, SBCL with Coalton (static types, pre-1.0). The author's lead, Carp, is the closest to Rust's ground but the farthest from Rust's process: every typed value crossing into it goes through a C ABI and is rebuilt, which is the copy crius exists to remove. Only an embedded Lisp keeps one runtime and one owner of each value.

*Material:* [research/lisp/2026-12-07/](../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-landscape-2026-12-07`

</details>

<details><summary>The pasted talk was right on Carp and Metacarp's existence and size, wrong on package counts (Guix 33.7k, Nixpkgs 151k), and named a co-author Metacarp does not show</summary>

*Asked:* Do the claims of the talk the author pasted, which this research leans on, hold against their sources?

checks.md, twelve claims. True: Carp compiles to C with no GC, inferred types, ownership tracking; Metacarp exists, self-hosts, ~42,000 lines, split into phase libraries; Gentoo ~19k packages with official binaries since 2023-12; Clojure has no guaranteed tail calls, recur loops; no mainstream Lisp-native version control. Partly: Metacarp is Veit Heller's (407 of ~430 commits), Erik Svedäng is not among its contributors; Nix compresses (not truncates, per its manual) SHA-256 to 160 bits in 32 Nix32 characters; ecosyste.ms now shows 19.06M packages and 204.2M versions, not 16.08M/191.8M. False, too low: Guix ~20k (Repology 33,659), Nixpkgs ~80k (151,193). The talk is a fair map of the ground; its numbers age, and it adds people.

*Material:* [research/lisp/2026-12-07/](../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-pasted-claims-checked`

</details>

<details><summary>Of the author's six themes, five are answered by a model or store that can be asked; only a REPL over live values asks for a Lisp, and it is crius' question</summary>

*Asked:* For each theme the author raised - code as data, a REPL, a fact store, references, structural versioning, ids and hashing - does a Lisp answer it, or something else, measured against one's notions and practices?

themes.md. Code as data and asking code without grep: a Lisp makes the shape of code data, but what a name means, its type, who refers to it and what owns what only the compiler knows - even Metacarp answers those through its compiler as JSON. For Rust that model is rust-analyzer, asked through rust-ide-one; argenv already makes one Rust declaration its own contract. A store of facts instead of an ORM, and references between records: the Datomic model (datoms, Datalog, pull) is about the store, not the language; tad keeps our knowledge as typed tables with keys and named queries, and in Rust ascent and differential-dataflow are alive (Cozo dormant since 2024-12, Mentat archived). Versioning by structure: no maintained s-expression VCS exists; Unison stores code by the hash of its tree, difftastic diffs trees, our rows diff per fact. Ids: a content hash for immutable values (Nix: SHA-256 compressed to 160 bits; Unison: SHA3-512), a sequence or chosen key for an entity that stays itself while it changes. A REPL over live values is the one theme where a Lisp is strongest and Rust weakest; in one it belongs to crius' shell, and there an embedded Lisp (Steel) or a typed shell language in Rust (Nushell's model) are the two ways.

*Material:* [research/lisp/2026-12-07/](../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-themes-answered`

</details>

## 4. The decision

**Not yet: one takes no Lisp now and logic stays in Rust; if crius' shell wants a Lisp REPL, an embedded one (Steel) is tried first, decided by a measure** (`2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one`, 2026-12-07)

One takes no Lisp now. Logic stays in Rust (practice 21 holds); no tool or base brings a Lisp in on its own. The one place a Lisp would earn its keep is a REPL over live typed values, and that is crius' shell, which does not exist yet. If it wants a Lisp, the Lisp lives inside the Rust program, its values Rust values - Steel is tried first - never a language with its own runtime beside Rust and never one reached through C. What decides: the measure on backlog lisp-measure-repl-in-crius-shell - in crius' first shell, a typed value received live from another program is read and changed from the REPL with no text and no second schema, Steel embedded against a typed command language in Rust. The code-as-data, fact-store, reference, versioning and id themes are answered by models and stores that can be asked, not by a language: ask the compiler's model (rust-analyzer through rust-ide-one), keep facts in tad and question a-store-of-facts-for-one, ids by kind (content hash for values, key or sequence for entities).

*Why.* The author's rule of 2026-12-07: a Lisp is chosen once, for everything, by research, and practice 21 holds until then. Research lisp-themes-answered: five of his six themes are answered by a model or a store, in any language; the shape of code as lists does not tell what a name means or what owns what - only a compiler does, and even Metacarp answers that through its compiler as JSON. Research lisp-landscape-2026-12-07: only Steel lives inside a Rust process; every other Lisp brings a second runtime or a C boundary where typed values are rebuilt - the copy crius exists to remove, and a second owner of each value against one owner per fact. Nothing is built yet for a Lisp to serve: crius is for later.

<details><summary>What was weighed and not chosen</summary>

Carp as one's Lisp (the author's lead): the closest to Rust's ground - no GC, ownership, static types - but its own README calls it a research project not for anything important yet, it had no release from 2022-04 to 2026-03, and it reaches Rust only through a C ABI, so every typed value is copied and rebuilt at the boundary and two type systems describe one value. Metacarp: self-hosting and admirable - its compiler answers types and ownership as JSON, the shape one wants of every tool - but 0.0.x, one author, not a drop-in replacement; learn from it. Guile (Guix's way): mature and one language for a whole system, but a GC runtime in C beside Rust, and two languages for logic; learn from Guix as a system model (candidate guix-system). Janet, Racket, SBCL with Coalton: healthy, but each its own runtime. Clojure with Datomic, DataScript, XTDB: their gift is the data model - immutable values, facts, Datalog, pull - which is taken without the JVM (candidate rust-datalog, question a-store-of-facts-for-one). Pre-Scheme: state not known. Small Rust Lisps (tulisp, scheme-rs, Ketos, rust_lisp, glisp): dormant or barely used where Steel covers the place. Choosing Steel now: there is no shell to embed it in, and the measure is not run - a choice before its check is a conclusion written before a check counted it.

</details>

*Binds:* every base and tool of the ecosystem (no Lisp enters through one tool); one-research; crius when it starts.

*Still uncertain.* Carp is moving: its self-hosting compiler Metacarp appeared in 2026 and is young and mostly one person's work. Steel is not 1.0 and its use as the Helix editor's plugin system is still a proposal. Pre-Scheme's state is not known. The decision is a 'not yet' with a measure, not a 'never'.

## 5. Next, and what proves each done

```mermaid
flowchart TD
    dec(["decision: not yet"])
    dec --> s1["The measure that decides a Lisp: in crius' first shell, a REPL over a typed value received..."]
    s1 -.- w1(["waits: crius' first Rust shell (crius is the author's direction for..."])
    dec --> s2["Record the author's crius turns of 2026-12-03 and 2026-12-04 here, verbatim, as turns abou..."]
    s2 -.- w2(["waits: the Top coordinator, which holds the transcript"])
    dec --> s3["Look at the Lisps again by 2027-06: Metacarp as Carp's compiler, Steel at 1.0 or in Helix,..."]
```

| Step | Waits on | Proof |
|---|---|---|
| The measure that decides a Lisp: in crius' first shell, a REPL over a typed value received live from another program - Steel embedded vs a typed command language in Rust | crius' first Rust shell (crius is the author's direction for later; it starts on his word) | test still to write, in crius' repository, in Rust: a typed value sent by one running program is read and changed from the shell's REPL and handed on, with no text in between; run once with Steel embedded and once with a typed command language in Rust; fails until the shell exists |
| Record the author's crius turns of 2026-12-03 and 2026-12-04 here, verbatim, as turns about the notion crius | the Top coordinator, which holds the transcript | tad q about --subject crius shows his turns of 2026-12-03 and 2026-12-04 |
| Look at the Lisps again by 2027-06: Metacarp as Carp's compiler, Steel at 1.0 or in Helix, Pre-Scheme's state | - | a new landscape research row about a-lisp-for-one that supersedes lisp-landscape-2026-12-07, with its sources read that day |

No test is written yet: the measure needs crius' first shell, which does not exist; its test is the first step's proof. Ask: `tad q next --about a-lisp-for-one`

## 6. Where it came from

*The author, 2026-12-07T04:18:56+01:00:* "about lisps. lets research lisps. im thinking of carp that is both lisp and rust goodies. but again all for consideration. and here is a bunch of points to consider for the ecosystem in that research. it has a bunch of good points on code as data, lisps as data, datomic and so on. i think it makes sense to make it another research in one-research or how was the repo named, rendered from ikb as always, with infographics where it will be fitting. [Then he pasted a talk with another AI assistant. His questions in it,  ..." (`tad q row --id 2026-12-07-041856`)

<details><summary>The 28 sources, each with what was taken and the day it was read</summary>

- [argenv README](https://github.com/argenv-opencommons/argenv) - Read 2026-12-07: one Rust declaration is at once a program's contract entry, its typed accessor and a compile-checked symbol, so the published contract cannot drift from the code
- [Babashka and jank](https://jank-lang.org/blog/2026-03-06-great-start/) - Read 2026-12-07: Babashka v1.13.230 2026-11-19 (github.com/babashka/babashka); jank, Clojure on LLVM with C++ interop, alpha since 2026-01, no releases, last commit 2026-11-27
- [Carp README](https://github.com/carp-lang/Carp) - Read 2026-12-07: Lisp compiled to C; no garbage collector or VM; inferred static types; ownership tracking; REPL; warns it is a research project not for anything important yet; compiler in Haskell; last commit on master 2026-11-04
- [Carp v0.6.0 release](https://github.com/carp-lang/Carp/releases/tag/v0.6.0) - Read 2026-12-07: v0.6.0 published 2026-03-28, the first release since v0.5.5 (2022-04)
- [Clojure reference: special forms](https://clojure.org/reference/special_forms) - Read 2026-12-07: no tail-call optimization; recur is the only non-stack-consuming looping construct
- [CozoDB and Mozilla Mentat repositories](https://github.com/cozodb/cozo) - Read 2026-12-07: Cozo's last commit 2024-12-04 (dormant); mozilla/mentat archived, last push 2018
- [DataScript and Datahike](https://github.com/tonsky/datascript) - Read 2026-12-07: DataScript 1.8.1 2026-08-15; Datahike (github.com/replikativ/datahike) tagged 2026-12-07
- [Datomic is Free](https://blog.datomic.com/2023/04/datomic-is-free.html) - read 2026-12-02: on 2023-04-27 Datomic binaries were released under Apache 2.0 without fees; the source is not open; development continues at Nubank.
- [difftastic](https://github.com/Wilfred/difftastic) - Read 2026-12-07: a structural diff over tree-sitter syntax trees; 0.72.0 2026-10-29; no maintained diff specific to s-expressions found besides
- [ecosyste.ms packages](https://packages.ecosyste.ms/) - Read 2026-12-07: 19,063,249 packages, 204,151,729 versions, 134 registries
- [Gentoo goes binary](https://www.gentoo.org/news/2023/12/29/Gentoo-binary.html) - Read 2026-12-07: official binary packages announced 2023-12-29; packages.gentoo.org shows 19,432 packages
- [GNU Guile and Guix release directories](https://ftp.gnu.org/gnu/guile/) - Read 2026-12-07: Guile 3.0.12 dated 2026-12-01; Guix 1.5.0 dated 2026-01-22 (ftp.gnu.org/gnu/guix)
- [GNU Guix manual: Using the Configuration System](https://guix.gnu.org/manual/en/html_node/Using-the-Configuration-System.html) - read 2026-12-02: the operating system is configured by one operating-system declaration passed to guix system; manual version 1.5.0.
- [Helix PR 8675: Add Steel as an optional plugin system](https://github.com/helix-editor/helix/pull/8675) - Read 2026-12-07: open, not merged, updated 2026-12-04
- [Janet](https://github.com/janet-lang/janet) - Read 2026-12-07: a small Lisp, bytecode VM with GC, written in C, embedded through a C API; PEG built in; v1.43.1 2026-11-23, commit 2026-12-06; MIT
- [Metacarp (blog post)](https://github.com/hellerve/blog/blob/master/posts/Metacarp.md) - Read 2026-12-07: Veit Heller announces Metacarp, 2026-09-12; Erik Svedäng is not named
- [Metacarp README](https://github.com/cyberwitchery/metacarp) - Read 2026-12-07: a self-hosting Carp compiler written in Carp, ~42,000 lines; byte-identical self-rebuild, 154 reference tests; C, LLVM and a JIT REPL; --annotate prints inferred types, --ownership the move/borrow/delete plan as JSON, --library a C unit without main; not a drop-in replacement; created 2026-07-22, v0.0.3 2026-10-24, last push 2026-11-18, MIT; hellerve 407 commits, others under 10
- [Nix manual: Store path specification](https://nix.dev/manual/nix/latest/protocols/store-path) - Read 2026-12-07: a store path's digest is the SHA-256 hash compressed to 160 bits, in Nix32 (32 characters)
- [Nushell contributor book: Plugin protocol reference](https://www.nushell.sh/contributor-book/plugin_protocol_reference.html) - read 2026-12-02: plugins speak JSON or MsgPack over stdio (optional local socket), exchange Hello, Call, CallResponse and PipelineData with signatures; protocol versions must be semver-compatible.
- [Pre-Scheme restoration](https://prescheme.org/) - Read 2026-12-07: only the announcement and the first report (2024); a Guile IRC log of 2026-02-14 says public activity is quiet; current state not known
- [Racket and Coalton repositories](https://github.com/coalton-lang/coalton) - Read 2026-12-07: Racket v9.3 2026-08-13 on Chez Scheme; Coalton, Hindley-Milner types with type classes on Common Lisp, commits through 2026-12-03, no main release
- [Repology: GNU Guix, nix_unstable and Gentoo repositories](https://repology.org/repository/gnuguix) - Read 2026-12-07: Guix 33,659 packages (32,207 projects); nix_unstable 151,193 packages (121,273 projects); Gentoo 31,749 packages (18,114 projects)
- [Datalog in Rust: ascent, datafrog, crepe, differential-dataflow](https://github.com/s-arash/ascent) - Read 2026-12-07: ascent push 2026-11-26 (0.8.1); datafrog 2.0.1 2026-10; crepe 0.2.0 2025-12; differential-dataflow push 2026-12-07
- [crates.io: tulisp, scheme-rs, ketos, rust_lisp, glisp](https://crates.io/crates/tulisp) - Read 2026-12-07: tulisp 0.32.0 2026-10-09 and scheme-rs 0.2.0 2026-05-06 alive but little used; ketos (2019-12), rust_lisp (2022-12), glisp (2019-03) dormant
- [Steel: an embeddable Scheme in Rust](https://github.com/mattwparas/steel) - Read 2026-12-07: Scheme with a bytecode VM written in Rust, embedded in Rust programs with Rust functions and types registered; REPL; steel-core 0.8.3 on crates.io 2026-08-20, ~30k recent downloads; last push 2026-11-21
- [The big idea - Unison docs](https://www.unison-lang.org/docs/the-big-idea/) - read 2026-12-02: each definition is identified by a 512-bit SHA3 hash of its syntax tree with dependencies replaced by hashes; names are separately stored metadata; parse/typecheck cache is never invalidated; concedes the existing text-tool ecosystem is given up.
- [Unison releases](https://github.com/unisonweb/unison/releases) - Read 2026-12-07: release 2.0.2 on 2026-11-22
- [What is XTDB](https://docs.xtdb.com/intro/what-is-xtdb.html) - read 2026-12-02: SQL database with automatic system-time and valid-time versioning, dynamic tables, Arrow columnar storage on object stores, JVM, single-writer transaction processing.

</details>

