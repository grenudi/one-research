# How Rust compiles: the lowering pipeline, stage by stage

A Rust program starts as text and ends as bytes a CPU runs. Between the two, each stage takes the program in one form and hands it on in a form closer to the machine - it *lowers* it; the whole chain is the lowering pipeline. This page walks it from the top: Cargo, which plans the build; rustc, the compiler, with its front end, middle and back end (LLVM); the object files; the linker; and, beside rustc, rust-analyzer, which does the front end's work again for editors. For each stage and each of its steps: what lives there, what happens there, what comes in and what goes out, which program or crate does it and where that is in the world, and what puts it on the pipeline.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q compilation-lowering-pipeline`) - 8 stages and 26 steps (table pipeline_stages, `tad q pipeline-stages`), the forms they make (table layers, `tad q layers`), 16 sources. Names of crates and programs are exact and linked to where they live; every name was checked on 2026-12-08 against rust-lang/rust, rust-lang/cargo, llvm-project and rust-analyzer as they stood. The graphs that live along this pipeline, and how a Rust program can hold each, are on their own page: [the graph in the lowering chain](../graph-in-lowering-chain.md). Where a stage has a parallel on the JVM, a line *On the JVM* names it, from the 25 rows of stage_parallels that [How Clojure runs on the JVM](clojure-jvm-lowering-pipeline.md) reads from its side; [the two chains side by side](#beside-the-jvm-the-two-chains-side-by-side) are at the end.*

## The whole, top to bottom

Each box is a stage; each arrow says what the next stage receives. The large box is one run of rustc, the compiler: Cargo starts one per crate. The dotted box is rust-analyzer: it reads the same crates and does the same front-end work, for an editor, and makes no code.

```mermaid
flowchart TB
    start(["`a command, cargo build, in a folder with a Cargo.toml`"])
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
    start --> build
    build -- "`the rustc command Cargo wrote`" --> driver
    driver -- "`the crate's root file (src/lib.rs or src/main.rs) and the files its mod items name`" --> front
    front -- "`THIR`" --> middle
    middle -- "`codegen units`" --> back
    back -- "`bytes, symbols and relocations`" --> object
    object -- "`the objects and rlibs of the crate and of every crate it uses, and the C library`" --> link
    done(["`an ELF executable or shared library`"])
    link --> done
    beside["`**Beside rustc: rust-analyzer, the front end for editors**`"]
    build -. "`the workspace (cargo metadata, run as a process, lists the crates) and each file's text from the editor`" .-> beside
    beside -. "`the same front-end work, apart, sharing some of rustc's crates`" .- front
    classDef stage fill:#e8eef8,stroke:#33518a,color:#000
    classDef beside fill:#f4f4f4,stroke:#777,stroke-dasharray: 4 3,color:#000
    class build,driver,front,middle,back,object,link stage
    class beside beside
```

## The stages at a glance

| Stage | What lives there | What comes in | What goes out | Done by | Put on the pipeline by |
|---|---|---|---|---|---|
| [Cargo: the build plan](#cargo-the-build-plan) | The package's manifest (Cargo.toml), the lock file (Cargo.lock) with the exact version of every dependency, and the sources of every package, downloaded from crates.io or taken from git or a folder. | a command, cargo build, in a folder with a Cargo.toml | one rustc command per crate: its root file, its edition, its features as --cfg, and --extern NAME=PATH for every crate it uses | [cargo: the binary from Arch's rust package, and the same code published as the crate cargo on crates.io](https://github.com/rust-lang/cargo) | a person or a tool typing cargo build (or check, test, run) |
| [rustc's driver: one crate, one session](#rustcs-driver-one-crate-one-session) | The session - the command line's options, the target CPU and system, the sysroot with std - and one type context through which every later step asks for what it needs. | the rustc command Cargo wrote | the files asked for: .rlib and .rmeta, an executable, or with --emit: MIR, LLVM IR, assembly, objects | [rustc_driver_impl (the main function), rustc_interface (the session and its passes), rustc_session; the rustc binary is a thin main over the shared library librustc_driver-*.so (on Arch in /usr/lib)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_driver_impl) | cargo, one process per crate |
| [The front end: text to checked types](#the-front-end-text-to-checked-types) | The crate's source, turned step by step into trees the compiler can reason about. | the crate's root file (src/lib.rs or src/main.rs) and the files its mod items name | type-checked HIR and THIR for each function | [rustc_lexer, rustc_parse, rustc_expand, rustc_resolve, rustc_ast_lowering, rustc_hir_analysis, rustc_hir_typeck, rustc_mir_build](https://github.com/rust-lang/rust/tree/main/compiler) | the driver, through rustc_interface's passes |
| [The middle: MIR](#the-middle-mir) | Each function's MIR: its control-flow graph. | THIR | concrete MIR, split into codegen units, for the back end | [rustc_mir_build, rustc_borrowck, rustc_mir_transform, rustc_const_eval, rustc_monomorphize; the types in rustc_middle/src/mir](https://github.com/rust-lang/rust/tree/main/compiler/rustc_middle/src/mir) | the optimized_mir and collect_and_partition_mono_items queries |
| [The back end: code generation and LLVM](#the-back-end-code-generation-and-llvm) | For each codegen unit, an LLVM module: functions in SSA form, later the target CPU's machine instructions. | codegen units | one object file per codegen unit | [rustc_codegen_ssa (backend-neutral), rustc_codegen_llvm (through LLVM's C++ API; rustc_llvm holds the C++ glue), and LLVM itself: on Arch the system's /usr/lib/libLLVM.so.23.1, linked by rustc](https://github.com/rust-lang/rust/tree/main/compiler/rustc_codegen_llvm) | the driver's code generation step (rustc_codegen_ssa::base::codegen_crate), one thread per codegen unit |
| [Object files and Rust libraries](#object-files-and-rust-libraries) | Per codegen unit a relocatable ELF object: sections of code and data, a table of symbols (names mangled from the definition's path, with a hash), and relocations. | bytes, symbols and relocations | .o files; a .rlib per library crate | [LLVM's ELF writer (llvm/lib/MC/ELFObjectWriter.cpp); rustc_codegen_ssa's back::archive for the .rlib; rustc_symbol_mangling for the names](https://github.com/llvm/llvm-project/blob/main/llvm/lib/MC/ELFObjectWriter.cpp) | the back end, per codegen unit |
| [Linking](#linking) | The graph of symbols across every object and rlib of the program and the system's libraries: who defines each name, and who uses it. | the objects and rlibs of the crate and of every crate it uses, and the C library | an ELF executable or shared library | [rustc_codegen_ssa's back::link (the command), cc, ld or lld (on Arch /usr/bin/ld.lld 23.1.5)](https://github.com/rust-lang/rust/blob/main/compiler/rustc_codegen_ssa/src/back/link.rs) | rustc, last, for a binary crate; -C linker=PROGRAM puts another program there |
| [Beside rustc: rust-analyzer, the front end for editors](#beside-rustc-rust-analyzer-the-front-end-for-editors) | A database of queries over the whole workspace, held in memory: every file's lossless syntax tree, the crate graph, name resolution, types, and its own MIR, recomputed only where an edit reaches. | the workspace (cargo metadata, run as a process, lists the crates) and each file's text from the editor | answers: types, definitions, references, completions, diagnostics | [rust-analyzer (rust-lang/rust-analyzer; its crates published weekly on crates.io as ra_ap_*); ours from the rhizoid cutting grenudi/rust-analyzer at 2026-12-07-cut.1](https://github.com/rust-lang/rust-analyzer) | an editor, over LSP; or our own program, linking its crates |

## Cargo: the build plan

*What lives there.* The package's manifest (Cargo.toml), the lock file (Cargo.lock) with the exact version of every dependency, and the sources of every package, downloaded from crates.io or taken from git or a folder.

*What happens.* Cargo reads the manifests, settles one version of every dependency, works out each crate to compile and in which order, and runs the compiler, rustc, once per crate - handing each the compiled description of the crates it uses. It is what brings the pipeline together across crates.

*Done by* [cargo: the binary from Arch's rust package, and the same code published as the crate cargo on crates.io](https://github.com/rust-lang/cargo). *Explained in* [the Cargo contributor guide, index](https://doc.crates.io/contrib/architecture/index.html). *Its API:* [cargo on docs.rs](https://docs.rs/cargo). *Put on the pipeline by* a person or a tool typing cargo build (or check, test, run).

*On the JVM:* [Loading a namespace: require and RT.load](clojure-jvm-lowering-pipeline.md#loading-a-namespace-require-and-rtload), alike. Both decide what to compile and in what order, one unit at a time: a namespace for Clojure, a crate for Cargo. Cargo plans the whole build before anything runs and starts rustc once per crate; Clojure loads a namespace while the program runs, when a require first names it - loading is compiling, on demand.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_build(["`a command, cargo build, in a folder with a Cargo.toml`"])
    build_resolve["`**Resolving the dependencies**`"]
    build_units["`**The unit graph and freshness**<br/>unit`"]
    build_jobs["`**Running the compiler, crate by crate**`"]
    in_build --> build_resolve
    build_resolve -- "`the resolved package graph (cargo metadata prints it as JSON, rust-analyzer reads that)`" --> build_units
    build_units -- "`the units that must run, in dependency order`" --> build_jobs
    out_build(["`one rustc command per crate: its root file, its edition, its features as --cfg, and --extern NAME=PATH for every crate it uses`"])
    build_jobs --> out_build
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class build_resolve,build_units,build_jobs step
```

### Resolving the dependencies

*What lives there.* The graph of packages: each package, the version chosen for it, the features turned on, and which package needs which.

*What happens.* The resolver picks, for every requirement such as serde = 1, one version that satisfies every package that asks for it, and writes the choice into Cargo.lock so the next build makes the same one.

*Comes in:* the manifests and the registry's index of versions (crates.io). *Goes out:* the resolved package graph (cargo metadata prints it as JSON; rust-analyzer reads that).

