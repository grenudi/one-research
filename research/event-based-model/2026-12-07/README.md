Material for the question event-based-model (2026-12-07): the three read-only surveys behind its findings, the
read-only counts taken on the author's desktop, the 40 ways a change reaches others as JSON Lines, and the failing test
handed on. The page docs/event-based-model.md is composed from the rows (tad q event-based-model); the findings are the
research rows about event-based-model, their sources in tad q row.

- `channels.jsonl` - the 40 ways, one per line, loaded with `ikb change-channels-surveyed`; read back with
  `tad q change-channels`.
- `hardware.md` - does hardware tell or is it asked: interrupts, doorbells, coherence, MWAIT, clockless circuits,
  polling at volume, and what it carries of who, when, why.
- `rust-and-locks.md` - the borrow checker as a static exclusion proof, Tree Borrows as the event-shaped spec, and what
  each lock and its replacements keep of who, when, why.
- `our-own-case.md` - practice 47, the keeper and our records counted as the actor model and an event log.
- `consensus.md` - the author's second turn tested: sharing chosen from a view of every actor, against one owner; the
  closed world and the open one, and whether a single writer stays.
- `measures-cachyos.txt` - read-only counts on the CachyOS desktop with their commands: locks and their holders,
  waiters, open files, inotify and fanotify, audit, interrupts, polling, the tick. Nothing was changed.
- `who_acts_on.rs` - the failing test: the os-data reader answers who acts on a path now, from the kernel's records.
  It fails today: no `os_data::acts_on`.

The change-channels survey's notes were returned in the session, not kept as a file: its facts are the rows of
channels.jsonl and the sources each row names.
