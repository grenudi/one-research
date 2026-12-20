# The composed pages

*Each page here is the answer of one query, written down whole from the rows of this base - never by hand. The pages one per table are made on demand, not kept: `tad render` writes them into docs/ (or ask `tad q`). The front page for any reader is [OVERVIEW.md](../../OVERVIEW.md).*

| Page | What it holds | Subject | Query |
|---|---|---|---|
| [OVERVIEW](../../OVERVIEW.md) | The whole probing as one document for any reader - plain words and the world first, details folded, diagrams | `one` | `tad q overview` |
| [a-program-composition](a-program-composition.md) | A program's composition: one Rust function through 21 layers to the CPU, 18 languages by the layer they join, syntax as a view, the idea layers above | `a-program-composition` | `tad q a-program-composition` |
| [a-programs-surface](a-programs-surface.md) | A program's surface: 62 surfaces by what crosses and when, how each is contracted, 32 systems that tried, the decision and its failing tests | `a-programs-surface` | `tad q a-programs-surface` |
| [actors](actors.md) | Every program an actor with declared inputs: 25 systems by what isolates a program and when an input is swapped, the decision and its failing test | `every-program-an-actor-with-declared-inputs` | `tad q actors` |
| [altering-lowering-chain](altering-lowering-chain.md) | Altering the lowering chain with Rust: 18 hooks into 11 stages by channel and what each writes, one alteration per open stage counted, Oxur's round trip, the decisions and the failing test | `altering-lowering-chain` | `tad q altering-lowering-chain` |
| [clojure-lowering-chain](clojure-lowering-chain.md) | Clojure and the JVM seen through our lowering chain: whether Clojure writes itself (19k Clojure over 43k Java), its 5 layers and the JVM's 6 printed for one function with how a program reaches each, the JVM's doors (JVMCI gone in JDK 27), dialects, OpenJDK's 9.6M lines, Hickey on Clojure in Clojure, and what carries to The ONE | `clojure-lowering-chain` | `tad q clojure-lowering-chain` |
| [concepts/lens](concepts/lens.md) | The lens: join where a shape is made, keep it as live data, draw text only when someone looks - what it is, as the world knows it, the decisions it rests on, where it was first used, the author's words | `lens-into-lowering-chain` | `tad q concept` |
| [concepts/nini](concepts/nini.md) | nini, name is not identity: a thing is its id and nothing relies on a name; a name is a convenient, reliable way to reach the id | `name-is-not-identity` | `tad q concept` |
| [event-based-model](event-based-model.md) | The event-based model: a change told to all it affects with who, when and why; 40 ways a change reaches others, the decision as amended | `event-based-model` | `tad q event-based-model` |
| [event-lisps-and-layers](event-lisps-and-layers.md) | Event Lisps and the shared layers: 14 Lisps by how deep their events go and which layer they share, 16 paths to the missing hardware | `event-lisps-and-layers` | `tad q event-lisps-and-layers` |
| [github-as-a-mirror](github-as-a-mirror.md) | GitHub as a mirror: checks and merges run here - a lock per repository, the merged tree checked in a fresh worktree, the commit says so - 30 days of our CI counted, the decisions and the failing test | `github-as-a-mirror` | `tad q github-as-a-mirror` |
| [graph-in-lowering-chain](graph-in-lowering-chain.md) | The graph in the lowering chain: seven graphs from Cargo to the linker placed at their steps, which a Rust program holds live, the rhizome's graph smeared across them, the pipeline taken in as cuttings and prebuilt crates, the decisions and the failing test | `graph-in-lowering-chain` | `tad q graph-in-lowering-chain` |
| [hardware-aware-rust](hardware-aware-rust.md) | Hardware-aware Rust: ports and adapters over hardware capabilities, 33 ways a program meets its hardware, the lowering chain, the decision | `hardware-aware-rust` | `tad q hardware-aware-rust` |
| [how-is/clojure-jvm-lowering-pipeline](how-is/clojure-jvm-lowering-pipeline.md) | How Clojure runs on the JVM, stage by stage: Clojure's compiler (reader, macros, analyzer, bytecode) and the JVM (loading and verifying, interpreter, JIT tiers C1 and C2, deoptimization, heap and collector), each with its graph, how a program reaches in, and the Rust stage it parallels - from the same rows as the Rust page | `clojure-lowering-chain` | `tad q clojure-jvm-lowering-pipeline` |
| [how-is/compilation-lowering-pipeline](how-is/compilation-lowering-pipeline.md) | How Rust compiles: the lowering pipeline from Cargo's plan through rustc's front end, MIR and LLVM to the linker, with rust-analyzer beside - each stage and step in plain words, exact names and where each lives, every abbreviation, diagrams | `graph-in-lowering-chain` | `tad q compilation-lowering-pipeline` |
| [idea-koyaanisqatsi](idea-koyaanisqatsi.md) | Koyaanisqatsi, software out of balance: 13 symptoms of bloat with evidence and a measure here, the thesis and counter-thesis, the decision amended | `idea-koyaanisqatsi` | `tad q idea-koyaanisqatsi` |
| [kernel-names-spelled-out](kernel-names-spelled-out.md) | A kernel driver's names spelled out under the agents' frame: the frame drawn as the questions a name answers, the boundary kept, the code before and after side by side, the measures as bars; the same machine code, proven on the host | `kernel-names-spelled-out` | `tad q kernel-names-spelled-out` |
| [lens-into-lowering-chain](lens-into-lowering-chain.md) | The lens into the lowering chain: where an editor and rust-analyzer's tree-maker become one Rust program, measured - today's seam beside the lens, the places weighed, prior work, the word, the decisions and the failing test | `lens-into-lowering-chain` | `tad q lens-into-lowering-chain` |
| [lisp](lisp.md) | A Lisp for one: the field of Lisps by group, how the nearest would sit beside Rust, the decision (not yet) and its measure | `a-lisp-for-one` | `tad q lisp` |
| [name-is-not-identity](name-is-not-identity.md) | nini for directories: a thing is its id, a name how you reach it - ids as counters in a hash map, nini.edn per directory, a command and a navigator over one core, what argenv is asked, the decisions and the failing test | `name-is-not-identity` | `tad q name-is-not-identity` |
| [needs](needs.md) | What a script needs: 136 tools by who makes a need true, the decision (declared once in Rust, made true by each fact's owner) | `a-script-that-declares-its-needs` | `tad q needs` |
| [os-data](os-data.md) | The OS described as data: tad rows, one Rust crate per owner (render, read live, check), drift a query, the field of formats and engines | `the-os-described-as-data` | `tad q os-data` |
| [racket-and-drracket](racket-and-drracket.md) | Racket, DrRacket and Scribble seen from where we stand: Racket's 5 layers and Chez's 5 printed for one add with how a program reaches each, Racket among 14 Lisps, why it is slow (start-up and Check Syntax timed, causes by nature), 19 DrRacket features with 13 screenshots (3 on Scribble's own code), Scribble beside tad in 13 aspects, the decision (Racket's ideas, not Racket) and its failing test | `racket-and-drracket` | `tad q racket-and-drracket` |
| [the-tree-of-needs](the-tree-of-needs.md) | The tree of needs: every need a program has as one tree, what provides each here and how many duplicate it, the decision and its failing test | `the-tree-of-needs` | `tad q the-tree-of-needs` |
| [there-is-no-one-offs](there-is-no-one-offs.md) | There are no one-offs: 27 of ours with what each cost later and who paid, the world's debt and drift, the decision and its failing test | `there-is-no-one-offs` | `tad q there-is-no-one-offs` |
| [ways](ways.md) | The six findings proposed for the ways agents and people learn from, each change with the text now beside the text proposed | `one` | `tad q ways` |

## The folders

A page sits at the top here when it answers one of our questions; a kind of page that is not an answer has its own folder (decision `2026-12-08-composed-pages-may-have-a-folder`).

| Folder | What its pages are | Pages |
|---|---|---|
| `concepts/` | A concept of ours, one page each - what it is, where it came from, the decisions it rests on - composed from the same rows as the research it came out of | 2 |
| `how-is/` | How a thing of the world works - the Rust compilation pipeline, say - in plain words with exact names and where each lives; a research page draws on it by link and by the same rows | 2 |

## How a page is made and kept

A composed page is a row of `composed_pages` (`ikb composed-page --page docs/composed/NAME.md --query NAME --about SUBJECT --brief ...`) and a named query, `queries/NAME.sql`, whose `md` column is the page in order. `sh bin/compose-pages.sh` writes every page from its query; CI runs it after `tad render` and fails when a page is not what its query writes, so a page is renewed in the same change as the rows it is made of. How the pages are laid out and why: decision `2026-12-07-composed-pages-are-rows-and-checked` (`tad q row --id 2026-12-07-composed-pages-are-rows-and-checked`).

