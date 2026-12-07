Material for the question the-tree-of-needs (2026-12-07): the tree of a program's needs as JSON Lines, the measures
taken on the author's machine, and the failing test handed on. The page docs/the-tree-of-needs.md is composed from the
rows (tad q the-tree-of-needs); the findings are the research rows needs-tree-2026-12-07, needs-not-findable-2026-12-07
and representation-not-data-2026-12-07, their sources in tad q row. The three surveys behind them were read-only.

- `needs.jsonl` - the tree, 76 needs, one per line, loaded with `ikb program-needs-surveyed`; read it back with
  `tad q program-needs` (`--under ID` for one branch). Each row's provider was observed on 2026-12-07 with the command
  it names.
- `measures-cachyos.txt` - read-only counts on the CachyOS desktop, 2026-12-07, with the commands: GPU, outputs and
  modes, compositor, audio, buses, toolkits, TLS, JSON, image, 2D, audio and crypto libraries, ways to ask about the
  screen and the hardware, the local search tools and what they hold, portals, Wayland globals, and the copies of 22
  common libraries on disk (412) grouped by where they lie. Nothing was changed.
- `providers_of_a_need.rs` - the failing test: the os-data reader answers "what provides need N here" from the owners
  that declare it (kernel, Wayland globals, packages), with how it was asked. It fails today: no `os_data::needs`.
