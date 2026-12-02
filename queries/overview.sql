-- The whole probing as one document, in Markdown, every line and every diagram made from the rows: the problems by
-- root, the ideal, what the world has (the candidates as a map), what we have, the direction and its steps, what we
-- will not do now, what is open. One row per block, in order; the document is the md column, top to bottom:
--   tad q overview --format json | jq -r '.[].md' > OVERVIEW.md
WITH
cell AS (SELECT 1),
root_n AS (
    SELECT n.id, n.name, n.what, n.explained, count(p.id) AS pains
      FROM notions n LEFT JOIN pains p ON p.root = n.id WHERE n.kind = 'root' GROUP BY n.id, n.name, n.what, n.explained),
root_counts AS (SELECT *, row_number() OVER (ORDER BY pains DESC, id) AS pos FROM root_n),
totals AS (
    SELECT (SELECT count(*) FROM pains) AS pains, (SELECT count(*) FROM notions WHERE kind = 'root') AS roots,
           (SELECT count(*) FROM candidates) AS candidates, (SELECT count(*) FROM sources) AS sources,
           (SELECT count(*) FROM notions) AS notions, (SELECT min(seen) FROM pains) AS first_seen, (SELECT max(seen) FROM pains) AS last_seen),
families AS (
    SELECT family, count(*) AS n, row_number() OVER (ORDER BY family) AS pos FROM candidates GROUP BY family),
direction AS (SELECT * FROM decisions WHERE id = '2026-12-02-one-is-the-join-among-owners'),
latest AS (
    SELECT l.place, l.day, l.count AS logic, t.count AS total, round(100.0 * l.count / t.count) AS pct
      FROM measures l JOIN measures t ON t.place = l.place AND t.day = l.day AND t.kind = 'shell-total' AND t.count > 0
     WHERE l.kind = 'logic-shell' AND l.day = (SELECT max(day) FROM measures m WHERE m.place = l.place AND m.kind = 'logic-shell')),
blocks AS (
-- 0: the head
SELECT 0 AS ord, '# Toward one: where the probing stands' || chr(10) || chr(10)
    || '*Made from the rows of this base by `tad q overview` on ' || CAST(current_date AS VARCHAR) || ' - not written by hand. '
    || totals.pains || ' pains, ' || totals.notions || ' notions, ' || totals.candidates || ' systems of the world, ' || totals.sources
    || ' sources. To ask further: `tad q about --subject one`, and the queries named under each part.*' || chr(10) || chr(10)
    || '> ' || (SELECT says FROM summaries WHERE about = 'one') || chr(10) AS md FROM totals
UNION ALL SELECT 1, '**In this document:** [1 The problems](#1-the-problems-by-root) - [2 The ideal](#2-the-ideal-one) - [3 What the world has](#3-what-the-world-already-has) - [4 What we have](#4-what-we-already-have-and-where-it-still-meets-by-strings) - [5 The direction](#5-the-direction-and-the-next-steps) - [6 Not now](#6-what-we-will-not-do-now) - [7 Open](#7-what-is-still-open)' || chr(10)

-- 1: the problems, by root
UNION ALL SELECT 100, '## 1. The problems, by root' || chr(10) || chr(10)
    || totals.pains || ' gaps, signs, drifts and workarounds, read off our own bases between ' || CAST(totals.first_seen AS VARCHAR) || ' and '
    || CAST(totals.last_seen AS VARCHAR) || ', grow from ' || totals.roots || ' roots. Each pain is a row with the record that shows it (`tad q pains`).' || chr(10) FROM totals
UNION ALL SELECT 101, '```mermaid' || chr(10) || 'pie showData title Pains by root' || chr(10)
    || string_agg('    "' || name || '" : ' || pains, chr(10) ORDER BY pos) || chr(10) || '```' || chr(10) FROM root_counts
UNION ALL SELECT 110 + pos * 2, '### ' || name || ' (' || pains || ')' || chr(10) || chr(10) || coalesce(explained, what) || chr(10) FROM root_counts
UNION ALL SELECT 111 + r.pos * 2, '| Seen | The pain | Where our records show it |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || CAST(p.seen AS VARCHAR) || ' | ' || replace(replace(p.title, '|', '/'), chr(10), ' ') || ' | '
                  || replace(replace(left(p.where_seen, 170) || CASE WHEN length(p.where_seen) > 170 THEN ' ...' ELSE '' END, '|', '/'), chr(10), ' ') || ' |', chr(10) ORDER BY p.seen, p.id) || chr(10)
    FROM root_counts r JOIN pains p ON p.root = r.id GROUP BY r.pos
UNION ALL SELECT 190, '**Does one nature lie behind them?** ' || (SELECT found FROM research WHERE id = 'retrospective-pains-2026-11-10-to-12-02') || chr(10)

