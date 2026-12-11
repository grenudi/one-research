# A Lisp for one

**The question.** Should one - the project to make a machine one typed system of related data - have a Lisp, a language whose programs are themselves data? If so which one, for what, and how would it live beside Rust, which our programs are written in? The author named Carp first, and asked that the answer weigh every Lisp there is, not a handful.

**The answer.** Not yet. We read 113 Lisps and sorted them by how they hold memory, because that decides whether a Lisp can share values with a Rust program. Four of the five groups bring a second runtime that would own our data beside Rust's, so they are ruled out; their ideas (immutable values, facts with history, a whole system declared as one value) are taken without them. The fifth group, Lisps with no garbage collector such as Carp, is worth learning from but none is used in production beside Rust. One door stays open: a Lisp living inside a Rust shell, sharing its values - Steel first.

**What comes next.** When crius - the author's planned shell written in Rust - has its first version, a measure decides: the same task done once with Steel embedded and once with a typed command language in Rust, counting glue, copies and schemas written twice. Before that, read the two shells that already fuse a Unix shell with a Lisp (schemesh, scsh). By mid-2027 look again at Steel, Metacarp and the rest.

---

*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q lisp`, 2026-12-11) - 113 Lisps and Lisp-like systems in 5 groups, 55 sources each read on the day it names. The evidence is folded under lines you can open. The scripts question that grew out of this one has its own page: [what a script needs](needs.md).*

## 1. The whole field

Every Lisp worth knowing, found from lists, registries and threads, not only the names we started with - grouped first by how it holds memory, because that decides how it could live beside Rust.

```mermaid
xychart-beta
    title "Lisps by how they hold memory"
    x-axis ["No collector, no virtual machine", "Native code with a collector", "Its own virtual machine", "On another platform's runtime", "A small interpreter inside a host program"]
    y-axis "Lisps" 0 --> 35
    bar [12, 30, 23, 28, 20]
```

**By purpose and memory** - how many in each cell; the last column is our ruling on the purpose.

| Purpose | No collector, no virtual machine | Native code with a collector | Its own virtual machine | On another platform's runtime | A small interpreter inside a host program | all | ruling |
|---|:-:|:-:|:-:|:-:|:-:|:-:|---|
| **systems** | 9 | 2 | · | · | 1 | 12 | learn |
| **general** | 1 | 15 | 5 | 19 | 2 | 42 | leave |
| **scripting** | · | 1 | 5 | 3 | 4 | 13 | leave |
| **embedded** | · | 2 | 8 | · | 13 | 23 | learn |
| **data, facts** | 2 | · | · | 2 | · | 4 | learn |
| **config, OS** | · | 1 | 3 | · | · | 4 | learn |
| **teaching, research** | · | 4 | 2 | 2 | · | 8 | leave |
| **proof, types** | · | 5 | · | 2 | · | 7 | learn |

```mermaid
pie showData title Maturity across the field
    "production" : 22
    "stable" : 58
    "young" : 5
    "experimental" : 8
    "dormant" : 17
    "historical" : 3
