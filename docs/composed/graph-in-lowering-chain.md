# The graph in the lowering chain: where a graph like the rhizome's lives, and how a Rust program holds it

**The question.** The rhizome, the author's picture of software as one graph, has no files: it has definitions - a function, a type, a constant - each linked to the definitions it uses, each named by a fingerprint of its structure rather than by a name or a place, and anything built from them kept by that fingerprint, so changing one line rebuilds one thing. Rust's compiler already works out much of such a graph while it turns text into a program, then throws it away. The question: where along that chain - Cargo, the compiler, its optimiser LLVM, the linker - does such a graph already live; can our own Rust program hold it as live data in the same process, the way the lens holds the syntax tree; and how do we bring the whole chain into our project so that a small change rebuilds little?

**The answer.** Seven graphs live along the chain, and the rhizome's is smeared across them. Its links - which definition uses which - are made where names are resolved. rust-analyzer, the program behind Rust's editors, makes them too, and links into our program on stable Rust: on an 8,000-line project of ours it gave 1,081 definitions and 4,060 links in about a second, and after an edit in memory it answered again in a fifth of a second. rustc, the compiler, now shows its own graphs to our program too, through its internal crates that Arch Linux ships as a package (rustc-dev): on that project's library both find the same 1,973 links, and every link only one of them has is explained - most are names inside macro expansions, which the compiler sees and rust-analyzer's reading of the source does not. The fingerprint exists nowhere: every hash along the chain keeps names, the compiler's included. So the fingerprint is ours, made over rust-analyzer's view of each definition, with the compiler as its check. A change to the part of rust-analyzer we carry as a rhizoid cutting rebuilds 4 to 18 crates in seconds, not all 177.

**What comes next.** Build the fingerprint: two of three tests fail on purpose until it exists - two definitions that differ only in the name of a local must be one, and the same text using different things must be two. Its walk must also read names in patterns, and settle whether calling a trait's method uses the trait's method or the implementation that runs. The compiler's graph checks it; the compiler's crates must be upgraded together with Rust itself.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q graph-in-lowering-chain`) - 13 graphs (table chain_graphs, `tad q chain-graphs`), 6 findings, 4 decisions, 2 steps ahead, 28 sources each read on the day it names. The stages are the rows the pipeline's own page is made of: what lives and happens at each step, with exact names and where each lives, is on [how Rust compiles](how-is/compilation-lowering-pipeline.md); here each graph is placed at its step. It builds on [the lens into the lowering chain](lens-into-lowering-chain.md) (rust-analyzer's tree held live) and [altering the lowering chain](altering-lowering-chain.md) (where a Rust program can enter at all).*

## 1. The pipeline, and the graphs that live on it

The stages as on [the pipeline's page](how-is/compilation-lowering-pipeline.md#the-whole-top-to-bottom); each rounded box holds the graphs living at that stage, with what was counted and how each reaches our program: live (held in our own process), a file (only as a file rustc wrote), or not reached. A box is green when one of its graphs is held live, amber when the best is a file, red when none is reached.

```mermaid
flowchart TB
    build["`**Cargo: the build plan**`"]
    object["`**Object files and Rust libraries**`"]
    link["`**Linking**`"]
    subgraph rustc["`rustc: one process per crate`"]
        direction TB
        driver["`**rustc's driver: one crate, one session**`"]
        front["`**The front end: text to checked types**`"]
        middle["`**The middle: MIR**`"]
        back["`**The back end: code generation and LLVM**`"]
    end
    build -- "`the rustc command Cargo wrote`" --> driver
    driver -- "`the crate's root file (src/lib.rs or src/main.rs) and the files its mod items name`" --> front
    front -- "`THIR`" --> middle
    middle -- "`codegen units`" --> back
    back -- "`bytes, symbols and relocations`" --> object
    object -- "`the objects and rlibs of the crate and of every crate it uses, and the C library`" --> link
    beside["`**Beside rustc: rust-analyzer, the front end for editors**`"]
    build -. "`cargo metadata`" .-> beside
    g_build("`**Cargo's graph of crates and build units**: 44 nodes, 90 edges, live`")
    build -.-> g_build
    g_beside("`**rust-analyzer's crate graph**: 68 nodes, 487 edges, live<br/>**rust-analyzer's database of queries and their dependencies**: not measured yet, not reached<br/>**Name resolution: modules and the definitions they declare**: 25,784 nodes, live<br/>**The graph of references between definitions**: 1,081 nodes, 4,060 edges, live<br/>**rust-analyzer's control-flow graph per function**: 39,781 nodes, 39,633 edges, live`")
    beside -.-> g_beside
    g_front("`**rustc's name resolution: each name linked to its definition**: 2,056 nodes, 4,860 edges, live<br/>**rustc's HIR owners and their hashes**: 2,056 nodes, live`")
    front -.-> g_front
    g_driver("`**rustc's query dependency graph, which drives incremental builds**: 97,490 nodes, 577,124 edges, live`")
    driver -.-> g_driver
    g_middle("`**The control-flow graph inside each function, in rustc's MIR**: 9,842 nodes, 15,563 edges, live<br/>**rustc's mono items and their uses**: not measured yet, not reached`")
    middle -.-> g_middle
    g_back("`**LLVM's graph of values and their uses**: 198,478 nodes, 160,549 edges, a file`")
    back -.-> g_back
    g_link("`**The linker's graph of symbols**: 13,213 nodes, 15,937 edges, a file`")
    link -.-> g_link
    classDef stage fill:#e8eef8,stroke:#33518a,color:#000
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class build,driver,front,middle,back,object,link,beside stage
    class g_back,g_link file
    class g_beside,g_build,g_driver,g_front,g_middle live
