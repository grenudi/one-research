-- The whole probing as one document, in Markdown, every line and every diagram made from the rows. Each part leads
-- with plain words a reader who has never heard of our projects can follow - the world's phenomenon first, us as
-- the live example (plain, notions.world) - and the details follow in support, folded: the problems by root, the
-- ideal, what the world has, what we have, the direction and its steps, what we will not do now, what is open.
-- One row per block, in order; the document is the md column, top to bottom:
--   tad q overview --format json | jq -r '.[].md' > OVERVIEW.md
WITH
root_n AS (
    SELECT n.id, n.name, n.what, n.explained, n.world, n.also_called, n.outside, n.world_sources, count(p.id) AS pains
      FROM notions n LEFT JOIN pains p ON p.root = n.id WHERE n.kind = 'root'
     GROUP BY n.id, n.name, n.what, n.explained, n.world, n.also_called, n.outside, n.world_sources),
root_counts AS (SELECT *, row_number() OVER (ORDER BY pains DESC, id) AS pos FROM root_n),
-- the sources a notion's world-level statement was read from, as links
cited AS (
    SELECT n.id, string_agg('[' || s.title || '](' || s.url || ')', '; ' ORDER BY s.id) AS links
      FROM (SELECT id, trim(unnest(string_split(world_sources, ','))) AS sid FROM notions WHERE world_sources IS NOT NULL) n
      JOIN sources s ON s.id = n.sid GROUP BY n.id),
-- a notion's everyday example: a sentence or two, then the two ways side by side, folded
ex AS (
    SELECT about, '*For example.* ' || says || chr(10) || chr(10)
        || CASE WHEN before IS NOT NULL AND after IS NOT NULL THEN
               '<details><summary>example</summary>' || chr(10) || chr(10)
            || '*' || coalesce(before_label, 'Guessing from text') || ':*' || chr(10) || chr(10) || '```' || coalesce(lang, 'sh') || chr(10) || before || chr(10) || '```' || chr(10) || chr(10)
            || '*' || coalesce(after_label, 'Asking the thing that knows') || ':*' || chr(10) || chr(10) || '```' || coalesce(after_lang, lang, 'sh') || chr(10) || after || chr(10) || '```' || chr(10) || chr(10)
            || '</details>' || chr(10) || chr(10) ELSE '' END AS md
      FROM examples),
totals AS (
    SELECT (SELECT count(*) FROM pains) AS pains, (SELECT count(*) FROM notions WHERE kind = 'root') AS roots,
           (SELECT count(*) FROM candidates) AS candidates, (SELECT count(*) FROM sources) AS sources,
           (SELECT count(*) FROM notions) AS notions, (SELECT min(seen) FROM pains) AS first_seen, (SELECT max(seen) FROM pains) AS last_seen),
families AS (SELECT family, count(*) AS n, row_number() OVER (ORDER BY family) AS pos FROM candidates GROUP BY family),
direction AS (SELECT * FROM decisions WHERE id = '2026-12-02-one-is-the-join-among-owners'),
steps AS (
    SELECT b.*, row_number() OVER (ORDER BY b.rank, b.id) AS pos, (SELECT says FROM plain p WHERE p.about = b.id AND p.aspect = 'plainly') AS plainly
      FROM backlog b WHERE b.status IN ('open', 'in-progress')),
props AS (SELECT n.*, row_number() OVER (ORDER BY n.id) AS pos FROM notions n WHERE n.kind = 'property' AND n.id <> 'one'),
latest AS (
    SELECT l.place, l.day, l.count AS logic, t.count AS total, round(100.0 * l.count / t.count) AS pct
      FROM measures l JOIN measures t ON t.place = l.place AND t.day = l.day AND t.kind = 'shell-total' AND t.count > 0
     WHERE l.kind = 'logic-shell' AND l.day = (SELECT max(day) FROM measures m WHERE m.place = l.place AND m.kind = 'logic-shell')),