```

*What to see: the column on the left - no collector, no VM, the ground Rust stands on - is thin and young; the field's weight is in collectors and other platforms' runtimes.*

### 1. No collector, no virtual machine (12)

*compiled to native code or C; memory freed by ownership, regions or by hand.* **Ruled: learn.** Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020)

| Lisp | Family | Runs on | Types | For | Maturity | Seen | Who uses it, or what is notable | Stance |
|---|---|---|---|---|---|---|---|---|
| [Canonical S-expressions (csexp)](https://people.csail.mit.edu/rivest/Sexp.txt) | lisp-like | data notation (Rivest) | dynamic | data-and-facts | production | not read (seen 2026-12-07) | SPKI; libgcrypt key data (gcry_sexp). length-prefixed binary-safe s-expressions; one canonical byte form | learn |
| [GOAL / OpenGOAL](https://github.com/open-goal/jak-project) | other-lisp | native x86-64 (PC port of a PS2 language) | static | systems | production | v0.3.9 2026-10-15; last commit 2026-11-28 (seen 2026-12-07) | Jak and Daxter (Naughty Dog, 2001); OpenGOAL PC port players. Naughty Dog's game Lisp revived as a compiler to run the original game code | learn |
| [ISLE (Cranelift)](https://github.com/bytecodealliance/wasmtime/tree/main/cranelift/isle) | lisp-like | generates Rust | static | systems | production | cranelift-isle 0.139.0-rc.1 2026-12-05 (crates.io) (seen 2026-12-07) | Cranelift / Wasmtime instruction selection. typed s-expression term-rewriting DSL compiled into Rust; a Lisp syntax inside a Rust compiler | learn |
| [Cakelisp](https://macoy.me/code/macoy/cakelisp) | lisp-like | generates C/C++ | static | systems | stable | not read (site timed out) (seen 2026-12-07) | C++ semantics in s-expressions with compile-time code generation, no runtime; state not read today | learn |
| [Extempore (xtlang)](https://github.com/digego/extempore) | other-lisp | xtlang via LLVM; Scheme side interpreted | static | general | stable | v0.13.0 2026-11-27 (seen 2026-12-07) | live-coding music performers. live coding: GC-free typed xtlang plus a Scheme, hot-swapped at runtime | learn |
| [Scopes](https://hg.sr.ht/~duangle/scopes) | other-lisp | native via LLVM, also SPIR-V | static | systems | stable | not read (hg.sr.ht answered 502) (seen 2026-12-07) | retargetable Lisp-like language with borrow checking, compiles for CPU and GPU (SPIR-V); state not read today | learn |
| [lexpr / serde-lexpr](https://github.com/rotty/lexpr-rs) | lisp-like | Rust crates | static | data-and-facts | stable | lexpr 0.2.7 2023-03-16 (crates.io); last commit 2026-10-03 (seen 2026-12-07) | Lisp data values and serde mapping in Rust; ~73k recent downloads | learn |
| [Metacarp](https://github.com/cyberwitchery/metacarp) | other-lisp | self-hosting; emits C, and in its metacarp binary LLVM with a JIT REPL | static | systems | young | created 2026-07-22; v0.0.3 2026-10-24, v0.0.4 being prepared; last push 2026-11-18 (seen 2026-12-07) | Carp's compiler written in Carp, its phases separate libraries; the compiler's model asked as data: inferred types (--annotate) and the move/borrow/delete plan (--ownership) as JSON | learn ★ |
| [Carp](https://github.com/carp-lang/Carp) | other-lisp | compiled to C; no garbage collector, no VM; compiler in Haskell | static | systems | experimental | v0.6.0 2026-03-28, the first release since 2022-04; last commit 2026-11-04; a few commits a week (seen 2026-12-07) | a statically typed Lisp: inferred types, ownership of values tracked by the compiler, macros over s-expressions | learn ★ |
| [Pre-Scheme restoration](https://prescheme.org/) | scheme | compiled to C | static | systems | experimental | only the announcement and a first report (2024); quiet in 2026 per a Guile IRC log of 2026-02-14 (seen 2026-12-07) | Scheme 48 VM. a statically typed Scheme subset compiled to C, without a runtime GC | unknown ★ |
| [rlisp (Rust but Lisp)](https://github.com/ThatXliner/rust-but-lisp) | lisp-like | generates Rust source | static | systems | experimental | no release; last commit 2026-11-06 (seen 2026-12-07) | s-expressions to Rust: Rust ownership plus Lisp macros; README: weekend project | learn |
| [Dale](https://github.com/tomhrr/dale) | lisp-like | native via LLVM | static | systems | dormant | 0.3 2021-01-16; last commit 2024-10-20 (seen 2026-12-07) | Lisp-flavoured C: manual memory, macros, no GC | learn |


### 2. Native code with a collector (30)

*compiled to machine code, memory reclaimed by a garbage collector.* **Ruled: leave.** A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours

| Lisp | Family | Runs on | Types | For | Maturity | Seen | Who uses it, or what is notable | Stance |
|---|---|---|---|---|---|---|---|---|
| [ACL2](https://github.com/acl2/acl2) | common-lisp | on a host CL (CCL, SBCL) | dynamic | proof-and-types | production | tag post-8.7-for-debian-gcl 2026-05-16; last commit 2026-12-06 (seen 2026-12-07) | AMD, Intel, Centaur: hardware verification. applicative CL subset that is also a theorem prover; programs and proofs together | leave |
| [Allegro CL](https://franz.com/products/allegro-common-lisp/) | common-lisp | native code, commercial | dynamic | general | production | 11.0 (date not read) (seen 2026-12-07) | AllegroGraph (Franz Inc.). commercial CL from Franz; ARM on Mac and Linux | leave |
| [Chez Scheme](https://github.com/cisco/ChezScheme) | scheme | native code, own compiler | dynamic | general | production | v10.4.1 2026-05-12; last commit 2026-12-03 (seen 2026-12-07) | Racket CS backend; Cisco. R6RS, among the fastest Schemes; nanopass compiler | leave |
| [Racket](https://racket-lang.org/) | scheme | on Chez Scheme, native code with GC | dynamic | general | production | v9.3 2026-08-13 (seen 2026-12-07) | How to Design Programs courses; DrRacket. Scheme family, language-oriented: languages as libraries; Typed Racket optional | leave ★ |
| [SBCL (Steel Bank Common Lisp)](https://www.sbcl.org/) | common-lisp | native code, own compiler | dynamic | general | production | sbcl-2.6.11 2026-11-29; last commit 2026-12-07 (seen 2026-12-07) | Google Flights QPX (ex-ITA); Kandria game (2023). the default CL; monthly releases; type inference from declarations | leave |
| SBCL with Coalton | common-lisp | native code with GC | gradual | proof-and-types | production | Coalton commits through 2026-12-03, no main release (seen 2026-12-07) | Common Lisp; Coalton adds Hindley-Milner types and type classes inside it | learn ★ |
| [Bigloo](https://github.com/manuel-serrano/bigloo) | scheme | native via C, also JVM | dynamic | general | stable | v4.7b 2026-09-30; last commit 2026-09-15 (seen 2026-12-07) | Hop / Hop.js (Inria). optimising Scheme compiler with optional type annotations | leave |
| [CHICKEN Scheme](https://call-cc.org/) | scheme | native via C | dynamic | general | stable | 6.1.0 2026-11-05 (release directory date) (seen 2026-12-07) | Cheney-on-the-MTA compile to C; large egg library; 6.x is R7RS | leave |
| [Clasp](https://github.com/clasp-developers/clasp) | common-lisp | native via LLVM, C++ interop | dynamic | general | stable | 3.0.1 2026-06-24; last commit 2026-12-02 (seen 2026-12-07) | Cando molecular design (Schafmeister lab). CL on LLVM that links C++ libraries directly | leave |
| [Clozure CL](https://github.com/Clozure/ccl) | common-lisp | native code, own compiler | dynamic | general | stable | v1.14 2026-10-28; last commit 2026-12-05 (seen 2026-12-07) | fast compiler, good macOS/ObjC bridge; ACL2 often built on it | leave |
| [Coalton](https://github.com/coalton-lang/coalton) | common-lisp | inside Common Lisp (SBCL) | static | proof-and-types | stable | no Coalton release (pre-1.0); last commit 2026-12-03 (seen 2026-12-07) | HRL Laboratories quantum compiler work. Hindley-Milner with type classes, embedded in CL; mixes with untyped CL | leave |
| [Cyclone](https://github.com/justinethier/cyclone) | scheme | native via C | dynamic | general | stable | v0.36.0 2024-02-13; last commit 2026-03-13 (seen 2026-12-07) | R7RS to C with Cheney-on-the-MTA and concurrent GC for native threads | leave |
| [ECL (Embeddable Common Lisp)](https://ecl.common-lisp.dev/) | common-lisp | native via C, also bytecode | dynamic | embedded-in-host | stable | 26.5.5 2026-05-05; last commit 2026-11-20 (seen 2026-12-07) | CL as a C library; compiles to C; runs on Android/iOS/WASM | leave |
| [GCL (GNU Common Lisp)](https://www.gnu.org/software/gcl/) | common-lisp | native via C | dynamic | general | stable | 2.7.1 2025-04-11 (seen 2026-12-07) | Maxima and ACL2 builds historically. compiles through C; old Kyoto CL lineage | leave |
| [Gambit Scheme](https://github.com/gambit/gambit) | scheme | native via C, also JS and others | dynamic | general | stable | tag v4.9.8 2026-08-09; last commit 2026-11-26 (seen 2026-12-07) | Gerbil; Jazz Scheme. portable compiler to C; strong threads and FFI | leave |
| [Gerbil Scheme](https://github.com/mighty-gerbils/gerbil) | scheme | on Gambit, native via C | dynamic | systems | stable | v0.18.2 2026-04-03; last commit 2026-05-02 (seen 2026-12-07) | Racket-style modules and macros on Gambit, aimed at systems programming | leave |
| [Larceny](https://github.com/larcenists/larceny) | scheme | native code (x86, ARM) | dynamic | teaching-and-research | stable | v2.0.1 2026-11-29; last commit 2026-12-05 (seen 2026-12-07) | R7RS/R6RS research compiler; GC research lineage | leave |
| [LispWorks](https://www.lispworks.com/) | common-lisp | native code, commercial | dynamic | general | stable | 8.1.2 Personal Edition 2025-12-18 (seen 2026-12-07) | commercial CL with CAPI GUI; 8.1 adds GTK+3 and Wayland | leave |
| [Loko Scheme](https://gitlab.com/weinholt/loko) | scheme | native amd64, Linux or bare metal | dynamic | systems | stable | v0.13.1 2026-11-29 (seen 2026-12-07) | R6RS/R7RS compiled to machine code; can boot without an OS | leave |
| [MIT/GNU Scheme](https://www.gnu.org/software/mit-scheme/) | scheme | native code, own compiler | dynamic | teaching-and-research | stable | 12.1 2023-01-07 (release directory date) (seen 2026-12-07) | SICP / MIT courses. the SICP Scheme; Edwin editor | leave |
| [Open Dylan](https://opendylan.org/) | lisp-like | native code (own backend, LLVM) | gradual | general | stable | v2026.2.0 2026-07-10; last commit 2026-11-13 (seen 2026-12-07) | Lisp semantics with infix syntax; multiple dispatch, optional types | leave |
| [Rhombus](https://github.com/racket/rhombus) | lisp-like | on Racket | dynamic | general | stable | tag v1.0 2026-06-21; last commit 2026-12-03 (seen 2026-12-07) | Racket's macro power with infix, shrubbery-notation syntax | leave |
| [Typed Racket](https://github.com/racket/typed-racket) | scheme | on Racket | gradual | proof-and-types | stable | v9.3 2026-08-10; last commit 2026-11-12 (seen 2026-12-07) | sound gradual typing with occurrence typing; contracts at typed/untyped edges | leave |
| [schemesh](https://github.com/cosmos72/schemesh) | scheme | on Chez Scheme | dynamic | scripting | young | v1.0.3 2026-11-28; last commit 2026-12-03 (seen 2026-12-07) | interactive Unix shell and Scheme REPL fused; shell syntax and Lisp mix | leave |
| [Mezzano](https://github.com/froggey/Mezzano) | common-lisp | bare metal x86-64 / arm64 | dynamic | configuration-and-os | experimental | demo5 2020-07-24; last commit 2026-11-23 (seen 2026-12-07) | whole OS in CL: one address space, live objects, no Unix underneath | leave |
| [SICL](https://github.com/robert-strandh/SICL) | common-lisp | native, bootstrapped on a host CL | dynamic | teaching-and-research | experimental | no release; last commit 2026-08-30 (seen 2026-12-07) | fresh modular CL; its parts (Eclector, Cleavir, Trucler) reused by Clasp and others | leave |
| [jank](https://github.com/jank-lang/jank) | clojure | native via LLVM, C++ interop | dynamic | general | experimental | no release (alpha); last commit 2026-11-27 (seen 2026-12-07) | Clojure dialect with C++ interop and JIT; alpha; startup regression named on its blog 2026-03 | leave |
| [Ferret](https://github.com/nakkaya/ferret) | clojure | compiles to C++ (reference counting) | dynamic | embedded-in-host | dormant | last commit 2020-01-29 (seen 2026-12-07) | Clojure subset for microcontrollers and real-time control | leave |
| [Hackett](https://github.com/lexi-lambda/hackett) | other-lisp | on Racket | static | proof-and-types | dormant | last commit 2020-08-16 (seen 2026-12-07) | Haskell-like typed Lisp with macros that see types; says WIP | leave |
| [Stalin](https://engineering.purdue.edu/~qobi/) | scheme | whole-program compiler to C | dynamic | teaching-and-research | historical | not read (seen 2026-12-07) | aggressive whole-program optimising R4RS compiler; showed how fast Scheme can be | leave |


### 3. Its own virtual machine (23)

*a bytecode VM of its own (sometimes with a JIT), usually written in C.* **Ruled: leave.** A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own

| Lisp | Family | Runs on | Types | For | Maturity | Seen | Who uses it, or what is notable | Stance |
|---|---|---|---|---|---|---|---|---|
| [Emacs Lisp](https://www.gnu.org/software/emacs/) | other-lisp | bytecode VM in C, native-comp via libgccjit | dynamic | embedded-in-host | production | Emacs 31.1 2026-08-24; 31.2-rc1 tag 2026-11-28 (seen 2026-12-07) | GNU Emacs and its package archives. the Lisp most people meet; bytecode plus native compilation; dynamic and lexical binding | leave |
| [GNU Guile](https://www.gnu.org/software/guile/) | scheme | bytecode VM with JIT, GC; written in C and Scheme | dynamic | embedded-in-host | production | Guile 3.0.12 2026-12-01; Guix 1.5.0 2026-01-22, 33,659 packages on Repology (seen 2026-12-07) | GNU Guix, GnuCash, LilyPond. Scheme: s-expressions, hygienic macros, GOOPS, delimited continuations; the language of Guix | leave ★ |
| [GNU Guix](https://guix.gnu.org/) | scheme | Guile | dynamic | configuration-and-os | production | 1.5.0 2026-01-22 (from this base's earlier read) (seen 2026-12-07) | Guix System users; HPC centres (Guix-HPC). package manager and OS configured as Scheme data and code | leave |
| [Chibi-Scheme](https://github.com/ashinn/chibi-scheme) | scheme | own VM in C | dynamic | embedded-in-host | stable | 0.12 2026-03-18; last commit 2026-11-30 (seen 2026-12-07) | small R7RS reference-quality implementation for embedding in C | leave |
| [GNU CLISP](https://gitlab.com/gnu-clisp/clisp) | common-lisp | own bytecode VM in C | dynamic | general | stable | last release 2.49 2010-07-07; last commit 2026-12-07 (seen 2026-12-07) | bytecode CL; commits continue but no release in 16 years | leave |
| [Gauche](https://practical-scheme.net/gauche/) | scheme | own VM in C | dynamic | scripting | stable | 0.9.15 2024-04-23; last commit 2026-12-06 (seen 2026-12-07) | R7RS scripting engine, fast start; no release since 2024-04 but daily commits | leave |
| [Janet](https://janet-lang.org/) | other-lisp | bytecode VM with GC, written in C | dynamic | scripting | stable | v1.43.1 2026-11-23, commit 2026-12-06 (seen 2026-12-07) | jwno tiling window manager. a small Lisp with tables, arrays and PEG grammars; code as data | leave ★ |
| [Medley Interlisp](https://github.com/Interlisp/medley) | other-lisp | Maiko VM in C (emulated Lisp machine) | dynamic | configuration-and-os | stable | release medley-261130 2026-12-02 (seen 2026-12-07) | Xerox Interlisp-D environment revived; image-based residential system | leave |
| [Owl Lisp](https://gitlab.com/owl-lisp/owl) | scheme | own VM in C, or compiled to C | dynamic | general | stable | v0.2.2 2023-10-28; last commit 2026-09-05 (seen 2026-12-07) | purely functional Scheme: no mutation | leave |
| [Ribbit](https://github.com/udem-dlteam/ribbit) | scheme | tiny VM ported to ~25 host languages | dynamic | teaching-and-research | stable | v1.0.0 2023-07-27; last commit 2026-09-29 (seen 2026-12-07) | R4RS in a few KB; the VM is rewritten per target | leave |
| [STklos](https://github.com/egallesio/STklos) | scheme | own VM in C | dynamic | general | stable | version-26.0 2026-02-10; last commit 2026-12-05 (seen 2026-12-07) | R7RS with CLOS-like object system; many SRFIs | leave |
| [Sagittarius Scheme](https://github.com/ktakashi/sagittarius-scheme) | scheme | own VM in C | dynamic | scripting | stable | v0.9.15 2026-08-20; last commit 2026-12-02 (seen 2026-12-07) | R6RS/R7RS with large crypto and network library | leave |
| [Scheme 48](https://s48.org/) | scheme | own VM written in Pre-Scheme | dynamic | teaching-and-research | stable | 1.9.3 2024-11 (month from site) (seen 2026-12-07) | VM written in Pre-Scheme; base of scsh | leave |
| [Steel](https://github.com/mattwparas/steel) | scheme | bytecode VM written in Rust, inside the host process | dynamic | embedded-in-host | stable | steel-core 0.8.3 2026-08-20, ~30k recent downloads; last push 2026-11-21; Helix plugin PR #8675 open, not merged (seen 2026-12-07) | Helix plugin system PR (open, not merged). a Scheme embedded in a Rust program: Rust functions and types registered into it, s-expressions as data, a REPL over the host's live values | learn ★ |
| [Ypsilon](https://github.com/fujita-y/ypsilon) | scheme | own VM in C++ | dynamic | general | stable | v2.0.8 2022-04-16; last commit 2026-05-04 (seen 2026-12-07) | R6RS/R7RS; README names LLVM-based features | leave |
| [let-go](https://github.com/nooga/let-go) | clojure | own VM in Go | dynamic | scripting | stable | v1.13.0 2026-09-20; last commit 2026-12-04 (seen 2026-12-07) | almost-Clojure in Go, boots in ~7 ms (HN 2026-05) | leave |
| [zygomys](https://github.com/glycerine/zygomys) | other-lisp | own VM in Go | dynamic | embedded-in-host | stable | tag v9.6.4 2026-10-13 (seen 2026-12-07) | scripting that composes Go struct trees, then calls compiled Go | leave |
| [Ketos](https://github.com/murarth/ketos) | other-lisp | Rust process (bytecode VM) | dynamic | embedded-in-host | dormant | 0.12.0 2019-12-25 (crates.io); last commit 2020-01-17 (seen 2026-12-07) | scripting and extension Lisp for Rust programs | leave |
| [Pixie](https://github.com/pixie-lang/pixie) | clojure | RPython VM with JIT | dynamic | general | dormant | last commit 2017-10-05 (seen 2026-12-07) | small Clojure-like Lisp with a tracing JIT | leave |
| [femtolisp](https://github.com/JeffBezanson/femtolisp) | scheme | own VM in C | dynamic | embedded-in-host | dormant | last commit 2019-06 (seen 2026-12-07) | Julia's front end (vendored copy). small fast Scheme-like Lisp; lives on inside Julia | leave |
| [glisp](https://github.com/zhemao/glisp) | other-lisp | own VM in Go | dynamic | embedded-in-host | dormant | 0.4.0 tag; last commit 2016-01-28 (seen 2026-12-07) | Lisp in Go; zygomys is its continued fork | leave |
| [scsh (Scheme Shell)](https://github.com/scheme/scsh) | scheme | on Scheme 48 | dynamic | scripting | dormant | last commit 2024-03-10 (seen 2026-12-07) | Unix process and pipe notation embedded in Scheme; the classic Lisp shell | leave |
| [Symbolics Genera](https://en.wikipedia.org/wiki/Genera_(operating_system)) | other-lisp | Lisp machine; Portable Genera emulates Ivory | dynamic | configuration-and-os | historical | not read (seen 2026-12-07) | the Lisp machine OS: every object live and inspectable; commercial, closed | leave |


### 4. On another platform's runtime (28)

*lives on the JVM, JavaScript, Lua, BEAM, Python, Go, .NET or Dart.* **Ruled: leave.** Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime

| Lisp | Family | Runs on | Types | For | Maturity | Seen | Who uses it, or what is notable | Stance |
|---|---|---|---|---|---|---|---|---|
| [Clojure](https://clojure.org/) | clojure | JVM | dynamic | general | production | 1.12.8 2026-12-02; 1.13.0-alpha12 2026-12-04 (seen 2026-12-07) | Nubank. persistent immutable data, REPL-driven; strong Java interop | leave |
| Clojure, EDN, Babashka, jank | clojure | the JVM; Babashka a GraalVM native binary; jank on LLVM with C++ interop (alpha) | dynamic | data-and-facts | production | Babashka v1.13.230 2026-11-19; jank alpha since 2026-01, no releases, last commit 2026-11-27 (seen 2026-12-07) | persistent immutable maps, vectors and sets as literal syntax; EDN as a data notation; the home of Datomic's model | learn ★ |
| [ClojureScript](https://github.com/clojure/clojurescript) | clojure | JavaScript (Google Closure) | dynamic | general | production | r1.12.145 2026-05-07; last commit 2026-12-06 (seen 2026-12-07) | Logseq. Clojure compiled to JS | leave |
| [EDN (Extensible Data Notation)](https://github.com/edn-format/edn) | clojure | data notation, read by many languages | dynamic | data-and-facts | production | spec last commit 2014-01-08 (seen 2026-12-07) | Datomic; Clojure deps.edn. Clojure's data syntax with tagged literals; spec frozen, readers in many languages | leave |
| [Fennel](https://fennel-lang.org/) | other-lisp | Lua | dynamic | scripting | production | 1.6.1 2025-12-30 (GitHub mirror tag); last commit 2026-02-08 (seen 2026-12-07) | TIC-80; LOVE games; Neovim configs. compiles to plain Lua with no runtime | leave |
| [ABCL (Armed Bear Common Lisp)](https://abcl.org/) | common-lisp | JVM | dynamic | general | stable | 1.9.2 (date not read); last commit 2026-11-28 (seen 2026-12-07) | full CL on the JVM with Java interop | leave |
| [Basilisp](https://github.com/basilisp-lang/basilisp) | clojure | Python 3 | dynamic | general | stable | v0.5.1 2026-04-09; last commit 2026-11-22 (seen 2026-12-07) | Clojure-compatible(-ish) on Python with Python interop | leave |
| [BiwaScheme](https://github.com/biwascheme/biwascheme) | scheme | JavaScript | dynamic | scripting | stable | v0.8.3 2025-09-01; last commit 2026-09-10 (seen 2026-12-07) | Scheme interpreter in JS | leave |
| [Clojerl](https://github.com/clojerl/clojerl) | clojure | BEAM (Erlang VM) | dynamic | general | stable | tag 0.9.1 2026-11-07; last commit 2026-11-08 (seen 2026-12-07) | unofficial Clojure on the Erlang VM | leave |
| [ClojureCLR](https://github.com/clojure/clojure-clr) | clojure | CLR (.NET) | dynamic | general | stable | tag clojure-1.13.0-alpha8 2026-10-02; last push 2026-11-17 (seen 2026-12-07) | official Clojure port to .NET | leave |
| [ClojureDart](https://github.com/Tensegritics/ClojureDart) | clojure | Dart / Flutter | dynamic | general | stable | 0.9.20261002 2026-10-02; last commit 2026-11-09 (seen 2026-12-07) | Clojure for Flutter apps | leave |
| [Hy](https://github.com/hylang/hy) | other-lisp | Python | dynamic | general | stable | 1.3.1 2026-07-31; last commit 2026-11-27 (seen 2026-12-07) | Lisp that compiles to Python AST | leave |
| [JSCL](https://github.com/jscl-project/jscl) | common-lisp | JavaScript | dynamic | general | stable | v0.9.0-alpha.0 2026-01-21; last commit 2026-11-18 (seen 2026-12-07) | CL-to-JS compiler bootstrapped from CL; partial CL | leave |
| [Kawa](https://www.gnu.org/software/kawa/) | scheme | JVM | gradual | general | stable | 3.1.1 2020-01-16; last commit 2026-09-19 (seen 2026-12-07) | Scheme compiled to JVM bytecode with optional type declarations | leave |
| [LFE (Lisp Flavoured Erlang)](https://github.com/lfe/lfe) | other-lisp | BEAM | dynamic | general | stable | v2.2.2 2026-08-05 (seen 2026-12-07) | Lisp-2 on the Erlang VM with OTP | leave |
| [LIPS](https://github.com/jcubic/lips) | scheme | JavaScript | dynamic | scripting | stable | 1.0.0-beta.24 2026-11-21 (seen 2026-12-07) | Scheme in the browser and Node with JS interop | leave |
| [Lux](https://github.com/LuxLang/lux) | other-lisp | JVM, also JS, Python, Lua, Ruby | static | general | stable | 0.9.0 2025-11-01; last commit 2026-12-04 (seen 2026-12-07) | statically typed functional Lisp with type-level macros | leave |
| [Phel](https://github.com/phel-lang/phel-lang) | clojure | PHP | dynamic | general | stable | v0.54.0 2026-10-04; tag v1.0.0-rc3 2026-11-15 (seen 2026-12-07) | Clojure-inspired Lisp compiling to PHP | leave |
| [Shen](https://shenlanguage.org/) | other-lisp | many hosts via KLambda (CL, Scheme, JS, ...) | gradual | proof-and-types | stable | shen-cl v3.2.0 2026-10-16; last commit 2026-12-04 (seen 2026-12-07) | optional sequent-calculus type system and Prolog built in; shen-cl repo calls itself unmaintained | leave |
| [Squint](https://github.com/squint-cljs/squint) | clojure | JavaScript (ES modules) | dynamic | general | stable | v0.16.214 2026-11-15; last commit 2026-12-03 (seen 2026-12-07) | light ClojureScript dialect using native JS data structures | leave |
| [Typed Clojure](https://github.com/typedclojure/typedclojure) | clojure | JVM (checker over Clojure) | gradual | proof-and-types | stable | tag 1.4.0 2026-07-01; last push 2026-11-15 (seen 2026-12-07) | optional type system checked over ordinary Clojure | leave |
| [Guile Hoot](https://codeberg.org/spritely/hoot) | scheme | WebAssembly with GC | dynamic | general | young | v0.10.0 2026-10-28; last commit 2026-12-03 (seen 2026-12-07) | Spritely Goblins in the browser. Scheme to Wasm GC compiler with its own Wasm toolchain in Scheme | leave |
| [Cherry](https://github.com/squint-cljs/cherry) | clojure | JavaScript (ES modules) | dynamic | general | experimental | v0.6.38 2026-08-10; tag v0.6.39 2026-11-30 (seen 2026-12-07) | ClojureScript to ES6 modules without Closure; says experimental | leave |
| [Schism](https://github.com/google/schism) | scheme | WebAssembly | dynamic | teaching-and-research | dormant | archived; last commit 2021-08-30 (seen 2026-12-07) | self-hosting Scheme to Wasm compiler (Google); superseded in spirit by Hoot | leave |
| [Unsyntax](https://gitlab.com/nieper/unsyntax) | scheme | runs on an R7RS Scheme | dynamic | teaching-and-research | dormant | v0.0.3 2020-10-18; last commit 2021-09-01 (seen 2026-12-07) | portable R7RS expander with syntax-case (Marc Nieper-Wisskirchen) | leave |
| [Urn](https://github.com/SquidDev/urn) | other-lisp | Lua | dynamic | general | dormant | archived; last commit 2019-01-08 (seen 2026-12-07) | Lisp to Lua with optimiser | leave |
| [Wisp](https://github.com/wisp-lang/wisp) | clojure | JavaScript | dynamic | general | dormant | 0.11.1 2018-08-24; last commit 2019-12-27 (seen 2026-12-07) | little Clojure-like Lisp compiled to JS | leave |
| [Arc (and Anarki)](https://github.com/arclanguage/anarki) | other-lisp | Racket | dynamic | general | historical | arc3.1 2009-08-04; Anarki last commit 2025-05-26 (seen 2026-12-07) | Hacker News (written in Arc). Paul Graham's terse Lisp; Anarki is the community fork | leave |


### 5. A small interpreter inside a host program (20)

*a library a C, Go or Rust program embeds.* **Ruled: leave.** A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place

| Lisp | Family | Runs on | Types | For | Maturity | Seen | Who uses it, or what is notable | Stance |
|---|---|---|---|---|---|---|---|---|
| [AutoLISP](https://www.autodesk.com/) | other-lisp | inside AutoCAD | dynamic | embedded-in-host | production | not read (seen 2026-12-07) | AutoCAD users. CAD automation Lisp since 1986 | leave |
| [Cadence SKILL](https://www.cadence.com/) | other-lisp | inside Cadence EDA tools | dynamic | embedded-in-host | production | not read (seen 2026-12-07) | Cadence Virtuoso chip design flows. proprietary Lisp extension language of chip-design tools | leave |
| [LispBM](https://github.com/svenssonjoel/lispBM) | other-lisp | C, embedded (ChibiOS, Zephyr, bare metal) | dynamic | embedded-in-host | production | tag 0.41.0 2026-10-16; last commit 2026-12-06 (seen 2026-12-07) | VESC motor controller firmware. concurrent Lisp for microcontrollers with message passing | leave |
| [Zuo](https://github.com/racket/zuo) | scheme | single C file | dynamic | scripting | production | tag v1.16 2026-08-20; last commit 2026-10-23 (seen 2026-12-07) | Racket's build system. tiny Racket for build scripts; replaces make logic | leave |
| [s7](https://ccrma.stanford.edu/software/s7/) | scheme | C, one file | dynamic | embedded-in-host | production | s7.tar.gz Last-Modified 2026-12-05 (seen 2026-12-07) | Snd sound editor; Common Music; Radium tracker. embeddable Scheme in one C file, first-class environments | leave |
| [Babashka](https://github.com/babashka/babashka) | clojure | native binary (GraalVM), SCI interpreter | dynamic | scripting | stable | v1.13.230 2026-11-19 (seen 2026-12-07) | fast-starting Clojure for shell scripts | leave |
| [Joker](https://github.com/candid82/joker) | clojure | Go | dynamic | scripting | stable | v1.10.0 2026-08-23 (seen 2026-12-07) | small Clojure interpreter, also a linter and formatter | leave |
| [PicoLisp](https://software-lab.de/down.html) | other-lisp | interpreter built via LLVM IR | dynamic | general | stable | picoLisp-26.9 release; pil21 last commit 2026-12-02 (seen 2026-12-07) | tiny interpreter with built-in database and Prolog (Pilog) | leave |
| [SCI (Small Clojure Interpreter)](https://github.com/babashka/sci) | clojure | JVM, JS or GraalVM native | dynamic | embedded-in-host | stable | v0.15.60 2026-11-17 (seen 2026-12-07) | Babashka, nbb, Clerk. configurable Clojure interpreter for DSLs and sandboxed eval | leave |
| [rust_lisp](https://github.com/brundonsmith/rust_lisp) | other-lisp | Rust process | dynamic | embedded-in-host | stable | 0.18.0 2022-12-24 (crates.io); last commit 2025-09-22 (seen 2026-12-07) | small Rust-embeddable Lisp; no crate release since 2022 | leave |
| [tulisp](https://github.com/shsms/tulisp) | other-lisp | Rust process | dynamic | embedded-in-host | stable | 0.32.0 2026-10-09 (crates.io) (seen 2026-12-07) | Emacs-Lisp-like embeddable interpreter for Rust; few downloads | leave |
| [uLisp](http://www.ulisp.com/) | other-lisp | C on Arduino and other microcontrollers | dynamic | embedded-in-host | stable | last commit 2026-03-02 (seen 2026-12-07) | Lisp REPL on microcontrollers with a few KB RAM | leave |
| [Glojure](https://github.com/glojurelang/glojure) | clojure | Go | dynamic | embedded-in-host | young | v0.7.25 2026-11-20; last commit 2026-12-07 (seen 2026-12-07) | Clojure interpreter hosted on Go with Go interop | leave |
| [scheme-rs](https://github.com/maplant/scheme-rs) | scheme | Rust process | dynamic | embedded-in-host | young | 0.2.0 2026-05-06 (crates.io); last commit 2026-11-24 (seen 2026-12-07) | embedded Scheme for async Rust; tiny use (hundreds of downloads) | leave |
| [Lone](https://github.com/lone-lang/lone) | other-lisp | freestanding on the Linux kernel, no libc | dynamic | systems | experimental | no release; last commit 2026-06-17 (seen 2026-12-07) | Lisp interpreter making Linux system calls directly, no libc; public since 2023-02, no release | leave |
| [Foment](https://github.com/leftmike/foment) | scheme | C++ | dynamic | general | dormant | v0.4.1 tag; last commit 2022-09-07 (seen 2026-12-07) | R7RS implementation; full Unicode and threads | leave |
| [GameLisp](https://github.com/fleabitdev/glsp) | other-lisp | Rust process | dynamic | embedded-in-host | dormant | last commit 2022-03-08 (seen 2026-12-07) | Lisp for scripting Rust games, GC tuned for frame budgets | leave |
| Small Lisps in Rust: tulisp, scheme-rs, Ketos, rust_lisp, glisp | other-lisp | interpreters in the host process | dynamic | embedded-in-host | dormant | tulisp 0.32.0 2026-10-09, scheme-rs 0.2.0 2026-05-06, both little used; Ketos 2019, rust_lisp 2022, glisp 2019 dormant (seen 2026-12-07) | Lisp interpreters as Rust crates | leave ★ |
| [TinyScheme](https://tinyscheme.sourceforge.net/) | scheme | C | dynamic | embedded-in-host | dormant | 1.42 2020-05-30 (seen 2026-12-07) | GIMP Script-Fu (forked copy). tiny embeddable R5RS interpreter; lives on in forks | leave |
| [newLISP](http://www.newlisp.org/) | other-lisp | C | dynamic | scripting | dormant | not read (newlisp.org did not resolve 2026-12-07) (seen 2026-12-07) | scripting Lisp with ORO memory (one reference only), no GC; state not read today | leave |


★ weighed one by one (section 3); the rest take their group's ruling. Ask: `tad q candidates --family lisp`

## 2. The nearest, and how they would sit beside Rust

Our programs are Rust. A Lisp can live *inside* a Rust program, sharing its values; it can be compiled to C and linked in, so every value crossing over is copied and rebuilt; or it can run *beside* it as a runtime of its own. crius - typed data passed live between running programs - exists to remove that copy, so where a Lisp lives matters more than which Lisp it is.

```mermaid
flowchart LR
    rust(["a Rust program of ours<br/>(crius' shell, a tool)"])
    subgraph inside["Inside the Rust program: its values are Rust values, one runtime"]
        edn["EDN (Extensible Data Notation)<br/><i>leave</i>"]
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
    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827
    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827
    classDef unknown fill:#fef9c3,stroke:#a16207,color:#111827
    class carp,clojure_edn,metacarp,sbcl_coalton,steel learn
    class edn,guile,janet,racket,rust_small_lisps leave
    class prescheme unknown
