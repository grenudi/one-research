-- There are no one-offs, as one document for any reader: the question and the answer in plain words, a one-off's
-- life as a picture, what one is and its kinds, our own cases (a table, what guards each now, and how they came back
-- where only a practice stood), what the world measured, the claim weighed, the decision with what was rejected, the
-- next steps with their proofs, the author's words and every source - each line made from the rows about question
-- there-is-no-one-offs. One row per block, in order:
--   tad q there-is-no-one-offs --format json | jq -r '.[].md' > docs/composed/there-is-no-one-offs.md
WITH
qid AS (SELECT 'there-is-no-one-offs' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
o AS (SELECT * FROM one_offs),
kinds AS (SELECT * FROM (VALUES
        ('experiment-left', 1, 'An experiment left', 'a try, a build dir, a loop, a window, a timer nobody ended'),
        ('manual-fix', 2, 'A manual fix', 'a hand change to a running machine, clone or setting'),
        ('hand-moved-value', 3, 'A value typed by hand', 'a pin, a version, a checksum moved by hand instead of by its mover'),
        ('copied-snippet', 4, 'A copied snippet', 'code, a test or an instruction copied instead of shared'),
        ('uncommitted-work', 5, 'Work left uncommitted', 'work only one session can see, in a place others share'),
        ('script', 6, 'A script kept by chance', 'written for one case, then relied on'),
        ('temporary-workaround', 7, 'A temporary workaround', 'said to be temporary, with no end'),
        ('hand-edit', 8, 'A hand edit', 'a generated or owned file changed by hand')) AS k(kind, pos, label, says)),
guards AS (SELECT * FROM (VALUES ('hook', 1, 'a hook refuses it before it happens'), ('check', 2, 'a check catches it after, before it lands'),
        ('practice', 3, 'a written practice only'), ('none', 4, 'nothing yet')) AS g(guard, pos, says)),
res AS (SELECT *, row_number() OVER (ORDER BY CASE id WHEN 'what-a-one-off-is' THEN 1 WHEN 'one-offs-in-our-records' THEN 2 WHEN 'one-offs-in-the-world' THEN 3 ELSE 4 END, id) AS pos
          FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE status IN ('open', 'in-progress') AND (about = (SELECT id FROM qid) OR id IN (SELECT tracked_by FROM d)))

SELECT 0 AS ord, '# There are no one-offs' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q there-is-no-one-offs`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM o) || ' one-offs read off our own records, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names. It leans on [what a script needs](needs.md): a program that declares its needs leaves no setup script behind.*' || chr(10) AS md

-- 1: a one-off's life
UNION ALL SELECT 100, '## 1. A one-off, from "just this once" to its cost' || chr(10) || chr(10)
    || (SELECT says FROM pl WHERE aspect = 'plainly') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    act["just this once<br/>a hand fix, a try, a typed version,<br/>a copied file, a working copy"] --> outlives{{"its effect outlives the act"}}' || chr(10)
    || '    outlives --> none["no owner · no end · no record"]' || chr(10)
    || '    none --> meet["someone else meets it<br/>days later"]' || chr(10)
    || '    meet --> cost["the cost<br/>a full disk, a stale pin, a 2-hour stall,<br/>words stranded for 4 days"]' || chr(10)
    || '    cost --> hand["cleaned by hand<br/>by whoever paid"]' || chr(10)
    || '    hand -.->|"a rule is written; it comes back"| act' || chr(10)
    || '    act ==>|"the tool asks, at the moment of making"| try["a try<br/>owner · end · record"]' || chr(10)
    || '    try --> ends["falls back or is removed<br/>by itself, on its end"]' || chr(10)
    || '    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10) || '    classDef good fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    class none,cost,hand bad' || chr(10) || '    class try,ends good' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the dotted loop is what our records show - a written rule did not stop the next one. The thick arrow is the decision: the same act, with its owner and end asked for by the tool that makes it.*' || chr(10)

UNION ALL SELECT 110, '### The kinds' || chr(10) || chr(10)
    || '| Kind | What it is | Met in our records |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || k.label || ' | ' || k.says || ' | ' || (SELECT count(*) FROM o WHERE o.kind = k.kind) || ' |', chr(10) ORDER BY k.pos) || chr(10)
    FROM kinds k

-- 2: our own cases
UNION ALL SELECT 200, '## 2. Our own cases' || chr(10) || chr(10)
    || 'Each one read off a record in one of our bases - what was done, what it cost later, who paid, what stands in its place now and what would stop it next time. "Not measured" is said where the record counts nothing.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'pie showData title What stops each one-off from happening again' || chr(10)
    || string_agg('    "' || g.says || '" : ' || (SELECT count(*) FROM o WHERE o.guard = g.guard), chr(10) ORDER BY g.pos) || chr(10)
    || '```' || chr(10) FROM guards g

UNION ALL SELECT 210, '| Seen | Kind | The one-off | What it cost later | Who paid | What replaced it | Guard now |' || chr(10)
    || '|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CAST(o.seen AS VARCHAR) || ' | ' || o.kind || ' | ' || replace(o.act, '|', '/') || ' | ' || replace(o.cost, '|', '/')
        || ' | ' || replace(o.paid_by, '|', '/') || ' | ' || replace(o.replaced_by, '|', '/') || ' | **' || o.guard || '** |', chr(10) ORDER BY o.seen, o.id) || chr(10) || chr(10)
    || 'Ask: `tad q one-offs` (`--kind K`, `--guard G`)' || chr(10) FROM o

UNION ALL SELECT 220, '### Where only a practice stood, they came back' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'timeline' || chr(10)
    || '    title A rule written, and the next one-off' || chr(10)
    || '    2026-11-19 : /tmp at 98% : decision large outputs on disk : practice 21 widened against shell logic' || chr(10)
    || '    2026-11-28 : a check stuck by hand stalls walleye 122 minutes : decision land re-runs a stuck run' || chr(10)
    || '    2026-12-02 : /tmp 100% full again, 13.3 GB of ended scratchpads : 109 of 125 new shell files carry logic : decision a run leaves nothing of its own' || chr(10)
    || '    2026-12-03 : five Zed windows left the next day : practice 48 widened : the author''s turn stranded in a shared clone, past the git guard' || chr(10)
    || '    2026-12-07 : the stuck check again (conveyor #38) : the pin-move timer still failed in systemd : 13 worktrees with uncommitted work, owner unknown' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: each rule was right and each was written; the act came back anyway. The guard that refuses git writes in a shared clone held for what it covers - the stranded turn went through `ikb`, which it does not cover.*' || chr(10)

-- 3: what was found
UNION ALL SELECT 300, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 300 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 4: the decision
UNION ALL SELECT 400, '## 4. The decision' || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || coalesce('*Not now.* ' || (SELECT says FROM pl WHERE aspect = 'not-now') || chr(10), '') FROM d

-- 5: next
UNION ALL SELECT 500, '## 5. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Proof |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test: [one_off_has_an_owner.rs](../../research/there-is-no-one-offs/2026-12-07/one_off_has_an_owner.rs). Ask: `tad q next --about there-is-no-one-offs`' || chr(10) FROM steps

-- 6: where it came from
UNION ALL SELECT 600, '## 6. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || t.text || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = (SELECT id FROM qid)
UNION ALL SELECT 601, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