*Done by* [cargo's resolver, src/resolver in rust-lang/cargo](https://github.com/rust-lang/cargo/tree/master/src/resolver). *Explained in* [the Cargo book, resolver](https://doc.rust-lang.org/cargo/reference/resolver.html). *Its API:* [cargo on docs.rs](https://docs.rs/cargo). *Put on the pipeline by* cargo, before any build.

### The unit graph and freshness

**unit** - one crate built once for one purpose: a library, a binary, a test, a build script, or the run of a build script.

*What lives there.* Units, and for each the units it needs first; for each unit a fingerprint of what went into its last build.

*What happens.* Cargo turns the package graph into units and decides which are fresh: a unit is rebuilt when its fingerprint moves - the compiler's version, the profile, the features, its dependencies' fingerprints, the modification times of its sources. The unit of rebuilding is a whole crate.

*Comes in:* the resolved package graph and the command's profile (dev, release). *Goes out:* the units that must run, in dependency order.

*Done by* [cargo: src/compiler (unit_dependencies.rs, unit_graph.rs, fingerprint/)](https://github.com/rust-lang/cargo/tree/master/src/compiler). *Explained in* [the Cargo book, build-cache](https://doc.rust-lang.org/cargo/reference/build-cache.html). *Its API:* [cargo on docs.rs](https://docs.rs/cargo). *Put on the pipeline by* cargo build, after resolving.

*On the JVM:* [Finding it, and deciding source or classes](clojure-jvm-lowering-pipeline.md#finding-it-and-deciding-source-or-classes), alike. Both ask whether a unit's compiled form is fresh, to skip compiling it again. Cargo's fingerprint covers a unit's inputs and its dependencies' fingerprints; Clojure compares one timestamp - the __init class against the .clj - and knows nothing of what the namespace depends on.

### Running the compiler, crate by crate

*What lives there.* A queue of jobs, as many running at once as there are cores.

*What happens.* Each unit becomes one process: rustc for a crate, the compiled build script for its run. A crate may start as soon as the metadata (.rmeta) of the crates it uses exists, before their code is finished (pipelining).

*Comes in:* the units that must run. *Goes out:* for each crate a .rlib (its compiled code and its metadata) or an executable, under target/.

*Done by* [cargo: src/compiler/job_queue](https://github.com/rust-lang/cargo/tree/master/src/compiler/job_queue). *Explained in* [the Cargo contributor guide, compilation](https://doc.crates.io/contrib/architecture/compilation.html). *Its API:* [cargo on docs.rs](https://docs.rs/cargo). *Put on the pipeline by* cargo build.

## rustc's driver: one crate, one session

**rustc** - the Rust compiler.

*What lives there.* The session - the command line's options, the target CPU and system, the sysroot with std - and one type context through which every later step asks for what it needs.

*What happens.* rustc starts, reads its arguments, loads the metadata of every crate named by --extern, and asks for the crate's outputs. Everything below happens as the answer to an ask (a query), each answer remembered. This is what brings the stages of one crate together.

*Done by* [rustc_driver_impl (the main function), rustc_interface (the session and its passes), rustc_session; the rustc binary is a thin main over the shared library librustc_driver-*.so (on Arch in /usr/lib)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_driver_impl). *Explained in* [the rustc-dev-guide, rustc-driver: intro](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html). *Its API:* [rustc_driver_impl in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_driver_impl/index.html). *Put on the pipeline by* cargo, one process per crate.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_driver(["`the rustc command Cargo wrote`"])
    driver_queries["`**Queries and the incremental cache**<br/>TyCtxt, DepGraph`"]
    driver_metadata["`**Crates joined: metadata**<br/>rmeta`"]
    in_driver -. "`asks`" .-> driver_queries
    in_driver -. "`asks`" .-> driver_metadata
    out_driver(["`the files asked for: .rlib and .rmeta, an executable, or with --emit: MIR, LLVM IR, assembly, objects`"])
    in_driver --> out_driver
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class driver_queries,driver_metadata under
```

### Queries and the incremental cache

**TyCtxt, DepGraph** - TyCtxt: the type context, rustc's central store, the handle every query goes through; DepGraph: the dependency graph, which query read which, kept for incremental builds.

*What lives there.* Every fact the compiler works out about the crate, each a query with a key and a remembered result (type_of of a definition, optimized_mir of a function ...). Under incremental compilation (cargo's dev profile), a dependency graph of which query read which, with a 128-bit fingerprint of each result, saved in target/debug/incremental/.

*What happens.* A query is computed once and remembered. On the next build each saved result is marked green (unchanged, reused) or red (computed again) by walking what it read the last time.

*Comes in:* asks from the driver and from other queries. *Goes out:* answers to the asks; the saved dependency graph for the next build.

*Done by* [rustc_middle (TyCtxt; the dep_graph module: DepNode, DepGraph), rustc_query_impl, rustc_incremental](https://github.com/rust-lang/rust/tree/main/compiler/rustc_middle/src/dep_graph). *Explained in* [the rustc-dev-guide, queries: incremental-compilation](https://rustc-dev-guide.rust-lang.org/queries/incremental-compilation.html). *Its API:* [rustc_middle::dep_graph in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_middle/dep_graph/index.html). *Put on the pipeline by* the driver's first ask; every step below is reached through it.

*On the JVM:* [One form at a time: read, compile, run](clojure-jvm-lowering-pipeline.md#one-form-at-a-time-read-compile-run), differs in kind. Both are what drives the compiler through one unit. rustc's driver asks queries over the whole crate before any of it runs; Clojure reads, compiles and runs one top-level form before reading the next, so a macro defined earlier in a file shapes how later forms compile.

### Crates joined: metadata

**rmeta** - Rust metadata: a crate's compiled description - its items, their types, the MIR of its generic and inline functions - written beside its code.

*What lives there.* For each crate used, its .rmeta, read as needed: what the crate offers, each definition named by its DefPathHash.

*What happens.* Names that point into other crates resolve into their metadata; the MIR of their generic functions is read so those can be compiled into this crate.

*Comes in:* the --extern paths, and std from the sysroot. *Goes out:* the other crates' definitions, usable as if local.

*Done by* [rustc_metadata](https://github.com/rust-lang/rust/tree/main/compiler/rustc_metadata). *Explained in* [the rustc-dev-guide, backend: libs-and-metadata](https://rustc-dev-guide.rust-lang.org/backend/libs-and-metadata.html). *Its API:* [rustc_metadata in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_metadata/index.html). *Put on the pipeline by* name resolution and type checking, asking for another crate's items.

## The front end: text to checked types

*What lives there.* The crate's source, turned step by step into trees the compiler can reason about.

*What happens.* The text is cut into tokens, parsed into a syntax tree, its macros run and its names linked to what they mean; then it is lowered to a smaller tree in which every expression gets a type and every use of a trait is proven.

*Done by* [rustc_lexer, rustc_parse, rustc_expand, rustc_resolve, rustc_ast_lowering, rustc_hir_analysis, rustc_hir_typeck, rustc_mir_build](https://github.com/rust-lang/rust/tree/main/compiler). *Explained in* [the rustc-dev-guide, overview](https://rustc-dev-guide.rust-lang.org/overview.html). *Its API:* [rustc_interface in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_interface/index.html). *Put on the pipeline by* the driver, through rustc_interface's passes.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_front(["`the crate's root file (src/lib.rs or src/main.rs) and the files its mod items name`"])
    front_lex["`**Lexing**`"]
    front_parse["`**Parsing**<br/>AST`"]
    front_expand["`**Macro expansion and name resolution**<br/>DefId, DefPath`"]
    front_hir["`**Lowering to HIR**<br/>HIR`"]
    front_typeck["`**Type checking and trait solving**`"]
    front_thir["`**THIR**<br/>THIR`"]
    in_front --> front_lex
    front_lex -- "`a stream of token trees (what a procedural macro receives as a TokenStream)`" --> front_parse
    front_parse -- "`the AST of the crate`" --> front_expand
    front_expand -- "`the expanded AST, every name linked to its definition`" --> front_hir
    front_hir -- "`the crate's HIR`" --> front_typeck
    front_typeck -- "`typed HIR`" --> front_thir
    out_front(["`type-checked HIR and THIR for each function`"])
    front_thir --> out_front
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class front_lex,front_parse,front_expand,front_hir,front_typeck,front_thir step
```

### Lexing

*What lives there.* Tokens - identifiers, literals, punctuation - with comments and whitespace as tokens of their own at first; then token trees, grouped by their brackets.

*What happens.* The characters of each file are cut into tokens and the brackets paired.

*Comes in:* the file's text. *Goes out:* a stream of token trees (what a procedural macro receives as a TokenStream).

*Done by* [rustc_lexer (raw tokens; the same crate is published on crates.io as ra-ap-rustc_lexer and used by rust-analyzer), rustc_parse's lexer (token trees)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_lexer). *Explained in* [the rustc-dev-guide, the-parser](https://rustc-dev-guide.rust-lang.org/the-parser.html). *Its API:* [rustc_lexer in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_lexer/index.html). *Put on the pipeline by* the parser, file by file.

*The form it makes:* Tokens and token trees - Ident fn / Ident sum_of_squares / Group Parenthesis [Ident xs, Punct :, Punct &, Group Bracket [Ident u32]] / Punct - Joint, Punct > Alone ... (`tad q row --id rust-tokens`)

*On the JVM:* [Reading: text to data](clojure-jvm-lowering-pipeline.md#reading-text-to-data), alike. Both turn characters into the first units of the program. rustc makes tokens - not yet a tree, and private to the compiler; Clojure's reader goes straight to a tree, and that tree is ordinary data the program itself holds.

### Parsing

**AST** - abstract syntax tree: the program's structure, with layout and comments dropped.

*What lives there.* The AST: items, statements, expressions, patterns, types, and macro calls not yet expanded.

*What happens.* Token trees are read by Rust's grammar into the tree; mod items pull in more files.

*Comes in:* token trees. *Goes out:* the AST of the crate.

*Done by* [rustc_parse (the parser), rustc_ast (the tree's types)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_parse). *Explained in* [the rustc-dev-guide, the-parser](https://rustc-dev-guide.rust-lang.org/the-parser.html). *Its API:* [rustc_ast in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_ast/index.html). *Put on the pipeline by* the driver, from the crate's root file.

*The form it makes:* AST - Fn { ident: sum_of_squares, sig: FnSig { decl: FnDecl { inputs: [Param { ty: Ref(Slice(u32)) }] } }, body: MethodCall(MethodCall(MethodCall(xs.iter).map).sum) } - 755 lines for 11 of text (`tad q row --id rust-ast`)

*On the JVM:* [Reading: text to data](clojure-jvm-lowering-pipeline.md#reading-text-to-data), alike. Both make the program's tree from text, dropping comments and layout. Rust's AST has a type per construct (an item, an expression, a pattern) and exists only inside rustc; Clojure's forms are lists, vectors and symbols, the same values any program uses - code as data, which is why its macros need no syntax library.

### Macro expansion and name resolution

**DefId, DefPath** - a definition's number inside one compilation, and the path that names it across compilations (crate, modules, name), hashed into a DefPathHash.

*What lives there.* The expanded AST, and the resolver's tables: each module's names (its definitions, its imports), and for every path in the code the definition it means (a Res). Every definition gets its DefId and its DefPath here.

*What happens.* Macros run - macro_rules by the expander, derives and attribute macros as procedural macros loaded from their own compiled libraries - and use items and paths are resolved, in a loop until nothing is left to expand. This is where each name is linked to its definition: the edges of a graph of definitions.

*Comes in:* the AST. *Goes out:* the expanded AST, every name linked to its definition.

*Done by* [rustc_expand, rustc_builtin_macros, rustc_proc_macro (the bridge to procedural macros), rustc_resolve](https://github.com/rust-lang/rust/tree/main/compiler/rustc_resolve). *Explained in* [the rustc-dev-guide, macro-expansion](https://rustc-dev-guide.rust-lang.org/macro-expansion.html). *Its API:* [rustc_resolve in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_resolve/index.html). *Put on the pipeline by* the driver, after parsing.

*The form it makes:* Expanded AST, names resolved - vec![1, 2, 3, 4] became ::alloc::boxed::box_assume_init_into_vec_unsafe(::alloc::intrinsics::write_box_via_move(Box::new_uninit(), [1, 2, 3, 4])); the comment printed beside it landed on the wrong line (`tad q row --id rust-expanded`)

*On the JVM:* [Macro expansion](clojure-jvm-lowering-pipeline.md#macro-expansion), alike. Both rewrite the program before its meaning is fixed, by running code the program brings: macros. Rust's procedural macros are separate compiled crates loaded into rustc, working on tokens, with hygiene; Clojure's macros are functions in the same running program, working on its data, with no hygiene beyond qualified symbols and gensyms - and expansion is interleaved with analysis, form by form.

### Lowering to HIR

**HIR** - high-level intermediate representation: the AST with its sugar removed (a for loop becomes a loop over an iterator, ? becomes a match), each definition the owner of its own nodes.

*What lives there.* HIR, one owner per definition; under incremental compilation, a hash of each owner's nodes, bodies included (with names and positions in it).

*What happens.* The AST is lowered to the smaller tree; from here on rustc asks for each item by its DefId.

*Comes in:* the expanded, resolved AST. *Goes out:* the crate's HIR.

*Done by* [rustc_ast_lowering (AST to HIR), rustc_hir (its types)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_ast_lowering). *Explained in* [the rustc-dev-guide, hir](https://rustc-dev-guide.rust-lang.org/hir.html). *Its API:* [rustc_hir in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_hir/index.html). *Put on the pipeline by* the hir_crate query.

*The form it makes:* HIR - #[attr = Inline(Never)] fn sum_of_squares(xs: &'_ [u32]) -> u32 { ... } - 1260 lines as a tree (`tad q row --id rust-hir`)

*On the JVM:* [Analysis: special forms to Expr objects](clojure-jvm-lowering-pipeline.md#analysis-special-forms-to-expr-objects), alike. Both take the expanded program to a form with sugar removed and every name bound to what it means. HIR is one form among several in rustc (then THIR, then MIR); Clojure's Expr graph is its only one - it evaluates or emits itself directly.

### Type checking and trait solving

*What lives there.* For each function the type of every expression, which method each call means and every coercion (its TypeckResults); proofs that each use of a trait holds.

*What happens.* Types are inferred and checked, trait obligations solved, lints and privacy checked.

*Comes in:* HIR. *Goes out:* typed HIR.

*Done by* [rustc_hir_analysis (signatures, coherence), rustc_hir_typeck (function bodies), rustc_infer, rustc_trait_selection, rustc_next_trait_solver and rustc_type_ir (both also published on crates.io as ra-ap-rustc_next_trait_solver and ra-ap-rustc_type_ir, which rust-analyzer uses)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_hir_typeck). *Explained in* [the rustc-dev-guide, hir-typeck: summary](https://rustc-dev-guide.rust-lang.org/hir-typeck/summary.html). *Its API:* [rustc_hir_typeck in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_hir_typeck/index.html). *Put on the pipeline by* the typeck query, per body.

*On the JVM:* [Analysis: special forms to Expr objects](clojure-jvm-lowering-pipeline.md#analysis-special-forms-to-expr-objects), differs in kind. Both look up what a call refers to. rustc proves every expression's type and every trait bound and refuses a program that fails; Clojure checks no types: where a Java type is unknown it emits a reflective call made at run time, warned of only if *warn-on-reflection* is set.

### THIR

**THIR** - typed high-level intermediate representation: a function's body with every type, method and coercion written in, nothing left to infer.

*What lives there.* One THIR per function body.

*What happens.* Built from typed HIR; every match is checked to cover all its cases.

*Comes in:* typed HIR. *Goes out:* THIR.

*Done by* [rustc_mir_build (builds it; its types in rustc_middle/src/thir.rs), rustc_pattern_analysis (exhaustiveness; also on crates.io as ra-ap-rustc_pattern_analysis)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_mir_build). *Explained in* [the rustc-dev-guide, thir](https://rustc-dev-guide.rust-lang.org/thir.html). *Its API:* [rustc_middle::thir in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_middle/thir/index.html). *Put on the pipeline by* the thir_body query, per function.

*The form it makes:* THIR - Call { ty: FnDef(core::iter::traits::iterator::Iterator::sum, [Map<slice::Iter<u32>, Closure(sum_of_squares::{closure#0})>, u32]) } - 908 lines (`tad q row --id rust-thir`)

## The middle: MIR

**MIR** - mid-level intermediate representation: each function as a graph of basic blocks - straight runs of statements, each ending in a jump, a branch, a call or a return.

*What lives there.* Each function's MIR: its control-flow graph.

*What happens.* MIR is built from THIR, the borrow checker proves every reference safe, optimisations run, and the generic functions in use are made concrete (monomorphised) and grouped into codegen units.

*Done by* [rustc_mir_build, rustc_borrowck, rustc_mir_transform, rustc_const_eval, rustc_monomorphize; the types in rustc_middle/src/mir](https://github.com/rust-lang/rust/tree/main/compiler/rustc_middle/src/mir). *Explained in* [the rustc-dev-guide, mir: index](https://rustc-dev-guide.rust-lang.org/mir/index.html). *Its API:* [rustc_middle::mir in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_middle/mir/index.html). *Put on the pipeline by* the optimized_mir and collect_and_partition_mono_items queries.

*On the JVM:* [Emitting bytecode: one class per fn](clojure-jvm-lowering-pipeline.md#emitting-bytecode-one-class-per-fn), differs in kind. Both stand between the checked program and the code generator. Rust has a middle of its own - MIR, a control-flow graph where borrows are checked and the program optimised; Clojure has none: the Expr graph emits bytecode at once, and every optimisation is left to the JVM's JIT.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_middle(["`THIR`"])
    middle_build["`**MIR built**`"]
    middle_borrowck["`**Borrow checking**`"]
    middle_opt["`**MIR optimised**<br/>CTFE`"]
    middle_mono["`**Monomorphisation and codegen units**<br/>CGU`"]
    in_middle --> middle_build
    middle_build -- "`built MIR`" --> middle_borrowck
    middle_borrowck -- "`MIR proven safe, or errors`" --> middle_opt
    middle_opt -- "`optimized_mir, per function`" --> middle_mono
    out_middle(["`concrete MIR, split into codegen units, for the back end`"])
    middle_mono --> out_middle
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class middle_build,middle_borrowck,middle_opt,middle_mono step
```

### MIR built

*What lives there.* MIR as built: basic blocks, locals, every drop made explicit.

*What happens.* THIR is lowered to blocks and the jumps between them.

*Comes in:* THIR. *Goes out:* built MIR.

*Done by* [rustc_mir_build](https://github.com/rust-lang/rust/tree/main/compiler/rustc_mir_build). *Explained in* [the rustc-dev-guide, mir: construction](https://rustc-dev-guide.rust-lang.org/mir/construction.html). *Its API:* [rustc_mir_build in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_mir_build/index.html). *Put on the pipeline by* the mir_built query.

*The form it makes:* MIR, as built - bb0: _3 = core::slice::<impl [u32]>::iter(copy _1) -> [return: bb1, unwind continue]; bb1: _2 = <Iter<u32> as Iterator>::map(move _3, const ZeroSized) ...; closure: _0 = <&u32 as Mul>::mul(copy _2, copy _2) (`tad q row --id rust-mir-built`)

### Borrow checking

*What lives there.* Lifetimes inferred over the control-flow graph; which loan is live at which point.

*What happens.* Every borrow is proven not to outlive what it borrows, and not to clash with a change to it; an error stops the build here.

*Comes in:* built MIR. *Goes out:* MIR proven safe, or errors.

*Done by* [rustc_borrowck, with rustc_mir_dataflow](https://github.com/rust-lang/rust/tree/main/compiler/rustc_borrowck). *Explained in* [the rustc-dev-guide, borrow_check](https://rustc-dev-guide.rust-lang.org/borrow_check.html). *Its API:* [rustc_borrowck in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_borrowck/index.html). *Put on the pipeline by* the mir_borrowck query, per function.

*On the JVM:* [Verification](clojure-jvm-lowering-pipeline.md#verification), differs in kind. Both are a check on the program's lowered form that refuses what would be unsafe for memory. The verifier checks types on the operand stack and in the locals - that bytecode cannot forge a pointer - at load time, in the VM, for code from anyone; the borrow checker proves aliasing and lifetimes at compile time, which is what lets Rust have no collector. Bytecode can still leak, race and be freed only by the GC.

*On the JVM:* [The runtime under every stage: heap and collector](clojure-jvm-lowering-pipeline.md#the-runtime-under-every-stage-heap-and-collector), differs in kind. Both answer when memory may be freed. Rust answers at compile time: ownership and borrows, checked in MIR, free each value when its owner goes out of scope, and no runtime is needed. The JVM answers at run time: a collector finds what nothing reaches, at the cost of a runtime under every stage, barriers compiled into the code, and pauses.

### MIR optimised

**CTFE** - compile-time function evaluation: constants computed by an interpreter of MIR inside rustc, the same engine Miri runs.

*What lives there.* MIR after its passes: drops elaborated, constants propagated, small functions inlined, dead blocks removed.

*What happens.* rustc_mir_transform's passes run in order; constant expressions are evaluated at compile time.

*Comes in:* borrow-checked MIR. *Goes out:* optimized_mir, per function.

*Done by* [rustc_mir_transform, rustc_const_eval](https://github.com/rust-lang/rust/tree/main/compiler/rustc_mir_transform). *Explained in* [the rustc-dev-guide, mir: optimizations](https://rustc-dev-guide.rust-lang.org/mir/optimizations.html). *Its API:* [rustc_mir_transform in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_mir_transform/index.html). *Put on the pipeline by* the optimized_mir query.

*The form it makes:* MIR, optimised and made monomorphic - iter, map and sum inlined into one call of Iterator::fold with the closure; 105 lines grew to 293, mostly inlining scopes (`tad q row --id rust-mir-optimised`)

*On the JVM:* [Running bytecode](clojure-jvm-lowering-pipeline.md#running-bytecode), differs in kind. Both interpret the program's IR: HotSpot's interpreter runs bytecode, rustc's CTFE runs MIR to compute constants (Miri runs whole programs on the same engine). rustc interprets only at compile time, for constants; the JVM begins every run of every method in its interpreter, and compiles only what turns hot.

### Monomorphisation and codegen units

**CGU** - codegen unit: a group of functions compiled together by the back end - the unit of parallel work and of reuse in code generation.

*What lives there.* Mono items - every function and static the program needs, generic parameters filled in - and which one uses which; their grouping into CGUs.

*What happens.* The collector walks from the roots (main, exported items) through every call and use, making each generic instance concrete; the partitioner groups the items into CGUs, and under incremental compilation a CGU whose items did not change keeps its compiled object.

*Comes in:* optimized MIR. *Goes out:* codegen units of mono items.

*Done by* [rustc_monomorphize (the collector and the partitioner); symbol names by rustc_symbol_mangling](https://github.com/rust-lang/rust/tree/main/compiler/rustc_monomorphize). *Explained in* [the rustc-dev-guide, backend: monomorph](https://rustc-dev-guide.rust-lang.org/backend/monomorph.html). *Its API:* [rustc_monomorphize in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_monomorphize/index.html). *Put on the pipeline by* the collect_and_partition_mono_items query, asked by code generation.

## The back end: code generation and LLVM

**LLVM** - the LLVM compiler infrastructure (once Low Level Virtual Machine, now just its name): a C++ library of optimisers and code generators for many CPUs.

*What lives there.* For each codegen unit, an LLVM module: functions in SSA form, later the target CPU's machine instructions.

*What happens.* Each codegen unit's MIR is translated into LLVM IR; LLVM optimises it and turns it into machine code for the target. The backend is chosen at this step: rustc_codegen_ssa defines what any backend must do, and LLVM is the default one (rustc_codegen_cranelift and rustc_codegen_gcc are the others).

*Done by* [rustc_codegen_ssa (backend-neutral), rustc_codegen_llvm (through LLVM's C++ API; rustc_llvm holds the C++ glue), and LLVM itself: on Arch the system's /usr/lib/libLLVM.so.23.1, linked by rustc](https://github.com/rust-lang/rust/tree/main/compiler/rustc_codegen_llvm). *Explained in* [the rustc-dev-guide, backend: codegen](https://rustc-dev-guide.rust-lang.org/backend/codegen.html). *Its API:* [rustc_codegen_ssa in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_codegen_ssa/index.html). *Put on the pipeline by* the driver's code generation step (rustc_codegen_ssa::base::codegen_crate), one thread per codegen unit.

*On the JVM:* [A JIT written in Java: JVMCI and Graal, until JDK 26](clojure-jvm-lowering-pipeline.md#a-jit-written-in-java-jvmci-and-graal-until-jdk-26), alike. Both were a back end that can be swapped: Graal for C2 through JVMCI, as Cranelift or GCC for LLVM through rustc's codegen backend. rustc's codegen backend stays a published choice (Cranelift as a component, GCC experimental); JVMCI was removed from OpenJDK for JDK 27, so the JVM's back end is no longer swappable there.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_back(["`codegen units`"])
    back_ir["`**LLVM IR**<br/>IR, SSA`"]
    back_passes["`**LLVM's optimisation passes**`"]
    back_isel["`**Instruction selection**<br/>SelectionDAG, GlobalISel`"]
    back_regalloc["`**Register allocation and scheduling**<br/>MachineInstr`"]
    back_mc["`**Machine code**<br/>MC`"]
    in_back --> back_ir
    back_ir -- "`LLVM IR`" --> back_passes
    back_passes -- "`optimised LLVM IR`" --> back_isel
    back_isel -- "`machine instructions with virtual registers`" --> back_regalloc
    back_regalloc -- "`final machine instructions`" --> back_mc
    out_back(["`one object file per codegen unit`"])
    back_mc --> out_back
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class back_ir,back_passes,back_isel,back_regalloc,back_mc step
```

### LLVM IR

**IR, SSA** - intermediate representation, in static single assignment form: every value is defined once, and each use points at its one definition.

*What lives there.* An LLVM module per codegen unit: functions, basic blocks, instructions; each instruction's value linked to all its uses.

*What happens.* rustc writes the IR through LLVM's IR builder.

*Comes in:* the MIR of a codegen unit's mono items. *Goes out:* LLVM IR.

*Done by* [rustc_codegen_llvm; the IR's types in llvm/include/llvm/IR and llvm/lib/IR](https://github.com/llvm/llvm-project/tree/main/llvm/lib/IR). *Explained in* [LLVM's documentation, docs/LangRef](https://llvm.org/docs/LangRef.html). *Its API:* [llvm::Module in LLVM's API docs](https://llvm.org/doxygen/classllvm_1_1Module.html). *Put on the pipeline by* rustc_codegen_ssa, per codegen unit.

*The form it makes:* LLVM IR, as rustc hands it over - define internal fastcc noundef i32 @_RNvCs3ffa20hPz6a_3sum14sum_of_squares(ptr noalias nofree noundef nonnull readonly align 4 %xs.0, i64 noundef range(i64 0, 2305843009213693952) %xs.1) (`tad q row --id llvm-ir-unoptimised`)

*On the JVM:* [Bytecode for each fn](clojure-jvm-lowering-pipeline.md#bytecode-for-each-fn), alike. Both are where the language hands its program to someone else's back end, in a form many languages share: JVM bytecode as LLVM IR is for Rust, Clang, Swift. Bytecode is specified and stable (the JVM specification), and checked by the VM before it runs; LLVM IR changes with each LLVM release and is trusted. Bytecode is a stack machine with names; LLVM IR is SSA with registers.

### LLVM's optimisation passes

*What lives there.* The IR, rewritten pass by pass: inlining, loop vectorising, dead-code removal.

*What happens.* LLVM's pass pipeline for the level asked (-C opt-level) runs over each module.

*Comes in:* LLVM IR. *Goes out:* optimised LLVM IR.

*Done by* [LLVM: llvm/lib/Passes (the pipeline), llvm/lib/Transforms (the passes)](https://github.com/llvm/llvm-project/tree/main/llvm/lib/Passes). *Explained in* [LLVM's documentation, docs/NewPassManager](https://llvm.org/docs/NewPassManager.html). *Its API:* [llvm::PassBuilder in LLVM's API docs](https://llvm.org/doxygen/classllvm_1_1PassBuilder.html). *Put on the pipeline by* rustc_codegen_llvm's back::write, per module.

*The form it makes:* LLVM optimisation passes - default<O3>: 1626 pass runs, 176 changed the IR; LoopVectorize turned the loop into two <4 x i32> multiplies per step and a reduction (`tad q row --id llvm-passes`)

*On the JVM:* [C1: the quick compiler](clojure-jvm-lowering-pipeline.md#c1-the-quick-compiler), alike. Both compile from an SSA graph of basic blocks to machine code, choosing speed of compiling over speed of the result - as a Rust debug build (opt-level 0) does. C1 compiles one hot method while the program runs, in milliseconds; LLVM at opt-level 0 compiles every function of a crate before it runs.

*On the JVM:* [C2: the optimizing compiler](clojure-jvm-lowering-pipeline.md#c2-the-optimizing-compiler), alike. Both optimise an SSA graph hard - inlining, value numbering, loop work, escape analysis or its equal - and pick instructions by rules written per CPU (C2's .ad files, LLVM's TableGen). C2 speculates: it inlines along the one target this run has seen and leaves out branches never taken, guarded by checks that deoptimize if wrong. LLVM must be right for every possible run, so it cannot guess - it inlines what it can prove.

### Instruction selection

**SelectionDAG, GlobalISel** - two ways LLVM picks the CPU's instructions: a graph of target operations per block, or generic machine instructions legalised step by step.

*What lives there.* Each function as target operations, then the CPU's own instructions with unlimited virtual registers.

*What happens.* IR operations are matched to the target CPU's instructions, by patterns written in TableGen (.td) files.

*Comes in:* optimised LLVM IR. *Goes out:* machine instructions with virtual registers.

*Done by* [LLVM: llvm/lib/CodeGen/SelectionDAG, llvm/lib/CodeGen/GlobalISel, llvm/lib/Target/X86](https://github.com/llvm/llvm-project/tree/main/llvm/lib/CodeGen/SelectionDAG). *Explained in* [LLVM's documentation, docs/CodeGenerator](https://llvm.org/docs/CodeGenerator.html). *Its API:* [llvm::SelectionDAG in LLVM's API docs](https://llvm.org/doxygen/classllvm_1_1SelectionDAG.html). *Put on the pipeline by* LLVM's code generator, per function.

*The form it makes:* SelectionDAG to machine instructions - %29:vr128 = PMULUDQrr %27, %27; %30:vr128 = PSHUFDri killed %29, -24 - SSE2 has no 32-bit vector multiply, so mul <4 x i32> became two pmuludq and shuffles (`tad q row --id llvm-selectiondag`)

*On the JVM:* [C2: the optimizing compiler](clojure-jvm-lowering-pipeline.md#c2-the-optimizing-compiler), alike. Both turn a graph of generic operations into the CPU's instructions by patterns written per architecture. C2's patterns are its .ad architecture descriptions, made into C++ by adlc when HotSpot is built; LLVM's are TableGen files made into SelectionDAG and GlobalISel tables.

### Register allocation and scheduling

**MachineInstr** - LLVM's form of one target instruction inside its code generator.

*What lives there.* Machine instructions with real registers, and each function's stack frame.

*What happens.* Virtual registers get the CPU's registers or are spilled to the stack; instructions are scheduled; each function's prologue and epilogue are added.

*Comes in:* machine instructions with virtual registers. *Goes out:* final machine instructions.

*Done by* [LLVM: llvm/lib/CodeGen (RegAllocGreedy.cpp, MachineScheduler.cpp, PrologEpilogInserter.cpp)](https://github.com/llvm/llvm-project/tree/main/llvm/lib/CodeGen). *Explained in* [LLVM's documentation, docs/MIRLangRef](https://llvm.org/docs/MIRLangRef.html). *Its API:* [llvm::MachineInstr in LLVM's API docs](https://llvm.org/doxygen/classllvm_1_1MachineInstr.html). *Put on the pipeline by* LLVM's code generator, per function.

*The form it makes:* MachineInstr after register allocation - renamable $ecx = MOV32r0 implicit-def dead $eflags; CMP64ri32 renamable $rsi, 8; JCC_1 %bb.4, 3 - 203 machine passes in llc's pipeline (`tad q row --id llvm-machineinstr`)

### Machine code

**MC** - LLVM's machine-code layer: instructions as bytes, with the symbols and relocations an object file needs.

*What lives there.* Encoded instructions in sections, symbols, and relocations: the places where the address of another symbol has still to be filled in.

*What happens.* Each instruction is encoded into bytes; every reference to another symbol is left as a relocation.

*Comes in:* final machine instructions. *Goes out:* bytes, symbols and relocations for an object file.

*Done by* [LLVM: llvm/lib/MC, llvm/lib/Target/X86/MCTargetDesc, the AsmPrinter in llvm/lib/CodeGen/AsmPrinter](https://github.com/llvm/llvm-project/tree/main/llvm/lib/MC). *Explained in* [LLVM's documentation, docs/CodeGenerator](https://llvm.org/docs/CodeGenerator.html). *Its API:* [llvm::MCStreamer in LLVM's API docs](https://llvm.org/doxygen/classllvm_1_1MCStreamer.html). *Put on the pipeline by* LLVM's AsmPrinter, per function.

*The form it makes:* MC: instructions as bytes - movl (%rdi,%rcx,4), %edx  # encoding: [0x8b,0x14,0x8f]  <MCInst MOV32rm <Reg:EDX> <Reg:RDI> <Imm:4> <Reg:RCX>>; imull %edx, %edx = 0f af d2 (`tad q row --id llvm-mc`)

*On the JVM:* [The code cache](clojure-jvm-lowering-pipeline.md#the-code-cache), alike. Both end in machine code for the CPU, with the relocations it needs. LLVM's MC writes bytes into an object file, kept; HotSpot installs them in the code cache in memory, replaces them when a better tier is ready, and throws them away at exit - unless Leyden's AOT cache keeps them.

## Object files and Rust libraries

**ELF, rlib** - ELF: Executable and Linkable Format, Linux's format for objects and programs; rlib: a Rust library - an ar archive of a crate's objects with its .rmeta.

*What lives there.* Per codegen unit a relocatable ELF object: sections of code and data, a table of symbols (names mangled from the definition's path, with a hash), and relocations.

*What happens.* LLVM writes each object; for a library crate rustc bundles the objects and the metadata into one .rlib.

*Done by* [LLVM's ELF writer (llvm/lib/MC/ELFObjectWriter.cpp); rustc_codegen_ssa's back::archive for the .rlib; rustc_symbol_mangling for the names](https://github.com/llvm/llvm-project/blob/main/llvm/lib/MC/ELFObjectWriter.cpp). *Explained in* [the System V ABI's ELF chapters (gABI)](https://refspecs.linuxfoundation.org/elf/gabi4+/contents.html). *Its API:* [object on docs.rs](https://docs.rs/object). *Put on the pipeline by* the back end, per codegen unit.

*On the JVM:* [Handing the class to the JVM, or to a file](clojure-jvm-lowering-pipeline.md#handing-the-class-to-the-jvm-or-to-a-file), alike. Both are bytes with holes: symbolic references to be filled in later - a constant pool, relocations. An object file is written to disk once per crate for the linker; a Clojure class is one per fn, usually never written anywhere - defined in memory, straight into the running VM.


## Linking

*What lives there.* The graph of symbols across every object and rlib of the program and the system's libraries: who defines each name, and who uses it.

*What happens.* rustc writes a command for the system's C compiler driver (cc), which runs the linker (GNU ld, or lld or mold when asked). Each undefined symbol is found in another object, sections nothing reaches are dropped (--gc-sections), addresses are fixed and relocations filled in.

*Done by* [rustc_codegen_ssa's back::link (the command), cc, ld or lld (on Arch /usr/bin/ld.lld 23.1.5)](https://github.com/rust-lang/rust/blob/main/compiler/rustc_codegen_ssa/src/back/link.rs). *Explained in* [LLD's documentation](https://lld.llvm.org/). *Its API:* [rustc_codegen_ssa::back::link in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_codegen_ssa/back/link/index.html). *Put on the pipeline by* rustc, last, for a binary crate; -C linker=PROGRAM puts another program there.

*On the JVM:* [Linking, resolution and initialisation](clojure-jvm-lowering-pipeline.md#linking-resolution-and-initialisation), alike. Both resolve symbolic references to real definitions - a call to a method, a name to its address. The linker resolves every symbol of the program once, before it runs, into one file; the JVM resolves each reference lazily, the first time it is used, and a class can arrive later and be linked then - so the program's graph of calls is never closed.

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_link(["`the objects and rlibs of the crate and of every crate it uses, and the C library`"])
    link_exe["`**The executable**`"]
    in_link --> link_exe
    out_link(["`an ELF executable or shared library`"])
    link_exe --> out_link
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class link_exe step
```

### The executable

*What lives there.* ELF headers, program headers (what to map where in memory), and the dynamic section naming the shared libraries to load.

*What happens.* Written by the linker. When it runs, the kernel maps it and the dynamic loader (ld-linux) loads the C library and any other shared library it names.

*Comes in:* the linked sections. *Goes out:* the running program.

*Done by* [the linker; at run time the kernel and /usr/lib/ld-linux-x86-64.so.2](https://gitlab.com/x86-psABIs/x86-64-ABI). *Explained in* [the System V ABI's ELF chapters (gABI)](https://refspecs.linuxfoundation.org/elf/gabi4+/contents.html). *Put on the pipeline by* the linker; then a person or a service starting the program.

*The form it makes:* ELF executable - DYN (position-independent), entry 0x14650, 12 program headers: INTERP /lib64/ld-linux-x86-64.so.2, LOAD R / R E / RW / RW, NEEDED libgcc_s.so.1, libc.so.6; 438,600 bytes, 1,079 symbols (`tad q row --id elf-executable`)

*On the JVM:* [The code cache](clojure-jvm-lowering-pipeline.md#the-code-cache), differs in kind. Both are where the program's machine code lives while it runs. A Rust executable is the machine code, fixed before the run; the code cache is filled during the run, method by method, and differs from one run to the next.

## Beside rustc: rust-analyzer, the front end for editors

**LSP** - Language Server Protocol: how an editor and a language's tool talk - text, positions and answers as JSON messages between two processes.

*What lives there.* A database of queries over the whole workspace, held in memory: every file's lossless syntax tree, the crate graph, name resolution, types, and its own MIR, recomputed only where an edit reaches.

*What happens.* The same front-end work as rustc's, written separately to answer an editor at every keystroke; it makes no code. It shares some of rustc's own crates, published on crates.io as ra-ap-rustc_lexer, ra-ap-rustc_type_ir, ra-ap-rustc_next_trait_solver, ra-ap-rustc_pattern_analysis and others.

*Done by* [rust-analyzer (rust-lang/rust-analyzer; its crates published weekly on crates.io as ra_ap_*); ours from the rhizoid cutting grenudi/rust-analyzer at 2026-12-07-cut.1](https://github.com/rust-lang/rust-analyzer). *Explained in* [rust-analyzer's architecture](https://rust-analyzer.github.io/book/contributing/architecture.html). *Its API:* [ra_ap_ide_db on docs.rs](https://docs.rs/ra_ap_ide_db). *Put on the pipeline by* an editor, over LSP; or our own program, linking its crates.

*On the JVM:* [Beside the compiler: Clojure analysed in Clojure](clojure-jvm-lowering-pipeline.md#beside-the-compiler-clojure-analysed-in-clojure), alike. Both do the front end's work again, apart from the compiler, for tools and editors. rust-analyzer is one project holding the whole crate graph incrementally; Clojure has two that do part of it each - tools.analyzer.jvm analyses as the compiler does, clj-kondo reads without running - and in a running Clojure program the definitions are already live (all-ns).

Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:

```mermaid
flowchart TB
    in_beside(["`the workspace (cargo metadata, run as a process, lists the crates) and each file's text from the editor`"])
    beside_salsa["`**The query database**<br/>salsa`"]
    beside_syntax["`**The lossless syntax tree**`"]
    beside_defmap["`**Name resolution: item trees and DefMaps**<br/>DefMap`"]
    beside_hir["`**Semantics: definitions, references, types**<br/>hir`"]
    beside_mir["`**rust-analyzer's own MIR**`"]
    in_beside --> beside_syntax
    beside_syntax -- "`the tree, for the steps below and for the editor`" --> beside_defmap
    beside_defmap -- "`each module's scope`" --> beside_hir
    beside_hir -- "`definitions, references, types`" --> beside_mir
    in_beside -. "`asks`" .-> beside_salsa
    out_beside(["`answers: types, definitions, references, completions, diagnostics`"])
    beside_mir --> out_beside
    classDef step fill:#e8eef8,stroke:#33518a,color:#000
    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000
    class beside_syntax,beside_defmap,beside_hir,beside_mir step
    class beside_salsa under
```

### The query database

**salsa** - a name, not an acronym: the incremental query framework rust-analyzer is built on.

*What lives there.* Inputs (each file's text, the crate graph) and remembered queries, each with the queries it read.

*What happens.* An edit sets an input; a query asked again runs again only if something it read has changed.

*Comes in:* inputs set by the editor or by our program. *Goes out:* answers to queries.

*Done by* [salsa (crates.io), ide-db's RootDatabase](https://crates.io/crates/salsa). *Explained in* [the salsa book](https://salsa-rs.github.io/salsa/). *Its API:* [salsa on docs.rs](https://docs.rs/salsa). *Put on the pipeline by* every ask of rust-analyzer.

### The lossless syntax tree

*What lives there.* A tree that keeps every character of the file, comments and spaces too (rowan's green and red trees).

*What happens.* Each file's text is parsed; an edit re-parses only the part it touched.

*Comes in:* a file's text. *Goes out:* the tree, for the steps below and for the editor.

*Done by* [rust-analyzer's syntax and parser crates (ra_ap_syntax on crates.io), rowan](https://github.com/rust-lang/rust-analyzer/tree/master/crates/syntax). *Explained in* [rust-analyzer's architecture](https://rust-analyzer.github.io/book/contributing/architecture.html). *Its API:* [ra_ap_syntax on docs.rs](https://docs.rs/ra_ap_syntax). *Put on the pipeline by* the parse query.

*On the JVM:* [Reading: text to data](clojure-jvm-lowering-pipeline.md#reading-text-to-data), differs in kind. Both are the program's text as a tree. rust-analyzer's tree keeps every character and gives the text back exactly; Clojure's reader keeps only line and column, so text does not come back from forms - an editor or clj-kondo parses again for that.

### Name resolution: item trees and DefMaps

**DefMap** - definition map: for each module of a crate, what each name means there.

*What lives there.* An item tree per file (its items without their bodies), and per crate a DefMap; the expansions of macros.

*What happens.* Modules and imports are resolved crate by crate; macros expanded, procedural ones through a separate server process.

*Comes in:* the syntax trees and the crate graph. *Goes out:* each module's scope.

*Done by* [hir-def, hir-expand](https://github.com/rust-lang/rust-analyzer/tree/master/crates/hir-def). *Explained in* [rust-analyzer's architecture](https://rust-analyzer.github.io/book/contributing/architecture.html). *Its API:* [ra_ap_hir_def on docs.rs](https://docs.rs/ra_ap_hir_def). *Put on the pipeline by* the crate_def_map query.

*On the JVM:* [clj-kondo: reading without running](clojure-jvm-lowering-pipeline.md#clj-kondo-reading-without-running), alike. Both resolve what each name means without compiling the code, to serve an editor. clj-kondo exports its definitions and uses as data; rust-analyzer's DefMap stays inside its database.

### Semantics: definitions, references, types

**hir** - rust-analyzer's high-level API over definitions - its own, not rustc's HIR.

*What lives there.* The definitions as a typed API (Crate, Module, Function, Struct ...); each body as a store of expressions, structure without text; the inferred types.

*What happens.* A name in the source is resolved to the definition it means (Semantics, NameRefClass); bodies are lowered and their types inferred with rustc's own trait solver crates.

*Comes in:* DefMaps and syntax trees. *Goes out:* definitions, references, types.

*Done by* [hir, hir-ty, ide-db](https://github.com/rust-lang/rust-analyzer/tree/master/crates/hir). *Explained in* [rust-analyzer's architecture](https://rust-analyzer.github.io/book/contributing/architecture.html). *Its API:* [ra_ap_hir on docs.rs](https://docs.rs/ra_ap_hir). *Put on the pipeline by* an ask from the editor or our program.

*On the JVM:* [tools.analyzer.jvm: the analysis as maps](clojure-jvm-lowering-pipeline.md#toolsanalyzerjvm-the-analysis-as-maps), alike. Both give a program the analysed form of the code, names resolved, as an API. tools.analyzer's AST is plain maps any Clojure function can walk and rewrite; rust-analyzer's semantics are Rust types behind an unstable API (ra_ap_hir).

### rust-analyzer's own MIR

*What lives there.* Per function its own MIR: basic blocks and the terminators that link them - not rustc's.

*What happens.* Lowered from the bodies, unoptimised, for evaluating constants and for diagnostics.

*Comes in:* bodies and their types. *Goes out:* MIR bodies.

*Done by* [hir-ty (its mir module; re-exported as hir::mir)](https://github.com/rust-lang/rust-analyzer/blob/master/crates/hir-ty/src/mir.rs). *Explained in* [rust-analyzer's architecture](https://rust-analyzer.github.io/book/contributing/architecture.html). *Its API:* [ra_ap_hir_ty on docs.rs](https://docs.rs/ra_ap_hir_ty). *Put on the pipeline by* the mir_body query.

## Beside the JVM: the two chains side by side

Each Rust stage with the stages of [How Clojure runs on the JVM](clojure-jvm-lowering-pipeline.md) laid beside it, from the rows of stage_parallels. A Rust stage with no row has no JVM stage laid beside it; the JVM stages with no Rust counterpart at all - profiles, tiers, deoptimization, the collector, safepoints - are listed on that page.

| Rust and rustc | Clojure and the JVM | How | What differs |
|---|---|---|---|
| [Cargo: the build plan](#cargo-the-build-plan) | [Loading a namespace: require and RT.load](clojure-jvm-lowering-pipeline.md#loading-a-namespace-require-and-rtload) | alike | Cargo plans the whole build before anything runs and starts rustc once per crate; Clojure loads a namespace while the program runs, when a require first names it - loading is compiling, on demand. |
| [The unit graph and freshness](#the-unit-graph-and-freshness) | [Finding it, and deciding source or classes](clojure-jvm-lowering-pipeline.md#finding-it-and-deciding-source-or-classes) | alike | Cargo's fingerprint covers a unit's inputs and its dependencies' fingerprints; Clojure compares one timestamp - the __init class against the .clj - and knows nothing of what the namespace depends on. |
| [Queries and the incremental cache](#queries-and-the-incremental-cache) | [One form at a time: read, compile, run](clojure-jvm-lowering-pipeline.md#one-form-at-a-time-read-compile-run) | differs in kind | rustc's driver asks queries over the whole crate before any of it runs; Clojure reads, compiles and runs one top-level form before reading the next, so a macro defined earlier in a file shapes how later forms compile. |
| [Lexing](#lexing) | [Reading: text to data](clojure-jvm-lowering-pipeline.md#reading-text-to-data) | alike | rustc makes tokens - not yet a tree, and private to the compiler; Clojure's reader goes straight to a tree, and that tree is ordinary data the program itself holds. |
| [Parsing](#parsing) | [Reading: text to data](clojure-jvm-lowering-pipeline.md#reading-text-to-data) | alike | Rust's AST has a type per construct (an item, an expression, a pattern) and exists only inside rustc; Clojure's forms are lists, vectors and symbols, the same values any program uses - code as data, which is why its macros need no syntax library. |
| [Macro expansion and name resolution](#macro-expansion-and-name-resolution) | [Macro expansion](clojure-jvm-lowering-pipeline.md#macro-expansion) | alike | Rust's procedural macros are separate compiled crates loaded into rustc, working on tokens, with hygiene; Clojure's macros are functions in the same running program, working on its data, with no hygiene beyond qualified symbols and gensyms - and expansion is interleaved with analysis, form by form. |
| [Lowering to HIR](#lowering-to-hir) | [Analysis: special forms to Expr objects](clojure-jvm-lowering-pipeline.md#analysis-special-forms-to-expr-objects) | alike | HIR is one form among several in rustc (then THIR, then MIR); Clojure's Expr graph is its only one - it evaluates or emits itself directly. |
| [Type checking and trait solving](#type-checking-and-trait-solving) | [Analysis: special forms to Expr objects](clojure-jvm-lowering-pipeline.md#analysis-special-forms-to-expr-objects) | differs in kind | rustc proves every expression's type and every trait bound and refuses a program that fails; Clojure checks no types: where a Java type is unknown it emits a reflective call made at run time, warned of only if *warn-on-reflection* is set. |
| [The middle: MIR](#the-middle-mir) | [Emitting bytecode: one class per fn](clojure-jvm-lowering-pipeline.md#emitting-bytecode-one-class-per-fn) | differs in kind | Rust has a middle of its own - MIR, a control-flow graph where borrows are checked and the program optimised; Clojure has none: the Expr graph emits bytecode at once, and every optimisation is left to the JVM's JIT. |
| [Borrow checking](#borrow-checking) | [Verification](clojure-jvm-lowering-pipeline.md#verification) | differs in kind | The verifier checks types on the operand stack and in the locals - that bytecode cannot forge a pointer - at load time, in the VM, for code from anyone; the borrow checker proves aliasing and lifetimes at compile time, which is what lets Rust have no collector. Bytecode can still leak, race and be freed only by the GC. |
| [Borrow checking](#borrow-checking) | [The runtime under every stage: heap and collector](clojure-jvm-lowering-pipeline.md#the-runtime-under-every-stage-heap-and-collector) | differs in kind | Rust answers at compile time: ownership and borrows, checked in MIR, free each value when its owner goes out of scope, and no runtime is needed. The JVM answers at run time: a collector finds what nothing reaches, at the cost of a runtime under every stage, barriers compiled into the code, and pauses. |
| [MIR optimised](#mir-optimised) | [Running bytecode](clojure-jvm-lowering-pipeline.md#running-bytecode) | differs in kind | rustc interprets only at compile time, for constants; the JVM begins every run of every method in its interpreter, and compiles only what turns hot. |
| [The back end: code generation and LLVM](#the-back-end-code-generation-and-llvm) | [A JIT written in Java: JVMCI and Graal, until JDK 26](clojure-jvm-lowering-pipeline.md#a-jit-written-in-java-jvmci-and-graal-until-jdk-26) | alike | rustc's codegen backend stays a published choice (Cranelift as a component, GCC experimental); JVMCI was removed from OpenJDK for JDK 27, so the JVM's back end is no longer swappable there. |
| [LLVM IR](#llvm-ir) | [Bytecode for each fn](clojure-jvm-lowering-pipeline.md#bytecode-for-each-fn) | alike | Bytecode is specified and stable (the JVM specification), and checked by the VM before it runs; LLVM IR changes with each LLVM release and is trusted. Bytecode is a stack machine with names; LLVM IR is SSA with registers. |
| [LLVM's optimisation passes](#llvms-optimisation-passes) | [C1: the quick compiler](clojure-jvm-lowering-pipeline.md#c1-the-quick-compiler) | alike | C1 compiles one hot method while the program runs, in milliseconds; LLVM at opt-level 0 compiles every function of a crate before it runs. |
| [LLVM's optimisation passes](#llvms-optimisation-passes) | [C2: the optimizing compiler](clojure-jvm-lowering-pipeline.md#c2-the-optimizing-compiler) | alike | C2 speculates: it inlines along the one target this run has seen and leaves out branches never taken, guarded by checks that deoptimize if wrong. LLVM must be right for every possible run, so it cannot guess - it inlines what it can prove. |
| [Instruction selection](#instruction-selection) | [C2: the optimizing compiler](clojure-jvm-lowering-pipeline.md#c2-the-optimizing-compiler) | alike | C2's patterns are its .ad architecture descriptions, made into C++ by adlc when HotSpot is built; LLVM's are TableGen files made into SelectionDAG and GlobalISel tables. |
| [Machine code](#machine-code) | [The code cache](clojure-jvm-lowering-pipeline.md#the-code-cache) | alike | LLVM's MC writes bytes into an object file, kept; HotSpot installs them in the code cache in memory, replaces them when a better tier is ready, and throws them away at exit - unless Leyden's AOT cache keeps them. |
| [Object files and Rust libraries](#object-files-and-rust-libraries) | [Handing the class to the JVM, or to a file](clojure-jvm-lowering-pipeline.md#handing-the-class-to-the-jvm-or-to-a-file) | alike | An object file is written to disk once per crate for the linker; a Clojure class is one per fn, usually never written anywhere - defined in memory, straight into the running VM. |
| [Linking](#linking) | [Linking, resolution and initialisation](clojure-jvm-lowering-pipeline.md#linking-resolution-and-initialisation) | alike | The linker resolves every symbol of the program once, before it runs, into one file; the JVM resolves each reference lazily, the first time it is used, and a class can arrive later and be linked then - so the program's graph of calls is never closed. |
| [The executable](#the-executable) | [The code cache](clojure-jvm-lowering-pipeline.md#the-code-cache) | differs in kind | A Rust executable is the machine code, fixed before the run; the code cache is filled during the run, method by method, and differs from one run to the next. |
| [Beside rustc: rust-analyzer, the front end for editors](#beside-rustc-rust-analyzer-the-front-end-for-editors) | [Beside the compiler: Clojure analysed in Clojure](clojure-jvm-lowering-pipeline.md#beside-the-compiler-clojure-analysed-in-clojure) | alike | rust-analyzer is one project holding the whole crate graph incrementally; Clojure has two that do part of it each - tools.analyzer.jvm analyses as the compiler does, clj-kondo reads without running - and in a running Clojure program the definitions are already live (all-ns). |
| [The lossless syntax tree](#the-lossless-syntax-tree) | [Reading: text to data](clojure-jvm-lowering-pipeline.md#reading-text-to-data) | differs in kind | rust-analyzer's tree keeps every character and gives the text back exactly; Clojure's reader keeps only line and column, so text does not come back from forms - an editor or clj-kondo parses again for that. |
| [Name resolution: item trees and DefMaps](#name-resolution-item-trees-and-defmaps) | [clj-kondo: reading without running](clojure-jvm-lowering-pipeline.md#clj-kondo-reading-without-running) | alike | clj-kondo exports its definitions and uses as data; rust-analyzer's DefMap stays inside its database. |
| [Semantics: definitions, references, types](#semantics-definitions-references-types) | [tools.analyzer.jvm: the analysis as maps](clojure-jvm-lowering-pipeline.md#toolsanalyzerjvm-the-analysis-as-maps) | alike | tools.analyzer's AST is plain maps any Clojure function can walk and rewrite; rust-analyzer's semantics are Rust types behind an unstable API (ra_ap_hir). |

## The abbreviations and short names

| Short | Stands for | Where it lives | Explained in |
|---|---|---|---|
| **unit** | one crate built once for one purpose: a library, a binary, a test, a build script, or the run of a build script | [The unit graph and freshness](https://github.com/rust-lang/cargo/tree/master/src/compiler) | [guide](https://doc.rust-lang.org/cargo/reference/build-cache.html), [API](https://docs.rs/cargo) |
| **rustc** | the Rust compiler | [rustc's driver: one crate, one session](https://github.com/rust-lang/rust/tree/main/compiler/rustc_driver_impl) | [guide](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_driver_impl/index.html) |
| **TyCtxt, DepGraph** | TyCtxt: the type context, rustc's central store, the handle every query goes through; DepGraph: the dependency graph, which query read which, kept for incremental builds | [Queries and the incremental cache](https://github.com/rust-lang/rust/tree/main/compiler/rustc_middle/src/dep_graph) | [guide](https://rustc-dev-guide.rust-lang.org/queries/incremental-compilation.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_middle/dep_graph/index.html) |
| **rmeta** | Rust metadata: a crate's compiled description - its items, their types, the MIR of its generic and inline functions - written beside its code | [Crates joined: metadata](https://github.com/rust-lang/rust/tree/main/compiler/rustc_metadata) | [guide](https://rustc-dev-guide.rust-lang.org/backend/libs-and-metadata.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_metadata/index.html) |
| **AST** | abstract syntax tree: the program's structure, with layout and comments dropped | [Parsing](https://github.com/rust-lang/rust/tree/main/compiler/rustc_parse) | [guide](https://rustc-dev-guide.rust-lang.org/the-parser.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_ast/index.html) |
| **DefId, DefPath** | a definition's number inside one compilation, and the path that names it across compilations (crate, modules, name), hashed into a DefPathHash | [Macro expansion and name resolution](https://github.com/rust-lang/rust/tree/main/compiler/rustc_resolve) | [guide](https://rustc-dev-guide.rust-lang.org/macro-expansion.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_resolve/index.html) |
| **HIR** | high-level intermediate representation: the AST with its sugar removed (a for loop becomes a loop over an iterator, ? becomes a match), each definition the owner of its own nodes | [Lowering to HIR](https://github.com/rust-lang/rust/tree/main/compiler/rustc_ast_lowering) | [guide](https://rustc-dev-guide.rust-lang.org/hir.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_hir/index.html) |
| **THIR** | typed high-level intermediate representation: a function's body with every type, method and coercion written in, nothing left to infer | [THIR](https://github.com/rust-lang/rust/tree/main/compiler/rustc_mir_build) | [guide](https://rustc-dev-guide.rust-lang.org/thir.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_middle/thir/index.html) |
| **MIR** | mid-level intermediate representation: each function as a graph of basic blocks - straight runs of statements, each ending in a jump, a branch, a call or a return | [The middle: MIR](https://github.com/rust-lang/rust/tree/main/compiler/rustc_middle/src/mir) | [guide](https://rustc-dev-guide.rust-lang.org/mir/index.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_middle/mir/index.html) |
| **CTFE** | compile-time function evaluation: constants computed by an interpreter of MIR inside rustc, the same engine Miri runs | [MIR optimised](https://github.com/rust-lang/rust/tree/main/compiler/rustc_mir_transform) | [guide](https://rustc-dev-guide.rust-lang.org/mir/optimizations.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_mir_transform/index.html) |
| **CGU** | codegen unit: a group of functions compiled together by the back end - the unit of parallel work and of reuse in code generation | [Monomorphisation and codegen units](https://github.com/rust-lang/rust/tree/main/compiler/rustc_monomorphize) | [guide](https://rustc-dev-guide.rust-lang.org/backend/monomorph.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_monomorphize/index.html) |
| **LLVM** | the LLVM compiler infrastructure (once Low Level Virtual Machine, now just its name): a C++ library of optimisers and code generators for many CPUs | [The back end: code generation and LLVM](https://github.com/rust-lang/rust/tree/main/compiler/rustc_codegen_llvm) | [guide](https://rustc-dev-guide.rust-lang.org/backend/codegen.html), [API](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_codegen_ssa/index.html) |
| **IR, SSA** | intermediate representation, in static single assignment form: every value is defined once, and each use points at its one definition | [LLVM IR](https://github.com/llvm/llvm-project/tree/main/llvm/lib/IR) | [guide](https://llvm.org/docs/LangRef.html), [API](https://llvm.org/doxygen/classllvm_1_1Module.html) |
| **SelectionDAG, GlobalISel** | two ways LLVM picks the CPU's instructions: a graph of target operations per block, or generic machine instructions legalised step by step | [Instruction selection](https://github.com/llvm/llvm-project/tree/main/llvm/lib/CodeGen/SelectionDAG) | [guide](https://llvm.org/docs/CodeGenerator.html), [API](https://llvm.org/doxygen/classllvm_1_1SelectionDAG.html) |
| **MachineInstr** | LLVM's form of one target instruction inside its code generator | [Register allocation and scheduling](https://github.com/llvm/llvm-project/tree/main/llvm/lib/CodeGen) | [guide](https://llvm.org/docs/MIRLangRef.html), [API](https://llvm.org/doxygen/classllvm_1_1MachineInstr.html) |
| **MC** | LLVM's machine-code layer: instructions as bytes, with the symbols and relocations an object file needs | [Machine code](https://github.com/llvm/llvm-project/tree/main/llvm/lib/MC) | [guide](https://llvm.org/docs/CodeGenerator.html), [API](https://llvm.org/doxygen/classllvm_1_1MCStreamer.html) |
| **ELF, rlib** | ELF: Executable and Linkable Format, Linux's format for objects and programs; rlib: a Rust library - an ar archive of a crate's objects with its .rmeta | [Object files and Rust libraries](https://github.com/llvm/llvm-project/blob/main/llvm/lib/MC/ELFObjectWriter.cpp) | [guide](https://refspecs.linuxfoundation.org/elf/gabi4+/contents.html), [API](https://docs.rs/object) |
| **LSP** | Language Server Protocol: how an editor and a language's tool talk - text, positions and answers as JSON messages between two processes | [Beside rustc: rust-analyzer, the front end for editors](https://github.com/rust-lang/rust-analyzer) | [guide](https://rust-analyzer.github.io/book/contributing/architecture.html), [API](https://docs.rs/ra_ap_ide_db) |
| **salsa** | a name, not an acronym: the incremental query framework rust-analyzer is built on | [The query database](https://crates.io/crates/salsa) | [guide](https://salsa-rs.github.io/salsa/), [API](https://docs.rs/salsa) |
| **DefMap** | definition map: for each module of a crate, what each name means there | [Name resolution: item trees and DefMaps](https://github.com/rust-lang/rust-analyzer/tree/master/crates/hir-def) | [guide](https://rust-analyzer.github.io/book/contributing/architecture.html), [API](https://docs.rs/ra_ap_hir_def) |
| **hir** | rust-analyzer's high-level API over definitions - its own, not rustc's HIR | [Semantics: definitions, references, types](https://github.com/rust-lang/rust-analyzer/tree/master/crates/hir) | [guide](https://rust-analyzer.github.io/book/contributing/architecture.html), [API](https://docs.rs/ra_ap_hir) |

## What brings the pipeline together

Four joints hold the whole together: Cargo starts rustc once per crate; inside rustc the driver and its queries call every step; the codegen backend is where MIR leaves Rust's own crates for LLVM; and the linker driver joins every crate's objects into one program.

- **Across crates: [Cargo: the build plan](#cargo-the-build-plan).** Cargo reads the manifests, settles one version of every dependency, works out each crate to compile and in which order, and runs the compiler, rustc, once per crate - handing each the compiled description of the crates it uses. It is what brings the pipeline together across crates. *Done by* [cargo: the binary from Arch's rust package, and the same code published as the crate cargo on crates.io](https://github.com/rust-lang/cargo). *Explained in* [the Cargo contributor guide, index](https://doc.crates.io/contrib/architecture/index.html). *Its API:* [cargo on docs.rs](https://docs.rs/cargo).
- **Within one crate: [rustc's driver: one crate, one session](#rustcs-driver-one-crate-one-session).** rustc starts, reads its arguments, loads the metadata of every crate named by --extern, and asks for the crate's outputs. Everything below happens as the answer to an ask (a query), each answer remembered. This is what brings the stages of one crate together. *Done by* [rustc_driver_impl (the main function), rustc_interface (the session and its passes), rustc_session; the rustc binary is a thin main over the shared library librustc_driver-*.so (on Arch in /usr/lib)](https://github.com/rust-lang/rust/tree/main/compiler/rustc_driver_impl). *Explained in* [the rustc-dev-guide, rustc-driver: intro](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html). *Its API:* [rustc_driver_impl in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_driver_impl/index.html).
- **From MIR to machine code: [The back end: code generation and LLVM](#the-back-end-code-generation-and-llvm).** Each codegen unit's MIR is translated into LLVM IR; LLVM optimises it and turns it into machine code for the target. The backend is chosen at this step: rustc_codegen_ssa defines what any backend must do, and LLVM is the default one (rustc_codegen_cranelift and rustc_codegen_gcc are the others). *Done by* [rustc_codegen_ssa (backend-neutral), rustc_codegen_llvm (through LLVM's C++ API; rustc_llvm holds the C++ glue), and LLVM itself: on Arch the system's /usr/lib/libLLVM.so.23.1, linked by rustc](https://github.com/rust-lang/rust/tree/main/compiler/rustc_codegen_llvm). *Explained in* [the rustc-dev-guide, backend: codegen](https://rustc-dev-guide.rust-lang.org/backend/codegen.html). *Its API:* [rustc_codegen_ssa in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_codegen_ssa/index.html).
- **Into one program: [Linking](#linking).** rustc writes a command for the system's C compiler driver (cc), which runs the linker (GNU ld, or lld or mold when asked). Each undefined symbol is found in another object, sections nothing reaches are dropped (--gc-sections), addresses are fixed and relocations filled in. *Done by* [rustc_codegen_ssa's back::link (the command), cc, ld or lld (on Arch /usr/bin/ld.lld 23.1.5)](https://github.com/rust-lang/rust/blob/main/compiler/rustc_codegen_ssa/src/back/link.rs). *Explained in* [LLD's documentation](https://lld.llvm.org/). *Its API:* [rustc_codegen_ssa::back::link in rustc's API docs](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_codegen_ssa/back/link/index.html).

<details><summary>The 16 sources, each with what was taken and the day it was read</summary>

- [cargo 0.101.0 on crates.io (and its README)](https://crates.io/crates/cargo/0.101.0) - Read 2026-12-08: cargo is published as a library; ops::create_bcx returns a BuildContext whose unit_graph (a map from each unit to its dependencies) and roots are public fields - held in-process here (44 units, 90 edges for rust-ide-one). Its README warns the crate is not meant for use outside Cargo and its API changes without notice; --unit-graph on the command line still needs -Z unstable-options.
- [cargo's fingerprint module (src/compiler/fingerprint/mod.rs)](https://github.com/rust-lang/cargo/blob/master/src/compiler/fingerprint/mod.rs) - Read 2026-12-08 (0.100 source): a unit is rebuilt when its fingerprint moves - rustc version, profile, mode, target, features, its direct dependencies' fingerprints, the source path, RUSTFLAGS, config, and the sources' mtimes; per crate, by mtime, not by the content of a definition.
- [LLD, the LLVM linker (ELF options; ld.lld --help of 23.1.5 here)](https://lld.llvm.org/) - Read 2026-12-08 from ld.lld 23.1.5 --help: --why-live prints the chain of references that keeps a symbol, --why-extract why each archive member came in, --print-gc-sections, -Map and --cref - the linker's graph of symbols and sections shown, never handed over as data.
- [llvm-sys 231.0.4: bindings to LLVM's C API](https://crates.io/crates/llvm-sys/231.0.4) - Read 2026-12-08: version 231 binds LLVM 23.1, the LLVM rustc 1.100.1 runs on Arch; used here to read, re-target and re-optimise rustc's IR from a Rust program.
- [object (crates.io)](https://crates.io/crates/object) - Used 2026-12-08 (0.37): reads an ELF object's symbols, sections and relocations; our count: 13213 symbols defined, 569 undefined, 215147 relocations, 15937 symbol-to-symbol edges in rust-ide-one's library object.
- [rust-analyzer architecture](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/architecture.md) - Read 2026-12-08: the ide crate is usable as a library in a text editor, LSP does not shape its API, only the rust-analyzer crate knows LSP; the input is (path, text) pairs through the VFS; incremental reparsing does not matter much for IDE use (syntax.md).
- [grenudi/rust-analyzer, the rhizoid cutting of rust-analyzer, tag 2026-12-07-cut.1](https://github.com/grenudi/rust-analyzer/releases/tag/2026-12-07-cut.1) - Built 2026-12-08: its crates hir, hir-def, ide-db, load-cargo, project-model, syntax, vfs and cfg taken by their own names by git tag, and patched to a worktree of the cutting the way rhizoid use-worktree writes it; 28 of the 177 crates of our probe are the cutting's.
- [rust-analyzer's own MIR (crates/hir-ty/src/mir.rs, db.rs)](https://github.com/rust-lang/rust-analyzer/blob/master/crates/hir-ty/src/mir.rs) - Read 2026-12-08 at the cutting's tag 2026-12-07-cut.1: HirDatabase::mir_body(InferBodyId) gives a MirBody with public basic_blocks, each with a terminator whose kinds (Goto, SwitchInt with all_targets, Call, Drop ...) name the next blocks - rust-analyzer's own lowering, unoptimised, on stable; hir re-exports it as hir::mir.
- [rust-analyzer: syntax (rowan lossless trees)](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/syntax.md) - From the known record (not opened 2026-12-07): rust-analyzer parses Rust into a lossless rowan tree - every token, whitespace and comment kept - and builds its semantic model (HIR, types, names) over it; published as ra_ap_syntax and ra_ap_hir
- [rustc-dev-guide: rustc_driver and rustc_interface](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html) - Callbacks after each phase through rustc_private; internal APIs always unstable (read 2026-12-07)
- [rustc-dev-guide: incremental compilation in detail](https://rustc-dev-guide.rust-lang.org/queries/incremental-compilation-in-detail.html) - Read 2026-12-08: rustc records which query read which (the dependency graph), keeps a 128-bit fingerprint of each result, and on the next build marks each node green (unchanged) or red by walking its previous dependencies; the graph is of queries over the compiler's own data, one per crate.
- [Overview of the compiler - Rust Compiler Development Guide](https://rustc-dev-guide.rust-lang.org/overview.html) - Read 2026-12-07: the query-driven pipeline and its crates - rustc_lexer and rustc_parse (tokens, AST), rustc_expand (macros), rustc_ast_lowering into rustc_hir, typeck, THIR built in rustc_mir_build, MIR in rustc_middle, rustc_borrowck, rustc_mir_transform, rustc_codegen_ssa then a backend; rustc_driver and rustc_interface run it
- [rustc_hir::hir::OwnerNodes (nightly-rustc docs)](https://doc.rust-lang.org/nightly/nightly-rustc/rustc_hir/hir/struct.OwnerNodes.html) - Read 2026-12-08: each HIR owner keeps a pre-computed hash of its full HIR, bodies included, present under incremental compilation - per definition, but with names and spans in it.
- [rustc's stable hashing of spans, symbols and definition paths (rustc_middle/src/ich.rs, rustc_span)](https://github.com/rust-lang/rust/blob/main/compiler/rustc_middle/src/ich.rs) - Read 2026-12-08: a span is hashed relative to its parent definition unless -Z incremental-ignore-spans; a Symbol hashes as its string, so names count; DefPathHash is a fingerprint of the crate's StableCrateId and the definition's path - every hash along rustc includes names, none is the rhizome's structural one.
- [salsa 0.28.7 source (event.rs, zalsa_local.rs)](https://crates.io/crates/salsa/0.28.7) - Read 2026-12-08: the edges between queries (QueryEdge, QueryOrigin) live in the private module zalsa_local and are not exported; what is public is an event callback (WillExecute, DidValidateMemoizedValue ...) each naming one query, and Backtrace::capture of the running stack - no way to list a query's inputs. rust-analyzer 0.0.370 uses 0.28.6.
- [Salsa book: Overview](https://salsa-rs.github.io/salsa/overview.html) - read 2026-12-02: inputs, tracked functions, tracked and interned structs, accumulators; memoised results reused via the red-green algorithm; persistence not stated on this page.

</details>

