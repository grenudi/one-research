# nini for directories: a thing is its id, a name is how you reach it

**The question.** A file is known by its name, so a name has to do two jobs: be the thing's identity, which every script, link and config holds, and be what a person calls it. Rename a folder and whatever held the old path breaks; want two names for one thing and you cannot have them. The world split the two jobs long ago in places (inodes, git trees, Wikidata, Unison), but on a desktop the name is still the identity, and every attempt to show friendly names over it (desktop.ini, .localized) split the person's view from every other tool's.

**The answer.** nini: name is not identity. Each thing in a directory gets an id - the next number of a counter, written nini_ and four or more Crockford base32 digits, nini_0000, nini_0001 - and that id is its name on disk. A file nini.edn in the directory keeps, for each id, one name unique there, a description and other names. Programs hold ids and load the vocabulary into a hash map, so id to name and name to id are one lookup each. A rename changes nini.edn only. A small command, declared with argenv, gives ids and writes entries without touching anything else on disk; a small navigator shows names with the id above and makes folders and files under their ids. Both are adapters over one core crate.

**What comes next.** Talk the build through with the author, then build the core (its failing test is written: tests/vocabulary.rs), the command, and the navigator, and try it on one new directory under ~/Projects. Two words are asked of him first: an underscore in nini_ instead of his dash, and whether a file keeps its extension on disk. argenv's owner is offered four findings through the Top: an output contract, a call made with a contract document, the contract as EDN and rendered by the program itself, and a direction toward programs chained by contracts.

---

*How to read this. A design, not a build: nothing here is made yet, and nothing on the page is written by hand - it is composed from the research database (`tad q name-is-not-identity`): 6 findings, 7 decisions, 5 steps ahead, 4 findings for argenv's owner, 32 sources each read on the day it names.*

*The word.* **nini (name is not identity)** - the concept on its own page: [concepts/nini.md](concepts/nini.md). Directories are its first application, not its limit.

## 1. A directory as nini keeps it

On disk every thing is its id; the directory's vocabulary, `nini.edn`, says what each id is called. The navigator reads the vocabulary and shows names; a program that does not know nini sees the ids. A file keeps its extension after the id, so programs still open it by type, and a file a program finds by its name (here `Cargo.toml`) is pinned: it keeps its name on disk and still gets an id.

```mermaid
flowchart LR
    subgraph disk["On disk: ~/Projects/trial"]
        direction TB
        f0["nini_0000/"]
        f1["nini_0001.md"]
        f2["Cargo.toml (pinned)"]
        v["nini.edn"]
    end
    subgraph voc["nini.edn, loaded: two hash maps"]
        direction TB
        e0["0 -> research<br/>also: findings"]
        e1["1 -> plan<br/>a description"]
        e2["2 -> Cargo.toml"]
        r["research -> 0, plan -> 1, ...<br/>the reverse map: a name checked in one lookup"]
    end
    subgraph see["What each sees"]
        direction TB
        nav["the navigator<br/>nini_0000 small, research large"]
        sh["the shell, Zed, git<br/>nini_0000 until adapted"]
    end
    v --> voc
    voc --> nav
    disk --> sh
    classDef id fill:#d7e6f7,stroke:#1f4e79,color:#000
    classDef name fill:#cdeccd,stroke:#2e7d32,color:#000
    class f0,f1,f2 id
    class e0,e1,e2,r name
```

*What to see: a rename touches only the green side. The blue side - the disk and everything that holds an id - never changes when a name does.*

The vocabulary of that directory, as nini would write it (decision `2026-12-08-nini-vocabulary-is-nini-edn`):

```clojure
{:nini/style :safe        ; names: a lowercase letter, then a-z, 0-9 and _
 :nini/width 4            ; ids written at least 4 digits; more when the number needs them
 :nini/max-width 13       ; freed ids are taken again only past this
 :nini/next 3
 :nini/wrapped 0
 :nini/entries
 {:nini_0000 {:name "research" :description "what was found" :also #{"findings"}}
  :nini_0001 {:name "plan" :description "the next steps" :ext "md"}
  :nini_0002 {:name "cargo_manifest" :also #{"Cargo.toml"} :ext "toml" :pinned true}}
 :nini/gone {}}
```

## 2. Two programs over one core

The core holds the vocabulary and its rules and knows no file, format or command line; each of those is an adapter on a port (decision `2026-12-08-nini-two-programs-ports-and-adapters`). The nini command is declared with argenv and touches nothing on disk but `nini.edn`; the navigator links the core in as a rhizcut, with no command line between.

```mermaid
flowchart TB
    subgraph core["nini core: one Rust crate"]
        model["the vocabulary<br/>id -> entry, name -> id<br/>next, add, rename, also, remove, move, drift"]
        ps(["port: store"])
        pf(["port: format"])
        pl(["port: listing"])
        model --- ps
        model --- pf
        model --- pl
    end
    fs["file store<br/>nini.edn under a lock"] --> ps
    edn["EDN"] --> pf
    json["JSON"] --> pf
    dir["a directory's listing"] --> pl
    cli["the nini command<br/>declared with argenv<br/>answers --format edn, json, text"] --> model
    navi["the navigator<br/>takes the core in as a rhizcut"] --> model
    navi -- "makes folders and files under their ids" --> disk[("the disk")]
    classDef c fill:#fff3c4,stroke:#8a6d00,color:#000
    class model c
```

*What to see: only the navigator writes to the disk beyond `nini.edn`; the command gives ids and names and leaves making things to whoever calls it.*

## 3. What was found

1. **argenv renders usage, man pages and completions from a JSON contract, but declares no output and takes no call by contract; libxo, kubectl, nushell, MCP's output schema and varlink show each way**
2. **Crockford base32 in lower case writes a counter safe in names, URLs and identifiers, sorts at one width, and has no i, l, o, u; widths sort only with the length first; reuse needs a generation**
3. **Here a directory holds 4 entries at the median and 23175 at most; a number key is found in 55 ns, a written id in 117; ids of every width are keys of one map, but text sorts them wrong**
4. **2.3% of the files under ~/Projects bear names programs look them up by (Cargo.toml, .git, README.md); 9 worktrees hold absolute paths: an id cannot be every name on disk**
5. **Ids apart from names is old and works where one program owns the map (git trees, Unison, Wikidata); it fails where tools go around it (Zotero, org-id, TMSU); nobody does nini on Linux**
6. **EDN fits the vocabulary (keywords as ids, sets of names, comments) and is 9.7% smaller than JSON, but its Rust crates are the weakest; JSON reaches every tool, TOML has the best crates**

