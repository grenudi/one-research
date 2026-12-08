# name-is-not-identity, 2026-12-08: nini measured, the world read

The material behind the research rows about `name-is-not-identity` (`tad q about --subject name-is-not-identity`):
what was counted on the author's desktop, the two surveys of the world, and the crate holding the id as decided and
the failing test of the core. The rows are the findings; this folder is only what they rest on.

| File | What it holds |
|---|---|
| [runs.txt](runs.txt) | Every count, with the command that made it: entries per directory, names programs look up by name, the probe's hash-map timings and file sizes, the tests' state |
| [prior-art.md](prior-art.md) | Who separated identity from name - inodes, Unison, petnames, desktop.ini and .localized, Wikidata, tag file systems, git trees, Perkeep, Zotero, Johnny.Decimal, Zettelkasten - and how each fared |
| [ids-formats-contracts.md](ids-formats-contracts.md) | Writing a counter as text (base36, base32hex, Crockford), widths that grow, reuse of freed ids; the vocabulary file's format (EDN, JSON, TOML, RON, KDL); command-line contracts beyond input |
| [nini/](nini/) | `src/lib.rs` the id as decided and the core's shape; `src/bin/probe.rs` the measure; `tests/id.rs` passes; `tests/vocabulary.rs` the failing test of the core (backlog `nini-core`) |

Run: `cd nini && cargo test` (5 pass, 7 fail until the core is built) and `cargo run --release --bin probe -- 1000000`.