-- 2: the ideal
UNION ALL SELECT 200, '## 2. The ideal: one' || chr(10) || chr(10) || '> ' || what || chr(10) FROM notions WHERE id = 'one'
UNION ALL SELECT 201, 'The author''s words (' || left("at", 10) || '): ' || text || chr(10) FROM turns WHERE id = '2026-12-02-research-toward-one'
UNION ALL SELECT 202, 'What the one system has, as it emerged from the pains and from what the world shows (`tad q notions --kind property`):' || chr(10) || chr(10)
    || '| Property | What it means | Which of ours carries it today |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| **' || n.name || '** | ' || replace(n.what, '|', '/') || ' | ' || coalesce((SELECT string_agg(o.name, ', ' ORDER BY o.name) FROM ours o WHERE o.carries = n.id), 'nothing yet') || ' |', chr(10) ORDER BY n.id) || chr(10)
    FROM notions n WHERE n.kind = 'property' AND n.id <> 'one'

-- 3: the world
UNION ALL SELECT 300, '## 3. What the world already has' || chr(10) || chr(10) || totals.candidates || ' systems, each read from its own pages (' || totals.sources
    || ' sources, every one with the day it was read). The three readings in one line each:' || chr(10) || chr(10)
    || (SELECT string_agg('- **' || id || '**: ' || brief, chr(10) ORDER BY id) FROM research WHERE id LIKE 'world-%') || chr(10) || chr(10)
    || 'How they fit: ' || (SELECT brief FROM research WHERE id = 'how-the-pieces-fit') || ' (whole: `tad q row --id how-the-pieces-fit`).' || chr(10) FROM totals
UNION ALL SELECT 301, '### The mechanisms that recur' || chr(10) || chr(10) || '| Mechanism | What it is, and who shows it |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(what, '|', '/') || ' |', chr(10) ORDER BY id) || chr(10) FROM notions WHERE kind = 'mechanism'
UNION ALL SELECT 302, '### Our stance, system by system' || chr(10) || chr(10) || '```mermaid' || chr(10) || 'pie showData title Stance on ' || (SELECT count(*) FROM candidates) || ' systems' || chr(10)
    || string_agg('    "' || stance || '" : ' || n, chr(10) ORDER BY n DESC) || chr(10) || '```' || chr(10)
    FROM (SELECT stance, count(*) AS n FROM candidates GROUP BY stance)
UNION ALL SELECT 303, 'What we would take up, and why (`tad q candidates --stance adopt`, `--stance contribute`):' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'mindmap' || chr(10) || '  root((adopt or contribute))' || chr(10)
    || string_agg('    ' || family || chr(10) || members, chr(10) ORDER BY family) || chr(10) || '```' || chr(10)
    FROM (SELECT family, string_agg('      ' || regexp_replace(name, '[^A-Za-z0-9 -]', '', 'g') || CASE WHEN stance = 'contribute' THEN ' - contribute' ELSE '' END, chr(10) ORDER BY name) AS members
            FROM candidates WHERE stance IN ('adopt', 'contribute') GROUP BY family)
UNION ALL SELECT 304, '| System | Stance | What it types and relates | Why |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || replace(name, '|', '/') || '** | ' || stance || ' | ' || replace(replace(types, '|', '/'), chr(10), ' ') || ' | ' || replace(coalesce(why, ''), '|', '/') || ' |', chr(10) ORDER BY stance, name) || chr(10)
    FROM candidates WHERE stance IN ('adopt', 'contribute')
UNION ALL SELECT 305, '### The map, family by family' || chr(10) || chr(10) || 'Every system looked at: what it types and relates, how it fits a phone and our Qualcomm bring-up, our stance. Empty means not read from a source, never guessed (`tad q candidates --family F`).' || chr(10)
UNION ALL SELECT 310 + f.pos * 2, '#### ' || f.family || ' (' || f.n || ')' || chr(10) || chr(10) || '| System | What it types and relates | Phone fit | Licence | Stance |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || replace(c.name, '|', '/') || '** | ' || replace(replace(left(c.types, 230) || CASE WHEN length(c.types) > 230 THEN ' ...' ELSE '' END, '|', '/'), chr(10), ' ')
                  || ' | ' || replace(coalesce(left(c.phone_fit, 150), ''), '|', '/') || ' | ' || replace(coalesce(left(c.licence, 60), ''), '|', '/') || ' | ' || c.stance || ' |', chr(10) ORDER BY c.stance, c.name) || chr(10)
    FROM families f JOIN candidates c ON c.family = f.family GROUP BY f.family, f.n, f.pos
UNION ALL SELECT 390, '### The risks the world shows' || chr(10) || chr(10) || '| Risk | What happened |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(what, '|', '/') || ' |', chr(10) ORDER BY id) || chr(10) FROM notions WHERE kind = 'risk'