blocks AS (
-- 0: the opening, a plain page on its own
SELECT 0 AS ord, '# Toward one' || chr(10) || chr(10)
    || '**The problem.** ' || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'problem') || chr(10) || chr(10)
    || '**The idea.** ' || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'idea') || chr(10) || chr(10)
    || '**What we do next.** ' || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'next') || chr(10) AS md
UNION ALL SELECT 1, '---' || chr(10) || chr(10) || '*How to read this. Every part opens in plain words, with the world''s experience first and ours as the live example. '
    || 'The evidence follows, folded under a line you can open: ' || totals.pains || ' troubles of our own, ' || totals.candidates || ' systems of the world, ' || totals.sources
    || ' sources each with the day it was read. Nothing here is written by hand: the page is printed from the research database (`tad q overview`, ' || CAST(current_date AS VARCHAR) || ').*' || chr(10) || chr(10)
    || '[1 The problems](#1-the-problems) - [2 The ideal](#2-the-ideal-one) - [3 What the world already has](#3-what-the-world-already-has) - [4 What we already have](#4-what-we-already-have) - [5 The direction](#5-the-direction-and-the-next-steps) - [6 Not now](#6-what-we-will-not-do-now) - [7 Still open](#7-what-is-still-open)' || chr(10) FROM totals

-- 1: the problems, the world's phenomenon first, ours as the example, the pains folded
UNION ALL SELECT 100, '## 1. The problems' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'retrospective-pains-2026-11-10-to-12-02' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 101, '```mermaid' || chr(10) || 'pie showData title Our ' || (SELECT pains FROM totals) || ' troubles, by kind' || chr(10)
    || string_agg('    "' || name || '" : ' || pains, chr(10) ORDER BY pos) || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: two kinds - copies of one fact, and knowledge that cannot be asked for - make up more than half.*' || chr(10) FROM root_counts
UNION ALL SELECT 110 + r.pos * 2, '### ' || r.name || chr(10) || chr(10)
    || '**In the world.** ' || coalesce(r.world, 'Not stated in general terms: this may be a quirk of ours, not part of the nature we claim. ' || r.what) || chr(10) || chr(10)
    || coalesce((SELECT md FROM ex WHERE ex.about = r.id), '')
    || coalesce('*Commonly called:* ' || r.also_called || '.' || chr(10) || chr(10), '')
    || coalesce('*Seen outside us:* ' || r.outside || chr(10) || chr(10), '')
    || '**Among us.** ' || coalesce(r.explained, r.what) || chr(10)
    FROM root_counts r
UNION ALL SELECT 111 + r.pos * 2, '<details><summary>The ' || count(p.id) || ' cases in our records, and what was read for the wider picture</summary>' || chr(10) || chr(10)
    || '| Seen | What happened | Where our records show it |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || CAST(p.seen AS VARCHAR) || ' | ' || replace(replace(p.title, '|', '/'), chr(10), ' ') || ' | '
                  || replace(replace(left(p.where_seen, 170) || CASE WHEN length(p.where_seen) > 170 THEN ' ...' ELSE '' END, '|', '/'), chr(10), ' ') || ' |', chr(10) ORDER BY p.seen, p.id) || chr(10) || chr(10)
    || coalesce('Read for the wider picture: ' || (SELECT links FROM cited c WHERE c.id = r.id) || '.' || chr(10) || chr(10), '')
    || 'Ask: `tad q pains --root ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM root_counts r JOIN pains p ON p.root = r.id GROUP BY r.pos, r.id
UNION ALL SELECT 190, '<details><summary>The whole finding: does one nature lie behind them? Evidence for and against</summary>' || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'retrospective-pains-2026-11-10-to-12-02') || chr(10) || chr(10) || '</details>' || chr(10)

-- 2: the ideal
UNION ALL SELECT 200, '## 2. The ideal: one' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 201, string_agg('**' || name || '.** ' || coalesce(world, what) || coalesce(' *Elsewhere this is called ' || also_called || '.*', '') || chr(10) || chr(10)
    || coalesce((SELECT md FROM ex WHERE ex.about = props.id), ''), '' ORDER BY pos) FROM props