<details><summary>argenv renders usage, man pages and completions from a JSON contract, but declares no output and takes no call by contract; libxo, kubectl, nushell, MCP's output schema and varlink show each way</summary>

*Asked:* What does nini's command line ask of argenv that argenv does not give: generated completion, man page and contract; an output contract; a call made with a contract instead of arguments?

argenv at v0.4.0 (read 2026-12-08): one Rust declaration per input is the contract entry, the typed accessor and a symbol; the argenv command renders usage, a man page and completions for bash, zsh, fish and nushell from the contract document, and completions can ask the program for a positional's values. The contract is JSON with a published schema. So gap (a) is mostly closed; what is left is a contract written as EDN as well, and a program rendering all of it from itself without the argenv command beside it.

Gap (b), an output contract, is open: argenv says what a program takes, not what it gives. Others show the way: FreeBSD's libxo (one emitter, --libxo json|xml|html, on ps, df, netstat - lasted, never spread), kubectl -o json|yaml (the output is the API object, its schema OpenAPI), nushell's typed signatures (input -> output), PowerShell's objects, and MCP's outputSchema (a tool with one must reply with conforming structuredContent - the first widely used declared output). No adopted 'OpenAPI for command lines' was found; jdx/usage's spec covers input only. jc's parsers of text show the cost of having none.

