# Prior art: identity apart from the name, read 2026-12-08

Who has kept a thing's identity (a stable id) apart from its human name, above all for files and directories, and
how it went. A researcher subagent read these pages on 2026-12-08; the condensed notes are ours.

**In short.** Keeping the id apart from the name is old, and it works when one program owns the map and people go
through that program: git trees, Unison, Wikidata, Perkeep and Plan 9 all work this way. It fails when ordinary tools
reach the stored objects without the map: Zotero storage, org-id, desktop.ini, `.localized` and TMSU all show it. The
closest model of nini is a git tree object, a per-directory map from name to id. nini differs from git in two ways:
its ids are counters, not hashes, and each entry has a description and alternative names, which git has nowhere to
keep. No Linux project was found that does exactly this: files named by id with a vocabulary per directory.

| System | Model | Per directory? | Id | Fate, lesson |
|---|---|---|---|---|
| Unix inodes and hard links ([wiki](https://en.wikipedia.org/wiki/Inode)) | the inode is the identity; a directory entry maps a name to it; a rename touches only the entry | yes | a number per file system, reused | everywhere; the number does not survive a copy, a backup or another file system; tools never fully came to terms with hard links (one file, many names) |
| Unison ([the big idea](https://www.unison-lang.org/docs/the-big-idea/)) | names are metadata stored apart, not part of the hash; a rename is instant and breaks nothing | per namespace | hash | active; works because Unison owns the whole toolchain (editor and store too); text editors and git cannot see its code |
| Petnames, Zooko's triangle ([petname](https://en.wikipedia.org/wiki/Petname), [triangle](https://en.wikipedia.org/wiki/Zooko%27s_triangle)) | no name is secure, global and memorable at once; a local table maps between them | per person | key | widely cited, little built; a name is local and belongs to a person, the id is the global part |
| Windows desktop.ini `LocalizedResourceName` ([Microsoft](https://learn.microsoft.com/en-us/previous-versions/aa932126(v=msdn.10)), [SANS](https://isc.sans.edu/diary/25912)) | a file in the folder gives the name Explorer shows; only if the folder is read-only | yes | the folder's own name | attackers use it to show a false name; the June 2026 Windows security update stopped it showing when the file carries Mark-of-the-Web |
| macOS `.localized` ([Apple, retired](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPFileSystem/Articles/DisplayNames.html)) | a strings table in the folder maps the real name to a display name per language; code must still use the real name | yes | the real name | used only for system folders; the document is retired |
| GNOME gvfs metadata ([Red Hat](https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/7/html/desktop_migration_and_administration_guide/using-gvfs-metadata)) | attributes in a private store on one machine; follow a file only when moved through GIO | no | path | a name only the file manager knows splits the person's view from the shell's and the backup's |
| Wikidata ([labels](https://www.wikidata.org/wiki/Help:Label), [id counters](https://doc.wikimedia.org/Wikibase/REL1_35/php/md_docs_2storage_2id-counters.html)) | Q-id with a label, a description and aliases per language; label and description together unique; a merge leaves a redirect | no, one space | a counter from one central table; failed writes leave gaps | thriving; the nearest model of nini's entry; one allocator; redirects for merges |
| Semantic File Systems ([Gifford et al. 1991](https://doi.org/10.1145/121132.121138)), TMSU ([tmsu.org](https://tmsu.org/)), Placeless Documents ([Dourish](https://www.dourish.com/publications/2000/tois-placeless.pdf)), Lifestreams | directories as queries; tags in a database with a FUSE view; properties instead of a place; a time stream | no | path, tags | research that did not spread; TMSU appears quiet since 2016 |
| TrueNames ([paper](https://cedric.cnam.fr/fichiers/art_3227.pdf)) | a FUSE file system giving applications a lasting id and building file names from metadata, about 15% overhead | no | id | the nearest academic twin; whether it was used is not known yet |
| Plan 9 qids, git trees, Nix store, IPFS | the server's qid path; blobs by hash, each tree a per-directory name to id table; `hash-name` paths; CIDs | git: yes | hash or server number | git is nini's shape with hashes; renames are not recorded, git guesses them; Nix works because only Nix writes the store |
| Perkeep permanodes ([schema](https://perkeep.org/doc/schema/permanode)) | a permanode is a signed random number; its title comes from signed claims | no | random | sound, little used; random ids need no coordination |
| Zotero ([data](https://www.zotero.org/support/zotero_data)) | folders with 8-character random keys, titles in SQLite | no | random | used; moving files while Zotero is open can damage data - a common complaint |
| Apple Photos, Lightroom, org-id, Obsidian, Logseq, Notion exports | UUID files inside a library; a catalog over paths; UUIDs with a central locations file; block ids; 32-hex ids in exported names | no | uuid, random | each says other tools must not touch the library; org-id's locations file goes stale |
| Johnny.Decimal ([JDex](https://johnnydecimal.com/10-19-concepts/11-core/11.05-the-jdex/)) | folders named `AC.ID name`, number and name together; the index is the system, "your filesystem is not your index" | per category | counter | used; overlapping systems prefix `SYS.AC.ID`; its forum reports the index falling out of step with the folders |
| Luhmann's Zettelkasten ([forum](https://forum.zettelkasten.de/discussion/comment/13615)) | ids like `21/3d5b` grow by branching, placing a note by its neighbour | per branch | counter | one writer, no collisions; digital users moved to timestamps so nobody coordinates |
| ownCloud oCIS decomposedfs ([CERN talk](https://indico.cern.ch/event/970232/contributions/4157935/)) | nodes stored by id, names and metadata in extended attributes and symlinks | yes | uuid | the nearest deployed Linux system |

**Pitfalls the sources show.**
- *Drift.* A map kept apart from the files goes stale whenever a tool goes around it (org-id, JDex, TMSU, gvfs). Git avoids it because the map is the commit itself.
- *Tools that do not know the map.* Every system that worked either owns all its tools (Unison, Nix, Photos) or keeps a human hint in the name on disk (Nix, Johnny.Decimal, Notion exports).
- *Copies and backups.* Metadata held elsewhere is lost on a copy (gvfs). A file that travels inside the folder survives (`.localized`, desktop.ini).
- *Two machines, one counter.* Wikidata keeps one central allocator; Johnny.Decimal prefixes a system; Zettelkasten users and Perkeep moved to time or random ids. No system found merges two counters after they split.
- *Case-insensitive file systems.* A single-case alphabet; Crockford's also avoids look-alikes.

**Lessons for nini.** One program owns the map (or a hint stays on disk); the vocabulary lives inside the directory and travels with it; never reuse an id lightly, leave a redirect for a move; one writer per vocabulary, or a prefix per machine; a check that finds files without an entry and entries without a file.
