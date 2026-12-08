# graph-in-lowering-chain, 2026-12-08: the graphs along Rust's lowering chain, read live and counted

The material of the research graph-in-lowering-chain (`tad q about --subject graph-in-lowering-chain`): where a graph
like the rhizome's lives along the chain from Cargo to the linker, read by one Rust program and counted on the author's
desktop, and what a small change in a rhizoid cutting rebuilds.

- [runs.txt](runs.txt) - every count, with the command that made it and the subject (grenudi/rust-ide-one at 36a7fa4).
- [pipeline-stages.jsonl](pipeline-stages.jsonl) - the stages of compilation and their substages, loaded with
  `ikb pipeline-stages-surveyed` (table pipeline_stages; `tad q pipeline-stages`).
- [chain-graphs.jsonl](chain-graphs.jsonl) - the graphs along the chain, each at its step, loaded with
  `ikb chain-graphs-surveyed` (table chain_graphs; `tad q chain-graphs`).
- [graphs/](graphs/) - the probes, one Rust program per way in: `ra` holds rust-analyzer's crate graph, definitions,
  reference graph and MIR in-process from grenudi's rhizoid cutting and re-asks after an edit in memory; `llvm` counts
  LLVM's values and uses through the system's libLLVM 23 (llvm-sys); `objects` the symbol graph of an object file;
  `dumps` the MIR rustc writes out. Its tests (`tests/identity.rs`) are the failing test of decision
  2026-12-08-the-rhizome-graph-is-held-at-rust-analyzer: two of three fail until the definition fingerprint exists.
- [units/](units/) - cargo's unit graph, held by linking cargo 0.101.0 as a crate.
- [held/](held/) - rustc's own graphs held live, added the same day once the author installed Arch's rustc-dev
  (research rustc-graphs-measured): a rustc_driver program cargo runs as the library's rustc, built with
  RUSTC_BOOTSTRAP=1; it holds the crate's definitions, DefPathHashes, MIR and query dependency graph in its process
  and writes rustc's reference graph. `graphs/src/bin/raedges.rs` writes rust-analyzer's the same way,
  `graphs/src/compare.rs` lays them side by side and names each difference, `graphs/tests/held.rs` checks that none
  is unnamed. [held-runs.txt](held-runs.txt) - its counts, and rustc's stable hash asked on identity.rs's cases.

Not here: the rebuild measure's scratch copy (it ran in a scratch folder against a worktree of the cutting, the way
`rhizoid use-worktree` patches it - the flags are in runs.txt).