UNION ALL SELECT 202, '<details><summary>The author''s words that started this, and each property in detail</summary>' || chr(10) || chr(10)
    || (SELECT 'The author (' || left("at", 10) || '), ' || text FROM turns WHERE id = '2026-12-02-research-toward-one') || chr(10) || chr(10)
    || '| Property | In our terms | Which of our tools carries it today | Read for the wider picture |' || chr(10) || '|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || n.name || '** | ' || replace(n.what, '|', '/') || ' | ' || coalesce((SELECT string_agg(o.name, ', ' ORDER BY o.name) FROM ours o WHERE o.carries = n.id), 'nothing yet')
                          || ' | ' || coalesce((SELECT links FROM cited c WHERE c.id = n.id), '') || ' |', chr(10) ORDER BY n.pos) FROM props n) || chr(10) || chr(10)
    || 'Ask: `tad q notions --kind property`' || chr(10) || chr(10) || '</details>' || chr(10)

-- 3: the world
UNION ALL SELECT 300, '## 3. What the world already has' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'how-the-pieces-fit' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 301, '### The building blocks' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'how-the-pieces-fit' AND aspect = 'mechanisms') || chr(10) || chr(10)
    || '| The idea | What it is, and who shows it |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(what, '|', '/') || ' |', chr(10) ORDER BY id) || chr(10) FROM notions WHERE kind = 'mechanism'
UNION ALL SELECT 302, '### What we would use, help, learn from or pass' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'how-the-pieces-fit' AND aspect = 'map') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'pie showData title Our stance on ' || (SELECT count(*) FROM candidates) || ' systems' || chr(10)
    || string_agg('    "' || stance || '" : ' || n, chr(10) ORDER BY n DESC) || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: most of the world is there to learn from; only a few things are ready to be used as they are.*' || chr(10)
    FROM (SELECT stance, count(*) AS n FROM candidates GROUP BY stance)
UNION ALL SELECT 303, '```mermaid' || chr(10) || 'mindmap' || chr(10) || '  root((use or help))' || chr(10)
    || string_agg('    ' || family || chr(10) || members, chr(10) ORDER BY family) || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: the things we would take up now - nearly all of them are already on our machines or in our toolchain and only need to be asked.*' || chr(10)
    FROM (SELECT family, string_agg('      ' || regexp_replace(name, '[^A-Za-z0-9 -]', '', 'g') || CASE WHEN stance = 'contribute' THEN ' - help' ELSE '' END, chr(10) ORDER BY name) AS members
            FROM candidates WHERE stance IN ('adopt', 'contribute') GROUP BY family)
UNION ALL SELECT 304, '<details><summary>The systems we would use or help, with the reason for each</summary>' || chr(10) || chr(10)
    || '| System | Stance | What it keeps in checked form | Why |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || replace(name, '|', '/') || '** | ' || stance || ' | ' || replace(replace(types, '|', '/'), chr(10), ' ') || ' | ' || replace(coalesce(why, ''), '|', '/') || ' |', chr(10) ORDER BY stance, name) || chr(10) || chr(10)
    || 'Ask: `tad q candidates --stance adopt`, `--stance contribute`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM candidates WHERE stance IN ('adopt', 'contribute')
UNION ALL SELECT 305, '<details><summary>The three readings, each in one line, and how they fit</summary>' || chr(10) || chr(10)
    || (SELECT string_agg('- **' || id || '**: ' || brief, chr(10) ORDER BY id) FROM research WHERE id LIKE 'world-%') || chr(10)
    || '- **how-the-pieces-fit**: ' || (SELECT brief FROM research WHERE id = 'how-the-pieces-fit') || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'how-the-pieces-fit') || chr(10) || chr(10) || '</details>' || chr(10)