```

*What to see: the program's own graph - definitions and what each uses - is made at name resolution, and only rust-analyzer's is held live on stable Rust; rustc's graphs below need rustc's own crates (rustc-dev); LLVM's and the linker's reach us as files.*

## 2. The graphs at a glance

Entry is how a Rust program reaches the graph: **stable** (any Rust), **crate** (a published crate linked in, on stable), **nightly**, **rustc-dev** (rustc's own crates, compiled against with `RUSTC_BOOTSTRAP=1` or a nightly), **file** (only as a file written out), **none**. Counted on grenudi/rust-ide-one, 8,336 lines of ours.

| Stage | Graph | What holds it | Goes in | Comes out | Entry | Held | Cost to take in | Counted |
|---|---|---|---|---|---|---|---|---|
| [Cargo: the build plan](how-is/compilation-lowering-pipeline.md#cargo-the-build-plan) | **Cargo's graph of crates and build units** - nodes: units (a crate built for one purpose, or a build script's run); edges: unit needs unit. A unit's fingerprint (its inputs and its dependencies' fingerprints) decides whether it is rebuilt: a Merkle tree over whole crates, by modification time. | cargo, before any rustc runs | the resolved package graph and the profile | rustc commands, in order | crate | held live, in our process | the cargo crate and its dependencies built once (2 min 08 s, release, here); its API is not meant for others and changes with every Cargo | 44 nodes, 90 edges |
| [Beside rustc: rust-analyzer, the front end for editors](how-is/compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors) | **rust-analyzer's crate graph** - nodes: crates, std's included; edges: crate depends on crate | rust-analyzer's database, as an input | cargo metadata's JSON (rust-analyzer runs cargo as a process and reads it) and the sysroot | the crates every later query works within | crate | held live, in our process | the cutting's 28 crates in our build (with all dependencies 177 crates, 52 s from nothing, dev profile); the workspace loaded in 0.3 s | 68 nodes, 487 edges |
| [Beside rustc: rust-analyzer, the front end for editors](how-is/compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors) | **rust-analyzer's database of queries and their dependencies** - nodes: inputs and remembered queries; edges: query read query or input - the graph that decides what an edit recomputes | salsa, inside rust-analyzer's RootDatabase | inputs set by an edit | answers, recomputed only where an edit reaches | none | not reached | a patch to salsa, carried in a cutting, to expose a query's inputs | not measured yet |
| [Beside rustc: rust-analyzer, the front end for editors](how-is/compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors) | **Name resolution: modules and the definitions they declare** - nodes: modules and definitions; edges: module declares definition, module contains module, name in scope means definition | rust-analyzer's DefMap per crate | syntax trees, the crate graph | each module's scope | crate | held live, in our process | in the same build as the crate graph; every crate's definitions asked in 3.1 s | 25,784 nodes |
| [Beside rustc: rust-analyzer, the front end for editors](how-is/compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors) | **The graph of references between definitions** - nodes: definitions (functions, types, constants, fields, modules ...); edges: a definition names another - each name in its source resolved to the definition it means. The rhizome's graph without its fingerprints. | rust-analyzer's Semantics, asked name by name | the workspace's files, its DefMaps and bodies | definition to definition edges, inside the workspace and out to its dependencies and std | crate | held live, in our process | in the same build; asked whole in 1.1 s, again after an edit in memory in 0.2 s, 6 edges came and none went | 1,081 nodes, 4,060 edges |
| [Beside rustc: rust-analyzer, the front end for editors](how-is/compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors) | **rust-analyzer's control-flow graph per function** - nodes: basic blocks; edges: a terminator's next blocks (goto, switch targets, call return and cleanup, drop, assert) | hir-ty's own MIR | bodies and their inferred types | MIR bodies, unoptimised | crate | held live, in our process | in the same build; 802 bodies asked in 0.6 s | 39,781 nodes, 39,633 edges |
| [The front end: text to checked types](how-is/compilation-lowering-pipeline.md#the-front-end-text-to-checked-types) | **rustc's name resolution: each name linked to its definition** - nodes: definitions (DefId, named across builds by DefPathHash); edges: a path in the code resolves to a definition (Res) | rustc_resolve, during one compilation | the AST | the expanded AST, names linked | rustc-dev | held live, in our process | rustc-dev at the installed rust's version (Arch, 85 MiB, installed 2026-12-08) and RUSTC_BOOTSTRAP=1; held builds in 1.3 s, again at every rust upgrade; one crate per compilation, after cargo check | 2,056 nodes, 4,860 edges |
| [The front end: text to checked types](how-is/compilation-lowering-pipeline.md#the-front-end-text-to-checked-types) | **rustc's HIR owners and their hashes** - nodes: definitions as owners of their HIR nodes, each with a hash of its full HIR, bodies included - names and positions in it; edges: through each body's resolved paths | rustc_hir, one owner per definition | the expanded AST | HIR | rustc-dev | held live, in our process | as rustc's name resolution | 2,056 nodes |
| [rustc's driver: one crate, one session](how-is/compilation-lowering-pipeline.md#rustcs-driver-one-crate-one-session) | **rustc's query dependency graph, which drives incremental builds** - nodes: queries with their keys (type_of of a definition, optimized_mir of a function, a codegen unit ...), each with a 128-bit fingerprint of its result; edges: query read query. The compiler's cache of its own work over one crate, not the program's definitions. | rustc_middle's DepGraph, saved under target/debug/incremental/ | every query of one compilation | green or red per node at the next build | rustc-dev | held live, in our process | rustc-dev at the installed rust's version (Arch, 85 MiB, installed 2026-12-08) and RUSTC_BOOTSTRAP=1; held builds in 1.3 s, again at every rust upgrade; one crate per compilation, after cargo check; -Zquery-dep-graph added by held | 97,490 nodes, 577,124 edges |
| [The middle: MIR](how-is/compilation-lowering-pipeline.md#the-middle-mir) | **The control-flow graph inside each function, in rustc's MIR** - nodes: basic blocks; edges: each terminator's targets | rustc_middle's mir::Body, per function | THIR | optimized MIR, then codegen units | rustc-dev | held live, in our process | live: as rustc's name resolution (or rustc_public, research mir-read-counted); outside: a flag | 9,842 nodes, 15,563 edges |
| [The middle: MIR](how-is/compilation-lowering-pipeline.md#the-middle-mir) | **rustc's mono items and their uses** - nodes: concrete instances of functions and statics; edges: an instance uses another (a call, a reference, a drop) - the program's graph of definitions with generics filled in | rustc_monomorphize's collector | optimized MIR, from the roots | codegen units | rustc-dev | not reached | rustc-dev, as above | not measured yet |
| [The back end: code generation and LLVM](how-is/compilation-lowering-pipeline.md#the-back-end-code-generation-and-llvm) | **LLVM's graph of values and their uses** - nodes: values - functions, blocks, instructions, globals; edges: a value's uses (def-use, SSA), the jumps between blocks, the calls between functions | an LLVM module per codegen unit | MIR of a codegen unit | optimised IR, then machine code | file | read from a file rustc writes | llvm-sys built against the system's LLVM (seconds; prefer-dynamic); a plugin would need bindings of our own | 198,478 nodes, 160,549 edges |
| [Linking](how-is/compilation-lowering-pipeline.md#linking) | **The linker's graph of symbols** - nodes: symbols (functions and data, names mangled from definitions' paths); edges: a relocation inside one symbol naming another - what keeps sections alive | the linker, across every object of the program | objects and rlibs | the executable | file | read from a file rustc writes | the object crate (seconds) | 13,213 nodes, 15,937 edges |

## 3. Stage by stage: where each graph sits, and how to hold it

Each stage's steps as on the pipeline's page, with the graphs hung on the step that makes them.

### Cargo: the build plan

What lives and happens at each step: [Cargo: the build plan](how-is/compilation-lowering-pipeline.md#cargo-the-build-plan).

```mermaid
flowchart TB
    in_build(["`a command, cargo build, in a folder with a Cargo.toml`"])
    build_resolve["`**Resolving the dependencies**`"]
    build_units["`**The unit graph and freshness**`"]
    build_jobs["`**Running the compiler, crate by crate**`"]
    in_build --> build_resolve
    build_resolve --> build_units
    build_units --> build_jobs
    cargo_unit_graph{{"`Cargo's graph of crates and build units<br/>crate, 44 nodes, 90 edges`"}}
    build_units -.- cargo_unit_graph
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class cargo_unit_graph live
```

**Cargo's graph of crates and build units.** nodes: units (a crate built for one purpose, or a build script's run); edges: unit needs unit. A unit's fingerprint (its inputs and its dependencies' fingerprints) decides whether it is rebuilt: a Merkle tree over whole crates, by modification time.

*How a Rust program reaches it* (crate, held live, in our process): link the cargo crate (0.101.0) and call ops::create_bcx: BuildContext.unit_graph and .roots are public; cargo build --unit-graph prints it but needs -Z unstable-options. *Cost to take in:* the cargo crate and its dependencies built once (2 min 08 s, release, here); its API is not meant for others and changes with every Cargo. *Counted:* 44 nodes, 90 edges - research/graph-in-lowering-chain/2026-12-08/units on grenudi/rust-ide-one at 36a7fa4 (25 packages, 14 build-script units, 6 roots), 2026-12-08.

### rustc's driver: one crate, one session

What lives and happens at each step: [rustc's driver: one crate, one session](how-is/compilation-lowering-pipeline.md#rustcs-driver-one-crate-one-session).

```mermaid
flowchart TB
    in_driver(["`the rustc command Cargo wrote`"])
    driver_queries["`**Queries and the incremental cache**`"]
    driver_metadata["`**Crates joined: metadata**`"]
    in_driver -.-> driver_queries
    in_driver -.-> driver_metadata
    rustc_dep_graph{{"`rustc's query dependency graph, which drives incremental builds<br/>rustc-dev, 97,490 nodes, 577,124 edges`"}}
    driver_queries -.- rustc_dep_graph
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class rustc_dep_graph live
```

**rustc's query dependency graph, which drives incremental builds.** nodes: queries with their keys (type_of of a definition, optimized_mir of a function, a codegen unit ...), each with a 128-bit fingerprint of its result; edges: query read query. The compiler's cache of its own work over one crate, not the program's definitions.

*How a Rust program reaches it* (rustc-dev, held live, in our process): inside: a rustc_driver program (held) with -Zquery-dep-graph reads tcx.dep_graph.retained_dep_graph(); outside: RUSTC_BOOTSTRAP=1 with -Z query-dep-graph -Z dump-dep-graph (a text file) and -Z incremental-info (counts). *Cost to take in:* rustc-dev at the installed rust's version (Arch, 85 MiB, installed 2026-12-08) and RUSTC_BOOTSTRAP=1; held builds in 1.3 s, again at every rust upgrade; one crate per compilation, after cargo check; -Zquery-dep-graph added by held. *Counted:* 97,490 nodes, 577,124 edges - held (research/graph-in-lowering-chain/2026-12-08/held, graphs/tests/held.rs) in-process on grenudi/rust-ide-one's library at 36a7fa4 (held-runs.txt), after analysis (cargo check): 97490 nodes, 577124 edges; a full build with codegen counted 258206 and 1576950 by -Z incremental-info (runs.txt), 2026-12-08.

### The front end: text to checked types

What lives and happens at each step: [The front end: text to checked types](how-is/compilation-lowering-pipeline.md#the-front-end-text-to-checked-types).

```mermaid
flowchart TB
    in_front(["`the crate's root file (src/lib.rs or src/main.rs) and the files its mod items name`"])
    front_lex["`**Lexing**`"]
    front_parse["`**Parsing**`"]
    front_expand["`**Macro expansion and name resolution**`"]
    front_hir["`**Lowering to HIR**`"]
    front_typeck["`**Type checking and trait solving**`"]
    front_thir["`**THIR**`"]
    in_front --> front_lex
    front_lex --> front_parse
    front_parse --> front_expand
    front_expand --> front_hir
    front_hir --> front_typeck
    front_typeck --> front_thir
    rustc_name_resolution{{"`rustc's name resolution: each name linked to its definition<br/>rustc-dev, 2,056 nodes, 4,860 edges`"}}
    front_expand -.- rustc_name_resolution
    rustc_hir_owners{{"`rustc's HIR owners and their hashes<br/>rustc-dev, 2,056 nodes`"}}
    front_hir -.- rustc_hir_owners
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class rustc_name_resolution,rustc_hir_owners live
```

**rustc's name resolution: each name linked to its definition.** nodes: definitions (DefId, named across builds by DefPathHash); edges: a path in the code resolves to a definition (Res)

*How a Rust program reaches it* (rustc-dev, held live, in our process): a rustc_driver program (held): Callbacks::after_analysis, a HIR visitor over every item - each path's resolution, each method call and field by the body's TypeckResults - from the enclosing definition to the definition named. *Cost to take in:* rustc-dev at the installed rust's version (Arch, 85 MiB, installed 2026-12-08) and RUSTC_BOOTSTRAP=1; held builds in 1.3 s, again at every rust upgrade; one crate per compilation, after cargo check. *Counted:* 2,056 nodes, 4,860 edges - held (research/graph-in-lowering-chain/2026-12-08/held, graphs/tests/held.rs) in-process on grenudi/rust-ide-one's library at 36a7fa4 (held-runs.txt): 2056 definitions (DefIds), 4860 edges between them (3266 under a macro's expansion); against rust-analyzer's 2353 by place, 1973 in both, every difference named, 2026-12-08.

**rustc's HIR owners and their hashes.** nodes: definitions as owners of their HIR nodes, each with a hash of its full HIR, bodies included - names and positions in it; edges: through each body's resolved paths

*How a Rust program reaches it* (rustc-dev, held live, in our process): a rustc_driver program (held): tcx.def_path_hash(def) for every definition; the stable hash of a body by StableHash with tcx.with_stable_hashing_context. *Cost to take in:* as rustc's name resolution. *Counted:* 2,056 nodes - held (research/graph-in-lowering-chain/2026-12-08/held, graphs/tests/held.rs) in-process on grenudi/rust-ide-one's library at 36a7fa4 (held-runs.txt): 2056 DefPathHashes for 2056 definitions, unique; the stable hash of a body differs for identical text under two names - it carries the definition's own path (HIR owner hashes themselves not counted), 2026-12-08.

### The middle: MIR

What lives and happens at each step: [The middle: MIR](how-is/compilation-lowering-pipeline.md#the-middle-mir).

```mermaid
flowchart TB
    in_middle(["`THIR`"])
    middle_build["`**MIR built**`"]
    middle_borrowck["`**Borrow checking**`"]
    middle_opt["`**MIR optimised**`"]
    middle_mono["`**Monomorphisation and codegen units**`"]
    in_middle --> middle_build
    middle_build --> middle_borrowck
    middle_borrowck --> middle_opt
    middle_opt --> middle_mono
    rustc_mir_cfg{{"`The control-flow graph inside each function, in rustc's MIR<br/>rustc-dev, 9,842 nodes, 15,563 edges`"}}
    middle_opt -.- rustc_mir_cfg
    rustc_mono_items{{"`rustc's mono items and their uses<br/>rustc-dev, not measured yet`"}}
    middle_mono -.- rustc_mono_items
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class rustc_mir_cfg live
    class rustc_mono_items none
