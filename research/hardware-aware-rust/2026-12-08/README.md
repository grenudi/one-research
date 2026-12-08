Material for backlog item oxur-weighed (2026-12-08): Oxur's two-way converter, oxur-ast 0.2.0, run through
skin-round-trip-measured's law on our own crates, on grig (x86_64 znver2, Arch rust 1.100.1). Asked by the author's
turn 2026-12-08-073605; the finding is the research row oxur-round-trip-counted.

- `oxur-round-trip/` - a small Cargo project. `src/lib.rs` takes one file through Oxur's own chain (syn, from_syn,
  Generator, print_sexp, Parser, AstBuilder, generate_rust) and says where it stopped, what Oxur could not spell,
  whether the Rust came back byte for byte and with the same token trees, and how many plain comments came back.
  `src/main.rs` (`oxur-round-trip count DIR...`) counts every `.rs` file under the directories given.
  `tests/oxur_round_trip.rs` is skin_round_trip.rs's three tests with Oxur as the skin. `examples/show.rs` prints one
  file's trip whole. Build and run from inside it: `cargo test --release`; `cargo run --release -- count DIR...`.
- `oxur-round-trip-count.tsv` - the count over 204 files of eight of our repositories (rust-ide-one, logik-one,
  ideal-agent, ideal-knowledge-base, tad-engine, git-rhizoid, lab-agent, open-commons-observatory), one line each,
  totals and the reasons at the end (`#` lines). Home paths are written `~`; nothing else was edited.
- `oxur-round-trip-tests.txt` - the tests as they ran: one passes, two fail (the program stops at `let`; no comment
  comes back).
