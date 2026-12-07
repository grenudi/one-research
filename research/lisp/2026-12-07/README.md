# A Lisp for one: the material behind research `lisp-landscape-2026-12-07` (2026-12-07)

What was read and checked for the question `a-lisp-for-one`: should one have a Lisp, which, for what, and how it
sits beside Rust. Everything here was read on 2026-12-07 from the projects' own repositories (GitHub API),
crates.io, Repology and the projects' pages; the URLs are the sources rows the research and candidates cite.
Model and effort: the research lead ran on Claude Opus 5.5 at low effort, with one read-only researcher
subagent (same model) for the outside reading; the load-bearing facts (MetaCarp's existence, authors and flags;
Carp's release and warning; the Helix pull request's state; the Rust Datalog crates' last pushes) were
read again by the lead through the GitHub API before anything was written on them.

| File | What it holds |
|---|---|
| `author-pasted-2026-12-07-lisps-guix-data-and-ids.md` | the author's message and the talk he pasted, whole: his questions are his words, the answers only leads |
| `landscape.md` | each Lisp and each neighbour, as read: runtime, how it reaches Rust, state, risk |
| `checks.md` | each claim of the pasted talk this research leans on, checked against its source: true, partly, false |
| `themes.md` | the author's six themes, and what in the world answers each - a Lisp, a model, a store |
| `practice.md` | second pass (high effort): who runs Steel, Carp, Guix, NixOS, Datomic, Coalton, Janet, Racket, and where each broke for its users - behind `lisp-in-practice-2026-12-07` |
| `census.jsonl` | the whole field: 110 Lisps and Lisp-like systems, one JSON object per line (id, name, lineage, memory, host, typing, purpose, maturity, seen, users, note, url, licence), read by a researcher subagent from lists, registries and the projects' APIs; loaded as candidate rows by `ikb candidates-surveyed` - behind `lisp-field-2026-12-07` |