Gap (c), a call made with a contract document instead of argv, is open in argenv; varlink is that call for services (typed methods over a socket, systemd's tools, varlinkctl), and decision 2026-12-07-the-command-line-is-a-rendering already says a varlink door is rendered from the same declaration. (d), an interactive presentation completing values from the contract's ranges and programs chained by contracts, has no system that does it for command lines; nushell's typed pipeline is nearest. Notes: ids-formats-contracts.md.

*Material:* [research/name-is-not-identity/2026-12-08/](../../research/name-is-not-identity/2026-12-08/)

Ask: `tad q row --id nini-argenv-gaps`

</details>

<details><summary>Crockford base32 in lower case writes a counter safe in names, URLs and identifiers, sorts at one width, and has no i, l, o, u; widths sort only with the length first; reuse needs a generation</summary>

*Asked:* Which single-case alphabet writes a sequential id best, how can its width grow, and how do others reuse freed ids?

Three single-case alphabets fit file names, URLs and (behind a letter) identifiers. base36 (0-9a-z) is densest, 5.17 bits a character (4 digits 1.68M ids, 5 digits 60.5M), read by Rust's std (from_str_radix with radix 36), used by Reddit; it has the look-alikes 0/o and 1/l/i and every vowel, so it spells words. RFC 4648's base32hex (0-9a-v) keeps sort order by design and std reads it (radix 32), but has the same look-alikes. Crockford's base32 leaves out i, l, o and u (u against accidental words), is in ASCII order so equal widths sort as their numbers, and is what ULID uses; its forgiving decoding (any case, i and l as 1, o as 0) gives one number several spellings, so a vocabulary must read it strictly. All three are 13 characters for 64 bits. Standard base64 breaks paths (/) and base64url breaks on case-insensitive file systems and leading dashes.

Growth: strings of different widths do not sort as their numbers; FoundationDB's tuple layer and lexicographic number encodings put the length first to make them sort. Reuse: PIDs wrap at pid_max and led to races and pidfd; file descriptors take the lowest free and cause close-and-reuse bugs; ext4 reuses inodes and bumps a generation so NFS can tell; PostgreSQL sequences never give a number back. Wherever an id is held outside its allocator, reuse ends with a generation beside it. Notes: ids-formats-contracts.md.

*Material:* [research/name-is-not-identity/2026-12-08/](../../research/name-is-not-identity/2026-12-08/)

Ask: `tad q row --id nini-id-alphabets`

</details>

<details><summary>Here a directory holds 4 entries at the median and 23175 at most; a number key is found in 55 ns, a written id in 117; ids of every width are keys of one map, but text sorts them wrong</summary>

*Asked:* How many ids does a level need, and what does holding them as numbers or as written ids cost in a Rust hash map?

Counted on the author's desktop on 2026-12-08 (runs.txt). Entries per directory: under ~/Projects, 105270 directories, median 4, 99th percentile 163, 99.9th 654, largest 5382; on the root file system, 86356 directories, median 1, 99th 104, largest 23175. Four digits of base32 give 1048576 ids per level - 45 times the largest directory found; five give 33554432.

A probe in Rust (nini/src/bin/probe.rs) held one million ids in std's HashMap: keyed by the number (8 bytes), a lookup took 55-66 ns and building the map 60 ms; keyed by the written id (nini_ and the digits, a String of 24 bytes plus 9 on the heap), 116-146 ns and 155-167 ms; reading a written id back to its number first, then looking up, 139-169 ns. So the number is the key inside, about twice as fast and a quarter of the size, and the text is read once at the edge.

Widths: written as the number needs, with a minimum width, one number has one spelling - nini_0007 is 7 and nini_00007 is no id - so ids of 4 and 5 digits are keys of one hash map side by side (tests/id.rs). Text order holds within one width only: nini_10000 (the first five-digit id) sorts before nini_zzzz (the last four-digit one). File size: a vocabulary of 1000 entries with name, description and one alternative name took 102850 bytes as EDN and 112844 as JSON, 9.7% more.

*Material:* [research/name-is-not-identity/2026-12-08/](../../research/name-is-not-identity/2026-12-08/)

Ask: `tad q row --id nini-ids-measured`

</details>

<details><summary>2.3% of the files under ~/Projects bear names programs look them up by (Cargo.toml, .git, README.md); 9 worktrees hold absolute paths: an id cannot be every name on disk</summary>

*Asked:* Can every file and folder of a directory be renamed to its id on disk?

Counted on 2026-12-08 under ~/Projects (runs.txt), .git, target and node_modules not entered: 1302323 files, of which 30098 (2.3%, a floor - the list held twenty names) bear a name a program looks them up by: Cargo.toml, Cargo.lock, README.md, Makefile, flake.nix, package.json, LICENSE, .gitignore, AGENTS.md, CLAUDE.md, build.rs, main.rs, lib.rs, mod.rs, PKGBUILD, Dockerfile, tables.toml. There are 65 .git entries, 9 of them worktree files holding an absolute path, and the agents' worktrees are named by their repository's folder name. A program that has not learned nini finds such a file by its name and opens a file by its extension; renaming it to an id breaks the program, and renaming an existing project's folder breaks every path held elsewhere. So an entry must be able to keep its name on disk (pinned), a file keeps its extension after the id, and the first trial is a new directory, not existing projects renamed.

*Material:* [research/name-is-not-identity/2026-12-08/](../../research/name-is-not-identity/2026-12-08/)

Ask: `tad q row --id nini-names-on-disk`

</details>

<details><summary>Ids apart from names is old and works where one program owns the map (git trees, Unison, Wikidata); it fails where tools go around it (Zotero, org-id, TMSU); nobody does nini on Linux</summary>

*Asked:* Who has kept a thing's identity apart from its name, above all for files and directories, and how did it fare?

Keeping a stable id apart from a human name is old. Unix already does it: the inode is the identity and a directory entry only maps a name to it, so a rename touches the entry alone. Git does it per directory: a tree object maps names to ids (hashes) - nini's shape, with counters instead of hashes and no place for a description or alternative names. Unison stores names apart from definitions' hashes, so a rename is free - because Unison owns its whole toolchain. Wikidata is the nearest model of nini's entry: a counter id (Q-id) from one central allocator, and per language a label, a description and aliases; labels need not be unique but label and description together must, and a merge leaves a redirect. Petnames and Zooko's triangle say why: no name is secure, global and memorable at once, so a name is local to a person and the id is the global part.

Display names held beside files - Windows desktop.ini, macOS .localized, GNOME's gvfs metadata - show the cost: a name only the file manager knows splits the person's view from the shell's and the backup's; desktop.ini is used by attackers to show false names, and a 2026 Windows update stopped showing it on files marked from the web. Systems that store files under opaque ids with a separate map (Zotero, Apple Photos, org-id, TMSU, Johnny.Decimal's index) all report the same failure: the map drifts when a tool goes around it. What worked either owns every tool that touches the store (Unison, Nix, Photos) or keeps a hint of the name on disk (Nix's hash-name, Johnny.Decimal's number then name).

A counter needs one allocator: Wikidata keeps one; Zettelkasten users and Perkeep moved to time or random ids to avoid coordinating; no system found merges two counters after they split. No Linux project was found naming files by id with a vocabulary per directory; TrueNames (a FUSE research system) and ownCloud's decomposedfs (ids, names in extended attributes) are the nearest.

Lessons for nini: one program owns the vocabulary, or a hint stays on disk; the vocabulary lives inside the directory and travels with it; a move leaves a redirect; one writer per vocabulary; a check that finds files with no entry and entries with no file. Notes: prior-art.md.

*Material:* [research/name-is-not-identity/2026-12-08/](../../research/name-is-not-identity/2026-12-08/)

Ask: `tad q row --id nini-prior-art`

</details>

<details><summary>EDN fits the vocabulary (keywords as ids, sets of names, comments) and is 9.7% smaller than JSON, but its Rust crates are the weakest; JSON reaches every tool, TOML has the best crates</summary>

*Asked:* Which format should a level's vocabulary file take: EDN, JSON, TOML, RON, KDL or S-expressions?

EDN has what the vocabulary's model is: maps, keywords (an id as :nini_0000), sets (alternative names as #{...}, unordered and unique), comments, no commas; it is the data of the Lisps (Datomic, Logseq's config.edn, babashka's bb.edn, deps.edn), and jet reads it as jq reads JSON. Its Rust crates are the weakest of the six: edn-rs 0.19.0 (237K downloads, serde support not confirmed) and edn-format 3.3.0 (2023). JSON has serde_json (1.79G downloads), jq and every editor, and is argenv's contract format, but no comments, sets or keywords. TOML has toml and toml_edit (keeps comments and order on rewrite; Cargo's), comments, no sets; a table per entry reads well but arrays of tables grow verbose. RON is Rust's own shapes and loses comments on rewrite; KDL keeps formatting but few tools read it; S-expression crates are unmaintained since 2023. Measured: the same 1000 entries were 102850 bytes as EDN and 112844 as JSON. The researcher who read the crates recommended TOML for its crates; the author leans to EDN. Since only nini writes the file, keeping a person's comments on rewrite matters less than the model's fit. Notes: ids-formats-contracts.md.

*Material:* [research/name-is-not-identity/2026-12-08/](../../research/name-is-not-identity/2026-12-08/)

Ask: `tad q row --id nini-vocabulary-format`

</details>

## 4. The decisions

**nini: identity is an id and nothing relies on a name; a name is a convenience, a reliable relative way to reach the id - a concept, first applied to directories** (`2026-12-08-nini-name-is-not-identity`, 2026-12-08)

The author's concept, taken as a way of working, not a thing:

- A thing is its id. Every reference, record and program holds the id; nothing relies on a name.

- A name is a convenience: a reliable, relative way for someone to navigate to the id, kept in a vocabulary beside it. Changing a name changes the vocabulary, never the thing or anything that refers to it.

- The concept is not tied to directories, the rhizome or the lowering chain - like the lens, it is a mindset that each application takes up. Directories are its first application (decisions 2026-12-08-nini-ids-are-crockford-counters, 2026-12-08-nini-ids-grow-one-digit-and-wrap-at-the-cap, 2026-12-08-nini-names-unique-with-description-and-also, 2026-12-08-nini-vocabulary-is-nini-edn, 2026-12-08-nini-two-programs-ports-and-adapters); code comes later.

- Programs that do not know nini see ids, and that is accepted: they are adapted one at a time as they are needed.

*Why.* The author's three turns of 2026-12-08 (2026-12-08-162913, 2026-12-08-172000, 2026-12-08-173256): name is not identity; a name is just a convenience, relative navigation to the id, but nothing relies on the name; not related to the rhizome yet, a concept like the lens. The world agrees where one program owns the map: Unix inodes, git trees, Unison, Wikidata all keep identity apart from names (research nini-prior-art).

<details><summary>What was weighed and not chosen</summary>

Names as identity, as file systems and most code have them: a rename breaks every holder of the old name, and two views of one thing need two names. Content hashes as identity (git, Unison, Nix): identity would change with every edit, and the author asked for a counter. Random ids (Perkeep, Zotero, UUIDs): the author said never random; they are long and need no order. Display names held only by the file manager (desktop.ini, .localized, gvfs): they split the person's view from every other tool's, and are used to deceive.

</details>

*Binds:* one-research and every program of one that names things: directories first, code later.

**An id is a counter per level, a u64 in memory, written nini_ and lowercase Crockford base32 at the edges, read strictly: one spelling per number, safe as file name, URL and identifier** (`2026-12-08-nini-ids-are-crockford-counters`, 2026-12-08)

- An id is a number given by a counter, in sequence, per level (per vocabulary); never random, never a hash of content. It is held in memory as a u64 - the key of the vocabulary's hash map - and written as text only at the edges: on disk, in the vocabulary file, in a URL, in a command's answer.

- Written, it is the prefix nini_ and the number in lowercase Crockford base32 (0-9 and a-z without i, l, o, u). The prefix is everywhere, code included, so the string says what it is.

- Reading is strict: only the canonical spelling is an id. Crockford's forgiving reading (case, i and l as 1, o as 0) is for a person's edge - a search box - and never enters a vocabulary.

- The separator is an underscore, not the dash of the author's example nini-xxxx: a dash is not allowed in identifiers of Rust, C, Python or JavaScript, and he asked for ids safe as names, URLs and variables. His word on this is asked (backlog nini-core's note).

*Why.* Measured (research nini-ids-measured): a number key is found in 55-66 ns against 116-146 for a written id, and is 8 bytes against 33. Read (research nini-id-alphabets): Crockford base32 is single case (no folding on case-insensitive file systems), in ASCII order (equal widths sort as numbers), without look-alikes of 0 and 1, used by ULID. The author: a counter, never random; a hash only in the sense that it loads into a hash map; a prefix everywhere (turns 2026-12-08-172000, 2026-12-08-173256). tests/id.rs passes.

<details><summary>What was weighed and not chosen</summary>

base36 (0-9a-z): denser by 0.17 bits a character and read by Rust's std, but it has o and 0, l and 1 and i, and spells words - and ids are typed in the shell while programs see ids. base32hex (0-9a-v): read by std (radix 32), but the same look-alikes and no gain over Crockford. base64 or base64url: case-sensitive, so two ids fold into one on case-insensitive file systems; / breaks paths; a leading dash reads as a flag. Hex and decimal: longer for the same count. The dash nini-: not an identifier. Crockford's forgiving decoding inside the vocabulary: several spellings of one number.

</details>

*Binds:* nini's core and every vocabulary it writes.

**Ids are written at least 4 digits and grow one digit by themselves; never reused until the level's cap (13 digits, all of u64), then the lowest freed one, the wrap counted** (`2026-12-08-nini-ids-grow-one-digit-and-wrap-at-the-cap`, 2026-12-08)

- A level writes ids at least width digits, 4 by default (1048576 ids); the level's file may set another. A number that needs more digits is written with more: nini_zzzz is followed by nini_10000. No jump from 5 to 8, no marker: the width grows one digit as the counter does.

- Ids of every width are keys of one hash map, because the key is the number and each number has one spelling. Order is the number's, held in memory; text order holds within one width only.

- A removed id is left as gone, and a moved one as gone with the path of ids it has now. Neither is given again while the counter has room.

- The counter has room up to the level's max-width, 13 digits (all of u64) by default; a level may set less. At the cap the lowest freed id is taken, and the level's wrapped count rises by one, so whoever holds an old id can tell it may name another thing now. A program that creates and deletes in a loop thus runs out only when that many things are present.

*Why.* Measured (research nini-ids-measured, runs.txt): the largest directory found holds 23175 entries, ~/Projects' 5382, the median 4 - four digits are 45 times the largest. tests/id.rs shows mixed widths in one map and the order breaking across widths. Read (research nini-id-alphabets): reuse without a generation caused PID races and close-and-reuse bugs; ext4 and pidfd added a generation; PostgreSQL never reuses. The author: use a freed id only when the combinations end, planned from the start for programs that create and delete (turn 2026-12-08-162913); a width that grows by itself, side by side in one map (turn 2026-12-08-172000).

<details><summary>What was weighed and not chosen</summary>

5 digits by default, the author's example: one more character on every id for a room no directory here comes near; a level may still set 5. A jump from 5 to 8 digits: adds a rule and a gap for nothing a one-digit growth does not give. A width letter first, as FoundationDB's tuple layer does, to keep text order across widths: a character on every id for an order no one reads from text - people order by name, programs by number. A fixed width of 13 forever: every id 18 characters long. Reusing the lowest free id at once, as file descriptors do: a holder of an old id silently reaches another thing.

</details>

*Binds:* nini's core and every vocabulary it writes.

**One name per id, unique in its vocabulary and found by a reverse map in one lookup; beside it a free description and alternative names, not unique; a move takes a new id and carries them** (`2026-12-08-nini-names-unique-with-description-and-also`, 2026-12-08)

- Each id has exactly one name, unique in its vocabulary. The vocabulary is held as two hash maps, id to entry and name to id, so checking a wanted name is one lookup.

- Beside the name: a description, free text, and also, alternative names - the same thing from other views - not unique and never a key.

- The level's file sets a naming style. The default, safe, is a lowercase letter, then lowercase letters, digits and underscore: a name that is also a file name, a URL segment and an identifier. A level may choose any (all text but slash, NUL and surrounding spaces) for names only ever shown.

- Only nini writes a vocabulary. A thing's full identity is its path of ids from the root it is counted from.

- A move to another level gives the thing a new id there and carries its name, description and also; if the name is taken there, the move is refused until another is given. Here it is left as gone with its new path, so a holder of the old one can follow (Wikidata's redirect).

*Why.* The author settled it (turn 2026-12-08-172000): id and name always unique on the level of the file, a description and an array of alternative names arbitrary and only for explanation; the check as cheap as the hash map; a move takes a new id and carries the name. Wikidata does the same - label, description, aliases - and leaves a redirect on a merge (research nini-prior-art).

<details><summary>What was weighed and not chosen</summary>

Several names per id with a preferred flag (the author's first thought, dropped by him): the uniqueness check becomes a scan or several maps, and which name is the name is a second fact to keep. Names unique only together with the description, as Wikidata: a name is how someone reaches the id, so it must reach one. Keeping the id on a move: ids are counted per level, so the same number may be taken there. No trace on a move: a holder of the old path is lost.

</details>

*Binds:* nini's core, its command line and its navigator.

**A level's vocabulary is nini.edn in the directory, written only by nini, one writer at a time; on disk a thing is its id plus a file's extension, or keeps its name when pinned** (`2026-12-08-nini-vocabulary-is-nini-edn`, 2026-12-08)

- Each directory nini keeps holds its vocabulary as nini.edn: visible, in the directory, travelling with it. It is not an entry of its own map. Other vocabularies of the same directory (another language, another view) are nini.VIEW.edn later; nini.edn is the one in use unless the navigator is told otherwise.

- The format is EDN: a map with :nini/style, :nini/width, :nini/max-width, :nini/next, :nini/wrapped, :nini/entries (each id a keyword, :nini_0000, to a map of :name, :description, :also as a set, :ext, :pinned) and :nini/gone. JSON is a second adapter of the same model, for jq and any tool that reads no EDN. The core knows neither: it holds the model, the format is an adapter.

- Only nini writes the file, one writer at a time: a lock, a new file written beside it, then renamed over it.

- On disk a folder is its id (nini_0000) and a file is its id plus the extension its name had (nini_0001.rs), so programs that know nothing of nini still open it by type. An entry may be pinned: then it keeps its name on disk, because a program finds it by that name (Cargo.toml, .git, README.md); nini still gives it an id and names it.

*Why.* The author leans to EDN and asked for its upsides and downsides (turn 2026-12-08-162913). Read and measured (research nini-vocabulary-format): EDN holds the model as it is - keywords, a set for alternative names, comments - and was 9.7% smaller than JSON for 1000 entries; its weakness is its Rust crates, which an adapter can close. A file in the folder travels with it, where gvfs's private store does not (research nini-prior-art). 2.3% of the files under ~/Projects are found by their names, and programs open files by extension (research nini-names-on-disk).

<details><summary>What was weighed and not chosen</summary>

JSON as the file: every tool reads it, but no comments, sets or keywords, and 9.7% larger; kept as an adapter. TOML, the reading researcher's pick for its crates (toml_edit keeps comments): only nini writes the file, so comment keeping weighs little, and it has no sets. RON, KDL, S-expressions: few tools, comments lost on rewrite (RON) or crates unmaintained. The file name default.nini: its extension says nothing of its format, so no editor or tool knows it. A hidden .nini: a vocabulary the person cannot see is a vocabulary that drifts unseen. A private store outside the directory (gvfs, a database): lost on every copy. Every file renamed to a bare id: Cargo, git and xdg-open stop finding things.

</details>

*Binds:* nini's core and its adapters; every directory nini keeps.

**Two programs over one core: a pure Rust crate (the vocabulary, ports for store, format and listing); the nini command declared with argenv as one adapter; a navigator taking the core in as a rhizcut** (`2026-12-08-nini-two-programs-ports-and-adapters`, 2026-12-08)

- The core is one Rust crate with no file system, format or command line in it: the vocabulary model and its operations (next, add, rename, also, remove, move, drift), and three ports - a store (bytes of a vocabulary in, bytes out), a format (EDN, JSON) and a listing (the names a directory holds, for drift). Adapters: the file store (nini.edn under a lock), the EDN and JSON formats, the command line, the navigator. This is the canon's ports and adapters.

- The nini command is declared with argenv. It reads and writes the current directory's nini.edn and nothing else: it never creates, moves or deletes a file or folder. It gives the next id, checks a wanted name, writes the entry, and answers as one Rust type rendered by --format edn, json or text. check reads a listing given to it and reports drift.

- The navigator is a small Rust program taking the core in as a rhizoid cutting (rhizcut), linked in-process with no command line between. It shows each thing's name with its id small above it, and which vocabulary is in use; it creates folders and files under their ids; a rename changes the vocabulary, never the disk; add and delete keep the vocabulary in step. Programs that do not know nini (Zed, the shell) see ids until each is adapted.

- The first trial is one new directory under ~/Projects, not existing projects renamed.

*Why.* The author (turns 2026-12-08-162913 and 2026-12-08-172000): a small Rust command with argenv that does not work with the file system; its core abstracted by ports and adapters, the proper architecture from the canons; a navigator simpler than Dolphin that rhizcuts nini instead of using its command line; one directory in ~/Projects to begin with. Paths of existing projects are held by worktrees and configs (research nini-names-on-disk). Every system that kept its map honest owned the tools that touch it (research nini-prior-art).

<details><summary>What was weighed and not chosen</summary>

One program doing both: the command line and the navigator would share their adapters' faults, and scripts need the command without a window. The navigator calling the nini command: text and a process between two Rust programs that can share the crate (the lens's argument). A FUSE file system showing names over ids (TrueNames, TMSU): a daemon and a mount for every program, at a measured 15% cost, and the shell would see names again - the concept says programs reach ids. Renaming the existing ~/Projects tree for the trial: breaks held paths for nothing a new directory does not show.

</details>

*Binds:* the builders of nini-core, nini-cli and nini-navigator.

**argenv's declaration also declares what a program gives back, so --format edn or json needs no handwork, and a program can be called with a contract document instead of argv - parsing one rendering** (`2026-12-08-nini-asks-argenv-for-output-and-calls`, 2026-12-08, amends `2026-12-07-the-command-line-is-a-rendering`)

Amending 2026-12-07-the-command-line-is-a-rendering in part, as findings for argenv's owner (upstream items, carried by the Top):

- (a) What argenv already renders from one declaration - usage, man page, completions for four shells, the JSON contract - is also rendered by the program itself (prog argenv contract, prog argenv completions SHELL), and the contract can be written as EDN as well as JSON.

- (b) An output contract beside the input one: each command declares the Rust type it answers with, and argenv renders it as EDN, JSON or text under one declared --format - the libxo and kubectl pattern, and MCP's outputSchema; the published contract carries the output's schema as OpenAPI carries a response's.

- (c) A call made with a contract document: prog argenv --edn (or --json) reads a document of the declared keys' values on stdin and runs as if parsed from argv, with the same checks. Argument parsing becomes one rendering for shells; a varlink door (already decided) is the same call over a socket.

- (d) A direction only, not asked yet: an interactive presentation of a program's contract completing values from their declared ranges, and programs chained by matching one's output contract to another's input.

*Why.* The author (turn 2026-12-08-172000 and his first): the contract says what a program takes but not what it gives; inspiration from Swagger, which is the same over another interface; a program should take a piece of argenv contract as invocation, bypassing parsing; the interactive and chained presentation a future direction. Read (research nini-argenv-gaps): argenv v0.4.0 renders usage, man and completions from a JSON contract and has neither (b) nor (c); libxo, kubectl, nushell and MCP's output schemas show (b) working; varlink shows (c) for services.

<details><summary>What was weighed and not chosen</summary>

Each program writing its own --json by hand (util-linux, iproute2 one by one): the shape drifts from the code and no contract says it. Parsing text afterwards (jc): breaks when the text changes. Adopting jdx/usage's KDL spec as the contract: input only, and a second declaration beside the Rust one. A call by contract only over varlink: a socket and a service for what a one-shot command can take on stdin.

</details>

*Binds:* argenv's owner, through the Top; one-research's backlog argenv-renders-its-doors.

## 5. Next, and what proves each done

| Step | Status | Waits on | Proof |
|---|---|---|---|
| Carry nini's findings to argenv's owner: (a) the contract also as EDN and rendered by the program itself; (b) an output contract beside the input; (c) a call made with a contract document instead of argv; (d) a direction: an interactive presentation completing from the contract's ranges, programs chained by contracts | done | - | not said |
| The nini command line, declared with argenv: next, add, rename, also, remove, show, check - it reads and writes only the current directory's nini.edn, never creates or deletes anything else, and answers as EDN, JSON or text | open | nini-core | a test to write: in an empty temporary directory, nini add --name research --format edn answers the entry with id nini_0000, nini.edn is the only file there, and a second add of research is refused with the id that holds the name |
| The nini core: a Rust crate holding a level's vocabulary as two hash maps (id to entry, name to id) - add, rename, remove, move, the cap and its wrap, drift - with EDN and JSON adapters, no file system in it | open | - | research/name-is-not-identity/2026-12-08/nini/tests/vocabulary.rs: all 7 tests pass against the core (fail 2026-12-08: every operation is todo!()) |
| A small navigator in Rust that takes nini's core in as a rhizcut: shows names with the id small above, which vocabulary is in use, creates folders and files under their ids, renames in the vocabulary only, keeps nini's records in step on add and delete | open | nini-core | a test to write: driven headless, the navigator creates a folder named research in an empty directory - the disk holds nini_0000 and nini.edn names it research; a rename to notes changes nini.edn and leaves the disk as it was; deleting it leaves nini_0000 as gone |
| A first trial: one new directory under ~/Projects kept by nini - things made through the navigator and the command line, lived with for a while, what other programs (Zed, the shell, git) do with ids noted | open | nini-cli,nini-navigator | a test to write: nini check over the trial directory finds no drift after a week of use, and the notes of what broke are recorded as research |

The id as decided and the failing test of the core are in [nini/](../../research/name-is-not-identity/2026-12-08/nini/): `cargo test` passes `tests/id.rs` and fails `tests/vocabulary.rs` until the core is built. Ask: `tad q next --about name-is-not-identity`

**For argenv's owner** (upstream items, carried by the Top; argenv's own base takes them only through its owner):

- A call made with a contract document: prog argenv --edn|--json reads the declared keys' values on stdin and runs as if parsed from argv, with the same checks (`argenv-call-by-contract`, finding, accepted)
- A direction, not a request: an interactive presentation completing values from the contract's ranges, and programs chained by matching output contracts to input contracts (`argenv-contract-chaining`, information, accepted)
- The contract, usage, man page and completions rendered by the program itself (prog argenv contract|completions SHELL), the contract as EDN as well as JSON (`argenv-edn-contract`, finding, accepted)
- An output contract beside the input: each command declares the type it answers with; argenv renders it under one declared --format edn|json|text and publishes its schema (`argenv-output-contract`, finding, accepted)

Ask: `tad q upstream --upstream argenv`

## 6. Still open

- What happens when every abbreviated name in one of our kernel drivers is spelled out in full under a frame like the agents' ABBR--role--domain--purpose (the first part the abbreviation of the rest): does the compiled code stay the same, what changes for its readers, and which frame of groups fits every kind of name in code and describes itself? (`kernel-names-spelled-out`)
- How does nini apply to code - identifiers of a program as ids in a hash map with names a vocabulary beside them, as Unison does by hash - and where along the lowering chain would such a vocabulary live? The author, 2026-12-08: it depends on the structure the file is used in, so that structure is adapted to have a notion of nini; for Rust it is a research of its own, with the IDE accounted for (a language without its IDE is not a language) - later. (`nini-in-code`)
- When two machines (or two clones synced by git) each add to the same directory's vocabulary, both counters give the same next id: is a level's counter owned by one machine, split by a prefix per machine, or merged by renumbering one side - and what does a merge of nini.edn look like? (`nini-two-writers`)

## 7. Where it came from

*The author, 2026-12-08T16:29:13+01:00:* "its called nini - name is not identity . its a system of using a hash (url,names,variable names, and so on. all names compatible) instead of typing in string values, and storing that hash alongside an arbitrary name that someone actually wants to use. and an interactive representation concept of presenting desired, human readable name from the made vocabulary hashmap. basically the concept best fits for the filesystem, for a start (but later on we will use it in code as well). where each folder can have a file .nini next to it that will contain the mapping for filenames and current level directory names, that is easily transferable to hash map (maybe edn will work best for the format. need to consider) , and a folder is created only through a system that will read the .nini of the current level bump the hash enumeration (we will not use random hash, just enumerate sequentially from last used) and the system will propose a new name and add a record for desired name. basically i think it can be made into a small cli program for a start (rust, argenv, autocomplete from argenv(also need to look into making autocompletes, man, contract(json/edn), generation from argenv as part of argenv as smooth and easy as possible. also a programs cli output in json/edn(if we settle that edn is better) so that programs dont poop arbitrary output but use argenv for it, i think its a gap in the current argenv, where the contract says what it takes but doesnt define what it gives when its the same arg/env program surface, that gap should be closed i think, that way json/edn/etc flag for a cli program to give output in them can produce such autput automatically without much handwork from a developer when they use argenv) , that cli will not work with filesystem, it just reads default.nini ((probably best to call the file nini.[a format that we settle on edn/json/other that works best (i tend to edn, or just want to know its upsides and downsides) from the current directory (there can be multiple .nini  in the same directory. more on that later) and when we request a new entry it just looks at the file, bumps a hash number from the previous one takes our desired name (checks that names dont duplicate in that level) and gives back an entry that this hash is this name(arbitrary string(but best to keep that string names/urls/vars compatible too,just in case. can be a style prefferense in nini cli that is read from .nini file of a level )),  and from there another small program to work with filestructures, some navigator/browser like dolphin(it will not actually need the argenv surface, when it can rhizcut the nini and use its functions/structures/etc directly), but simpler and in rust can then create a directory, a file, and display in the view of filestructure names from nini. instead of hashes, for convenience (still displaying hash as a small font above the name), and displaying what vocabulary file is currently used to do that. and when we rename something through that view program it doesnt actually rename any file or folder, it gives us option to rename the current entry or add an alternative one(need to figure out the best way to organize multiple names per hash, and how to best switch between them, maybe they can just be an array and a flag next to it with id of preffered name), and so on, when we add/delete something the view program talks with nini to keep records up to date (we use freed up hash only when possible combinations end, when we have enumerated to the end(which will not be easy, but we have that bit in the nini just in case. if something will dynamicly create and delete filestructures that can actually happen so nini needs to account for that from the start, so that we run out of hashes to use only if there is really that amout of entities present on that level)) . that covers working with filestructure from filebrowser, the viewing program, but in all other programs that doesnt have understanding of nini, like zed names will make no sense, and its ok, we will adopt them to work with it one at the time as we need it. and we dont need to jump to renaming the whole filesystem structure, we will just use one directory in ~/Projects to begin with.  maybe someone already did, tried and uses something like that, thats for the research to find out.   and again, research, design, concept first, for actually building all that we will talk after it. do you get the idea? can you relay back, in better words where needed ?" (`tad q row --id 2026-12-08-162913`)

*The author, 2026-12-08T17:20:00+01:00:* "oh, and here is some thinking with another agent, some info to help us to settle on the actual format (base36, base32 etc (should be easily enumeratable, bumpable) and to settle on the best default length, and maybe we can use variable size hash (need to research can they work side by side if we decide to load them into one hash map) , i mean say we use base36 5 chars long by default, and if thats not enough, nini automatically starts to use 8 chars or something(im not an expert how best to work with this, so needs research and design considerations, explanations), so that that nini.xxx file stays compatible for being loaded into a real hashmap structure, in rust for example, with all hashmap goodies of fast navigation to an element and so on.   " [pasted: his talk with another agent about base64, base32, base36 and 64-bit sizes - material, not his words: research/name-is-not-identity/2026-12-08/author-turns.md]  "  "Names must be unique within a level. The level's file can also set a naming style, for example that names stay safe as URLs and identifiers too." yes, and if at least one name in array of names for one id is unique to all other names in the whole hashmap for the level its exceptable too, though need to figure out a way to check names just like the hashmap too, so that this operation isnt expensive, basically when we add new name we can try to access an entry in the hashmap using names as hashmaps and if nothing comes back, its ok, if comesback entry that has alternative name its ok too (give that nini is managed only through nini, the only name for an id will be guaranteed to be unique), maybe instead of this bullshit of trying to have more names in the same nini its better to just add, description field to an id, where id and name are always unique on the level of the file, and we have description and alternative names array that are arbitrary and just for explanation of the same from different view perspectives, ye, i think that should be better.  "It reads the vocabulary file in the current directory," and its core is abstracted, from working with filesystem and all that stuf, the proper architecture from canons, practices, ports and adapters hexagonal and so on.  "The output side: today argenv's contract says what a program takes, but not what it gives back. Declaring the output on the same surface means a flag such as --format edn or --format json produces structured output by itself, so programs stop printing arbitrary text. This extends one-research's earlier decision that a program's surface is declared once." i think inspiration can be taken from swagger, because it basically swagger over another interface, with some cli conventions.  and another gap that follows from it, a program that uses argenv should be able to take a piece of argenv contract or the whole contract as invocation with `blabla-cli argenv --json[--edn,--etc]` or something , bypassing parsing shenanigans all together . and that way parsing itself can be just a current convenience for shells, where for programs that use such argenv we will be able to use another, presentation aspect of argenv to chain commands, extracting parsing from a specific program into a specific aspect of argenv, or rather reusing the same existing one that programs are currently using so we could use custom interactive presentation of argenv with dynamic auto completes for a cli program selection of values from ranges in supplied contract and so on `prog1-cli $(argenv  subcommand --option asdb --asdf (uses input contract, output contract options in invocation by default)) | chains of other programs`. last part is a future design direction.  "Identity across directories. An id is unique only within its level, so a thing's full identity is its path of ids. If I move a file to another directory, does it get a new id there and carry its names along?" good question, seems that its the best solution for it.  "The id itself. You wrote "hash", but you also said it's enumerated in sequence. So it's a counter written in a compact, name-safe alphabet such as base32, not a hash of content. Right?" yes. but its hash in a sense that i talk about it in between there somewhere, that we should be able to load the whole thing as a hashmap in programming stack like rust, or in some other tool, so that accessing an entry by the same id is fast just like with a hashmap.  3. we dont relate it to rhizome just yet. its like with the lens, lens is not a thing its a concept, and nini isnt a thing its a concept, we just talk about implementing it for directories, but the concept isnt tied to it, the concept is an idea, a mindset, its like those top most layers of the lowering-pipeline that currently doesnt exist in the world and isnt implemented to be tied to the pipeline." (`tad q row --id 2026-12-08-172000`)

*The author, 2026-12-08T17:32:56+01:00:* ""and a name is only how someone presents it" and name is just a convinience, relative navigation to the id, but nothing relies on the name, only on id, name needed only as a convenience for someone to be able to navigate to the id with relative navigation, but reliable at the same time.   "identifiers can't start with a digit, so code may need a letter prefix;" i think there is no need to do code a special case, we can add prefix everywhere, so that the string has at least something that tells what it is , something like `nini-xxxx..."` .  yes, lets go with it" (`tad q row --id 2026-12-08-173256`)

*Between his turns the Top relayed the concept back in its own words; his quotes of it are marked by his quotation marks, and the last "yes, lets go with it" started this research.*

<details><summary>The 32 sources, each with what was taken and the day it was read</summary>

- [File System Programming Guide: Display Names (Apple, retired)](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPFileSystem/Articles/DisplayNames.html) - read 2026-12-08: a .localized folder maps its real name to a display name per language; code must still use the real name; used for system folders
- [argenv (argenv-opencommons) at v0.4.0](https://github.com/argenv-opencommons/argenv) - read 2026-12-08: the argenv command renders usage, a man page and completions (bash, zsh, fish, nushell) from a JSON contract with a published schema; no output contract, no EDN, no call by contract document
- [crates.io API](https://crates.io/api/v1/crates) - read 2026-12-08: versions, release dates and downloads of serde_json, toml, ron, kdl, edn-rs, edn-format, lexpr, crockford, data-encoding, clap_complete, clap_mangen, usage-lib, zlink, varlink, rmcp
- [Base 32 (Douglas Crockford)](https://www.crockford.com/base32.html) - read 2026-12-08: 0-9 and letters without I, L, O, U, in ASCII order; U left out against accidental obscenity; decoding forgives case and I, L, O
- [desktop.ini: LocalizedResourceName (Microsoft Learn, archived)](https://learn.microsoft.com/en-us/previous-versions/aa932126(v=msdn.10)) - read 2026-12-08: a file in a folder gives the name Explorer shows, honoured only when the folder is read-only
- [edn: extensible data notation](https://github.com/edn-format/edn) - read 2026-12-08: maps, vectors, sets, keywords, tagged literals, comments; no commas needed
- [FoundationDB: tuple layer encoding](https://github.com/apple/foundationdb/blob/main/design/tuple.md) - read 2026-12-08: an integer of 1-8 bytes is written after a type byte that says its length, so keys of every width sort as their numbers
- [Using GVFS metadata (Red Hat Enterprise Linux 7 guide)](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/7/html/desktop_migration_and_administration_guide/using-gvfs-metadata) - read 2026-12-08: metadata:: attributes live in a private store on one machine and follow a file only when moved through GIO
- [Inode (Wikipedia)](https://en.wikipedia.org/wiki/Inode) - read 2026-12-08: the inode is a file's identity, a directory entry maps a name to its number; a rename changes only the entry; numbers are per file system and reused
- [Johnny.Decimal forum: JDex out of sync with filesystem](https://forum.johnnydecimal.com/t/jdex-out-of-sync-with-filesystem/2800) - read 2026-12-08: people report the index of ids and names falling out of step with the folders
- [usage: a specification for CLIs (jdx)](https://usage.jdx.dev/) - read 2026-12-08: one KDL spec renders completions for five shells, Markdown, man pages, clients and a breaking-change lint; imports clap and Cobra; covers input only
- [Johnny.Decimal: the JDex](https://johnnydecimal.com/10-19-concepts/11-core/11.05-the-jdex/) - read 2026-12-08: folders named number then name; the index of ids and names is the system, not the file system; counters per category
- [On the lexicographic representation of numbers (arXiv 1505.00458)](https://arxiv.org/pdf/1505.00458) - read 2026-12-08: nested length prefixes make numbers of any size sort as text; read through the lexnum and ELEN readmes, not the paper whole
- [libxo: Introduction](https://libxo.readthedocs.io/en/latest/intro.html) - read 2026-12-02: one set of xo_emit calls renders text, XML, JSON or HTML chosen at run time by --libxo; same code path and format strings for all styles.
- [Model Context Protocol: tools (spec 2025-06-18)](https://modelcontextprotocol.io/specification/2025-06-18/server/tools) - read 2026-12-08: a tool declares inputSchema and an optional outputSchema; with one, the reply must carry conforming structuredContent
- [The oCIS storage driver: a deconstructed file system (CERN)](https://indico.cern.ch/event/970232/contributions/4157935/) - read 2026-12-08: nodes stored by id, names and metadata in extended attributes and symlinks: the nearest deployed Linux system
- [Perkeep: permanode schema](https://perkeep.org/doc/schema/permanode) - read 2026-12-08: a permanode is a signed random number; its title and attributes come from signed claims applied in order
- [Petname (Wikipedia)](https://en.wikipedia.org/wiki/Petname) - read 2026-12-08: a petname system is a local table mapping a person's own names to keys and back; a name is local, the key global
- [RFC 4648: The Base16, Base32, and Base64 Data Encodings](https://www.rfc-editor.org/rfc/rfc4648) - read 2026-12-08: base32hex (0-9A-V) keeps the sort order of what it encodes; base64url's two signs and case
- [SANS ISC diary 25912: desktop.ini display names](https://isc.sans.edu/diary/25912) - read 2026-12-08: attackers use desktop.ini to show a folder under a false name
- [Semantic File Systems (Gifford, Jouvelot, Sheldon, O'Toole, SOSP 1991)](https://doi.org/10.1145/121132.121138) - read 2026-12-08: directory names read as queries over files' attributes, the directories virtual; research that did not spread
- [varlinkctl(1), systemd 262](https://www.freedesktop.org/software/systemd/man/latest/varlinkctl.html) - read 2026-12-02: commands info, list-interfaces, list-methods, introspect, call, list-registry, list-sockets, validate-idl; replies as JSON with --json=pretty|short.
- [TMSU](https://tmsu.org/) - read 2026-12-08: tags kept in a database beside the files, seen through a FUSE mount; the site's copyright ends at 2016
- [TrueNames: a FUSE file system of lasting ids and names built from metadata](https://cedric.cnam.fr/fichiers/art_3227.pdf) - read 2026-12-08: gives applications a lasting unique id and builds file names from structured metadata, about 15% overhead; whether it was used is not known
- [The big idea - Unison docs](https://www.unison-lang.org/docs/the-big-idea/) - read 2026-12-02: each definition is identified by a 512-bit SHA3 hash of its syntax tree with dependencies replaced by hashes; names are separately stored metadata; parse/typecheck cache is never invalidated; concedes the existing text-tool ecosystem is given up.
- [varlink](https://varlink.org/) - read 2026-12-02: interface description format and protocol, plain-text, type-safe, discoverable, self-documenting; bindings include Rust.
- [Wikibase: id counters](https://doc.wikimedia.org/Wikibase/REL1_35/php/md_docs_2storage_2id-counters.html) - read 2026-12-08: Q-ids come from one central counter table; failed writes use numbers up, leaving gaps
- [Help:Label (Wikidata)](https://www.wikidata.org/wiki/Help:Label) - read 2026-12-08: an item has a Q-id and per language a label, a description and aliases; labels need not be unique, but no two items share label and description
- [Zettelkasten forum: Luhmann's ids](https://forum.zettelkasten.de/discussion/comment/13615) - read 2026-12-08: Luhmann's ids grow by branching to place a note by its neighbour; digital users moved to timestamp ids so nobody coordinates
- [zlink](https://github.com/z-galaxy/zlink) - read 2026-12-07: varlink in Rust declared on an impl block (#[interface]); the IDL generated at compile time and served by GetInterfaceDescription; streams as 'more' replies; 0.9.1 on 2026-11-20
- [Zooko's triangle (Wikipedia)](https://en.wikipedia.org/wiki/Zooko%27s_triangle) - read 2026-12-08: no name is at once secure, global and memorable
- [The Zotero data directory](https://www.zotero.org/support/zotero_data) - read 2026-12-08: attachments live in folders named by 8-character random keys, mapped to titles in SQLite; moving files while Zotero runs can damage data

</details>

