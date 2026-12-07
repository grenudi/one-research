-- The event-based model, as one document for any reader: the question in plain words, the answer, a change told
-- beside a change discovered after, the author's claims each tested with its verdict, the 40 ways a change reaches
-- others with what each carries of who, when and why, locks beside every actor seen, the findings, the
-- decision and its amendment with what was rejected, what is open, the next steps with their proofs, the author's words and every source - each
-- line made from the rows about question event-based-model.
-- One row per block, in order:
--   tad q event-based-model --format json | jq -r '.[].md' > docs/composed/event-based-model.md
WITH
qid AS (SELECT 'event-based-model' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC, d.amends IS NOT NULL DESC) = 1),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
ch AS (SELECT *, CASE layer WHEN 'hardware' THEN 1 WHEN 'kernel' THEN 2 WHEN 'service' THEN 3 WHEN 'database' THEN 4
                  WHEN 'language' THEN 5 ELSE 6 END AS lpos FROM change_channels),
mark AS (SELECT * FROM (VALUES ('carried', '✅'), ('partly', '◐'), ('discarded', '✖')) AS m(v, sign)),
-- the author's claims, as the Top read his turn, each tied to the research that tests it
claims AS (SELECT * FROM (VALUES
        (1, 'Hardware supports an event model at a low level: propagated calls and subscribers, not loops and clocks.', 'hardware-tells-on-clocks-2026-12-07'),
        (2, 'A change to machine state is ignored as information and investigated after, instead of everyone affected being told.', 'changes-told-who-why-lost-2026-12-07'),
        (3, 'Rust''s borrow checker is a local application of the event model, turned inside out.', 'borrow-checker-is-a-proof-2026-12-07'),
        (4, 'The OS offers locks that say nothing of who reads or writes, when or why: deadlocks, stalls, "file in use".', 'locks-know-who-never-why-2026-12-07'),
        (5, 'Kernel developers guess sharing defaults that fit no one; developers are excused from it and wrap the mess in containers.', 'the-split-at-sharing-2026-12-07'),
        (6, 'The need is one - shared state acted on in order; with one sharing system nobody bypasses, no locks are needed.', 'one-owner-moves-the-lock-2026-12-07'),
        (7, 'Ownership itself is a workaround for not seeing the whole: with every actor visible, their sharing is chosen by consensus, not by one owner''s ultimatum.', 'sharing-chosen-from-all-2026-12-07')) AS c(n, claim, rid)),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM change_channels WHERE sources IS NOT NULL)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE about = (SELECT id FROM qid) AND status IN ('open', 'in-progress')),
classes AS (SELECT '    classDef good fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
                || '    classDef some fill:#fef9c3,stroke:#a16207,color:#111827' || chr(10)
                || '    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
                || '    classDef none fill:#f3f4f6,stroke:#9ca3af,color:#6b7280,stroke-dasharray:4 3' || chr(10) AS md)