```

**The control-flow graph inside each function, in rustc's MIR.** nodes: basic blocks; edges: each terminator's targets

*How a Rust program reaches it* (rustc-dev, held live, in our process): inside: rustc_public (stable MIR) or tcx.optimized_mir through rustc_driver; outside: --emit=mir (stable) writes it as text. *Cost to take in:* live: as rustc's name resolution (or rustc_public, research mir-read-counted); outside: a flag. *Counted:* 9,842 nodes, 15,563 edges - held (research/graph-in-lowering-chain/2026-12-08/held, graphs/tests/held.rs) in-process on grenudi/rust-ide-one's library at 36a7fa4 (held-runs.txt): tcx.optimized_mir of 482 functions and closures, 9842 basic blocks, 15563 control-flow edges; --emit=mir of a full build counted 9990 and 15565 (runs.txt), 2026-12-08.

**rustc's mono items and their uses.** nodes: concrete instances of functions and statics; edges: an instance uses another (a call, a reference, a drop) - the program's graph of definitions with generics filled in

*How a Rust program reaches it* (rustc-dev, not reached): inside: tcx.collect_and_partition_mono_items through rustc_driver; outside: -Z print-mono-items (nightly) prints the items, not their edges. *Cost to take in:* rustc-dev, as above. *Counted:* not measured yet - not measured, 2026-12-08.

### The back end: code generation and LLVM

What lives and happens at each step: [The back end: code generation and LLVM](how-is/compilation-lowering-pipeline.md#the-back-end-code-generation-and-llvm).

```mermaid
flowchart TB
    in_back(["`codegen units`"])
    back_ir["`**LLVM IR**`"]
    back_passes["`**LLVM's optimisation passes**`"]
    back_isel["`**Instruction selection**`"]
    back_regalloc["`**Register allocation and scheduling**`"]
    back_mc["`**Machine code**`"]
    in_back --> back_ir
    back_ir --> back_passes
    back_passes --> back_isel
    back_isel --> back_regalloc
    back_regalloc --> back_mc
    llvm_def_use{{"`LLVM's graph of values and their uses<br/>file, 198,478 nodes, 160,549 edges`"}}
    back_ir -.- llvm_def_use
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class llvm_def_use file
```

**LLVM's graph of values and their uses.** nodes: values - functions, blocks, instructions, globals; edges: a value's uses (def-use, SSA), the jumps between blocks, the calls between functions

*How a Rust program reaches it* (file, read from a file rustc writes): --emit=llvm-bc (stable) read by llvm-sys 231 through the system's libLLVM.so.23.1, the same library rustc links; inside rustc only -Z llvm-plugins (nightly) with a pass plugin, and no Rust binding for LLVM 23 plugins (llvm-plugin stops at 18). *Cost to take in:* llvm-sys built against the system's LLVM (seconds; prefer-dynamic); a plugin would need bindings of our own. *Counted:* 198,478 nodes, 160,549 edges - graphs (bin llvm) on rust-ide-one's library bitcode (dev, one codegen unit): 5069 functions defined, 38506 blocks, 41486 control-flow edges, 13963 call edges, 2026-12-08.

### Linking

What lives and happens at each step: [Linking](how-is/compilation-lowering-pipeline.md#linking).

```mermaid
flowchart TB
    in_link(["`the objects and rlibs of the crate and of every crate it uses, and the C library`"])
    link_exe["`**The executable**`"]
    in_link --> link_exe
    linker_symbols{{"`The linker's graph of symbols<br/>file, 13,213 nodes, 15,937 edges`"}}
    in_link -.- linker_symbols
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class linker_symbols file
```

**The linker's graph of symbols.** nodes: symbols (functions and data, names mangled from definitions' paths); edges: a relocation inside one symbol naming another - what keeps sections alive

*How a Rust program reaches it* (file, read from a file rustc writes): the object crate reads the objects rustc wrote; -C linker=PROGRAM (stable) puts our program where the linker runs, still handed files; ld.lld --why-live and mold --print-dependencies print parts of the graph. *Cost to take in:* the object crate (seconds). *Counted:* 13,213 nodes, 15,937 edges - graphs (bin objects) on rust-ide-one's library object (dev, one codegen unit): 569 symbols undefined, 215147 relocations, 2026-12-08.

### Beside rustc: rust-analyzer, the front end for editors

What lives and happens at each step: [Beside rustc: rust-analyzer, the front end for editors](how-is/compilation-lowering-pipeline.md#beside-rustc-rust-analyzer-the-front-end-for-editors).

```mermaid
flowchart TB
    in_beside(["`the workspace (cargo metadata, run as a process, lists the crates) and each file's text from the editor`"])
    beside_salsa["`**The query database**`"]
    beside_syntax["`**The lossless syntax tree**`"]
    beside_defmap["`**Name resolution: item trees and DefMaps**`"]
    beside_hir["`**Semantics: definitions, references, types**`"]
    beside_mir["`**rust-analyzer's own MIR**`"]
    in_beside --> beside_syntax
    beside_syntax --> beside_defmap
    beside_defmap --> beside_hir
    beside_hir --> beside_mir
    in_beside -.-> beside_salsa
    ra_crate_graph{{"`rust-analyzer's crate graph<br/>crate, 68 nodes, 487 edges`"}}
    in_beside -.- ra_crate_graph
    ra_salsa_deps{{"`rust-analyzer's database of queries and their dependencies<br/>none, not measured yet`"}}
    beside_salsa -.- ra_salsa_deps
    ra_defmap{{"`Name resolution: modules and the definitions they declare<br/>crate, 25,784 nodes`"}}
    beside_defmap -.- ra_defmap
    ra_reference_graph{{"`The graph of references between definitions<br/>crate, 1,081 nodes, 4,060 edges`"}}
    beside_hir -.- ra_reference_graph
    ra_mir_cfg{{"`rust-analyzer's control-flow graph per function<br/>crate, 39,781 nodes, 39,633 edges`"}}
    beside_mir -.- ra_mir_cfg
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    class ra_crate_graph,ra_defmap,ra_reference_graph,ra_mir_cfg live
    class ra_salsa_deps none