```

| Lisp | How it runs | Beside Rust | Alive (as seen) | Stance | Why |
|---|---|---|---|---|---|
| **Carp** | compiled to C; no garbage collector, no VM; compiler in Haskell | through-c | v0.6.0 2026-03-28, the first release since 2022-04; last commit 2026-11-04; a few commits a week (seen 2026-12-07) | learn | Closest Lisp to Rust's ground (no GC, ownership), and the author's lead. Learn: ownership inside a Lisp, and a compiler that answers as data. Not adopted: its own README calls it a research project not for anything important yet, it reaches Rust only through C, and logic stays in Rust (practice 21) |
| **Clojure, EDN, Babashka, jank** | the JVM; Babashka a GraalVM native binary; jank on LLVM with C++ interop (alpha) | beside | Babashka v1.13.230 2026-11-19; jank alpha since 2026-01, no releases, last commit 2026-11-27 (seen 2026-12-07) | learn | Learn its data: immutable values, EDN, facts with Datomic; leave the runtime |
| **Metacarp** | self-hosting; emits C, and in its metacarp binary LLVM with a JIT REPL | through-c | created 2026-07-22; v0.0.3 2026-10-24, v0.0.4 being prepared; last push 2026-11-18 (seen 2026-12-07) | learn | A compiler whose model - types, ownership - can be asked as data is exactly what one asks of every tool; learn that shape. Too young and single-authored to build on (its README: not a drop-in replacement) |
| **SBCL with Coalton** | native code with GC | beside | Coalton commits through 2026-12-03, no main release (seen 2026-12-07) | learn | Static types inside a live Lisp image is worth learning; a second runtime, pre-1.0 |
| **Steel** | bytecode VM written in Rust, inside the host process | inside | steel-core 0.8.3 2026-08-20, ~30k recent downloads; last push 2026-11-21; Helix plugin PR #8675 open, not merged (seen 2026-12-07) | learn | The only alive Lisp that lives inside a Rust program, its values Rust values: the first to try if crius' shell wants a Lisp REPL. Not adopted now: one has no shell yet to embed it in, and the measure is not run |
| **Pre-Scheme restoration** | compiled to C | through-c | only the announcement and a first report (2024); quiet in 2026 per a Guile IRC log of 2026-02-14 (seen 2026-12-07) | unknown | State not known yet |
| **EDN (Extensible Data Notation)** | data notation, read by many languages | inside | spec last commit 2014-01-08 (seen 2026-12-07) | leave | by its group (memory: host-runtime): Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime |
| **GNU Guile** | bytecode VM with JIT, GC; written in C and Scheme | through-c | Guile 3.0.12 2026-12-01; Guix 1.5.0 2026-01-22, 33,659 packages on Repology (seen 2026-12-07) | leave | Learn from Guix (guix-system) how one language describes a whole system as values; leave Guile as a language for one: a GC runtime outside Rust |
| **Janet** | bytecode VM with GC, written in C | through-c | v1.43.1 2026-11-23, commit 2026-12-06 (seen 2026-12-07) | leave | Healthy and small, but it brings its own runtime and GC where Steel would live inside Rust |
| **Racket** | on Chez Scheme, native code with GC | beside | v9.3 2026-08-13 (seen 2026-12-07) | leave | Its own runtime; nothing it adds over Steel for the one place a Lisp might fit |
| **Small Lisps in Rust: tulisp, scheme-rs, Ketos, rust_lisp, glisp** | interpreters in the host process | inside | tulisp 0.32.0 2026-10-09, scheme-rs 0.2.0 2026-05-06, both little used; Ketos 2019, rust_lisp 2022, glisp 2019 dormant (seen 2026-12-07) | leave | Steel covers the same place and is far more used; the others are dormant or tiny |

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

## 3. What should be, and what is

**Guix and Nix declare what should be; crius would carry what is; one needs both and a reconciler between them, and none of the three needs a second language for logic.** Guix and NixOS make the whole OS one declared value, evaluated once and built into a store; crius would make the running machine's data live typed values passed between programs. They are two halves: what should be, and what is - and between them a reconciler that asks each owner what is, and acts only where it differs from what should be. Our osctrl units already do this by hand (a condition asked of the fact's owner, an action only when it says no). Guix and Nix put the declared half in one language and make their store the single owner of programs and configuration; the live half - /var, databases, running services - they leave to imperative steps (stateVersion, pg upgrades, herd restart: their own docs). One's direction is a join among owners over mainline Linux: the distro keeps owning packages, systemd the units, each program its data. The strongest case for a Lisp in one is therefore Guile as the language of a Guix-owned system - and it comes only with adopting Guix as the owner, which the join rejects (phone drivers through nonguix, Shepherd instead of systemd, slow pulls; and Nix as owner brings experimental flakes and unsettled governance). Rust-native attempts at the model (Snix, Tvix, Organist, system-manager) are unfinished or still configured in Nix. The declared half can be Rust values checked at compile time (argenv's way), data files read by Rust (lab.toml, conveyor.toml) or systemd drop-ins; the composition Guix does in Scheme is ordinary Rust. What Rust lacks is a live prompt to ask and try the declared value - crius' REPL again. What would overturn it: one choosing to own the whole system as one value, an OS of its own instead of a join; then Guix's model, and its Lisp, is the strongest prior art.

```mermaid
flowchart LR
    subgraph declared["What should be - declared"]
        guix["Guix / NixOS:<br/>the whole OS as one value,<br/>in Guile or Nix; the store owns it"]
        ours["one: each owner's own declaration<br/>(argenv, a package, lab.toml, units)<br/>read by Rust"]
    end
    subgraph live["What is - live"]
        crius["crius: typed values<br/>between running programs"]
        owners["each owner answers:<br/>pacman, systemd, osctrl, postgres"]
    end
    rec{{"a reconciler in Rust:<br/>ask, compare, act only where they differ"}}
    ours --> rec
    owners --> rec
    crius -.-> owners
    guix -. "/var, databases:<br/>left to hand steps" .-> owners
    rec -->|acts through the owner| owners
