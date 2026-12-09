# one-research

Probing toward **one**: a machine treated as what it is - one machine, one typed system of related data, with
programs as views, states and functions over it - instead of a pile of programs and files joined by strings.

Nothing of the one system is built here. This is where the probing itself is kept, as a
[tad](https://github.com/creation-guidelines/tad-engine) knowledge base following
[ideal-knowledge-base](https://github.com/grenudi/ideal-knowledge-base): the pains of our own work that ask
for it, the notions as they emerge, the systems of the world that already hold a piece of it, the questions
still open, the decisions, and the author's words that started it.

## Map

| Here | What it is |
|---|---|
| `tables.toml` | the tables, declared: notions, pains, candidates, questions, measures, and the standing ones (research, sources, decisions, backlog, turns, ...) |
| `data/` | the rows (never read to answer: ask a query) |
| `queries/`, `records/` | the named questions and the named ways to write |
| [`OVERVIEW.md`](OVERVIEW.md) | the front page: the whole probing as one document for any reader - plain words and the world first, details folded, diagrams |
| [`docs/composed/`](docs/composed/README.md) | the research pages, each the answer of one query written down whole - a Lisp for one, what a script needs, the OS as data, actors, a program's surface and composition, no one-offs, Koyaanisqatsi, the tree of needs, event Lisps, the event-based model, hardware-aware Rust, the ways; its README is their index, made from the rows |
| `docs/` | the composed pages above, and on your own machine the pages tad renders one per table (`tad render`; ikb renders them after each record) - those are made on demand and never committed (`.gitignore`) |
| `research/` | each research row's own material, by subject and date: `research/SUBJECT/YYYY-MM-DD/` |
| `bin/` | the base's scripts: install tad and ikb at their pins, write the composed pages, check the licences |
| `Makefile` | `make land-check`: the checks every change passes, the steps CI runs - land runs it on the merged tree before main moves |
| `.github/workflows/` | the check every change passes: rows and rules, canonical data, the table pages render, the composed pages exactly what the data writes, licences |
| `AGENTS.md` | how to ask and record |
| `idealkb.toml`, `REUSE.toml`, `.gitignore` | the ideal-knowledge-base release this base follows; the licence of every path; the table pages kept out of git |

A page in `docs/composed/`, and `OVERVIEW.md`, is never edited by hand: change the rows (or the query), then `ikb compose`, and commit the pages with the change - CI refuses a page that is not what the data writes. A new composed page is a query plus a row: `ikb composed-page --page docs/composed/NAME.md --query NAME --about SUBJECT --brief ...`.

Ask: `tad q about --subject one`, `tad q pains`, `tad q notions`, `tad q answers`, `tad q candidates`, `tad q questions`, `tad q shrinking`.

Where it stands: the first probe (2026-12-02) ended in a direction - one is the typed join among owners of facts,
over mainline Linux - recorded as decision `2026-12-02-one-is-the-join-among-owners`.

## Licence

0BSD: [LICENSE](LICENSE).