```

**rust-analyzer's crate graph.** nodes: crates, std's included; edges: crate depends on crate

*How a Rust program reaches it* (crate, held live, in our process): link the cutting's load-cargo, hir and ide-db: load_workspace_at, then Crate::all and Crate::dependencies. *Cost to take in:* the cutting's 28 crates in our build (with all dependencies 177 crates, 52 s from nothing, dev profile); the workspace loaded in 0.3 s. *Counted:* 68 nodes, 487 edges - research/graph-in-lowering-chain/2026-12-08/graphs (bin ra) on grenudi/rust-ide-one at 36a7fa4, 2026-12-08.

**rust-analyzer's database of queries and their dependencies.** nodes: inputs and remembered queries; edges: query read query or input - the graph that decides what an edit recomputes

*How a Rust program reaches it* (none, not reached): the edges are private to salsa (zalsa_local); only an event callback (WillExecute, DidValidateMemoizedValue) and the stack of running queries are public - an edge could be guessed from the stack for queries that run, never for those reused. *Cost to take in:* a patch to salsa, carried in a cutting, to expose a query's inputs. *Counted:* not measured yet - salsa 0.28.7 source, 2026-12-08.

**Name resolution: modules and the definitions they declare.** nodes: modules and definitions; edges: module declares definition, module contains module, name in scope means definition

*How a Rust program reaches it* (crate, held live, in our process): hir: Crate::modules, Module::declarations, Module::impl_defs. *Cost to take in:* in the same build as the crate graph; every crate's definitions asked in 3.1 s. *Counted:* 25,784 nodes - graphs (bin ra) on grenudi/rust-ide-one at 36a7fa4: 1805 modules, 25784 definitions in all 68 crates, 541 of them the workspace's own, 2026-12-08.

**The graph of references between definitions.** nodes: definitions (functions, types, constants, fields, modules ...); edges: a definition names another - each name in its source resolved to the definition it means. The rhizome's graph without its fingerprints.

*How a Rust program reaches it* (crate, held live, in our process): ide-db: Semantics::parse, each NameRef classified by NameRefClass::classify, its owner by Semantics::to_def; after an edit set as the database's input (apply_change), asked again. *Cost to take in:* in the same build; asked whole in 1.1 s, again after an edit in memory in 0.2 s, 6 edges came and none went. *Counted:* 1,081 nodes, 4,060 edges - graphs (bin ra) on grenudi/rust-ide-one at 36a7fa4: 40 files, 10658 names read, 5373 resolved; 3092 of the edges lead into dependencies or std, 2026-12-08.

**rust-analyzer's control-flow graph per function.** nodes: basic blocks; edges: a terminator's next blocks (goto, switch targets, call return and cleanup, drop, assert)

*How a Rust program reaches it* (crate, held live, in our process): HirDatabase::mir_body on a function's DefWithBodyId; MirBody.basic_blocks, each terminator's kind. *Cost to take in:* in the same build; 802 bodies asked in 0.6 s. *Counted:* 39,781 nodes, 39,633 edges - graphs (bin ra) on grenudi/rust-ide-one at 36a7fa4: 850 functions, 802 bodies lowered, 5 not, 2026-12-08.

## 4. The rhizome's graph is smeared across the chain

The rhizome needs three things of a graph: its nodes and edges (definitions, and which uses which), an identity per node (a fingerprint of its structure and of what it uses), and a store of built results per node. Each lives at a different place, or nowhere; a definition's path is what names one thing at every stage.

```mermaid
flowchart TB
    subgraph need["`What the rhizome needs`"]
        direction LR
        n1["`**nodes and edges**<br/>definitions, and which uses which`"]
        n2["`**identity**<br/>a fingerprint of structure and of what it uses`"]
        n3["`**built results per node**<br/>kept by fingerprint`"]
    end
    ra{{"`The graph of references between definitions<br/>1,081 nodes, 4,060 edges`"}}
    rr{{"`rustc's name resolution: each name linked to its definition<br/>rustc-dev`"}}
    fp["`**ours to make**: over rust-analyzer's body of each definition<br/>every hash along the chain keeps names`"]
    cache["`**per crate today**: cargo's fingerprint, rustc's incremental cache inside one crate<br/>per definition: ours, later`"]
    n1 --> ra
    n1 -.-> rr
    n2 --> fp
    n3 --> cache
    subgraph join["`One thing, named at each stage by its path`"]
        direction LR
        j1["`rust-analyzer's definition`"] --- j2["`rustc's DefPath and DefPathHash`"] --- j3["`the symbol the linker sees, mangled from the path`"]
    end
    ra --- j1
    cache -.- j3
    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000
    classDef ours fill:#e8eef8,stroke:#33518a,color:#000
    class ra live
    class rr none
    class fp,cache ours
```

## 5. Taking the pipeline into the project

What we change comes in as a rhizoid cutting, its crates taken by their own names at a cut tag; what is published comes from crates.io as it is; what we only run is prebuilt; rustc's own crates come from Arch's package when the author says so. The counts of what a change rebuilds are in the finding *Taken as a cutting, a one-line change in rust-analyzer's hir rebuilds 4 crates in 2.7 s, in its syntax 18 in 9.8 s, of 177 in 52 s; Arch now ships rustc-dev, so rustup is not needed*.

```mermaid
flowchart TB
    ours["`**our Rust program**<br/>one process: the graph held live`"]
    subgraph cut["`a rhizoid cutting: what we change`"]
        direction LR
        ra["`grenudi/rust-analyzer at a cut tag<br/>hir, hir-def, ide-db, load-cargo, syntax ...`"]
    end
    subgraph pub["`crates.io: what we use as it is`"]
        direction LR
        c1["`salsa`"]
        c2["`ra-ap-rustc_* (rustc's own crates, published for rust-analyzer)`"]
        c3["`llvm-sys, object, cargo`"]
    end
    subgraph pre["`prebuilt by Arch: what we only run`"]
        direction LR
        p1["`librustc_driver.so, which rustc is`"]
        p2["`libLLVM.so.23.1, which rustc and llvm-sys link`"]
    end
    dev["`rustc-dev: rustc's crates to compile against<br/>Arch package, installed 2026-12-08, kept at rust's version`"]
    ra -- "`by tag, or a worktree while we change it (rhizoid use-worktree)`" --> ours
    pub --> ours
    p2 --> ours
    dev -. "`to hold rustc's own graphs`" .-> ours
    dev -.- p1
    classDef ourcls fill:#cdeccd,stroke:#2e7d32,color:#000
    classDef wait fill:#f6d0d0,stroke:#b71c1c,color:#000
    class ours ourcls
    class dev wait