```

*What to see: Guix and NixOS fill the left box in one language and own it all; one keeps each owner and adds the arrow in the middle - which needs no second language.*

## 4. What was found

1. **Guix and Nix declare what should be; crius would carry what is; one needs both and a reconciler between them, and none of the three needs a second language for logic**
2. **The whole field, 113 Lisps by how they hold memory: four groups are second runtimes; only ISLE (a DSL compiled into Rust) and Steel (a VM inside Rust) live in Rust's world**
3. **In practice no Lisp near Rust has a production user: Steel's main user is an unmerged Helix PR, Carp never shipped a program; Guix and NixOS break on drivers, speed, governance and /var**
4. **Of ten Lisps, only Steel lives inside a Rust program; Carp and Metacarp reach Rust through C, the rest bring their own GC runtime**
5. **The pasted talk was right on Carp and Metacarp's existence and size, wrong on package counts (Guix 33.7k, Nixpkgs 151k), and named a co-author Metacarp does not show**
6. **Of the author's six themes, five are answered by a model or store that can be asked; only a REPL over live values asks for a Lisp, and it is crius' question**

<details><summary>Guix and Nix declare what should be; crius would carry what is; one needs both and a reconciler between them, and none of the three needs a second language for logic</summary>

*Asked:* Weighed seriously: does the Guix/Nix model - the OS as one declared value, Guix in a Lisp - or crius overturn 'logic stays in Rust'?

Guix and NixOS make the whole OS one declared value, evaluated once and built into a store; crius would make the running machine's data live typed values passed between programs. They are two halves: what should be, and what is - and between them a reconciler that asks each owner what is, and acts only where it differs from what should be. Our osctrl units already do this by hand (a condition asked of the fact's owner, an action only when it says no). Guix and Nix put the declared half in one language and make their store the single owner of programs and configuration; the live half - /var, databases, running services - they leave to imperative steps (stateVersion, pg upgrades, herd restart: their own docs). One's direction is a join among owners over mainline Linux: the distro keeps owning packages, systemd the units, each program its data. The strongest case for a Lisp in one is therefore Guile as the language of a Guix-owned system - and it comes only with adopting Guix as the owner, which the join rejects (phone drivers through nonguix, Shepherd instead of systemd, slow pulls; and Nix as owner brings experimental flakes and unsettled governance). Rust-native attempts at the model (Snix, Tvix, Organist, system-manager) are unfinished or still configured in Nix. The declared half can be Rust values checked at compile time (argenv's way), data files read by Rust (lab.toml, conveyor.toml) or systemd drop-ins; the composition Guix does in Scheme is ordinary Rust. What Rust lacks is a live prompt to ask and try the declared value - crius' REPL again. What would overturn it: one choosing to own the whole system as one value, an OS of its own instead of a join; then Guix's model, and its Lisp, is the strongest prior art.

*Material:* [research/lisp/2026-12-07/](../../research/lisp/2026-12-07/)

Ask: `tad q row --id declared-value-and-live-values`

</details>

<details><summary>The whole field, 113 Lisps by how they hold memory: four groups are second runtimes; only ISLE (a DSL compiled into Rust) and Steel (a VM inside Rust) live in Rust's world</summary>

*Asked:* Every Lisp and Lisp-like system: which groups exist, what each takes, who runs it, and which could sit with Rust

113 Lisps and Lisp-like systems read on 2026-12-07 (the census, research/lisp/2026-12-07/census.jsonl; 110 from the survey, 3 weighed together by hand), grouped by how each holds memory - the dimension that decides whether a Lisp can share Rust's values:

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

*Material:* [research/lisp/2026-12-07/](../../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-field-2026-12-07`

