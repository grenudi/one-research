# Rust's borrow checker, and locks: what each knows of who, when and why (read 2026-12-07, read-only survey)

What was found when the author's reading was tested: that the borrow checker is a local event model, turned inside
out, and that the OS offers only locks, which carry nothing about who holds them, when or why. Each fact names where
it was read.

## The borrow checker: a static exclusion proof, not an event model
- **What it checks.** Since NLL (RFC 2094), a lifetime is a set of points in the control-flow graph.
  https://rust-lang.github.io/rfcs/2094-nll.html
  In Polonius, a region is a set of loans. A point where a loan becomes invalid is an error if the loan is still
  live there.
  https://smallcultfollowing.com/babysteps/blog/2018/04/27/an-alias-based-formulation-of-the-borrow-checker/
  https://rust-lang.github.io/rust-project-goals/2026/polonius.html
- **It is proved to hold.** RustBelt (POPL 2018) is a machine-checked proof that safe Rust is sound.
  https://plv.mpi-sws.org/rustbelt/popl18/
- **It is a proof, not an event model.** It is made once, at compile time. No one is told anything at run time: the
  compiled program carries no loans and no record of who holds what. It removes the need to tell.
- **The event-shaped part exists, but only as a specification.** Tree Borrows (PLDI 2025) "informs" every reference
  of every access through a state machine. Stacked Borrows (POPL 2020) came before it. Both run in Miri, the checker
  for unsafe code, never in shipped programs.
  https://iris-project.org/pdfs/2025-pldi-treeborrows.pdf
  https://plv.mpi-sws.org/rustbelt/stacked-borrows/
- **Closest kin.** Ownership is "single writer, multiple readers", which is the invariant of cache coherence. DRust
  (2024) builds distributed shared memory on Rust ownership and drops explicit invalidation.
  https://arxiv.org/html/2406.02803v2
  No paper maps &mut and & onto MESI states line for line; that mapping is folklore.
- **Where Rust stops.**
  - Deadlocks are "safe" Rust. https://doc.rust-lang.org/nomicon/races.html
  - A Mutex cannot say who holds it. https://doc.rust-lang.org/std/sync/struct.Mutex.html
  - RefCell enforces the same rule at run time and panics on a conflict.
    https://doc.rust-lang.org/std/cell/struct.RefCell.html
  - memmap2 marks mapping a file `unsafe`, because the file may be changed "in or out of process", where the borrow
    checker cannot see. https://docs.rs/memmap2/latest/memmap2/struct.Mmap.html
- **Contracts between parties.** Ownership that crosses between parties, checked as a contract, is Singularity's
  channel contracts with an exchange heap (EuroSys 2006) and session types.
  https://www.read.seas.harvard.edu/~kohler/class/aosref/fahndrich06language.pdf
  https://github.com/Munksgaard/session-types

## Locks: why they exist, and what they cost
- **Origin.** Dijkstra's EWD123 defines semaphores and names the "deadly embrace".
  https://www.cs.utexas.edu/~EWD/transcriptions/EWD01xx/EWD123.html
- **Deadlock.** Coffman 1971 gives four conditions for deadlock (read from a secondary source).
  https://www.cs.virginia.edu/~cr4bd/3130/F2023/readings/deadlock.html
- **Convoys.** Lock convoys were described in 1979. https://blog.acolyer.org/2019/07/01/the-convoy-phenomenon/
- **Priority inversion.** Mars Pathfinder suffered it in 1997, because priority inheritance was off by default.
  https://www.cs.unc.edu/~anderson/teach/comp790/papers/mars_pathfinder_long_version.html
- **Without locks.** Herlihy (1991) showed compare-and-swap is universal for wait-free structures.
  https://cs.brown.edu/~mph/Herlihy91/p124-herlihy.pdf

## What each mechanism keeps of who, when and why
- **Linux flock, POSIX and OFD locks.**
  - Who: /proc/locks and lslocks give the holder's pid and command. OFD locks show pid -1.
  - When and why: nothing.
  - Locks are advisory. Mandatory locking was removed in Linux 5.15.
  - https://man7.org/linux/man-pages/man5/proc_locks.5.html
  - https://lore.kernel.org/linux-man/6cde9f13-cb35-375d-377e-7730452a1ef4@gmail.com/T/
- **Futex.** An uncontended futex keeps no state in the kernel. A priority-inheritance futex keeps the owner's TID in
  its word.
  https://man7.org/linux/man-pages/man2/futex.2.html
  https://docs.kernel.org/locking/rt-mutex-design.html
- **Lockdep.** It knows which lock class is taken while holding which, as order and not as time. It is a debug tool:
  checking every acquisition in full would be unusably slow.
  https://docs.kernel.org/locking/lockdep-design.html
- **Windows share modes.** A file opened with share mode 0 refuses every later open with ERROR_SHARING_VIOLATION.
  This is where "file is in use" comes from.
  https://learn.microsoft.com/en-us/windows/win32/api/fileapi/nf-fileapi-createfilew
- **Windows Restart Manager.** RmGetList returns who holds a file: the pid, the process start time and the app name.
  It gives no why, and no time since the file was held. It was built for installers.
  https://learn.microsoft.com/en-us/windows/win32/api/restartmanager/ns-restartmanager-rm_process_info
- **Linux unlink while open.** Unlinking an open file succeeds; the file lives until its last descriptor closes. So
  "in use" is rare on Linux. https://man7.org/linux/man-pages/man2/unlink.2.html
- **RCU.** Readers record almost nothing. Writers still lock among themselves.
  https://docs.kernel.org/RCU/whatisRCU.html
- **PostgreSQL MVCC.** Each row version keeps xmin and xmax, the transactions that made and ended it: who, as a
  transaction, and order. It keeps no why. A conflict ends in a serialization failure (40001), and the application
  retries.
  https://www.postgresql.org/docs/current/ddl-system-columns.html
  https://www.postgresql.org/docs/current/transaction-iso.html
- **Go channels.** Ownership moves only by convention, and the same guidance still advises a mutex in places.
  https://go.dev/doc/effective_go#sharing
- **Software transactional memory.** Transactions abort and retry, and they compose, which locks do not.
  https://www.microsoft.com/en-us/research/publication/composable-memory-transactions/
- **CRDTs.** Replicas converge with no coordination, but only for data types designed to merge.
  https://www.cs.tufts.edu/~nr/cs257/archive/marc-shapiro/CRDTs_SSS-2011.pdf

## Verdict
- **On the borrow checker.** The author is right that it enforces one writer or many readers per place, that a loan
  behaves like a subscription a write invalidates, and that it stops at the process. He is wrong that it is an event
  model turned inside out. It is a static exclusion proof that makes telling unnecessary. The event-shaped model,
  Tree Borrows, exists only as the specification that a checker runs.
- **On locks.** No lock records why it was taken. When is recorded at most as a process's start time (Restart
  Manager). Who is often known: /proc/locks, Restart Manager, PI futexes, lockdep, and MVCC's xmin. The OS rarely
  shows it to the person who needs it.
