# The lens into the lowering chain: one Rust program, one shape

**The question.** A program's source is a shape: words in order, and relations between them - this name is that function, this block belongs to that loop. A text file throws the relations away and keeps a long string; every tool that needs them parses the string again. Today an editor and the tool that understands Rust (rust-analyzer) are two programs that send each other text over a protocol (LSP): the shape lives on one side, text crosses between. The author asks for the other way, which he calls a lens: join where the shape is made, keep the shape as live data, and draw text only when someone looks.

**The answer.** Join at rust-analyzer's syntax tree, which keeps every character (comments and spaces too) and can re-shape only the part an edit touched. We linked it into one small Rust program and edited a real 890-line file of ours in memory: typing one letter rebuilt one token out of 16,095 pieces, typing a statement rebuilt its block, a rename made in the tree itself rebuilt 6 pieces, and no byte went to or from a file between edit and shape. rust-analyzer's next layer, which knows names and types, links into the same program too and answered a type before and after an edit - but it still wants the whole text after every keystroke and builds its own copy of the tree. That is the one seam left inside.

**What comes next.** Build the editor core whose document is the tree, not text. Ask rust-analyzer (on the author's go) whether its database could take the editor's tree instead of the text; until it does, one test fails on purpose: the analysis must hold the editor's own tree. The compiler (rustc) still reads files; our program writes one only when the program is built.

---

*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q lens-into-lowering-chain`) - 3 findings, 3 decisions, 3 steps ahead, 25 sources each read on the day it names. It builds on [altering the lowering chain](altering-lowering-chain.md) (where a Rust program can enter the chain) and [a program's composition](a-program-composition.md) (the lossless tree held, a skin measured).*

*The word.* **The lens (a way of working)** - Join where a shape is made instead of taking what is thrown out at the end: the shape (parts, order, relations) is the truth, kept as live data; a representation (text, a file) is a projection made at the moment someone looks, and nothing relies on it. First case: an editor and rust-analyzer's tree-maker as one Rust program, sharing the tree both ways (decision 2026-12-08-the-lens-joins-at-rust-analyzers-tree). Not Boomerang's lenses, Haskell's optics, Cambria's lenses or LSP's CodeLens (decision 2026-12-08-lens-names-a-way-of-working). The concept on its own page: [concepts/lens.md](concepts/lens.md).

## 1. Today's seam, and the lens

On the left, how an editor and rust-analyzer work today: two programs, text crossing between them. On the right, the lens as measured here: one Rust program whose document is the tree; text is drawn from it, and a file is written only for the compiler. The dotted arrow is the seam still left inside: rust-analyzer's analysis links into the same program, but takes the whole text.

```mermaid
flowchart LR
    subgraph today["Today: two programs, text between them"]
        direction TB
        e1["editor<br/>a text buffer"] -- "text and text diffs, over LSP" --> r1["rust-analyzer, its own process<br/>text, then its own tree, then names and types"]
        r1 -- "answers as text and ranges" --> e1
    end
    subgraph lens["The lens: one Rust program, one shape"]
        direction TB
        k["a keystroke or a typed edit"] --> t["the tree: ra_ap_syntax, lossless<br/>the editor's document"]
        t -- "re-shapes only what was touched" --> t
        t -- "drawn when someone looks" --> p["text on screen, a projection"]
        t -. "today the whole text: the seam left" .-> a["analysis: ra_ap_ide, in-process<br/>names and types"]
        t -- "written only when the chain runs" --> f["a file, for rustc"]
    end
    today ~~~ lens
    classDef seam fill:#f6d0d0,stroke:#b71c1c,color:#000
    classDef shape fill:#cdeccd,stroke:#2e7d32,color:#000
    class e1,r1 seam
    class t shape
```

*What to see: on the left the shape lives in one program and text crosses; on the right nothing crosses between an edit and the shape - the kernel counted no byte read or written while the tree was edited - and the one dotted arrow is what comes next.*

## 2. What was found

1. **Only rust-analyzer's lossless tree joins today: held and edited in our program, a letter re-shapes 1 token of 16095, no byte crosses; its analysis links in-process but takes the whole text**
2. **MPS, Hazel and Interlisp SEdit edit the shape itself, each for a language of its own; Roslyn, IntelliJ, CodeMirror, Zed and rust-analyzer share a tree in one program but text stays the input**
3. **"Lens" already means Boomerang's get/put, Haskell's optics, Cambria's schema lenses and LSP's CodeLens; projection fits the drawn text, not the way of working**

<details><summary>Only rust-analyzer's lossless tree joins today: held and edited in our program, a letter re-shapes 1 token of 16095, no byte crosses; its analysis links in-process but takes the whole text</summary>

*Asked:* For each place Rust code becomes a tree, can our Rust program link it in, and what does it hold - measured with an editor core that holds the tree and edits it?

Measured 2026-12-08 on grig (Arch rust 1.100.1, stable) with rust-analyzer's crates 0.0.370 from crates.io, on one of our own files (rust-ide-one a3fcb00 src/broker.rs, 890 lines, 32506 bytes); every count is in runs.txt.

1. ra_ap_syntax - the lossless tree (rowan), linked into our program: the file is read once and the first shape made in 2.7 ms (16095 elements). After that every edit goes to the tree in memory: a letter typed at the end of a name made 4 of 16095 elements anew and re-lexed 1 token of 14 bytes (0.04% of the file), 0.1 ms; a statement typed into a small body re-shaped its STMT_LIST (95 bytes, 0.29%); the same statement into fn tick re-shaped the enclosing impl's ASSOC_ITEM_LIST (11957 bytes, 37%) - the reparsers pick the unit, a token or a {} block; an unbalanced brace falls back to the whole file (100%, 3.2 ms). A typed edit through SyntaxEditor (fn route's name node replaced) made 6 elements anew and 1 token. Every result was the same tree a full parse of the edited text gives. The kernel counted no byte written and no read but the looks at /proc/self/io between the first edit and the last. Two limits: an edit is still said as a text splice (a range and a string) re-lexed inside the unit, and rust-analyzer's own node makers (make::name) build a node by parsing a text snippet ("mod route_to;").

2. ra_ap_ide - the analysis, linked in-process (AnalysisHost, no LSP, no process): builds on stable in 1m36s; asked the type of a binding in 5.3 ms (let p: u32), and after a keystroke u32 -> u64 again in 3 ms (let p: u64). But its one way in is change_file(file, Some(String)): the 3-byte keystroke handed it all 32592 bytes, and its parse query (base-db EditionedFileId::parse) parses that text whole into a tree of its own - 0 of its 16181 elements are the editor's allocation. The incremental reparse is used only in typing and completion, not in the database. This is the seam inside rust-analyzer: one program, two shapes, text between them.

3. rustc's parser (rustc_parse, the AST): nightly rustc_private, not linkable on Arch's rust (no rustc-dev - stage-hooks row driver-after-parsing); its AST keeps no spacing or plain comments, spans point into a source map of text.

4. syn 2: links on stable, but not lossless - printed back (prettyplease) 32614 bytes for 32506, not byte for byte, plain // comments 3 -> 0. A tree for macros, not a source.

5. tree-sitter-rust 0.24 (C, behind the tree-sitter crate): incremental and in-process, but a node is a byte range into a text the caller keeps; one letter typed hands it the whole 32507 bytes again. The text stays the source.

So only ra_ap_syntax gives the lens's join today: a lossless tree a Rust program holds and edits itself, both ways. One level up the analysis links but takes text.

*Material:* [research/lens-into-lowering-chain/2026-12-08/](../../research/lens-into-lowering-chain/2026-12-08/)

Ask: `tad q row --id lens-join-places-measured`

</details>

<details><summary>MPS, Hazel and Interlisp SEdit edit the shape itself, each for a language of its own; Roslyn, IntelliJ, CodeMirror, Zed and rust-analyzer share a tree in one program but text stays the input</summary>

*Asked:* Who already edits a program's shape as live data, with the editor and the tree-maker one program - and for which languages?

Read 2026-12-08 (sources named). Two families. The structure is the source, edited as live data, text only drawn: JetBrains MPS (the editor manipulates the AST directly, no parsing - but only for languages made in MPS), Hazel (typed holes; one program, its own small language), Interlisp-D/Medley SEdit (live Lisp objects in memory; a file only when MAKEFILES writes one). These are the lens's way, and each did it for a language of its own - none for an existing text language. Text stays the input, a tree shared in one program: Roslyn (immutable full-fidelity red/green trees reusing unchanged nodes; in Visual Studio partly out of process in ServiceHub), IntelliJ's PSI (a Document of characters, PSI reparsed by block; intellij-rust had its own Rust parser, now deprecated for RustRover), Lezer/CodeMirror 6 (tree in editor state, TreeFragment.applyChanges), tree-sitter in Zed (InputEdit, reparse with the old tree; rust-analyzer reached over LSP). rust-analyzer itself: its ide crate is meant to be usable as a library in an editor and only its rust-analyzer crate knows LSP; programs that link it in-process exist (28 on crates.io depend on ra_ap_ide - cargo-modules, evcxr's REPL) and all of them feed it text. Its tree (rowan) takes red/green from Roslyn and was inspired by Swift's libsyntax. Nothing found joins an editor and an existing language's compiler tree as one program with the tree as the source; for Rust, our probe is the first we know of, and it shows where the remaining seam is (the analysis database's text input).

Ask: `tad q row --id lens-prior-work`

</details>

<details><summary>"Lens" already means Boomerang's get/put, Haskell's optics, Cambria's schema lenses and LSP's CodeLens; projection fits the drawn text, not the way of working</summary>

*Asked:* What does the word lens already mean, near our use, and what else could name the way of working?

Read 2026-12-08. "Lens" already has four meanings near ours. Boomerang's lenses (Bohannon, Foster, Pierce et al., POPL 2008): a bidirectional program, get a view and put an updated view back - between two finished representations, losing what was learned between (the author's own objection, turn 2026-12-08-081728). Haskell's lens/optics (Kmett): a getter/setter pair focused on part of a value. Cambria's lenses (Ink & Switch), already in our base as the notion translate-on-read: translating between schema versions on read. And in editors, LSP's and VS Code's CodeLens: a command drawn along the source text - the very place our lens works. Words weighed: projection (MPS's word, and the author's for the text: right for the drawn text, but it names the output, not the way of working); projectional or structure editing (names an editor, and in MPS and Hazel the editor is the only tree-maker - ours joins an existing one); live shape, shape-first (plain, but no one uses them). The author named the concept lens, explained it over four turns and confirmed the relay; the clash is with words of other fields, not inside his talk.

Ask: `tad q row --id lens-word-weighed`

</details>

## 3. The decisions

**The lens joins at rust-analyzer's lossless tree: the editor's document is the tree, linked as a crate; the analysis links in-process but takes text - that seam goes next** (`2026-12-08-the-lens-joins-at-rust-analyzers-tree`, 2026-12-08)

1. The lens first joins the lowering chain at rust-analyzer's lossless tree: ra_ap_syntax, taken in as a crate (stable, crates.io), so the editor and the tree-maker are one Rust program agreeing at compile time on one data structure. The editor's document is the tree (Parse<SourceFile>), not a text buffer: a keystroke goes to Parse::reparse, which re-shapes only the token or {} block it touched (the whole file only when it cannot); a typed edit goes to SyntaxEditor and changes the shape itself; the text is drawn from the tree when someone looks, and nothing reads it back (backlog lens-editor-core).

2. One level up, rust-analyzer's analysis (ra_ap_ide's AnalysisHost) is linked in-process too - no LSP, no second process - and answers names and types. But it takes a file's whole text and makes a tree of its own: one program, two shapes, text between them. That seam is removed by making its parse query take the editor's tree; asked upstream first, on the author's go (lens-tree-asked-upstream), then carried in a fork if it falls to us (lens-host-takes-the-tree, its test the_analysis_host_holds_the_editors_tree failing until then).

3. The seam that stays at the bottom: rustc reads files. Our program writes the projection to a file only when the chain is run (cargo build). By 2026-12-08-rust-alters-the-chain-at-its-ends the middle of the chain is closed to a stable program, so the next link that passes a shape instead of a file is not chosen now; it is weighed link by link once the editor core and the shared analysis stand.

*Why.* lens-join-places-measured (2026-12-08, runs.txt): held in our program, rust-analyzer's tree took a typed letter by making 4 of 16095 elements anew (1 token, 0.04% of the file), a statement by re-shaping its block, a typed rename by 6 elements, each the same tree a full parse gives, with no byte crossing the kernel between edit and shape. ra_ap_ide builds on stable and answered a type before and after a keystroke in-process (u32, then u64 in 3 ms), but took all 32592 bytes for a 3-byte edit and shared 0 of its 16181 elements with the editor - base-db's parse query is a full parse of file_text. lens-prior-work: only systems with their own languages (MPS, Hazel, Interlisp SEdit) edit the shape itself; every one for an existing language (Roslyn, IntelliJ, CodeMirror, Zed, rust-analyzer) keeps text as the input. The author's turns 2026-12-08-075751 to -082635: join where the shape is made, as one Rust program, sharing the data at compile and run time, starting with the source and its tree.

<details><summary>What was weighed and not chosen</summary>

rustc's own parser (rustc_parse): nightly rustc_private, not linkable on Arch's rust (no rustc-dev), and its AST keeps no spacing or plain comments - not lossless, not reachable. syn: links on stable but not lossless (printed back not byte for byte, 3 plain comments -> 0); a tree for macros. tree-sitter-rust: incremental and in-process, but C, and its tree holds no text - the caller's text stays the source and is handed whole on every edit. LSP between an editor and rust-analyzer: the seam itself - text diffs cross, the shape stays one side. Writing our own projectional editor with its own language (MPS, Hazel): the author's first target is Rust's source and its existing chain. Forking rust-analyzer's database now: before asking upstream, and before the editor core exists to need it. Unison: the author sees no need now (turn 2026-12-08-081728).

</details>

*Binds:* one-research; the builder of the editor core (lens-editor-core) and of the shared analysis (lens-host-takes-the-tree); rust-ide-one if it becomes the editor's home.

**Each concept of ours gets a page in docs/composed/concepts/, all written by one query (concept --of NOTION) from the notion's row and the decisions it names; the lens is the first** (`2026-12-08-a-concept-has-a-page-in-concepts`, 2026-12-08, amends `2026-12-08-composed-pages-may-have-a-folder`)

A concept is a notion (tad q notions) with its plain explanation, its place in the world and the decisions its line names. Its page is docs/composed/concepts/NOTION.md, written by the one query concept, asked with the notion's id: composed_pages gains param, the value a page's query is asked with (--of), and bin/compose-pages.sh passes it. The page shows what the concept is, in plain words, as the world knows it, the decisions it rests on, where it was first used (the questions those decisions answer, with their pages and findings), the author's words and the sources; the research page of that question links to it and shows the same rows. A new concept needs no new query: its notion row, notion-explained, notion-in-the-world, the decisions named in its line, and one ikb composed-page --query concept --param NOTION.

*Why.* The author asked to extract the lens from the research and compose it in docs/composed/concepts, with more concepts to come (turn 2026-12-08-154017, relayed by the Top). One query per concept would copy the same SQL each time; a param keeps one structure for all, and the research pages share its rows instead of pasting.

<details><summary>What was weighed and not chosen</summary>

A query per concept (queries/concept-lens.sql, ...): the same SQL copied for every concept, drifting apart.

Moving the lens out of lens-into-lowering-chain's page: the research page keeps its own view of the same rows and links to the concept.

A hand-written concepts/README.md: docs/composed/README.md is the composed map and lists the folder with its pages.

</details>

*Binds:* one-research: docs/composed/concepts/, the composed_pages table (its param), bin/compose-pages.sh, the query concept; every session that brings a new concept.

**"Lens" stays the author's word, for a way of working only - join where the shape is made; the drawn text is a projection; never a crate, type or function named lens** (`2026-12-08-lens-names-a-way-of-working`, 2026-12-08)

1. The lens is the author's word and stays: it names a way of working - join where a shape is made and keep the shape as live data - never a part of a program. Nothing we build is named lens (no crate, type or function), so the word keeps one meaning in our code. 2. What is drawn for a reader (text, a file) is a projection. 3. Where a reader may know the other meanings, the first use says it: 'the lens (a way of working: join where the shape is made)'. It is not Boomerang's get/put lenses, Haskell's optics, Cambria's schema lenses (our notion translate-on-read) or LSP's CodeLens. The notion is lens.

*Why.* lens-word-weighed: four meanings of lens sit near ours, one of them (CodeLens) in the editor itself, and our base already says lenses for Cambria. The author coined the word, explained it in four turns and confirmed the relay (2026-12-08-082635); he rejected Boomerang's sense himself (2026-12-08-081728: it works between finished representations and loses what was between). Keeping his word with a fixed scope costs less than renaming what he and the Top already share.

<details><summary>What was weighed and not chosen</summary>

Projection: right for the drawn text, so it is used there, but it names the output, not the way of working. Projectional editing, structure editing: name an editor, and in MPS and Hazel the editor is the only tree-maker - ours joins an existing one. Live shape, shape-first: plain but used by no one, and not the author's. Renaming lens away: the author's word, confirmed; the clash is outside his talk and a scope note settles it.

</details>

*Binds:* one-research's records and pages; every session that writes about it.

## 4. Next, and what proves each done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| The editor core of the lens: a Rust crate whose document is rust-analyzer's Parse<SourceFile>, not a text buffer - keystrokes through Parse::reparse, typed edits through SyntaxEditor, text drawn from the tree only when shown, written to a file only when the chain runs | dropped | - | research/lens-into-lowering-chain/2026-12-08/lens/tests/tree.rs: a_keystroke_reshapes_only_what_it_touched_and_no_text_crosses, run against the core instead of the probe (passes against the probe 2026-12-08) |
| rust-analyzer's analysis host holds the editor's own tree: its parse query takes the editor's Parse (or the edit), not the file's whole text, in a patch carried in a fork of rust-analyzer's base-db until upstream has it | open | lens-tree-asked-upstream | research/lens-into-lowering-chain/2026-12-08/lens/tests/analysis.rs: the_analysis_host_holds_the_editors_tree passes (fails 2026-12-08: 32592 bytes handed per 3-byte keystroke, 0 of 16181 elements shared) |
| Ask rust-analyzer whether its database could take a tree (or an edit) as input beside a file's text, so an editor linking ra_ap_ide in-process shares one shape with it - our measure and test attached | open | the author's go: it is a message on his behalf | not said |

The tests are in [lens/tests](../../research/lens-into-lowering-chain/2026-12-08/lens/tests/). Ask: `tad q next --about lens-into-lowering-chain`

## 5. Where it came from

*The author, 2026-12-08T07:57:51+01:00:* "when we have a way of altering lowering chain, we will start using a concept of lenses. ill try to explain what a lens is, and you relay it back to me in better words, untill i can see that you get it.  its a pretty simple concept in its core. ill try to explain on example. so main point is for a shape of anything to be data and not to be discarded. what i mean by that, if we look at what is called a file, a source file with some rust code, what do we see, that some words appear in speciffic order and relations between them, text file ignores all of that, it discards all relations and just has a long text string, and we look further, ast is a shape that doesnt look at the code as a file or as a string, its the exact shape of it . and the source text can be seen backwards, as a projection from that ast shape, where we dont need to work with the text and discard the shape when we can work in the shape itself. its simple yet, hard for me to explain it. basically we despite text files because text files are representation and representation should occur only the moment someone looks and nothing should rely on it as representation discards the shape info. so after we figure out how we can work with the whole lowering stack, ast chain for begining, so that we can do ast of a file, a project, we try to render ast realtime, and see what shape we get (not file) we dont render it into a file, we look inside this ast'ing process where we have data, precise data and we use that data as a shape, we dont parse and reparse text, we produce that ast data shape as we go and make edits inside of it, and while we have no control of other layers at the end of our changes we produce a file if the lowering chain needs it, but our editor/ide will not work with files at all during the process. and later on we look at the rest of the-lowering-chain and see how we can alter relations of what passes between chain links and replace their interaction of files with interaction on real data instead. does that sheds a bit of light onto what a lens is ? we treat representation as a final projection from a lens onto a surface and treat it as useless beside being a representation, but our programs always work with what was before the data shape , and all interactions happen through data shapes not by spewing out representation file and forcing the other side to parse it all over again. when ast thing works it has those relations in code as a real data structures, not just defined in some json but live data structures in that ast program, the point is to join on using them instead of discarding them and then dealing with a dull resulting file. do you get the concept ?" (`tad q row --id 2026-12-08-075751`)

*The author, 2026-12-08T08:17:28+01:00:* ""One thing I'd like to check. Is a lens only the way out, shape to surface? Or does it also carry edits back? For example, someone types on the text surface, and the lens turns that keystroke into a change to the shape. From your description, edits always happen in the shape, so the surface would be read-only. But an editor where you type needs the way back too." if you got an impression that they are one way only you got it a bit off. basically imagine two rust programs (same rust stack is kinda important for the start, i guess, i may be wrong) so one is the ast chain link and another is representing and editing it, ast got source into a shape, it still has the source the sequence of words, and we want to edit the sequence of words, we dont edit them as a file anymore, our editor crosses with the ast program, as if they were the same program, well basically thats what we are aimed to do, we will bring ast into editor, or viseversa, ast as a crate or something and an editor will have access to the exact shape that ast has, we define interaction with it at compile time and in realtime changes of the shapes data propagate through an editor to ast, and writing something the shape doesnt has yet does another round of making ast and this ast becomes more detailed shape in which we continue edits, realtime.  "Bidirectional lenses (Pierce's Boomerang) use the same word for a get-and-put pair between a source and a view." its more detailed than that. "source and a view" discards data already of what was inbetween and already works with dull source text and source view(at least the way i read it from this quote), and the important part for a lens (a lens isnt a program or a class or a function in a program, its a concept of how to work and interact in a program. at least for now).  "Projectional editors: JetBrains MPS and Hazel never edit text at all." hmm, for real ? so im not reinventing a wheel here ? so they do what i say, they interact with the shape of ast as a live data interacting with what ever produces ast on its data structures, making the editor continuation of that ast program ?   unison i dont get, and dont see a need for now.  point is with the lens we dont try to make it general for now. we see an intersection of that ast and source code and what follows in the lowering chain, and for now, the point is to get into that lowering chain, be able to have the process as part of our rust program" (`tad q row --id 2026-12-08-081728`)

*The author, 2026-12-08T08:26:35+01:00:* "yes, it does match. "rust-analyzer is closer than either. Its syntax tree (the rowan crate) is lossless and incremental. An edit reparses only the part it touched, and the rest of the tree is kept. But the editor talks to it over LSP, which sends text diffs. The shape stays on one side and the text crosses the boundary. That's exactly the seam you want to remove." that looks like a nice crossing to poke into with that sense, but rustanalyzer is a whole composition or part of that lowering chain, we need to findout exactly where its best to poke into the lowering chain and how, as part of a rust program, not some external toolings with cli'es (again, rust-analyzer fits, if we can use the ast part as if it and and editor were the same rust program so that they could share compile and runtime real datastructure. i think you got the idea, right?)" (`tad q row --id 2026-12-08-082635`)

*The author, 2026-12-08T08:28:59+01:00:* "yes" (`tad q row --id 2026-12-08-082859`)

*The author, 2026-12-08T15:40:17+01:00:* "and lets extract lens concept from the research and compose it in docs/composed/concepts and i have another thing to research, design and compose in concepts that i will explain" (`tad q row --id 2026-12-08-154017`)

*Between his turns the Top relayed the concept back in its own words; the last "yes" confirmed the relay and started this research.*

<details><summary>The 25 sources, each with what was taken and the day it was read</summary>

- [Boomerang: Resourceful Lenses for String Data](https://bibtex.github.io/POPL-2008-BohannonFPPS.html) - Read 2026-12-07 (by a researcher): bidirectional transformations with put/get laws and keyed alignment, so an edited view goes back into its source without loss - for regular string formats
- [Project Cambria: Translate your data with lenses](https://www.inkandswitch.com/cambria/) - read 2026-12-02: bidirectional lenses in a graph between schema versions, translation on read not on write, lenses stored with the document; research prototype with listed gaps (few lenses, recursive schemas, performance).
- [lens: Lenses, Folds and Traversals](https://hackage.haskell.org/package/lens) - Read 2026-12-08: families of lenses, isomorphisms, folds, traversals, getters and setters - optics, a getter/setter pair focused on part of a value.
- [Hazel](https://hazel.org/) - read 2026-12-02: live functional environment with typed holes where no editor state is meaningless; research project led by Cyrus Omar; papers listed for October and November 2026.
- [Hazelnut: A Bidirectionally Typed Structure Editor Calculus](https://arxiv.org/abs/1607.04180) - Read 2026-12-08: edit actions operate on statically meaningful incomplete terms (holes); one program, its own small language.
- [IntelliJ Platform SDK: Documents](https://plugins.jetbrains.com/docs/intellij/documents.html) - Read 2026-12-08: a Document is an editable sequence of characters; PSI changes are written back to it; BlockSupportImpl reparses the changed block or the whole file - one JVM, text the input. intellij-rust (deprecated for RustRover) had its own Grammar-Kit parser.
- [Lezer system guide](https://lezer.codemirror.net/docs/guide/) - Read 2026-12-08: CodeMirror 6 keeps Lezer's tree in editor state in the same program; changed ranges go through TreeFragment.applyChanges and unchanged nodes are reused - text plus edits in.
- [MPS: Basic notions](https://www.jetbrains.com/help/mps/basic-notions.html) - Read 2026-12-08: the MPS editor manipulates the AST directly, no parsing; languages are MPS's own (DSLs); users named include Bosch, itemis, mbeddr.
- [JetBrains MPS](https://www.jetbrains.com/mps/) - read 2026-12-02: a system for domain-specific languages with projectional editing and non-textual notations; storage format and licence not stated on the page.
- [prettyplease - a minimal syn syntax tree pretty-printer](https://crates.io/crates/prettyplease) - 0.2, run 2026-12-08: prints a syn::File back as text; used to count what syn keeps: no plain comments, its own spacing.
- [ra_ap_ide - rust-analyzer's IDE layer, published on crates.io](https://crates.io/crates/ra_ap_ide) - 0.0.370 read 2026-12-08: AnalysisHost (apply_change, analysis) and Analysis (hover, parse, file_structure ...) are a library API meant to be usable apart from LSP (its own comment in lib.rs); the only way a file enters is ChangeWithProcMacros::change_file(file_id, Some(String)) - the whole text. Builds on stable rust 1.100.1 in 1m36s on grig.
- [crates.io: reverse dependencies of ra_ap_ide](https://crates.io/api/v1/crates/ra_ap_ide/reverse_dependencies) - Read 2026-12-08: 28 crates depend on ra_ap_ide (110 on ra_ap_syntax); cargo-modules 0.28 pins 14 ra_ap crates at =0.0.358; evcxr (a Rust REPL) links ra_ap_ide at 0.0.369 - the analysis in-process, fed text.
- [ra_ap_syntax on crates.io](https://crates.io/crates/ra_ap_syntax) - rust-analyzer's crates published weekly as 0.0.x, 0.0.370 that day (read 2026-12-07)
- [rust-analyzer architecture](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/architecture.md) - Read 2026-12-08: the ide crate is usable as a library in a text editor, LSP does not shape its API, only the rust-analyzer crate knows LSP; the input is (path, text) pairs through the VFS; incremental reparsing does not matter much for IDE use (syntax.md).
- [rust-analyzer base-db: EditionedFileId::parse, the parse query](https://github.com/rust-lang/rust-analyzer/blob/master/crates/base-db/src/editioned_file_id.rs) - Read 2026-12-08 in ra_ap_base_db 0.0.370: the salsa-tracked parse query is db.file_text(file_id) then ast::SourceFile::parse(text, edition) - a full parse of the file's text per change; the incremental Parse::reparse is used only in ide/typing.rs and ide-completion's context, not in the database.
- [rust-analyzer: syntax (rowan lossless trees)](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/contributing/syntax.md) - From the known record (not opened 2026-12-07): rust-analyzer parses Rust into a lossless rowan tree - every token, whitespace and comment kept - and builds its semantic model (HIR, types, names) over it; published as ra_ap_syntax and ra_ap_hir
- [.NET Compiler Platform (Roslyn) overview](https://github.com/dotnet/roslyn/blob/main/docs/wiki/Roslyn-Overview.md) - Read 2026-12-07 (by a researcher): full-fidelity syntax trees - every token, whitespace and comment - give back the original text exactly
- [Work with syntax (.NET Compiler Platform SDK)](https://learn.microsoft.com/en-us/dotnet/csharp/roslyn-sdk/work-with-syntax) - Read 2026-12-08: Roslyn's trees are immutable and full fidelity (every character back); a new tree reuses unchanged nodes. Its input stays SourceText; Visual Studio runs analysis in a ServiceHub process as well as in-process.
- [rowan - a generic library for lossless syntax trees](https://github.com/rust-analyzer/rowan) - Read 2026-12-08: red/green trees, inspired by Swift's libsyntax (its README); rust-analyzer's syntax doc credits Roslyn for the red-green terms.
- [rustc-dev-guide: rustc_driver and rustc_interface](https://rustc-dev-guide.rust-lang.org/rustc-driver/intro.html) - Callbacks after each phase through rustc_private; internal APIs always unstable (read 2026-12-07)
- [Interlisp primer: Editing functions with SEdit](https://primer.interlisp.org/editing-functions-with-sedit) - Read 2026-12-08: SEdit edits live Lisp objects in memory; a file is written only by MAKEFILES - the structure is the source, for Lisp.
- [syn](https://docs.rs/syn) - a parallel syntax tree, parsed and printed (read 2026-12-07)
- [tree-sitter-rust - Rust grammar for tree-sitter](https://crates.io/crates/tree-sitter-rust) - 0.24.2 with tree-sitter 0.25.10, read and run 2026-12-08: a C parser linked in-process; Tree::edit plus parse(text, Some(old)) re-parses incrementally, but a node is a byte range into a text the caller keeps and hands over whole on every parse.
- [VS Code API: CodeLens](https://github.com/microsoft/vscode/blob/main/src/vscode-dts/vscode.d.ts) - Read 2026-12-08: a code lens is a command shown along with source text - the word lens already names an editor feature (LSP textDocument/codeLens).
- [Zed: syntax-aware editing](https://zed.dev/blog/syntax-aware-editing) - Read 2026-12-08: tree-sitter runs inside Zed (syntax_map.rs: InputEdit, tree.edit, reparse with the old tree); language intelligence comes over LSP.

</details>