</details>

<details><summary>In practice no Lisp near Rust has a production user: Steel's main user is an unmerged Helix PR, Carp never shipped a program; Guix and NixOS break on drivers, speed, governance and /var</summary>

*Asked:* Past versions and stars: what does each candidate take in practice, who runs it, and where did it break for its users?

practice.md. Steel: its main user is Helix PR #8675, open since 2023-10-31 (338 comments) and waiting for a Helix release that has not come since 2025-07-18; beyond it gantz and a few small crates (32 reverse dependencies). No sandbox yet; Rust values cross by clone; the dylib path rests on abi_stable, quiet since 2023. Carp: no production user (Svedäng, 2022: no finished game); commits per year 36, 3, 3, 3, 98 (2022-2026); an ownership-checker hole open since 2020. Metacarp was written for phases as libraries and a fast persistent session, not because the old compiler failed. Guix: run by HPC clusters (UTHSC, Inria); its survey's leavers name maintenance time, missing drivers, slow guix pull, and a core not reliable enough for servers. NixOS: Replit, Mercury, MSF; flakes still experimental upstream, governance shaken three times in two years (core team disbanded 2026-08-07), forks (Lix, Determinate). Datomic at Nubank is the one large production Lisp-family fact store (2,300 databases in 2020; Jepsen 2024: safety holds, in-transaction operations act concurrently). Coalton: a small part of a quantum compiler. Every declared-OS model hands /var - databases, users' data - back to imperative steps.

