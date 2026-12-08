# nini (name is not identity)

**What it is.** A thing is its id and nothing relies on a name: the id a counter, enumerated in sequence and loaded into a hash map; a name only a convenient, reliable way for someone to reach the id, kept in a vocabulary beside it, changed without touching the thing (decision 2026-12-08-nini-name-is-not-identity). First applied to directories: ids written nini_ and Crockford base32 (2026-12-08-nini-ids-are-crockford-counters), growing one digit, reused only at the cap (2026-12-08-nini-ids-grow-one-digit-and-wrap-at-the-cap), one unique name with a description and alternative names (2026-12-08-nini-names-unique-with-description-and-also), a nini.edn per directory (2026-12-08-nini-vocabulary-is-nini-edn), a command and a navigator over one core (2026-12-08-nini-two-programs-ports-and-adapters).

**In plain words.** Today a file is known by its name: rename a folder and every script, bookmark, link and config that held the old path breaks, and a thing that two people would call differently must pick one name for both. nini turns this round. Each thing gets an id - a plain counter, the next number in its directory, written like nini_0007 - and every program and record holds that id. The name is kept beside it in a small vocabulary file in the same directory (nini.edn), with a description and other names people may know it by. Renaming is then a change to the vocabulary only: nothing on disk moves, nothing that held the id breaks. A navigator shows the names, with the id small above each; programs that have not learned nini see the ids until they are taught. The vocabulary loads into a hash map, so going from id to name, or name to id, is one lookup. Programs and scripts gain from it as they are: they hold the id, so a rename never breaks them, and nothing they do needs a name. The only cost is a minor inconvenience for people, in tools that do not yet show a name over each id the way the navigator does - a shell, an editor - until each is taught, one at a time. A file an existing program looks up by a fixed name (Cargo.toml) keeps that name pinned in the vocabulary, so it too works as it is.