UNION ALL SELECT 310 + f.pos * 2, '<details><summary>The map: ' || f.family || ' (' || f.n || ' systems)</summary>' || chr(10) || chr(10)
    || '| System | What it keeps in checked form | Fit for our phones | Licence | Stance |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || replace(c.name, '|', '/') || '** | ' || replace(replace(left(c.types, 230) || CASE WHEN length(c.types) > 230 THEN ' ...' ELSE '' END, '|', '/'), chr(10), ' ')
                  || ' | ' || replace(coalesce(left(c.phone_fit, 150), ''), '|', '/') || ' | ' || replace(coalesce(left(c.licence, 60), ''), '|', '/') || ' | ' || c.stance || ' |', chr(10) ORDER BY c.stance, c.name) || chr(10) || chr(10)
    || 'Empty means not read from a source, never guessed. Ask: `tad q candidates --family ' || f.family || '`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM families f JOIN candidates c ON c.family = f.family GROUP BY f.family, f.n, f.pos
UNION ALL SELECT 390, '### What went wrong for others' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'how-the-pieces-fit' AND aspect = 'risks') || chr(10) || chr(10)
    || '| The risk | What happened |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(what, '|', '/') || ' |', chr(10) ORDER BY id) || chr(10) FROM notions WHERE kind = 'risk'

-- 4: ours
UNION ALL SELECT 400, '## 4. What we already have' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'our-own-thinking-toward-one' AND aspect = 'plainly') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || (SELECT string_agg('    o_' || replace(o.id, '-', '_') || '["' || o.name || '"] -->|carries| p_' || replace(n.id, '-', '_') || '(["' || n.name || '"])', chr(10) ORDER BY n.id, o.id) FROM ours o JOIN notions n ON n.id = o.carries) || chr(10)
    || coalesce((SELECT string_agg('    p_' || replace(n.id, '-', '_') || '(["' || n.name || '"]):::bare', chr(10) ORDER BY n.id) FROM notions n WHERE n.kind = 'property' AND n.id <> 'one' AND n.id NOT IN (SELECT carries FROM ours)) || chr(10), '')
    || '    classDef bare stroke-dasharray: 5 5' || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: each of our tools (left) already carries one property of the ideal (right); a dashed property is carried by nothing of ours yet.*' || chr(10)
UNION ALL SELECT 401, '<details><summary>Each of our tools: what it keeps in checked form, and where it still meets the others through text</summary>' || chr(10) || chr(10)
    || '| Ours | Lives in | What it keeps in checked form today | Where it still meets the others through text |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || home || ' | ' || replace(types, '|', '/') || ' | ' || replace(strings, '|', '/') || ' |', chr(10) ORDER BY id) || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'our-own-thinking-toward-one') || chr(10) || chr(10) || '</details>' || chr(10) FROM ours

-- 5: the direction
UNION ALL SELECT 500, '## 5. The direction, and the next steps' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = direction.id AND aspect = 'plainly') || chr(10) || chr(10)
    || 'The steps, in order:' || chr(10) || chr(10)
    || (SELECT string_agg(pos || '. ' || coalesce(plainly, title), chr(10) ORDER BY pos) FROM steps) || chr(10) FROM direction
UNION ALL SELECT 501, '```mermaid' || chr(10) || 'flowchart TD' || chr(10)
    || (SELECT string_agg('    s_' || replace(b.id, '-', '_') || '["step ' || b.pos || ': ' || b.id || '"] -->|answers| n_' || replace(n.id, '-', '_') || '(["' || n.name || '"])', chr(10) ORDER BY b.pos) FROM steps b JOIN notions n ON n.id = b.about) || chr(10)
    || coalesce((SELECT string_agg('    s_' || replace(trim(w.dep), '-', '_') || ' -.->|must come before| s_' || replace(w.id, '-', '_'), chr(10) ORDER BY w.id) FROM (SELECT id, unnest(string_split(blocked_by, ',')) AS dep FROM backlog WHERE blocked_by IS NOT NULL) w) || chr(10), '')
    || '```' || chr(10) || chr(10) || '*What to see: every step answers one of the problems or carries one property of the ideal; the dotted arrow is the only ordering that is forced.*' || chr(10)