*Material:* [research/lisp/2026-12-07/](../../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-in-practice-2026-12-07`

</details>

<details><summary>Of ten Lisps, only Steel lives inside a Rust program; Carp and Metacarp reach Rust through C, the rest bring their own GC runtime</summary>

*Asked:* Which Lisps exist that could serve one, how does each run, how would a Rust program of ours hold it, and how alive is it (2026-12-07)?

Ten Lisps read on 2026-12-07 (landscape.md). By how a Rust program would hold them: inside the Rust process - Steel (alive: steel-core 0.8.3, last push 2026-11-21; its Helix plugin PR open, not merged) and small interpreters (tulisp, scheme-rs alive but little used; Ketos, rust_lisp, glisp dormant). Through C - Carp (no GC, inferred static types, ownership tracking; v0.6.0 2026-03-28 after four years without a release; its README: a research project, not for anything important yet), Metacarp (Carp's self-hosting compiler in Carp, ~42,000 lines, v0.0.3, one author, Veit Heller; it answers its model as data: --annotate types, --ownership plan as JSON), Pre-Scheme (state not known), Janet and Guile (each a GC runtime in C). Beside, as a runtime of its own - Clojure (JVM), Babashka, jank (alpha), Racket, SBCL with Coalton (static types, pre-1.0). The author's lead, Carp, is the closest to Rust's ground but the farthest from Rust's process: every typed value crossing into it goes through a C ABI and is rebuilt, which is the copy crius exists to remove. Only an embedded Lisp keeps one runtime and one owner of each value.

*Material:* [research/lisp/2026-12-07/](../../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-landscape-2026-12-07`

</details>

<details><summary>The pasted talk was right on Carp and Metacarp's existence and size, wrong on package counts (Guix 33.7k, Nixpkgs 151k), and named a co-author Metacarp does not show</summary>

*Asked:* Do the claims of the talk the author pasted, which this research leans on, hold against their sources?

checks.md, twelve claims. True: Carp compiles to C with no GC, inferred types, ownership tracking; Metacarp exists, self-hosts, ~42,000 lines, split into phase libraries; Gentoo ~19k packages with official binaries since 2023-12; Clojure has no guaranteed tail calls, recur loops; no mainstream Lisp-native version control. Partly: Metacarp is Veit Heller's (407 of ~430 commits), Erik Svedäng is not among its contributors; Nix compresses (not truncates, per its manual) SHA-256 to 160 bits in 32 Nix32 characters; ecosyste.ms now shows 19.06M packages and 204.2M versions, not 16.08M/191.8M. False, too low: Guix ~20k (Repology 33,659), Nixpkgs ~80k (151,193). The talk is a fair map of the ground; its numbers age, and it adds people.

*Material:* [research/lisp/2026-12-07/](../../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-pasted-claims-checked`

</details>

<details><summary>Of the author's six themes, five are answered by a model or store that can be asked; only a REPL over live values asks for a Lisp, and it is crius' question</summary>

*Asked:* For each theme the author raised - code as data, a REPL, a fact store, references, structural versioning, ids and hashing - does a Lisp answer it, or something else, measured against one's notions and practices?

themes.md. Code as data and asking code without grep: a Lisp makes the shape of code data, but what a name means, its type, who refers to it and what owns what only the compiler knows - even Metacarp answers those through its compiler as JSON. For Rust that model is rust-analyzer, asked through rust-ide-one; argenv already makes one Rust declaration its own contract. A store of facts instead of an ORM, and references between records: the Datomic model (datoms, Datalog, pull) is about the store, not the language; tad keeps our knowledge as typed tables with keys and named queries, and in Rust ascent and differential-dataflow are alive (Cozo dormant since 2024-12, Mentat archived). Versioning by structure: no maintained s-expression VCS exists; Unison stores code by the hash of its tree, difftastic diffs trees, our rows diff per fact. Ids: a content hash for immutable values (Nix: SHA-256 compressed to 160 bits; Unison: SHA3-512), a sequence or chosen key for an entity that stays itself while it changes. A REPL over live values is the one theme where a Lisp is strongest and Rust weakest; in one it belongs to crius' shell, and there an embedded Lisp (Steel) or a typed shell language in Rust (Nushell's model) are the two ways.

*Material:* [research/lisp/2026-12-07/](../../research/lisp/2026-12-07/)

Ask: `tad q row --id lisp-themes-answered`

</details>

## 5. The decision

**Still not yet, on the whole field of 113 Lisps: four memory groups ruled out, no-GC learned; only a Lisp inside crius' Rust shell stays open, Steel first, decided by a measure** (`2026-12-07-not-yet-on-the-whole-field-steel-first-in-crius`, 2026-12-07, replacing `2026-12-07-no-lisp-for-logic-steel-first-if-crius-wants-one`)

One takes no Lisp now, and its logic stays in Rust. The decision rests on the whole field - 113 Lisps grouped by how they hold memory - and rules out four of the five groups for one:

- **gc-native** (30), **own-vm** (23), **host-runtime** (28): each brings a second runtime that owns our values beside Rust's, so every value has two owners and crosses a boundary. What they teach (Clojure's immutable values and EDN, Datomic's facts, Guix's declared system, Coalton's types in a live image) is taken as ideas, without the runtime.
- **interpreter** (20): a foreign dependency for one feature; the ones written in Rust are dormant or barely used.
- **no-gc** (12): learned, not adopted - closest to Rust's ground, but each reaches Rust through C, brings a second type system for the same values, and only OpenGOAL and ISLE have production users.

One place stays open: **a Lisp embedded in crius' Rust shell**, sharing its values - Steel first, decided by the measure lisp-measure-repl-in-crius-shell (schemesh and scsh read first). What Steel would take: pin 0.8.x in process, register our types by value, no dylib path, our own sandbox. A second shape is noted, not chosen: a Lisp syntax compiled into Rust at build time, as Cranelift's ISLE does - weighed only if a tool of ours needs a DSL.

Guix's model - the OS as one declared value, with extensions and generations - is learned; its Lisp is not adopted, because it replaces the distro's owners instead of joining them, and like every declared-OS model it hands /var back to hand steps. How a script says what it needs is answered apart (decision 2026-12-07-needs-declared-once-made-true-by-their-owners), not by a scripting Lisp.

*Why.* The author asked that the decision rest on the whole field, grouped by what matters (his turn of 2026-12-07). The census counted 113 Lisps: only six run inside a Rust process, four alive, and only Steel has a user of note - Helix's plugin PR, open since 2023-10-31 and waiting on a Helix release (none since 2025-07-18); it has no sandbox and values cross by clone. Carp, the brief's first candidate, had 3 commits a year from 2023 to 2025 and an ownership-checker hole open since 2020; Metacarp is one author's work. Guix's leavers name maintenance time, drivers and slow pulls; NixOS keeps flakes experimental and lost its core team (2026-08-07). The only Lisp in production inside Rust's world is ISLE, a build-time DSL. Nothing in one needs a Lisp yet; the one place that might is crius' REPL, which does not exist.

<details><summary>What was weighed and not chosen</summary>

- **Carp or Metacarp as one's systems language** - no production user, the C boundary, a second type system for Rust's values; learned, watched (lisp-look-again).
- **Guix and Guile as one's language and model** - replaces pacman and systemd instead of joining them; Shepherd, nonguix for firmware, slow pulls; the model is learned.
- **Clojure with Datomic** - the JVM and a closed product; the data model (datoms, history) is taken into tad and Rust (question a-store-of-facts-for-one).
- **A scripting Lisp (Janet, Fennel, Babashka, Gauche, Zuo)** - a script's trouble is that it cannot declare its needs, which no language fixes; answered by declared needs and their owners.
- **schemesh or scsh as crius' shell** - a Chez or Scheme 48 runtime under the shell; read as prior art for the REPL.
- **A Lisp compiled into Rust (rlisp, ISLE's way)** - rlisp is a weekend project, ISLE made for one job; noted for when a DSL is wanted.
- **S-expressions as one's data notation (lexpr, canonical s-expressions, EDN)** - tad's rows and JSON already carry our data; no gain found.
- **Yes, a Lisp now** - nothing in one needs it yet, and a second language splits code, tools and reviewers (practice 21).

</details>

*Binds:* one-research; crius when it starts; any tool of ours tempted by an embedded language.

*Still uncertain.* Some of the census was not read on the day (Scopes, Cakelisp, newLISP did not answer), licences left empty were not checked, and a group's ruling stands for the rows not weighed one by one. Steel has no sandbox yet and has not reached 1.0.

<details><summary>Every ruling on a group, and why</summary>

| By | Group | Ruled | Why |
|---|---|---|---|
| memory | no-gc | learn | Closest to Rust's ground (no collector, no VM, often ownership), and Metacarp shows a compiler answering its model as data; but every one reaches Rust only through C, brings a second type system for the same values, and none has a production user (Carp: 3 commits a year 2023-2025, an ownership-checker hole open since 2020) |
| memory | gc-native | leave | A second runtime with its own collector beside our Rust programs: each value would have two owners and cross a boundary; mature and fast (SBCL runs Hacker News) but for a world that is not ours |
| memory | host-runtime | leave | Lives on another platform's runtime - the JVM, JS, Lua, BEAM, Python, Go, Dart - none of which is ours; their gift (Clojure's immutable values, Datomic's facts) is a data model, taken without the runtime |
| memory | interpreter | leave | A small interpreter in C or Go is a foreign dependency for one feature; those written in Rust are dormant or barely used where Steel covers the place |
| memory | own-vm | leave | A bytecode VM with its own heap, usually in C: the same second runtime; only a VM living inside a Rust process (Steel) keeps one owner, and it is weighed on its own |
| purpose | configuration-and-os | learn | Guix shows a whole system as one declared value in one language; learn the model (desired state, extensions, generations); do not adopt the language: it replaces the distro's owners instead of joining them, and leaves /var to hand steps like every model |
| purpose | data-and-facts | learn | Facts, history, Datalog and pull are the model the author asks for instead of an ORM; take it into tad and Rust (question a-store-of-facts-for-one) |
| purpose | embedded-in-host | learn | The one place a Lisp may earn its keep in one: a REPL inside crius' Rust shell over live typed values - if a host is Rust, the Lisp shares its values |
| purpose | proof-and-types | learn | Static types inside a live Lisp (Coalton, Typed Racket, Shen) is the idea a Rust REPL lacks; learn, no runtime of theirs |
| purpose | systems | learn | Systems Lisps (Carp, Pre-Scheme, Scopes) prove a Lisp can be low-level; Rust already is ours there, with the users and the tools |
| purpose | general | leave | A second general-purpose language beside Rust splits our code, tools and reviewers in two (practice 21) |
| purpose | scripting | leave | A script is not at home because no language is: the need it cannot declare is answered by declared needs and their owners (question a-script-that-declares-its-needs), not by a scripting Lisp |
| purpose | teaching-and-research | leave | Teaching and research systems: read when an idea needs them, never a dependency |

Ask: `tad q rulings --question a-lisp-for-one`

</details>

## 6. Next, and what proves each done

| Step | Waits on | Proof |
|---|---|---|
| The measure that decides a Lisp: in crius' first shell, a REPL over a typed value received live from another program - Steel embedded vs a typed command language in Rust | crius' first Rust shell (crius is the author's direction for later; it starts on his word) | test still to write, in crius' repository, in Rust: a typed value sent by one running program is read and changed from the shell's REPL and handed on, with no text in between; run once with Steel embedded and once with a typed command language in Rust; fails until the shell exists |
| Look at the Lisps again by 2027-06: Metacarp as Carp's compiler, Steel at 1.0 or in Helix, Pre-Scheme's state | - | a new landscape research row about a-lisp-for-one that supersedes lisp-landscape-2026-12-07, with its sources read that day |

No test is written yet: the measure needs crius' first shell, which does not exist; its test is that step's proof. Ask: `tad q next --about a-lisp-for-one`

## 7. Where it came from

*The author, 2026-12-07T04:18:56+01:00:* "about lisps. lets research lisps. im thinking of carp that is both lisp and rust goodies. but again all for consideration. and here is a bunch of points to consider for the ecosystem in that research. it has a bunch of good points on code as data, lisps as data, datomic and so on. i think it makes sense to make it another research in one-research or how was the repo named, rendered from ikb as always, with infographics where it will be fitting. [Then he pasted a talk with another AI assistant. His questions in it,  ..." (`tad q row --id 2026-12-07-041856`)

*The author, 2026-12-07T04:45:11+01:00:* "the research feels a bit shallow. another tension and resolution to add is resoning about scripts. scripts are considered one-offs when in reality most of the os setup is done with them, yet no scripting language has a proper os state regards, like a package system integration. i mean we write a script in bash and we call cli'es of abc, bcd, blabla, yet the script cannot guarantee and require as a dependency and satisfy them as a dependency because shells are not "at home" even when they are used with one specific  ..." (`tad q row --id 2026-12-07-044511`)

*The author, 2026-12-07T04:58:12+01:00:* "about research. it should not take any tools from the transcript as the only ones, it should form its own full list of similar tools sorted into tables, like (for example one of) lisps with no gc and vm overhead and so on the rest of them by purposes, structure, application, maturity and so on (again not these fields specifically, its expamples to understand the gist and figureout the best fitting groups and so on) [relayed by the Top coordinator on 2026-12-07; the moment is when this session received it]" (`tad q row --id 2026-12-07-045812`)

<details><summary>The 55 sources, each with what was taken and the day it was read</summary>

- [argenv README](https://github.com/argenv-opencommons/argenv) - Read 2026-12-07: one Rust declaration is at once a program's contract entry, its typed accessor and a compile-checked symbol, so the published contract cannot drift from the code
- [awesome-lisp-languages](https://github.com/dundalek/awesome-lisp-languages) - Read 2026-12-07 (last push 2026-06-25): the list of Lisp dialects the census started from
- [Babashka and jank](https://jank-lang.org/blog/2026-03-06-great-start/) - Read 2026-12-07: Babashka v1.13.230 2026-11-19 (github.com/babashka/babashka); jank, Clojure on LLVM with C++ interop, alpha since 2026-01, no releases, last commit 2026-11-27
- [bootc filesystem](https://github.com/bootc-dev/bootc/blob/main/docs/src/bootc-filesystem.7.md) - Read 2026-12-07: /etc 3-way merged; /var content unpacked only from the initial image; tmpfiles.d is the fix
- [Carp master: commits per year (GitHub search API)](https://github.com/carp-lang/Carp/commits/master) - Counted 2026-12-07: 2022 36, 2023 3, 2024 3, 2025 3, 2026 98
- [Carp README](https://github.com/carp-lang/Carp) - Read 2026-12-07: Lisp compiled to C; no garbage collector or VM; inferred static types; ownership tracking; REPL; warns it is a research project not for anything important yet; compiler in Haskell; last commit on master 2026-11-04
- [Carp v0.6.0 release](https://github.com/carp-lang/Carp/releases/tag/v0.6.0) - Read 2026-12-07: v0.6.0 published 2026-03-28, the first release since v0.5.5 (2022-04)
- [Clojure reference: special forms](https://clojure.org/reference/special_forms) - Read 2026-12-07: no tail-call optimization; recur is the only non-stack-consuming looping construct
- [Coalton README; Coalton in the quilc quantum compiler](https://coalton-lang.github.io/20220906-quantum-compiler/) - Read 2026-12-07: 'used in production to build defense and quantum computing software'; discrete compilation in quilc, credited to HRL's quantum group
- [CozoDB and Mozilla Mentat repositories](https://github.com/cozodb/cozo) - Read 2026-12-07: Cozo's last commit 2024-12-04 (dormant); mozilla/mentat archived, last push 2018
- [ISLE (Cranelift)](https://github.com/bytecodealliance/wasmtime/tree/main/cranelift/isle) - Read 2026-12-07 (cranelift-isle 0.139.0-rc.1 2026-12-05): a typed s-expression term-rewriting language compiled into Rust for Cranelift's instruction selection
- [DataScript and Datahike](https://github.com/tonsky/datascript) - Read 2026-12-07: DataScript 1.8.1 2026-08-15; Datahike (github.com/replikativ/datahike) tagged 2026-12-07
- [Datomic is Free](https://blog.datomic.com/2023/04/datomic-is-free.html) - read 2026-12-02: on 2023-04-27 Datomic binaries were released under Apache 2.0 without fees; the source is not open; development continues at Nubank.
- [difftastic](https://github.com/Wilfred/difftastic) - Read 2026-12-07: a structural diff over tree-sitter syntax trees; 0.72.0 2026-10-29; no maintained diff specific to s-expressions found besides
- [ecosyste.ms packages](https://packages.ecosyste.ms/) - Read 2026-12-07: 19,063,249 packages, 204,151,729 versions, 134 registries
- [Gentoo goes binary](https://www.gentoo.org/news/2023/12/29/Gentoo-binary.html) - Read 2026-12-07: official binary packages announced 2023-12-29; packages.gentoo.org shows 19,432 packages
- [GNU Guile and Guix release directories](https://ftp.gnu.org/gnu/guile/) - Read 2026-12-07: Guile 3.0.12 dated 2026-12-01; Guix 1.5.0 dated 2026-01-22 (ftp.gnu.org/gnu/guix)
- [GNU Guix manual: Using the Configuration System](https://guix.gnu.org/manual/en/html_node/Using-the-Configuration-System.html) - read 2026-12-02: the operating system is configured by one operating-system declaration passed to guix system; manual version 1.5.0.
- [Guix-HPC Activity Report 2025](https://hpc.guix.info/blog/2026/02/guix-hpc-activity-report-2025/) - Read 2026-12-07: UTHSC Octopus cluster, Inria PlaFRIM and Grid'5000; LUMI, MeluXina, Vega run guix pack or Apptainer instead; administrators resist a root daemon
- [Guix user and contributor survey 2024: results part 1](https://guix.gnu.org/en/blog/2025/guix-user-and-contributor-survey-2024-the-results-part-1/) - Read 2026-12-07: ~900 answers, 83 who stopped: maintenance time, missing drivers and proprietary software, slow guix pull, core not reliable enough for a server (shepherd, logging, rollback), contribution flow
- [Helix discussion 3806: why Scheme for plugins](https://github.com/helix-editor/helix/discussions/3806#discussioncomment-6686976) - Read 2026-12-07: Scheme is small enough that 'we can own the compiler and the VM'; WASM means a huge ABI with no cross-language memory layout; compiled plugins force Rust and long compiles
- [Helix releases and PR 8675 comments](https://github.com/helix-editor/helix/releases) - Read 2026-12-07: last release 25.07.1 (2025-07-18); archseer 2026-06-10: cut a release then land #8675; workspace trust v2 merged 2026-06-20; no sandbox yet (pascalkuthe 2023-12-07)
- [Helix PR 8675: Add Steel as an optional plugin system](https://github.com/helix-editor/helix/pull/8675) - Read 2026-12-07: open, not merged, updated 2026-12-04
- [Hacker News now runs on SBCL](https://lisp-journey.gitlab.io/blog/hacker-news-now-runs-on-top-of-common-lisp) - Read 2026-12-07: Arc moved from Racket to SBCL (Clarc) in 2024 for speed and multiple cores
- [Janet](https://github.com/janet-lang/janet) - Read 2026-12-07: a small Lisp, bytecode VM with GC, written in C, embedded through a C API; PEG built in; v1.43.1 2026-11-23, commit 2026-12-06; MIT
- [Jepsen: Datomic Pro 1.0.7075](https://jepsen.io/analyses/datomic-pro-1.0.7075) - Read 2026-12-07: core safety claims hold; operations inside one transaction act as if concurrent; ~94M users at Nubank, Datomic the system of record for almost all products
- [Census of every Lisp and Lisp-like system (110 rows, JSON Lines)](https://github.com/grenudi/one-research/blob/main/research/lisp/2026-12-07/census.jsonl) - Read 2026-12-07: 110 Lisps with lineage, memory, host, typing, purpose, maturity, last release or commit, named users; dates from the GitHub, GitLab, Codeberg, crates.io APIs and GNU ftp listings; 'not read' where none was read
- [Metacarp (blog post)](https://github.com/hellerve/blog/blob/master/posts/Metacarp.md) - Read 2026-12-07: Veit Heller announces Metacarp, 2026-09-12; Erik Svedäng is not named
- [Metacarp README](https://github.com/cyberwitchery/metacarp) - Read 2026-12-07: a self-hosting Carp compiler written in Carp, ~42,000 lines; byte-identical self-rebuild, 154 reference tests; C, LLVM and a JIT REPL; --annotate prints inferred types, --ownership the move/borrow/delete plan as JSON, --library a C unit without main; not a drop-in replacement; created 2026-07-22, v0.0.3 2026-10-24, last push 2026-11-18, MIT; hellerve 407 commits, others under 10
- [Nix experimental-features.cc on master; Determinate Nix 3.0 thread](https://github.com/NixOS/nix/blob/master/src/libutil/experimental-features.cc) - Read 2026-12-07: Xp::Flakes still experimental upstream; Determinate Nix 3.0 (2025-03) declared flakes stable on its own
- [Nix manual: Store path specification](https://nix.dev/manual/nix/latest/protocols/store-path) - Read 2026-12-07: a store path's digest is the SHA-256 hash compressed to 160 bits, in Nix32 (32 characters)
- [NixOS postgresql module docs; system.stateVersion](https://github.com/NixOS/nixpkgs/blob/master/nixos/modules/services/databases/postgresql.md) - Read 2026-12-07: major upgrades 'require a downtime and a few imperative steps'; stateVersion pins state formats and must not change after install, or data may be lost
- [The Nixpkgs core team has disbanded](https://discourse.nixos.org/t/the-nixpkgs-core-team-has-disbanded/79413) - Read 2026-12-07: 2026-08-07, after ten months; the Steering Committee 'lacks a native instinct for the delegation envisioned by the constitution'
- [Nubank: Welcoming Cognitect](https://building.nu.com/welcoming-cognitect-nubank/) - Read 2026-12-07: ~600 engineers, 2.7M lines of Clojure, 500 services, 2,300 Datomic databases
- [Nushell contributor book: Plugin protocol reference](https://www.nushell.sh/contributor-book/plugin_protocol_reference.html) - read 2026-12-02: plugins speak JSON or MsgPack over stdio (optional local socket), exchange Hello, Call, CallResponse and PipelineData with signatures; protocol versions must be semver-compatible.
- [osctrl-arch: README first start, and PR 6 osctrl.target](https://github.com/grenudi/osctrl-arch/pull/6) - Read 2026-12-07: main's README first start is eleven hand-run commands; open PR 6 turns each into a systemd oneshot unit that skips what is done (ConditionPathExists, ExecCondition asking osctrl-cli-db), osctrl.target as one switch; proven in a clean Arch container
- [Pre-Scheme restoration](https://prescheme.org/) - Read 2026-12-07: only the announcement and the first report (2024); a Guile IRC log of 2026-02-14 says public activity is quiet; current state not known
- [r7rs-benchmarks (ecraven)](https://github.com/ecraven/r7rs-benchmarks) - Read 2026-12-07 (last push 2026-02-03): the Scheme implementations benchmarked
- [Racket and Coalton repositories](https://github.com/coalton-lang/coalton) - Read 2026-12-07: Racket v9.3 2026-08-13 on Chez Scheme; Coalton, Hindley-Milner types with type classes on Common Lisp, commits through 2026-12-03, no main release
- [Replit: tvix-store](https://frontier.replit.com/tvix-store/) - Read 2026-12-07: a ~6 TB Nix store for all user containers, 1.2 TB compressed, served by tvix-store over FUSE
- [Repology: GNU Guix, nix_unstable and Gentoo repositories](https://repology.org/repository/gnuguix) - Read 2026-12-07: Guix 33,659 packages (32,207 projects); nix_unstable 151,193 packages (121,273 projects); Gentoo 31,749 packages (18,114 projects)
- [Datalog in Rust: ascent, datafrog, crepe, differential-dataflow](https://github.com/s-arash/ascent) - Read 2026-12-07: ascent push 2026-11-26 (0.8.1); datafrog 2.0.1 2026-10; crepe 0.2.0 2025-12; differential-dataflow push 2026-12-07
- [crates.io: tulisp, scheme-rs, ketos, rust_lisp, glisp](https://crates.io/crates/tulisp) - Read 2026-12-07: tulisp 0.32.0 2026-10-09 and scheme-rs 0.2.0 2026-05-06 alive but little used; ketos (2019-12), rust_lisp (2022-12), glisp (2019-03) dormant
- [schemedoc implementation-metadata](https://github.com/schemedoc/implementation-metadata) - Read 2026-12-07 (last push 2024-11-29): about 150 Scheme implementation names
- [schemesh](https://github.com/cosmos72/schemesh) - Read 2026-12-07 (v1.0.3 2026-11-28): an interactive Unix shell fused with a Chez Scheme REPL
- [Carp with Erik Svedäng (Serokell interview)](https://serokell.io/blog/carp-with-erik-svedang) - Read 2026-12-07: 'I have not yet made an actual finished game with Carp'; mentions an unpublished LLVM compiler
- [Snix: about](https://snix.dev/about/) - Read 2026-12-07: a Rust Nix (fork of Tvix, 2025), no full-featured drop-in replacement yet, no stable API; commits through 2026-12-04
- [Steel book: embedding values; reverse dependencies](https://crates.io/crates/steel-core/reverse_dependencies) - Read 2026-12-07: 32 reverse dependencies (gantz, scooter-core, small crates); values cross by clone ('functions that take self must take by value'); dylibs via abi_stable, last released 2023-10-12
- [Steel: an embeddable Scheme in Rust](https://github.com/mattwparas/steel) - Read 2026-12-07: Scheme with a bytecode VM written in Rust, embedded in Rust programs with Rust functions and types registered; REPL; steel-core 0.8.3 on crates.io 2026-08-20, ~30k recent downloads; last push 2026-11-21
- [numtide system-manager](https://github.com/numtide/system-manager) - Read 2026-12-07: NixOS modules (packages, /etc files) applied on Ubuntu or Debian; other distros only with allowAnyDistro, unsupported; existing files block activation; pushed 2026-12-07
- [The big idea - Unison docs](https://www.unison-lang.org/docs/the-big-idea/) - read 2026-12-02: each definition is identified by a 512-bit SHA3 hash of its syntax tree with dependencies replaced by hashes; names are separately stored metadata; parse/typecheck cache is never invalidated; concedes the existing text-tool ecosystem is given up.
- [Unison releases](https://github.com/unisonweb/unison/releases) - Read 2026-12-07: release 2.0.2 on 2026-11-22
- [End of my NixOS](https://karl-voit.at/2025/08/30/end-of-my-nixos/) - Read 2026-12-07: NumPy shells broken by upgrades; a firmware boot loop where 'the Nix rollbacks are worth nothing'; outdated docs
- [List of Lisp-family programming languages](https://en.wikipedia.org/wiki/List_of_Lisp-family_programming_languages) - Read 2026-12-07 via the API: Lisp dialects, historical ones included
- [What is XTDB](https://docs.xtdb.com/intro/what-is-xtdb.html) - read 2026-12-02: SQL database with automatic system-time and valid-time versioning, dynamic tables, Arrow columnar storage on object stores, JVM, single-writer transaction processing.

</details>

