Material for the question a-program-composition (2026-12-07): one small Rust program compiled on the author's machine
(grig: x86_64 znver2, Linux 7.3.7-cachyos; rustc 1.100.1 with LLVM 23.1.5, clang, go 1.27.4, gdb, binutils) and
printed at every layer from its text to the CPU; the same loop in C and Go beside it; and the failing test handed on.
The page docs/a-program-composition.md quotes these files; the rows (tad q layers) say what each layer is.

- `layers/` - one file per layer, numbered as in `tad q layers`: `00-sum.rs` the program; `01-tokens.txt` the token
  trees (printed by the proc macro `01-tokens-dump-macro.rs`, since rustc has no flag for tokens); `02` to `05` the
  AST, expanded program, HIR and THIR (`rustc -Z unpretty=...`, with `RUSTC_BOOTSTRAP=1`; the trees cut to the
  function); `06`, `07` MIR built and optimised; `08` LLVM IR as rustc hands it over (`-C no-prepopulate-passes`);
  `09` the passes of `opt -passes='default<O3>'` run and the ones that changed it; `10` LLVM IR optimised; `11`
  GlobalISel (`llc -global-isel -stop-after=...`); `12`, `13` machine instructions after SelectionDAG and after
  register allocation (`llc -stop-after=finalize-isel`, `virtregrewriter`) and llc's 203 machine passes; `14` MC with
  encodings (`llc -asm-show-inst -show-mc-encoding`); `15` the assembly; `16` the object file (readelf, objdump);
  `17` the link command (`rustc --print link-args`); `18` the executable (readelf, ldd); `19` the loader
  (`LD_SHOW_AUXV=1`, `LD_DEBUG=libs,statistics`); `20` the CPU at the function's first instruction (gdb); `21` main
  without `black_box` - the whole program folded to `exit(30)`.
- `beside/` - `sum.c` through clang -O2 (its AST, LLVM IR and assembly) and `sum.go` through go build (its machine
  code and the 26 SSA phases GOSSAFUNC printed).
- `skin_round_trip.rs` - the failing test: Rust shown in an s-expression skin over rust-analyzer's lossless tree and
  read back must give the same text byte for byte; what the skin cannot spell is listed. It fails today: no skin.
- Absolute paths of the scratch directory are replaced by `.`; nothing else was edited.
- `idea_realised_by.rs` - the failing test of the idea layers (added the same day, after the author's second turn):
  an idea row names the Rust items that realise it, and a check reading the code says whether each exists and is
  done (todo!() is not), and works out which ideas use which from the calls. It fails today: no blueprint crate.
  The two surveys behind the idea layers were read-only research; their findings are the rows `ideas-as-structure-systems` and
  `the-parts-of-an-idea`, their sources in `tad q row`.