-- 4: ours
UNION ALL SELECT 400, '## 4. What we already have, and where it still meets by strings' || chr(10) || chr(10)
    || (SELECT brief FROM research WHERE id = 'our-own-thinking-toward-one') || '.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || (SELECT string_agg('    o_' || replace(o.id, '-', '_') || '["' || o.name || '"] -->|carries| p_' || replace(n.id, '-', '_') || '(["' || n.name || '"])', chr(10) ORDER BY n.id, o.id) FROM ours o JOIN notions n ON n.id = o.carries) || chr(10)
    || coalesce((SELECT string_agg('    p_' || replace(n.id, '-', '_') || '(["' || n.name || '"]):::bare', chr(10) ORDER BY n.id) FROM notions n WHERE n.kind = 'property' AND n.id <> 'one' AND n.id NOT IN (SELECT carries FROM ours)) || chr(10), '')
    || '    classDef bare stroke-dasharray: 5 5' || chr(10) || '```' || chr(10) || chr(10) || 'A dashed property is carried by nothing of ours yet.' || chr(10)
UNION ALL SELECT 401, '| Ours | Lives in | What it types and relates today | Where it still meets the others by strings |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || home || ' | ' || replace(types, '|', '/') || ' | ' || replace(strings, '|', '/') || ' |', chr(10) ORDER BY id) || chr(10) FROM ours

-- 5: the direction
UNION ALL SELECT 500, '## 5. The direction, and the next steps' || chr(10) || chr(10) || '**' || brief || '** (decision `' || id || '`, ' || CAST(date AS VARCHAR) || ')' || chr(10) || chr(10) || decision || chr(10) FROM direction
UNION ALL SELECT 501, '### The steps (`tad q next`)' || chr(10) || chr(10) || '```mermaid' || chr(10) || 'flowchart TD' || chr(10)
    || (SELECT string_agg('    s_' || replace(b.id, '-', '_') || '["' || coalesce('step ' || CAST(b.rank AS VARCHAR) || ': ', '') || b.id || '"] -->|answers| n_' || replace(n.id, '-', '_') || '(["' || n.name || '"])', chr(10) ORDER BY b.rank, b.id) FROM backlog b JOIN notions n ON n.id = b.about WHERE b.status IN ('open', 'in-progress')) || chr(10)
    || coalesce((SELECT string_agg('    s_' || replace(trim(w.dep), '-', '_') || ' -.->|must come before| s_' || replace(w.id, '-', '_'), chr(10) ORDER BY w.id) FROM (SELECT id, unnest(string_split(blocked_by, ',')) AS dep FROM backlog WHERE blocked_by IS NOT NULL) w) || chr(10), '')
    || '```' || chr(10)
UNION ALL SELECT 502, '| Rank | Step | Its proof | Waits on |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || coalesce(CAST(rank AS VARCHAR), '') || ' | **' || replace(title, '|', '/') || '** (`' || id || '`) | ' || replace(coalesce(proof, ''), '|', '/') || ' | ' || replace(coalesce(waits, ''), '|', '/') || coalesce(' Blocked by: ' || blocked_by, '') || ' |', chr(10) ORDER BY rank, id) || chr(10)
    FROM backlog WHERE status IN ('open', 'in-progress')
UNION ALL SELECT 510, '### The measure: do string joins and copies shrink? (`tad q shrinking`)' || chr(10) || chr(10)
    || 'Logic that lives in shell, as a share of all shell files, place by place - the one kind counted so far. A kind with no row is not known yet, never zero.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'xychart-beta horizontal' || chr(10) || '    title "Shell files that carry logic, percent (' || CAST(max(day) AS VARCHAR) || ')"' || chr(10)
    || '    x-axis [' || string_agg('"' || place || '"', ', ' ORDER BY logic DESC, place) || ']' || chr(10) || '    y-axis "percent of .sh files" 0 --> 100' || chr(10)
    || '    bar [' || string_agg(CAST(CAST(pct AS INTEGER) AS VARCHAR), ', ' ORDER BY logic DESC, place) || ']' || chr(10) || '```' || chr(10) FROM latest
UNION ALL SELECT 511, '| Place | Kind | Day | Count | How it was counted |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || place || ' | ' || kind || ' | ' || CAST(day AS VARCHAR) || ' | ' || count || ' | ' || replace(left(how, 120), '|', '/') || ' |', chr(10) ORDER BY kind, count DESC, place) || chr(10)
    FROM measures WHERE kind <> 'shell-total'

-- 6: not now
UNION ALL SELECT 600, '## 6. What we will not do now' || chr(10) || chr(10) || rejected || chr(10) FROM direction

-- 7: open
UNION ALL SELECT 700, '## 7. What is still open' || chr(10) || chr(10) || '| Question | About |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| ' || replace(q.question, '|', '/') || ' (`' || q.id || '`) | ' || coalesce((SELECT name FROM notions n WHERE n.id = q.about), q.about, '') || ' |', chr(10) ORDER BY q.asked, q.id) || chr(10)
    FROM questions q WHERE q.status = 'open'
UNION ALL SELECT 800, '---' || chr(10) || chr(10) || 'The readers'' reports behind the findings, whole: [research/one/2026-12-02/](research/one/2026-12-02/README.md). Every table as a page: [docs/index.md](docs/index.md).' || chr(10)
)
SELECT ord, md FROM blocks ORDER BY ord;