**As the world knows it.** Keeping identity apart from name is one of computing's oldest moves. A Unix file system already does it below the surface: a file is an inode, a number, and a directory entry is only a name pointing at it, so a rename touches the entry alone. Databases do it with surrogate keys: a row is known by a number, and its name is a column that may change. Wikidata gives every item a Q-number and, per language, a label, a description and aliases. The Unison language keeps code by a hash and names in a separate map, so renaming never breaks a program. Petname systems carry it to people: a name is local and personal, the key is global, and Zooko's triangle says no single name can be secure, global and memorable at once. What keeps happening is that the name leaks back into identity: paths in scripts, file names that programs look up, links in documents. Every attempt to show friendly names over ids on a desktop (desktop.ini, .localized, GNOME's metadata) has split the person's view from the shell's, because only the file manager knew the map.

*Also called:* identity and naming, name binding, display names, petnames, surrogate keys, the inode and its links. *Seen outside us:* Unix inodes (a name is a directory entry pointing at the identity), git tree objects (a name per id in each directory), Unison (code by hash, names apart), Wikidata (Q-ids with labels, descriptions and aliases), databases' surrogate keys, desktop.ini and .localized display names

---

*How to read this. A concept of ours, composed from the research database (`tad q concept --of nini`): its notion (`tad q row --id nini`), the 6 decisions it names, the 6 findings of the question it came out of, and the author's words - the same rows the research pages show, nothing copied. Noted 2026-12-08. The other concepts are listed at the end.*

## What it rests on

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

## Where it was first used

**nini, name is not identity: can a thing be known by an id alone - a counter, enumerated in sequence, loaded into a hash map - with names only a convenient way to reach it, and how does it apply first to directories: the id's alphabet and width, the vocabulary file, the nini command declared with argenv, a small navigator, and what it asks of argenv?** (`name-is-not-identity`)

The whole of it: [name-is-not-identity.md](../name-is-not-identity.md).

- argenv renders usage, man pages and completions from a JSON contract, but declares no output and takes no call by contract; libxo, kubectl, nushell, MCP's output schema and varlink show each way (`tad q row --id nini-argenv-gaps`)
- Crockford base32 in lower case writes a counter safe in names, URLs and identifiers, sorts at one width, and has no i, l, o, u; widths sort only with the length first; reuse needs a generation (`tad q row --id nini-id-alphabets`)
- Here a directory holds 4 entries at the median and 23175 at most; a number key is found in 55 ns, a written id in 117; ids of every width are keys of one map, but text sorts them wrong (`tad q row --id nini-ids-measured`)
- 2.3% of the files under ~/Projects bear names programs look them up by (Cargo.toml, .git, README.md); 9 worktrees hold absolute paths: an id cannot be every name on disk (`tad q row --id nini-names-on-disk`)
- Ids apart from names is old and works where one program owns the map (git trees, Unison, Wikidata); it fails where tools go around it (Zotero, org-id, TMSU); nobody does nini on Linux (`tad q row --id nini-prior-art`)
- EDN fits the vocabulary (keywords as ids, sets of names, comments) and is 9.7% smaller than JSON, but its Rust crates are the weakest; JSON reaches every tool, TOML has the best crates (`tad q row --id nini-vocabulary-format`)


## Where it came from

*The author, 2026-12-08T16:29:13+01:00:* "its called nini - name is not identity . its a system of using a hash (url,names,variable names, and so on. all names compatible) instead of typing in string values, and storing that hash alongside an arbitrary name that someone actually wants to use. and an interactive representation concept of presenting desired, human readable name from the made vocabulary hashmap. basically the concept best fits for the filesystem, for a start (but later on we will use it in code as well). where each folder can have a file .nini next to it that will contain the mapping for filenames and current level directory names, that is easily transferable to hash map (maybe edn will work best for the format. need to consider) , and a folder is created only through a system that will read the .nini of the current level bump the hash enumeration (we will not use random hash, just enumerate sequentially from last used) and the system will propose a new name and add a record for desired name. basically i think it can be made into a small cli program for a start (rust, argenv, autocomplete from argenv(also need to look into making autocompletes, man, contract(json/edn), generation from argenv as part of argenv as smooth and easy as possible. also a programs cli output in json/edn(if we settle that edn is better) so that programs dont poop arbitrary output but use argenv for it, i think its a gap in the current argenv, where the contract says what it takes but doesnt define what it gives when its the same arg/env program surface, that gap should be closed i think, that way json/edn/etc flag for a cli program to give output in them can produce such autput automatically without much handwork from a developer when they use argenv) , that cli will not work with filesystem, it just reads default.nini ((probably best to call the file nini.[a format that we settle on edn/json/other that works best (i tend to edn, or just want to know its upsides and downsides) from the current directory (there can be multiple .nini  in the same directory. more on that later) and when we request a new entry it just looks at the file, bumps a hash number from the previous one takes our desired name (checks that names dont duplicate in that level) and gives back an entry that this hash is this name(arbitrary string(but best to keep that string names/urls/vars compatible too,just in case. can be a style prefferense in nini cli that is read from .nini file of a level )),  and from there another small program to work with filestructures, some navigator/browser like dolphin(it will not actually need the argenv surface, when it can rhizcut the nini and use its functions/structures/etc directly), but simpler and in rust can then create a directory, a file, and display in the view of filestructure names from nini. instead of hashes, for convenience (still displaying hash as a small font above the name), and displaying what vocabulary file is currently used to do that. and when we rename something through that view program it doesnt actually rename any file or folder, it gives us option to rename the current entry or add an alternative one(need to figure out the best way to organize multiple names per hash, and how to best switch between them, maybe they can just be an array and a flag next to it with id of preffered name), and so on, when we add/delete something the view program talks with nini to keep records up to date (we use freed up hash only when possible combinations end, when we have enumerated to the end(which will not be easy, but we have that bit in the nini just in case. if something will dynamicly create and delete filestructures that can actually happen so nini needs to account for that from the start, so that we run out of hashes to use only if there is really that amout of entities present on that level)) . that covers working with filestructure from filebrowser, the viewing program, but in all other programs that doesnt have understanding of nini, like zed names will make no sense, and its ok, we will adopt them to work with it one at the time as we need it. and we dont need to jump to renaming the whole filesystem structure, we will just use one directory in ~/Projects to begin with.  maybe someone already did, tried and uses something like that, thats for the research to find out.   and again, research, design, concept first, for actually building all that we will talk after it. do you get the idea? can you relay back, in better words where needed ?" (`tad q row --id 2026-12-08-162913`)

*The author, 2026-12-08T17:20:00+01:00:* "oh, and here is some thinking with another agent, some info to help us to settle on the actual format (base36, base32 etc (should be easily enumeratable, bumpable) and to settle on the best default length, and maybe we can use variable size hash (need to research can they work side by side if we decide to load them into one hash map) , i mean say we use base36 5 chars long by default, and if thats not enough, nini automatically starts to use 8 chars or something(im not an expert how best to work with this, so needs research and design considerations, explanations), so that that nini.xxx file stays compatible for being loaded into a real hashmap structure, in rust for example, with all hashmap goodies of fast navigation to an element and so on.   " [pasted: his talk with another agent about base64, base32, base36 and 64-bit sizes - material, not his words: research/name-is-not-identity/2026-12-08/author-turns.md]  "  "Names must be unique within a level. The level's file can also set a naming style, for example that names stay safe as URLs and identifiers too." yes, and if at least one name in array of names for one id is unique to all other names in the whole hashmap for the level its exceptable too, though need to figure out a way to check names just like the hashmap too, so that this operation isnt expensive, basically when we add new name we can try to access an entry in the hashmap using names as hashmaps and if nothing comes back, its ok, if comesback entry that has alternative name its ok too (give that nini is managed only through nini, the only name for an id will be guaranteed to be unique), maybe instead of this bullshit of trying to have more names in the same nini its better to just add, description field to an id, where id and name are always unique on the level of the file, and we have description and alternative names array that are arbitrary and just for explanation of the same from different view perspectives, ye, i think that should be better.  "It reads the vocabulary file in the current directory," and its core is abstracted, from working with filesystem and all that stuf, the proper architecture from canons, practices, ports and adapters hexagonal and so on.  "The output side: today argenv's contract says what a program takes, but not what it gives back. Declaring the output on the same surface means a flag such as --format edn or --format json produces structured output by itself, so programs stop printing arbitrary text. This extends one-research's earlier decision that a program's surface is declared once." i think inspiration can be taken from swagger, because it basically swagger over another interface, with some cli conventions.  and another gap that follows from it, a program that uses argenv should be able to take a piece of argenv contract or the whole contract as invocation with `blabla-cli argenv --json[--edn,--etc]` or something , bypassing parsing shenanigans all together . and that way parsing itself can be just a current convenience for shells, where for programs that use such argenv we will be able to use another, presentation aspect of argenv to chain commands, extracting parsing from a specific program into a specific aspect of argenv, or rather reusing the same existing one that programs are currently using so we could use custom interactive presentation of argenv with dynamic auto completes for a cli program selection of values from ranges in supplied contract and so on `prog1-cli $(argenv  subcommand --option asdb --asdf (uses input contract, output contract options in invocation by default)) | chains of other programs`. last part is a future design direction.  "Identity across directories. An id is unique only within its level, so a thing's full identity is its path of ids. If I move a file to another directory, does it get a new id there and carry its names along?" good question, seems that its the best solution for it.  "The id itself. You wrote "hash", but you also said it's enumerated in sequence. So it's a counter written in a compact, name-safe alphabet such as base32, not a hash of content. Right?" yes. but its hash in a sense that i talk about it in between there somewhere, that we should be able to load the whole thing as a hashmap in programming stack like rust, or in some other tool, so that accessing an entry by the same id is fast just like with a hashmap.  3. we dont relate it to rhizome just yet. its like with the lens, lens is not a thing its a concept, and nini isnt a thing its a concept, we just talk about implementing it for directories, but the concept isnt tied to it, the concept is an idea, a mindset, its like those top most layers of the lowering-pipeline that currently doesnt exist in the world and isnt implemented to be tied to the pipeline." (`tad q row --id 2026-12-08-172000`)

*The author, 2026-12-08T17:32:56+01:00:* ""and a name is only how someone presents it" and name is just a convinience, relative navigation to the id, but nothing relies on the name, only on id, name needed only as a convenience for someone to be able to navigate to the id with relative navigation, but reliable at the same time.   "identifiers can't start with a digit, so code may need a letter prefix;" i think there is no need to do code a special case, we can add prefix everywhere, so that the string has at least something that tells what it is , something like `nini-xxxx..."` .  yes, lets go with it" (`tad q row --id 2026-12-08-173256`)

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

## The concepts

- [The lens (a way of working)](lens.md) - The lens: join where a shape is made, keep it as live data, draw text only when someone looks - what it is, as the world knows it, the decisions it rests on, where it was first used, the author's words
- **nini (name is not identity)** (this page) - nini, name is not identity: a thing is its id and nothing relies on a name; a name is a convenient, reliable way to reach the id

