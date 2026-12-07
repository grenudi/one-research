# Our own case: how our work shares state (measured 2026-12-07, origin/main ec0a482)

The Top asked us to test whether our own ways already work as the actor model and event sourcing. This file holds the
counts, taken on our own records and history, with the command for each.

## What our ways are
- **Practice 47:** "A fact has one owner; everyone else asks it or refers to it by identity."
  This is the actor model's single owner of state. Others **ask** the owner; they are not told when it changes.
- **The keeper role:** "the only session that changes one shared resource, serving its queue under a lease."
  This is an actor with a mailbox. A change to the device happens only through the keeper, in queue order, and its
  health report is the reply.
  - Nothing bypasses it: the guard hook refuses a change made elsewhere.
  - There are no locks among the sessions. A lease names who holds the queue, and until when.
- **Messages between sessions are told.** A session pushes a message into another session's conversation, with a
  named sender. The Top's message to this session is one.

## Our records as a change log
Counted with `git log origin/main` and `tad sql`.
- **Every change to the base carries who, when and why.**
  - 33 commits on main.
  - 32 of them carry `Landed-by:`, the session that landed it.
  - 30 subjects begin with their kind and subject ("research: event-based-model - ...").
  - The body says why.
  - Git is a change channel that discards nothing of who, when or why. But it is **asked**: others fetch it. Nobody
    is told.
- **Decisions are never edited.** Of 24 decisions:
  - 1 is superseded whole by a later one,
  - 11 are amended in part by later ones (`--supersedes`, `--amends`; tad q decided).
  - This is event sourcing for decisions: the current state is read from the chain of decisions.
- **Turns are appended, never changed.** 35 turns, 20 of them linked to the turn before (`--after`).
- **The rest is edited in place.** Backlog rows are replaced: 8 earlier versions were removed in git's diffs of
  data/backlog.json. The state in data/*.json is the current state, not replayed from events. The only log of how it
  changed is git.

## What holds of the Top's reading
- **Practice 47 and the keeper are the actor model applied to agents.** One owner per fact or resource, changes
  through it in order, and no locks. Measured: it keeps working without a lock between sessions.
  - Where it is weaker than the actor model: an owner's change is not pushed to those who depend on it. They ask
    again. This is the same gap the author names for the OS.
- **tad is close to event sourcing only in part.** Decisions and turns are append-only, with links to what they
  change. The rest is state kept in place, with git as its log. Git carries who, when and why, but nobody is told.