SELECT 0 AS ord, '# The event-based model' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q event-based-model`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM change_channels) || ' ways a change reaches others, '
    || (SELECT count(*) FROM res) || ' findings, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names, and read-only counts on the author''s desktop. '
    || 'It builds on [a program''s surface](a-programs-surface.md) (doors), [Koyaanisqatsi](idea-koyaanisqatsi.md) (state and action, sending by default, the missing contract at a seam), '
    || '[no one-offs](there-is-no-one-offs.md) (killing a process is one) and [the tree of needs](the-tree-of-needs.md), where sharing state is now a need of its own.*' || chr(10) AS md

-- 1: a change told, beside a change discovered after
UNION ALL SELECT 100, '## 1. A change discovered after, and a change told' || chr(10) || chr(10)
    || 'Above, how a shared file changes on Linux today. Below, as decided here: every actor on the state is seen, each one''s way was chosen from that view, and whoever writes tells.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'sequenceDiagram' || chr(10)
    || '    autonumber' || chr(10)
    || '    participant W as Program A (writes)' || chr(10) || '    participant K as Kernel (the file)' || chr(10) || '    participant R as Program B (depends on it)' || chr(10) || '    participant V as The state''s protocol (chosen from the view of all)' || chr(10)
    || '    rect rgb(254, 226, 226)' || chr(10)
    || '    Note over W,R: today - discovered after' || chr(10)
    || '    W->>K: write(fd, bytes)' || chr(10)
    || '    K-->>R: inotify: IN_MODIFY, a name - no who, no when, no why' || chr(10)
    || '    Note over R: queue full? IN_Q_OVERFLOW - rescan everything' || chr(10)
    || '    R->>K: read the whole file again, compare, guess what changed' || chr(10)
    || '    W->>K: mmap write - nobody is told at all' || chr(10)
    || '    end' || chr(10)
    || '    rect rgb(220, 252, 231)' || chr(10)
    || '    Note over W,V: decided - every actor seen, each way chosen, the writer tells' || chr(10)
    || '    Note over V: A writes in a hold window until 20:05, B subscribes, C reads a snapshot and never waits' || chr(10)
    || '    W->>V: change "rename-key", why: "migrating to v2"' || chr(10)
    || '    V->>V: change row: who = A, when = change 812 at 20:03, why = migrating to v2' || chr(10)
    || '    V-->>R: changed: rename-key, by A, change 812, migrating to v2' || chr(10)
    || '    Note over R,V: fell behind? told it missed changes 790 to 811, asks for them' || chr(10)
    || '    end' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the kernel does tell B - but only a kind of change and a name, and when its queue fills, or the write is a mapping, B is back to finding out after. Below, nobody owns the state: A''s hold window was chosen from the view of A, B and C, and ends; the writer can say who, when and why because it made the change - no one watching from outside can recover why.*' || chr(10)

-- 2: the claims, tested
UNION ALL SELECT 200, '## 2. The author''s claims, tested' || chr(10) || chr(10)
    || 'He said his knowledge here is shallow and asked for every claim to be tested and corrected plainly. Each claim, as read from his words, beside what the research found.' || chr(10) || chr(10)
    || '| # | The claim | What was found | Row |' || chr(10) || '|---:|---|---|---|' || chr(10)
    || string_agg('| ' || c.n || ' | ' || c.claim || ' | ' || replace(r.brief, '|', '/') || ' | `' || r.id || '` |', chr(10) ORDER BY c.n) || chr(10)
    FROM claims c JOIN research r ON r.id = c.rid

-- 3: the ways a change reaches others
UNION ALL SELECT 300, '## 3. ' || count(*) || ' ways a change reaches others, and what each carries' || chr(10) || chr(10)
    || '**Told** - those affected are sent the change; **asked** - they must poll or read a log after; **none** - the conflict is prevented, so nobody needs telling. '
    || 'Who, when, why: ✅ carried, ◐ partly, ✖ discarded. **Before** - what those affected can do before the change lands: refuse it (veto), receive it in a shared order (order), or nothing.' || chr(10) || chr(10)
    || '*Counted:* ' || count(*) FILTER (WHERE tells IN ('told', 'both')) || ' tell, ' || count(*) FILTER (WHERE tells = 'asked') || ' must be asked, '
    || count(*) FILTER (WHERE tells = 'none') || ' prevent the conflict. Who is carried by ' || count(*) FILTER (WHERE who = 'carried') || ', when by '
    || count(*) FILTER (WHERE "at" = 'carried') || ', why by ' || count(*) FILTER (WHERE why = 'carried') || ' - and all three by '
    || count(*) FILTER (WHERE who = 'carried' AND "at" = 'carried' AND why = 'carried') || ': '
    || string_agg(CASE WHEN who = 'carried' AND "at" = 'carried' AND why = 'carried' THEN name END, ', ' ORDER BY name) || '.' || chr(10) || chr(10)
    || '| Way | Layer | Tells | Who | When | Why | Before | What it carries | What escapes it |' || chr(10) || '|---|---|---|:-:|:-:|:-:|---|---|---|' || chr(10)
    || string_agg('| ' || replace(name, '|', '/') || ' | ' || layer || ' | ' || tells
        || ' | ' || (SELECT sign FROM mark WHERE v = who) || ' | ' || (SELECT sign FROM mark WHERE v = "at") || ' | ' || (SELECT sign FROM mark WHERE v = why)
        || ' | ' || orders || ' | ' || replace(carries, '|', '/') || ' | ' || replace(coalesce(misses, ''), '|', '/') || ' |', chr(10) ORDER BY lpos, lower(name)) || chr(10) || chr(10)
    || '*What to see: the ticks for why gather at the bottom, where a writer states it - a signal''s name, a payload, an event, a commit message. No row that watches from outside carries why.*' || chr(10) || chr(10)
    || 'Ask: `tad q change-channels` (`--layer kernel`, `--tells asked`)' || chr(10) FROM ch

-- 4: locks, beside every actor seen and each one's way chosen
UNION ALL SELECT 400, '## 4. Locks, beside every actor seen' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph today["Locks between parties"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        a1(["program A"]) -->|"flock(LOCK_EX)"| f1[("shared file")]:::bad' || chr(10)
    || '        b1(["program B"]) -.->|"blocked, or<br/>file in use - by whom? since when? why?"| f1' || chr(10)
    || '        c1(["program C ignores the lock<br/>(Linux locks are advisory)"]) -.->|"writes anyway"| f1' || chr(10)
    || '        p1(["the person"]) -.->|"kills a process:<br/>a one-off"| a1' || chr(10)
    || '    end' || chr(10)
    || '    subgraph seen["Every actor seen, each one''s way chosen"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        v2["the view of all actors on the state<br/>declared needs + who acts on it now"]:::good' || chr(10)
    || '        a2(["program A: writes"]) -->|"hold window, until 20:05"| s2[("the state")]:::good' || chr(10)
    || '        b2(["program B: follows it"]) -->|"subscribes: told who, when, why"| s2' || chr(10)
    || '        c2(["program C: needs speed"]) -->|"reads a snapshot, never waits"| s2' || chr(10)
    || '        v2 -.->|"chooses each way"| a2 & b2 & c2' || chr(10)
    || '        p2(["the person"]) -->|"who acts on it, how, until when?"| v2' || chr(10)
    || '        x2(["a write outside the choice"]) -.->|"refused, or seen by fanotify<br/>with who"| s2' || chr(10)
    || '    end' || chr(10)
    || (SELECT md FROM classes) || '```' || chr(10) || chr(10)
    || '*What to see: on the right nobody claims the state. A single writer remains where writes conflict - A, in its window - but chosen from the view of all, bounded in time, and known to the others; the rest do not wait. On the author''s desktop today: '
    || '77 file locks, each named by lslocks with its holder, none waiting; 10670 files held open, 679 for writing, none of which tells anyone of its writes (measures-cachyos.txt).*' || chr(10)

-- 5: the findings
UNION ALL SELECT 500, '## 5. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 500 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 6: the decision, then each amendment after it
UNION ALL SELECT 700, '## 6. The decision, and how the author''s second turn amended it' || chr(10) || chr(10)
    || 'The first decision answered his first turn; his second turn (ownership is a workaround for not seeing the whole) was tested and amends it. Read the amendment as standing where they differ.' || chr(10)
UNION ALL SELECT 700 + row_number() OVER (ORDER BY d.date, d.amends IS NOT NULL, d.id),
    '### ' || CASE WHEN d.amends IS NULL THEN 'As first decided' ELSE 'Amended' END || ': ' || d.brief || ' (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 7: next
UNION ALL SELECT 800, '## 7. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about event-based-model`' || chr(10) FROM steps

-- 7b: what is open
UNION ALL SELECT 850, '**Open, for the author.** ' || string_agg(q.question, ' ' ORDER BY q.id) || ' (`' || string_agg(q.id, '`, `' ORDER BY q.id) || '`)' || chr(10)
    FROM questions q WHERE q.id = 'our-owners-workarounds' AND q.status = 'open'

-- 8: where it came from
UNION ALL SELECT 900, '## 8. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || tu.text || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 901, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