UNION ALL SELECT 502, '<details><summary>Each step in our terms: who takes it, what proves it done, what it waits on</summary>' || chr(10) || chr(10)
    || '| Step | In our terms | Its proof | Waits on |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || pos || ' | **' || replace(title, '|', '/') || '** (`' || id || '`) | ' || replace(coalesce(proof, ''), '|', '/') || ' | ' || replace(coalesce(waits, ''), '|', '/') || coalesce(' Blocked by: ' || blocked_by, '') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next`' || chr(10) || chr(10) || '</details>' || chr(10) FROM steps
UNION ALL SELECT 503, '<details><summary>The decision as recorded, whole</summary>' || chr(10) || chr(10) || '**' || brief || '** (`' || id || '`, ' || CAST(date AS VARCHAR) || ')' || chr(10) || chr(10)
    || decision || chr(10) || chr(10) || '**Why.** ' || why || chr(10) || chr(10) || '</details>' || chr(10) FROM direction
UNION ALL SELECT 510, '### How we will know it works' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'one-joins-shrink' AND aspect = 'plainly')
    || ' The first count we have is how much of each project''s shell scripting carries real logic - loops, text cutting - that belongs in a proper program asking a proper question.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'xychart-beta horizontal' || chr(10) || '    title "Shell files that carry logic, percent (' || CAST(max(day) AS VARCHAR) || ')"' || chr(10)
    || '    x-axis [' || string_agg('"' || place || '"', ', ' ORDER BY logic DESC, place) || ']' || chr(10) || '    y-axis "percent of shell files" 0 --> 100' || chr(10)
    || '    bar [' || string_agg(CAST(CAST(pct AS INTEGER) AS VARCHAR), ', ' ORDER BY logic DESC, place) || ']' || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: where we start from. The bars should get shorter, project by project; a bar that shrinks while that project''s own tests fail is not progress.*' || chr(10) FROM latest
UNION ALL SELECT 511, '<details><summary>The counts, and how each was counted</summary>' || chr(10) || chr(10) || '| Place | What was counted | Day | Count | How |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || place || ' | ' || kind || ' | ' || CAST(day AS VARCHAR) || ' | ' || count || ' | ' || replace(left(how, 120), '|', '/') || ' |', chr(10) ORDER BY kind, count DESC, place) || chr(10) || chr(10)
    || 'A kind with no row has not been counted: not known yet, never zero. Ask: `tad q shrinking`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM measures WHERE kind <> 'shell-total'

-- 6: not now
UNION ALL SELECT 600, '## 6. What we will not do now' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = direction.id AND aspect = 'not-now') || chr(10) || chr(10)
    || '<details><summary>Each road not taken, with its reason and what would reopen it</summary>' || chr(10) || chr(10) || rejected || chr(10) || chr(10) || '</details>' || chr(10) FROM direction

-- 7: open
UNION ALL SELECT 700, '## 7. What is still open' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'open') || chr(10) || chr(10)
    || string_agg('- ' || q.question || coalesce(' *(about: ' || (SELECT lower(name) FROM notions n WHERE n.id = q.about) || ')*', ''), chr(10) ORDER BY q.asked, q.id) || chr(10) || chr(10)
    || 'Ask: `tad q questions`' || chr(10)
    FROM questions q WHERE q.status = 'open'
UNION ALL SELECT 800, '---' || chr(10) || chr(10) || 'How this stands for those working on it: `tad q about --subject one`. The readers'' reports behind the findings, whole: [research/one/2026-12-02/](research/one/2026-12-02/README.md). Every table as a page: [docs/index.md](docs/index.md).' || chr(10)
)
SELECT ord, md FROM blocks ORDER BY ord;
