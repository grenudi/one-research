Material for the question event-lisps-and-layers (2026-12-07): each Lisp's composition layers as its own toolchain
prints them for one function, `(add a b)`, the CPU's event features on the author's desktop, and the failing test
handed on. The page docs/event-lisps-and-layers.md is composed from the rows (tad q event-lisps-and-layers); the
findings are the research rows event-lisps-field-2026-12-07, lisp-layers-measured-2026-12-07 and
lisp-hardware-paths-2026-12-07, their sources in tad q row. Everything here was read-only: the Lisps came from the
Nix store (nix build --no-link), nothing was installed into the system.

- `racket/` - Racket 9.3 CS: the expanded module, the schemified linklet, Chez's cp0 output, Chez's assembly
  (`PLT_LINKLET_SHOW`, `_CP0`, `_ASSEMBLY`). Every procedure entry decrements Chez's event counter (`$trap`).
- `guile/` - Guile 3.0.12: Tree-IL and CPS (`layers.txt`), bytecode (`bytecode.txt`, with `handle-interrupts`).
- `sbcl/` - SBCL 2.6.9: `compile-file :trace-file` - IR1, IR2 (VOPs), assembly and disassembly; a generic add
  (61 bytes, calls +) and a fixnum add (12 bytes).
- `chicken/` - CHICKEN 5.4.0: canonical and CPS forms (`csc -debug 23`), C (`csc -t`), `C_check_for_interrupt`.
- `gambit/` - Gambit 4.9.5: expansion, GVM (`jump/poll`), C.
- `ecl/` - ECL 26.5.5: C.
- `clasp/` - Clasp 3.0.1: bytecode on `defun`, LLVM IR after `compile` (224 lines).
- `jank/` - jank 20261127: C++ (`compile-module --output-target cpp`), LLVM IR from jank's clang 23 (cut at 200 of
  3904 lines for one add), x86-64 (1870 lines).
- `cpu-events.txt` - the CPU's event flags: MONITORX/MWAITX yes; UMWAIT (waitpkg) and user interrupts (uintr) absent.
- `told_by_the_cpu.rs` - the failing test: a write wakes its waiter in hardware within 2 us at the median, saying
  who wrote it and why. It fails today: no `one_events`.
- `beyond-pcs.md` - the survey beyond PCs (ARM and RISC-V boards, SoCs with fabric on the chip, small FPGAs, phones),
  after the author's turn 2026-12-07-195019.
- `events-field.md`, `hardware-paths.md` - the two read-only surveys behind the rows, with their sources.
