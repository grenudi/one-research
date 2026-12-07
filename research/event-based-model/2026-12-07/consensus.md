# Sharing chosen from a view of every actor, against one owner (read 2026-12-07; a read-only survey)

This file tests the author's turn of 2026-12-07 20:20:32. He holds that ownership itself is a workaround for not
seeing the whole: once every actor on a state is visible, the way they share it is chosen by consensus among them.
The sources are recorded in the base; ask with `tad q row --id ID`.

## What holds
- **Seeing every participant makes deadlock-freedom true by construction.** A choreography projected to each
  endpoint is deadlock-free by construction (Carbone & Montesi 2013; HasChor 2023; Choral 2020).
  Sources: carbone-montesi-choreo, haschor.
- **Agreeing first removes contention.** Calvin orders all transactions before taking any lock, and then needs no
  distributed commit. Source: calvin-2012.
- **The modes he names already exist:**
  - *Not depending on the state at all:* RCU readers use no synchronisation. Source: kernel-rcu.
  - *A hold window:* a lease gives write control for a term. Source: gray-cheriton-leases.
  - *No coordination where it is not needed:* CALM shows monotonic programs need none, and 10 of TPC-C's 12
    invariants need none, which runs 25 times faster. Sources: calm-2020, bailis-coordination-avoidance.
- **The closed world is certified in practice.**
  - Schedulability with every task known (Liu & Layland 1973). Source: liu-layland.
  - The priority ceiling protocol (1990). Source: priority-ceiling.
  - The time-triggered architecture, whose guardian cuts off any node that sends outside its slot (Kopetz 2003).
    Source: kopetz-tta.

## What does not hold
- **Wherever writes conflict, one writer acts at any moment.**
  - In hardware coherence, exactly one owner of a block at a time, moving on demand. Source: coherence-primer.
  - In Rust, one mutable reference.
  - In Calvin, exclusive locks still, granted in the agreed order.
  - In Raft, one leader per term. Source: raft-2014.
  - EPaxos is leaderless only when commands commute.
  - Seeing the whole changes who chooses the writer, and for how long. It does not remove the single writer.
- **Ownership has reasons other than not seeing.**
  - Local reasoning keeps proofs small even when the whole is visible. Source: local-reasoning.
  - Failure isolation: Erlang processes share no data to bound an error. Source: armstrong-thesis.
  - Authority against untrusted parts. Source: miller-robust-composition.
  - Code that arrives later: an analysis cannot assume it saw the whole program. Source: hirzel-online-analysis.
- **Global descriptions have limits.**
  - Projection is restrictive, so many protocols cannot be typed (Scalas & Yoshida 2019, disputed in part in
    2024). Source: scalas-yoshida-mpst.
  - Failures remain elusive in choreographies. Source: choreo-failures.
  - Roles must be known in advance.

## Closed world and open world
- **Closed world.** Every actor and its accesses are known, and failures are detectable. Here seeing all works.
  On one host the kernel knows when a process dies, so FLP's premise, that a death cannot be detected, does not hold.
- **Open world.** Across machines, FLP holds: consensus may not terminate. CAP holds: not consistency, availability
  and partition tolerance all at once. With traitors, agreement needs more than two-thirds loyal.
  Sources: flp-1985, gilbert-lynch-cap, byzantine-generals.
- **Every consensus needs a protocol all follow.** That is true of Raft, Paxos, priority ceiling, coherence and the
  time-triggered architecture alike. That protocol is the "one sharing system nobody bypasses" he asked for.

## One owner: workaround or chosen outcome?
It can be either, and the two can be told apart.
- **A workaround** is an owner fixed in advance and for good, because nobody could see who else acts.
- **A chosen outcome** is a single writer picked from the view, bounded to a block, a term or a lease, and chosen
  again.
- **Ownership that is not about seeing at all** is kept for proofs, failure isolation and authority.