```

## 6. What was found

1. **Seven graphs live along the chain; rust-analyzer's (crates, definitions, references, MIR) and cargo's are held live on stable; rustc's need rustc-dev; LLVM's and the linker's arrive as files**
2. **Only Unison has the rhizome's identity, by owning its language; tools inside rustc read its data for one purpose and none holds its graphs live as data; rustc_public is not on crates.io**
3. **Taken as a cutting, a one-line change in rust-analyzer's hir rebuilds 4 crates in 2.7 s, in its syntax 18 in 9.8 s, of 177 in 52 s; Arch now ships rustc-dev, so rustup is not needed**
4. **The rhizome's graph: definitions as nodes, each named by a fingerprint of its structure and of what it uses; references as edges; names only labels; built results kept per fingerprint**
5. **The rhizome's graph is smeared: its edges live at name resolution, its fingerprint nowhere (every hash keeps names), its cache per crate; a definition's path joins the stages**
6. **rustc's graphs held live in a rustc_driver program on Arch's rustc-dev: 1973 reference edges agree with rust-analyzer's, every difference named; rustc's stable hash keeps the definition's own path**

<details><summary>Seven graphs live along the chain; rust-analyzer's (crates, definitions, references, MIR) and cargo's are held live on stable; rustc's need rustc-dev; LLVM's and the linker's arrive as files</summary>

*Asked:* Which graphs live along the lowering chain, how big is each on a real crate of ours, and which can our Rust program hold live in its own process?

Counted 2026-12-08 on grenudi/rust-ide-one (8336 lines), each by a Rust program in the material (runs.txt; table chain_graphs, tad q chain-graphs).

Held live, in-process, on stable: cargo's unit graph, by linking cargo 0.101 (create_bcx): 44 units, 90 edges. rust-analyzer from our cutting: crate graph 68 crates, 487 edges; name resolution 1805 modules, 25784 definitions; the graph of references between definitions - each name resolved to what it means - 1081 definitions, 4060 edges in 1.1 s, asked again after an edit in memory in 0.2 s (6 edges came, none went); its own MIR, 802 bodies, 39781 blocks, 39633 edges.

Not reachable: salsa's own query dependency edges are private.

rustc's graphs need rustc-dev to be held live: from outside, -Z incremental-info counts its query dependency graph for the library alone at 258206 nodes and 1576950 edges - the compiler's cache of its own work, not the program's definitions; --emit=mir writes 652 bodies, 9990 blocks, 15565 edges.

LLVM's values and uses (llvm-sys through the system's libLLVM 23): 5069 functions, 198478 instructions, 160549 def-use edges, 13963 call edges - read from the bitcode rustc wrote.

The linker's graph (object crate): 13213 symbols, 15937 edges from 215147 relocations - from the object file.

*Material:* [research/graph-in-lowering-chain/2026-12-08/](../../research/graph-in-lowering-chain/2026-12-08/)

Ask: `tad q row --id chain-graphs-measured`

</details>

<details><summary>Only Unison has the rhizome's identity, by owning its language; tools inside rustc read its data for one purpose and none holds its graphs live as data; rustc_public is not on crates.io</summary>

*Asked:* Who already holds such a graph, or rustc's graphs, as data - and what can we build on?

Unison names every definition by a hash of its syntax tree, names kept outside, arguments by position, dependencies by their hashes - the rhizome's identity, reached by owning the language. Inside rustc: rustc_plugin (pinned to one nightly; Flowistry, Aquascope, Paralegal, Argus), Charon (writes types, functions and MIR as .llbc JSON, read back by charon_lib), Kani (rustc_driver and rustc_public) - each reads rustc's data for its own purpose; none keeps the query graph or the definitions graph as live data for others. rustc_public (stable MIR) is not on crates.io; publishing it is a 2026 project goal. salsa keeps its edges private. No build tool found caches finer than a crate (Bazel rules_rust, Buck2 and cargo-hakari not read today).

Ask: `tad q row --id graph-prior-work`

</details>

<details><summary>Taken as a cutting, a one-line change in rust-analyzer's hir rebuilds 4 crates in 2.7 s, in its syntax 18 in 9.8 s, of 177 in 52 s; Arch now ships rustc-dev, so rustup is not needed</summary>

*Asked:* How does the pipeline come into the project without being remade - what we change as a rhizoid cutting, the rest as the crates it is or prebuilt - and what does a small change in one cutting rebuild?

Measured 2026-12-08 (runs.txt): our probe takes rust-analyzer's crates by their own names from the cutting's cut tag, patched to a worktree of the cutting the way rhizoid use-worktree writes it. From nothing: 177 crates in 51.8 s (dev). Nothing changed: 0. One line of ours: 1 crate, 1.0 s. A function added to the cutting's hir: 4 crates (hir, ide-db, load-cargo, ours), 2.7 s. In its syntax, deep below: 18 crates, 9.8 s. The unit of rebuilding is the crate: cargo's fingerprint, then rustc's incremental cache inside it.

Prebuilt, not remade: Arch's rustc is a thin binary over /usr/lib/librustc_driver-50aae87d32cf0b58.so and the system's libLLVM.so.23.1; llvm-sys 231 with prefer-dynamic links that same libLLVM. rustc's own crates to compile a driver against: Arch has shipped them since 2026-11-11 as the package rustc-dev (1.100.1-1, 85 MiB, 344 MiB installed, matching the installed driver's hash) - correcting stage-hooks-measured, which said Arch has none; rustup is not needed for them. Several rustc crates are already on crates.io, published for rust-analyzer (ra-ap-rustc_lexer, ra-ap-rustc_type_ir, ra-ap-rustc_next_trait_solver, ra-ap-rustc_pattern_analysis ...). sccache is not installed; it caches one rustc run per crate, refuses incremental builds and binaries - nothing finer than cargo already gives here.

*Material:* [research/graph-in-lowering-chain/2026-12-08/](../../research/graph-in-lowering-chain/2026-12-08/)

Ask: `tad q row --id pipeline-intake-measured`

</details>

<details><summary>The rhizome's graph: definitions as nodes, each named by a fingerprint of its structure and of what it uses; references as edges; names only labels; built results kept per fingerprint</summary>

*Asked:* What graph does the rhizome (the author's gist, a moment of one) talk about - read from the gist, not guessed?

Read 2026-12-08 from Rhizome-1.md (the author's gist; what is speculation there is his and labelled so). There are no files: there is a graph of definitions and the links between them (section 7). Each definition is identified by a fingerprint computed from its structure, not its text: formatting and the names of its internal variables are left out (alpha-equivalence, section 6), and the fingerprint includes the fingerprints of everything it depends on, all the way down (a Merkle tree); definitions that refer to each other in a loop are fingerprinted together as one group. Names become labels pointing at fingerprints, many labels to one thing. A changed definition is a new node; whatever used it gets a new fingerprint up the chain (section 9); a succession link records which thing was derived from which. Grafting takes a definition with exactly what it needs - a walk of the edges (section 8). Compiled results and pure computed values are stored by fingerprint, so a change of one line rebuilds one thing (sections 12 and 19). Settings are nodes too; secrets are handles outside the graph (section 10). So the graph needs three things from the chain: its nodes and edges (definitions and what each names), an identity per node (structural, Merkle), and a cache of built results per node.

Ask: `tad q row --id rhizome-graph-read`

</details>

<details><summary>The rhizome's graph is smeared: its edges live at name resolution, its fingerprint nowhere (every hash keeps names), its cache per crate; a definition's path joins the stages</summary>

*Asked:* Is the graph the rhizome needs at one place of the chain, or smeared across stages - and where does each part live, and how do the stages join?

Smeared, in three parts. Its nodes and edges - definitions and what each names - are made at name resolution: rustc_resolve (live only through rustc-dev) and, beside it, rust-analyzer's DefMap and Semantics (live on stable, measured). Lower graphs are not the program's definitions: rustc's query graph is the compiler's work, MIR is inside one function, LLVM's and the linker's are of instances with generics filled in and names mangled. Its identity - a fingerprint of structure, names of locals out, what it uses in - exists nowhere: rustc's DefPathHash hashes the path, its HIR owner hash keeps names and spans, a Symbol hashes as its string; rust-analyzer's body of a function already leaves text and positions out (tests/identity.rs: formatting_is_not_part_of_a_definition passes) but keeps local names and keeps what it uses as names, not as resolved things (the two other tests fail). Its cache of built results per definition exists nowhere: cargo rebuilds a whole crate when its fingerprint (with sources' modification times) moves; rustc reuses queries and codegen units inside one crate only. The stages join by a definition's path: rust-analyzer's definition, rustc's DefPath (hashed to DefPathHash), and the symbol name the linker sees (mangled from the same path) name one thing - the key for a cache per definition later.

*Material:* [research/graph-in-lowering-chain/2026-12-08/](../../research/graph-in-lowering-chain/2026-12-08/)

Ask: `tad q row --id rhizome-graph-smeared`

</details>

<details><summary>rustc's graphs held live in a rustc_driver program on Arch's rustc-dev: 1973 reference edges agree with rust-analyzer's, every difference named; rustc's stable hash keeps the definition's own path</summary>

*Asked:* Can a Rust program hold rustc's own graphs of rust-ide-one's library live - name resolution, DefPathHashes, MIR, the query dependency graph - and does rust-analyzer's reference graph agree with rustc's? What does it mean for the definition fingerprint? (backlog rustc-graphs-held)

Measured 2026-12-08 on the author's desktop with Arch's rustc-dev 1:1.100.1-1, installed that day (material research/graph-in-lowering-chain/2026-12-08/held-runs.txt). held/ is a rustc_driver program built on stable rust with RUSTC_BOOTSTRAP=1 - the one unstable door, rustc_private - in 1.3 s from nothing (365 KiB over /usr/lib/librustc_driver). cargo runs it as the library's rustc (RUSTC_WORKSPACE_WRAPPER, cargo check --lib); every other crate it compiles as plain rustc. After analysis it holds, in its own process, of rust-ide-one's library at 36a7fa4:

- name resolution's result: 2056 definitions (DefIds; 578 lifetime parameters, 261 methods, 179 uses, 166 fields, 144 closures ...);

- DefPathHashes: 2056 for 2056 definitions, unique;

- MIR (optimized_mir): 482 bodies, 9842 basic blocks, 8189 statements, 15563 control-flow edges (the --emit=mir text of a full build counted 9990 blocks, 15565 edges);

- the query dependency graph after analysis (-Zquery-dep-graph, its RetainedDepGraph): 97490 nodes, 577124 edges (a full build with codegen counted 258206 and 1576950 from outside);

- the reference graph made as rust-analyzer's is (from each function, type, trait, constant or static to each definition it names - paths, method calls, fields), 4860 edges, 3266 of them under a macro's expansion; names resolved to no definition: 364 Self, 298 primitive types.



rust-analyzer's graph of the same 15 files (raedges, from the cutting): 2384 edges, 2353 by the place of each definition's name. Laid side by side by place: 1973 edges in both. Every other edge falls in a named class, checked by graphs/tests/held.rs (passing):

rust-analyzer only - 129 a trait's method called (rust-analyzer names the impl's method that will run, rustc's type check the trait's), 122 a macro's name (rustc's HIR has only the expansion), 107 a primitive type (no DefId in rustc), 15 a definition a macro made (placed at the macro's call by rust-analyzer, at the name's token inside the macro by rustc), 4 a derive's helper attribute, 3 a field of a tuple type.

rustc only - 2598 names under a macro's expansion (derives' impls, format_args!, macro bodies: rust-analyzer's walk reads only names written in the source), 60 a trait's method called (the other half of the 129), 16 a definition a macro made, 10 a variant or field named in a pattern (None =>, Call { key, .. }: the parser makes it a binding's Name, which our walk over NameRefs misses - a gap in our walk, not in rust-analyzer, whose NameClass resolves it).

Of rustc's 2059 edges from names written in the source, 1973 are rust-analyzer's too (96%); the 86 left are the trait-method, macro-made and pattern classes.



Two places had to be aligned before the counts meant anything: a module is placed at its `mod NAME` (rust-analyzer's navigation puts it at its file), and a use inside a function counts to the function (rustc's HIR makes the use an item; its last segment's resolution is on the path, the segment's is Err).



For the definition fingerprint: rustc's stable hashing (StableHash, its incremental cache's) asked on graphs/tests/identity.rs's three cases through held (HELD_SAME) - optimized MIR of retry_a and retry_b, a::run and b::run - says differ in all twelve runs, with spans hashed or left out (-Zincremental-ignore-spans), debuginfo 0 or 2; and differ for two bodies of identical text under two names. The hash carries the definition's own path: it can never call two definitions the same, so it is not the rhizome's identity. DefPathHash is unique per definition and stable across sessions - a name, the join key the decision already gives it, not a fingerprint. So rustc helps the fingerprint as a check, not as its hash. The comparison also says what the fingerprint's walk must settle: read pattern names (Name in IdentPat via NameClass, shorthand fields) as uses; choose whether a call to a trait's method is a use of the trait's method (rustc, what is written) or of the impl (rust-analyzer, what runs); and whether uses inside a macro's expansion belong to the definition.



Limit: rustc-dev is matched to the installed rust, but Arch's rustc-dev depends on rust with no version; a rust upgraded alone leaves it behind and held no longer builds. Owner: Arch's rust packaging; on this machine the author, who upgrades both together (pacman -Syu does).

*Material:* [research/graph-in-lowering-chain/2026-12-08/](../../research/graph-in-lowering-chain/2026-12-08/)

Ask: `tad q row --id rustc-graphs-measured`

</details>

## 7. The decisions

**rustc's graphs, now held live on Arch's rustc-dev, check rust-analyzer's: the graph stays at rust-analyzer; the fingerprint walk also reads pattern names and settles trait calls and macro uses** (`2026-12-08-rustc-checks-the-rhizome-graph`, 2026-12-08, amends `2026-12-08-the-rhizome-graph-is-held-at-rust-analyzer`)

The graph stays where 2026-12-08-the-rhizome-graph-is-held-at-rust-analyzer put it: rust-analyzer's definitions and references, live from our cutting. rustc's own graphs are now held live too - held, a rustc_driver program built against Arch's rustc-dev with RUSTC_BOOTSTRAP=1, run by cargo as the crate's rustc - and they are the check, kept as graphs/tests/held.rs: rust-analyzer's reference graph and rustc's laid side by side by the place of each definition's name, every difference in a named class, none unnamed.

Amended in part: the fingerprint's walk over rust-analyzer's body (backlog definition-fingerprint) also reads names in patterns (a unit variant or constant in IdentPat, a shorthand field) as uses, which our walk over NameRefs misses today; it says whether a call to a trait's method is a use of the trait's method (what is written, as rustc has it) or of the impl that runs (as rust-analyzer resolves it); and whether the names inside a macro's expansion are uses of the definition that calls the macro. DefPathHash is the join key to rustc's lower graphs, as decided; rustc's stable hashing is not the fingerprint.

Limit, with its owner: rustc-dev must stay at the installed rust's version. Arch's rustc-dev depends on rust without a version, so pacman lets rust move alone; the author, who upgrades the machine, upgrades both together (pacman -Syu does), and a held or mirread that no longer builds says so first.

*Why.* Measured 2026-12-08 (research rustc-graphs-measured, held-runs.txt): of rustc's 2059 edges from names written in rust-ide-one's library, 1973 are rust-analyzer's too (96%); the rest are three named classes - a trait's method (rustc 60, rust-analyzer 129 the impl's), a definition a macro made (16 and 15, placed differently), a name in a pattern (10, a gap in our walk). Beyond them rust-analyzer adds macro names (122), primitive types (107), derive helpers (4), tuple fields (3) that rustc has no definition for, and rustc adds 2598 names under macro expansions that rust-analyzer's walk over the source does not read. Nothing rust-analyzer resolves contradicts rustc. rustc's stable hash of a body differed in all twelve runs on identity.rs's cases, spans hashed or not, and for identical text under two names: it carries the definition's own path. The author installed rustc-dev for this (turn 2026-12-08-155323).

<details><summary>What was weighed and not chosen</summary>

Moving the graph to rustc now that it is held live: rustc's graph is one crate per compilation, after a full check (cargo check of the library, then held's analysis), not an in-memory edit asked again in 0.2 s; it needs rustc-dev at rust's exact version and RUSTC_BOOTSTRAP=1; and it adds what the source does not say (derive impls, format_args! internals - 2598 edges) where the rhizome's definitions are what is written.

rustc's stable hash of a body (StableHash over optimized MIR, spans left out or not) as the fingerprint: it carries the definition's DefPathHash, so two definitions are never the same.

Making the two graphs equal by hiding the classes: each is a real difference in what each side means by a use; named, they are the questions the fingerprint must answer.

</details>

*Binds:* one-research; grenudi/rust-lowering-chains-lensed and whoever builds the definition fingerprint; the author (keeps rustc-dev at rust's version).

## 7. The decisions

**The rhizome's graph is held at rust-analyzer's definitions and references, live in our program from our cutting; its fingerprint is ours, made over rust-analyzer's bodies** (`2026-12-08-the-rhizome-graph-is-held-at-rust-analyzer`, 2026-12-08)

Hold the graph the rhizome needs where its edges are made and can be held live on stable: rust-analyzer's database, linked from our rhizoid cutting (grenudi/rust-analyzer) into our own Rust program. Its nodes are the definitions name resolution declares (DefMap); its edges come from resolving each name in a definition to the definition it means (Semantics, NameRefClass); each function's control flow comes from rust-analyzer's own MIR. An edit is set into the database in memory and the graph asked again - no file, no LSP, nothing parsed back.

The identity is ours to make: a fingerprint of each definition computed over rust-analyzer's body of it (text and positions are already out), its locals numbered by position, each definition it uses replaced by that one's fingerprint, a group of definitions that use each other fingerprinted together (the gist's Merkle tree with alpha-equivalence).

Below name resolution the graphs are not the rhizome's - rustc's query graph is the compiler's work, MIR is inside one function, LLVM's values and the linker's symbols are instances with generics filled in. They are joined, when a cache per definition needs them, by the definition's path: rustc's DefPathHash and the mangled symbol name. rustc's own resolutions and MIR are held through rustc_driver only to check ours against the compiler's, once rustc-dev is installed.

*Why.* Measured 2026-12-08 on grenudi/rust-ide-one (research chain-graphs-measured, runs.txt): rust-analyzer from the cutting held, in-process on stable, 1081 definitions and 4060 edges between them in 1.1 s, asked again after an in-memory edit in 0.2 s (6 edges came); 25784 definitions in 1805 modules; 39781 MIR blocks. rustc's equivalents need rustc-dev to be held live, and no hash along the chain is the rhizome's: every one keeps names (research rhizome-graph-smeared). rust-analyzer's body already drops formatting (the passing test), so the fingerprint is a walk over what is there, not a new front end. The author asked to enter where the graph lives and hold it as live data, like the lens at the syntax tree (turns 2026-12-08-150225, -150850).

<details><summary>What was weighed and not chosen</summary>

rustc's query dependency graph as the rhizome's graph: it is the compiler's cache of its own work over one crate (258206 nodes, 1576950 edges for one library), not the program's definitions, and live only through rustc-dev.

rustc's hashes (DefPathHash, the HIR owner hash) as the identity: names and spans are in them.

LLVM's def-use graph and the linker's symbols: instances with generics filled in and names mangled, reachable only as files rustc wrote (or a pass plugin inside rustc, nightly, with no Rust binding for LLVM 23).

cargo's unit graph: whole crates; the cargo crate is heavy (2 min to build) and its API not meant for others.

salsa's own dependency edges: private; they would need a patch carried in a cutting, and they are rust-analyzer's work, not the program's definitions.

A front end of our own: rust-analyzer already holds the tree and the names (decision 2026-12-08-the-lens-joins-at-rust-analyzers-tree).

Exporting the graph (Charon's .llbc, SCIP or LSIF indexes) and reading it back: a file parsed back, which the author's turn rules out.

</details>

*Binds:* one-research; grenudi/rust-lowering-chains-lensed, where the graph is to be held beside the lens; whoever builds the definition fingerprint.

**A kind of composed page may have its own folder under docs/composed/ - how-is/ for how a thing of the world works; still one query per page, listed in docs/composed/README.md** (`2026-12-08-composed-pages-may-have-a-folder`, 2026-12-08, amends `2026-12-07-composed-pages-are-rows-and-checked`)

A composed page is written at docs/composed/NAME.md, or at docs/composed/FOLDER/NAME.md when it is of a kind that has its own folder. The first such folder is how-is/: pages that say how a thing of the world works (how Rust compiles), not the answer to one of our questions; a research's page draws on them by link and by the same rows, never by copying. Every page is still one row of composed_pages and one query, written by bin/compose-pages.sh and checked by CI; docs/composed/README.md lists them all, folders included.

*Why.* The author asked for the lowering pipeline as its own page in docs/composed/how-is, and for the research's page to use the same structures instead of pasting it (turn 2026-12-08-151503). The rule on composed_pages.page allowed no folder, so the record refused it.

<details><summary>What was weighed and not chosen</summary>

Keeping every page flat with a how-is- prefix in its name: the author named the folder.

A hand-written README in how-is/: the index of composed pages is itself composed (docs/composed/README.md) and lists the folder's pages; a second, hand-kept map would drift.

</details>

*Binds:* one-research: docs/composed/, the composed_pages table, the composed-pages query.

**The pipeline comes in as it is: what we change as a rhizoid cutting taken by its crates' own names, rustc and LLVM prebuilt from Arch, rustc's crates from Arch's rustc-dev - no rustup, no sccache** (`2026-12-08-the-pipeline-comes-in-as-it-is`, 2026-12-08)

Take the chain into the project without remaking it. What we change comes in as a rhizoid cutting whose crates we depend on by their own names at a cut tag (rust-analyzer now); while we work, rhizoid use-worktree patches them to a worktree of the cutting and use-tag puts the tag back. A change rebuilds that crate and the crates above it: the crate is the unit, cargo's fingerprint and rustc's incremental cache do the rest. What is published and we only use comes from crates.io as it is (salsa, the ra-ap-rustc_* crates, llvm-sys, object). What we only run is prebuilt: rustc as Arch ships it, a thin binary over librustc_driver.so, and LLVM as the system's libLLVM.so.23.1, which llvm-sys links too (prefer-dynamic). When a program of ours must hold rustc's own graphs it compiles against Arch's rustc-dev package, matched to the installed rustc, once the author says so; rustc becomes a cutting only when we must change it. A cache per definition, finer than a crate, is ours to build on the fingerprint later: nothing in the chain offers one.

*Why.* Measured 2026-12-08 (research pipeline-intake-measured, runs.txt): from nothing our probe builds 177 crates in 51.8 s; a one-line change of ours rebuilds 1 crate in 1.0 s, a function added to the cutting's hir 4 crates in 2.7 s, to its syntax 18 crates in 9.8 s. Arch ships rustc-dev 1.100.1-1 (85 MiB) built from the same package as the installed rust, so rustc's crates are there without a second toolchain. The author asked that what we use come in as cuttings and crates already compiled, so small changes rebuild little (turn 2026-12-08-150225), and that rustc-dev be weighed again with a reason (turn 2026-12-08-150850).

<details><summary>What was weighed and not chosen</summary>

rustup with a nightly and its rustc-dev component: a second toolchain beside Arch's that drifts from the system's rustc; kept only as the fallback if Arch's package fails to build a driver.

sccache: it caches one rustc run per crate, refuses incremental builds, binaries and proc macros, and is not installed - nothing finer than cargo already gives here.

rust-analyzer's source copied into our tree (vendored, or a git subtree): loses rhizoid's sync with upstream and its send-back of our patches.

ra_ap_* from crates.io for what we change: cannot carry our patches.

A cutting of rust-lang/rust now: hours to build, and nothing we change there yet.

Linking rustc's crates statically: they ship as one shared library, librustc_driver, which rustc-dev's metadata is made for.

</details>

*Binds:* one-research; grenudi/rust-lowering-chains-lensed and every project that takes a rhizoid cutting; the author (installing rustc-dev).

## 8. Next, and what proves each done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| A definition's fingerprint, the rhizome's identity, over rust-analyzer's body of it: locals numbered by position, each definition it uses by that one's fingerprint, definitions that use each other fingerprinted together - answering same_definition | done | - | research/graph-in-lowering-chain/2026-12-08/graphs/tests/identity.rs: formatting_is_not_part_of_a_definition, the_names_of_locals_are_not_part_of_a_definition, a_definition_is_what_it_uses all pass (today the last two fail) |
| rustc's own graphs held live: a rustc_driver program built against Arch's rustc-dev on stable (RUSTC_BOOTSTRAP=1) holds rust-ide-one's name resolution, DefPathHashes, MIR and query dependency graph in its process, and checks rust-analyzer's reference graph against rustc's | done | - | research/graph-in-lowering-chain/2026-12-08/graphs/tests/held.rs: every_difference_between_rustcs_and_rust_analyzers_reference_graphs_is_named passes (2026-12-08): 1973 edges in both, every other one in a named class |

The tests are in [graphs/tests](../../research/graph-in-lowering-chain/2026-12-08/graphs/tests/). Ask: `tad q next --about graph-in-lowering-chain`

## 9. Where it came from

*The author, 2026-12-08T15:02:25+01:00:* "another research for one-research . same idea of working with lowering-pipeline through rust . findout where graph already lives on the pipeline , a graph similar to what rhizome is talking about and how we can get into the pipeline on that crosssection , just like with ast . and how we can intake the whole pipeline into rust project, where what we use is taken into the project space as a rhizcut and the rust as crates, as they are already established, so we dont have to reinvent pipeline, and we use those crates as they are already compiled or something, so that we dont have to recompile the whole thing when our changes stay small. did i made it clear, can you read what i mean?" (`tad q row --id 2026-12-08-150225`)

*The author, 2026-12-08T15:08:50+01:00:* "yes, and each stage and its substage of the lowering pipeline should have explanaition like this "  &lt;pasted_content id="e286"> * Cargo's graph of crates and build units; * rust-analyzer's database of queries and their dependencies; * name resolution, which links each name to its definition; * rustc's query dependency graph, which drives incremental builds; * the control-flow graph inside each function, in MIR; * LLVM's graph of values and their uses; * the linker's graph of symbols. &lt;/pasted_content id="e286">  " of what lives and happens at that stage, and some clear infographics of the whole process top to bottom, what travels from stage to stage , and what passes it inside each stage, what happens inside each, what each has and so on.   "Enter there, the way we entered at the syntax tree. Our Rust program holds that graph as live data, in the same process, and works on it directly. No exported file, nothing parsed back in." and if the graph we need for rhizome is smeered across stages we look multiple entry points how we can interact with each graph .  "One fact from the earlier research bears on point 3. rustc's own crates do ship precompiled, as the rustc-dev component, but only through rustup. Arch's Rust doesn't ship them, and installing rustup was left as your call. The research would weigh that again, now with a reason behind it." yes, good point  looks about right" (`tad q row --id 2026-12-08-150850`)

*The author, 2026-12-08T15:15:03+01:00:* ""Every stage and substage explained, in the same plain style as that list: what lives there and what happens there." plain style but names and references to where that is in the world in crates io or where does that live stay exact, so that understanding has a real ground to grasp on. if abbrevations are used like THIR they are explained and a reference given where that is located in the world , how it gets on the lowering-pipeline, what brings the whole pipeline together and so on. composed page on lowering pipeline in such detail composed as its own page in docs/composed/how-is and the composed page graph-in-lowering-chain uses same structures that how-is/compilation-lowering-pipeline uses instead of bluntly pasting that composed page" (`tad q row --id 2026-12-08-151503`)

*Between his first and second turns the Top relayed his asks back as a list; the second turn quotes it.*

<details><summary>The 28 sources, each with what was taken and the day it was read</summary>

- [Arch's rust PKGBUILD history (Package rustc-dev component, 1:1.99.1-3)](https://gitlab.archlinux.org/archlinux/packaging/packages/rust) - Read 2026-12-08: the rust package base has split out rustc-dev since 2026-11-11 (1:1.99.1-3) - so the earlier finding that Arch's rust ships no rustc-dev no longer holds.
- [Arch Linux package extra/rustc-dev 1:1.100.1-1](https://archlinux.org/packages/extra/x86_64/rustc-dev/) - Read 2026-12-08 and checked with pacman -Si here: rustc's compiler libraries (231 .rmeta of the rustc_* crates) for exactly the installed rust 1.100.1, built 2026-11-28, 85 MiB to download and 344 MiB installed, depending on rust; its librustc_driver rmeta carries the hash of the installed /usr/lib/librustc_driver-50aae87d32cf0b58.so. Not installed here.
- [cargo 0.101.0 on crates.io (and its README)](https://crates.io/crates/cargo/0.101.0) - Read 2026-12-08: cargo is published as a library; ops::create_bcx returns a BuildContext whose unit_graph (a map from each unit to its dependencies) and roots are public fields - held in-process here (44 units, 90 edges for rust-ide-one). Its README warns the crate is not meant for use outside Cargo and its API changes without notice; --unit-graph on the command line still needs -Z unstable-options.
- [cargo's fingerprint module (src/compiler/fingerprint/mod.rs)](https://github.com/rust-lang/cargo/blob/master/src/compiler/fingerprint/mod.rs) - Read 2026-12-08 (0.100 source): a unit is rebuilt when its fingerprint moves - rustc version, profile, mode, target, features, its direct dependencies' fingerprints, the source path, RUSTFLAGS, config, and the sources' mtimes; per crate, by mtime, not by the content of a definition.
- [AeneasVerif/charon](https://github.com/AeneasVerif/charon) - Read 2026-12-08: drives rustc and writes a crate's types, functions and simplified MIR as .llbc JSON, read back by charon_lib - rustc's graphs taken out as a file.
- [LLD, the LLVM linker (ELF options; ld.lld --help of 23.1.5 here)](https://lld.llvm.org/) - Read 2026-12-08 from ld.lld 23.1.5 --help: --why-live prints the chain of references that keeps a symbol, --why-extract why each archive member came in, --print-gc-sections, -Map and --cref - the linker's graph of symbols and sections shown, never handed over as data.
- [jamesmth/llvm-plugin-rs: out-of-tree LLVM pass plugins in Rust](https://github.com/jamesmth/llvm-plugin-rs) - Read 2026-12-08: crate 0.6.0 (2024-08) has features llvm10-0 to llvm18-0, the repository speaks of up to 20, last push 2025-08-17; nothing for LLVM 23, so no pass plugin in Rust loads into this rustc.
- [-Z llvm-plugins, The Rust Unstable Book](https://doc.rust-lang.org/nightly/unstable-book/compiler-flags/llvm-plugins.html) - Read 2026-12-08: loads LLVM pass plugins into rustc's LLVM; nightly, no tracking issue, the plugin must be built for exactly rustc's LLVM.
- [llvm-sys 231.0.4: bindings to LLVM's C API](https://crates.io/crates/llvm-sys/231.0.4) - Read 2026-12-08: version 231 binds LLVM 23.1, the LLVM rustc 1.100.1 runs on Arch; used here to read, re-target and re-optimise rustc's IR from a Rust program.
- [mold manual](https://github.com/rui314/mold/blob/main/docs/mold.md) - Read 2026-12-08: --print-dependencies prints which file depends on which other file for which symbol; -Map, --print-gc-sections. Not installed here.
- [object (crates.io)](https://crates.io/crates/object) - Used 2026-12-08 (0.37): reads an ELF object's symbols, sections and relocations; our count: 13213 symbols defined, 569 undefined, 215147 relocations, 15937 symbol-to-symbol edges in rust-ide-one's library object.
- [rust-analyzer architecture](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/architecture.md) - Read 2026-12-08: the ide crate is usable as a library in a text editor, LSP does not shape its API, only the rust-analyzer crate knows LSP; the input is (path, text) pairs through the VFS; incremental reparsing does not matter much for IDE use (syntax.md).
- [grenudi/rust-analyzer, the rhizoid cutting of rust-analyzer, tag 2026-12-07-cut.1](https://github.com/grenudi/rust-analyzer/releases/tag/2026-12-07-cut.1) - Built 2026-12-08: its crates hir, hir-def, ide-db, load-cargo, project-model, syntax, vfs and cfg taken by their own names by git tag, and patched to a worktree of the cutting the way rhizoid use-worktree writes it; 28 of the 177 crates of our probe are the cutting's.
- [rust-analyzer's own MIR (crates/hir-ty/src/mir.rs, db.rs)](https://github.com/rust-lang/rust-analyzer/blob/master/crates/hir-ty/src/mir.rs) - Read 2026-12-08 at the cutting's tag 2026-12-07-cut.1: HirDatabase::mir_body(InferBodyId) gives a MirBody with public basic_blocks, each with a terminator whose kinds (Goto, SwitchInt with all_targets, Call, Drop ...) name the next blocks - rust-analyzer's own lowering, unoptimised, on stable; hir re-exports it as hir::mir.
- [Rhizome: what software could be, if we fixed the thing we got wrong in 1965 (gist, Rhizome-1.md)](https://gist.github.com/grenudi/82dfa243bab78516bee4424096516c94) - Read 2026-12-07 (80 KB, updated 2026-08-01): the same symptoms counted (a private browser engine per app, 80% of it redundant by arithmetic; node_modules per project; Rust build folders; a gigabyte base image per service) and their cause - things identified by name, versions too coarse, boundaries as walls, isolation the default; duplication consciously adopted as the lesser evil after DLL hell. The cure: identity by a fingerprint of structure and everything beneath (Merkle, alpha-equivalence), the closure instead of the package, grafting, changing as diverging, no version numbers; replace a guess with a calculation - what a program needs computed by following actual use, not a declared list. Every piece already exists (Unison, monorepos, josh, Kconfig, rustdoc JSON). It says nothing of licences, DHT or torrents.
- [rustc-dev-guide: rustc_driver and rustc_interface](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html) - Callbacks after each phase through rustc_private; internal APIs always unstable (read 2026-12-07)
- [rustc-dev-guide: debugging and testing dependencies](https://rustc-dev-guide.rust-lang.org/incrcomp-debugging.html) - Read 2026-12-08: -Z query-dep-graph with -Z dump-dep-graph writes the graph as dep_graph.txt and .dot (RUST_DEP_GRAPH sets the path, RUST_DEP_GRAPH_FILTER what is kept); #[rustc_if_this_changed] and #[rustc_then_this_would_need] test paths in it. Ran here with RUSTC_BOOTSTRAP=1, and -Z incremental-info printed 258206 nodes and 1576950 edges for rust-ide-one's library.
- [rustc-dev-guide: incremental compilation in detail](https://rustc-dev-guide.rust-lang.org/queries/incremental-compilation-in-detail.html) - Read 2026-12-08: rustc records which query read which (the dependency graph), keeps a 128-bit fingerprint of each result, and on the next build marks each node green (unchanged) or red by walking its previous dependencies; the graph is of queries over the compiler's own data, one per crate.
- [Overview of the compiler - Rust Compiler Development Guide](https://rustc-dev-guide.rust-lang.org/overview.html) - Read 2026-12-07: the query-driven pipeline and its crates - rustc_lexer and rustc_parse (tokens, AST), rustc_expand (macros), rustc_ast_lowering into rustc_hir, typeck, THIR built in rustc_mir_build, MIR in rustc_middle, rustc_borrowck, rustc_mir_transform, rustc_codegen_ssa then a backend; rustc_driver and rustc_interface run it
- [rustc_hir::hir::OwnerNodes (nightly-rustc docs)](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_hir/hir/struct.OwnerNodes.html) - Read 2026-12-08: each HIR owner keeps a pre-computed hash of its full HIR, bodies included, present under incremental compilation - per definition, but with names and spans in it.
- [cognitive-engineering-lab/rustc_plugin](https://github.com/cognitive-engineering-lab/rustc_plugin) - Read 2026-12-08: a framework for programs that run inside rustc through rustc_driver, pinned to one nightly (2026-05-01); Flowistry, Aquascope, Paralegal and Argus are built on it - all read rustc's data for one purpose, none keeps the query graph as data.
- [Publish first version of rustc_public on crates.io - Rust Project Goals 2026](https://goals.rust-lang.org/2026/rustc-public.html) - Read 2026-12-07: rustc_public (formerly Stable MIR) is a SemVer-minded API over MIR for tools, still imported with extern crate, no version, not on crates.io; publishing it is a 2026 goal; rustc_private breaks without notice and needs nightly
- [rust-lang/rust compiler/rustc_public, as Arch's rust 1.100.1 ships it](https://github.com/rust-lang/rust/tree/main/compiler/rustc_public) - Read 2026-12-08 in /usr/lib/rustlib/rustc-src: run! drives rustc_driver and names rustc_middle and rustc_interface; Arch ships librustc_public's rmeta but not rustc-dev, so a reader cannot link; MutMirVisitor edits the tool's copy only.
- [rustc's stable hashing of spans, symbols and definition paths (rustc_middle/src/ich.rs, rustc_span)](https://github.com/rust-lang/rust/blob/main/compiler/rustc_middle/src/ich.rs) - Read 2026-12-08: a span is hashed relative to its parent definition unless -Z incremental-ignore-spans; a Symbol hashes as its string, so names count; DefPathHash is a fingerprint of the crate's StableCrateId and the definition's path - every hash along rustc includes names, none is the rhizome's structural one.
- [salsa 0.28.7 source (event.rs, zalsa_local.rs)](https://crates.io/crates/salsa/0.28.7) - Read 2026-12-08: the edges between queries (QueryEdge, QueryOrigin) live in the private module zalsa_local and are not exported; what is public is an event callback (WillExecute, DidValidateMemoizedValue ...) each naming one query, and Backtrace::capture of the running stack - no way to list a query's inputs. rust-analyzer 0.0.370 uses 0.28.6.
- [Salsa book: Overview](https://salsa-rs.github.io/salsa/overview.html) - read 2026-12-02: inputs, tracked functions, tracked and interned structs, accumulators; memoised results reused via the red-green algorithm; persistence not stated on this page.
- [sccache: Rust](https://github.com/mozilla/sccache/blob/main/docs/Rust.md) - Read 2026-12-08: caches one rustc invocation per crate, keyed by the compiler, arguments, environment, externs and the sources named in dep-info; bin, dylib, cdylib and proc-macro crates are not cached; incremental builds are refused unless allowed. Not installed here.
- [The big idea - Unison docs](https://www.unison-lang.org/docs/the-big-idea/) - read 2026-12-02: each definition is identified by a 512-bit SHA3 hash of its syntax tree with dependencies replaced by hashes; names are separately stored metadata; parse/typecheck cache is never invalidated; concedes the existing text-tool ecosystem is given up.

</details>

