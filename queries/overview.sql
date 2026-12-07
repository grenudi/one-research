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
-- the questions and the natures, in the order they are told: wording and order of the questions from idealkb's rows
-- (thing_questions, kinds), which own the lists; the notions add what the research says around them
qs AS (SELECT n.* REPLACE (t.ask AS name, t.means AS what), t.seq AS pos, o.short FROM notions n JOIN thing_questions t ON t.id = n.id JOIN (VALUES ('q-which', 'which one'), ('q-what', 'what'), ('q-where', 'where'), ('q-whose', 'who answers'), ('q-ask', 'how to ask'), ('q-whence', 'where from'), ('q-why', 'why'), ('q-touch', 'touches'), ('q-until', 'still true'), ('q-may', 'who may'), ('q-proof', 'how known')) o(id, short) ON o.id = n.id),
nats AS (SELECT n.* REPLACE (k.title AS name, k.what AS what), o.pos FROM notions n JOIN kinds k ON k.id = n.id JOIN (VALUES ('thing-at-rest', 1), ('thing-that-runs', 2), ('thing-that-arrives', 3), ('actor', 4), ('place', 5), ('intent', 6), ('evidence', 7)) o(id, pos) ON o.id = n.id),
forms AS (SELECT form, count(*) AS n FROM answers GROUP BY form),
-- the insights of the wider view, in the order they are told, and each teaching's sources as links
ins AS (SELECT n.*, o.pos, o.grp FROM notions n JOIN (VALUES ('relations-make-the-thing', 1, 1), ('the-ground-shows-in-the-thing', 2, 1), ('breakdown-reveals', 3, 1), ('process-before-thing', 4, 1),
        ('every-thing-answers-for-itself', 5, 1), ('answers-are-thrown-away-at-each-handover', 6, 1),
        ('kind-variant-and-this-one', 7, 2), ('the-name-is-not-the-thing', 8, 2), ('there-is-no-up', 9, 2), ('what-is-known-has-an-age-and-a-width', 10, 2),
        ('a-hidden-relation-is-a-claim-until-tested', 11, 2), ('causes-loop-and-undoing-is-not-reversing', 12, 2),
        ('enough-of-a-little-is-something-else', 13, 3), ('the-gap-between-wish-and-what-is', 14, 3), ('the-model-is-a-raft', 15, 3)) o(id, pos, grp) ON o.id = n.id),
-- the kinds of grasp, in plain words
dom AS (SELECT * FROM (VALUES ('practice', 'a working practice'), ('standard', 'a standard'), ('science', 'a science'), ('mathematics', 'mathematics'), ('philosophy', 'philosophy'), ('tradition', 'a tradition')) d(id, label)),
tcited AS (
    SELECT t.id, string_agg('[' || s.title || '](' || s.url || ')', '; ' ORDER BY s.id) AS links
      FROM (SELECT id, trim(unnest(string_split(sources, ','))) AS sid FROM teachings) t JOIN sources s ON s.id = t.sid GROUP BY t.id),
blocks AS (
-- 0: the opening, a plain page on its own
SELECT 0 AS ord, '# Toward one' || chr(10) || chr(10)
    || '**The problem.** ' || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'problem') || chr(10) || chr(10)
    || '**The idea.** ' || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'idea') || chr(10) || chr(10)
    || '**What we do next.** ' || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'next') || chr(10) AS md
UNION ALL SELECT 1, '---' || chr(10) || chr(10) || '*How to read this. Every part opens in plain words, with the world''s experience first and ours as the live example. '
    || 'The evidence follows, folded under a line you can open: ' || totals.pains || ' troubles of our own, ' || totals.candidates || ' systems of the world, ' || totals.sources
    || ' sources each with the day it was read. Nothing here is written by hand: the page is printed from the research database (`tad q overview`, ' || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ').*' || chr(10) || chr(10)
    || '[1 The problems](#1-the-problems) - [2 What every thing needs](#2-what-every-thing-needs) - [3 The ideal](#3-the-ideal-one) - [4 A wider view](#4-a-wider-view-not-only-computers) - [5 What the world already has](#5-what-the-world-already-has) - [6 What we already have](#6-what-we-already-have) - [7 The direction](#7-the-direction-and-the-next-steps) - [8 Not now](#8-what-we-will-not-do-now) - [9 Still open](#9-what-is-still-open)' || chr(10) FROM totals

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

-- 2: what every thing needs: the natures of things, the questions each must answer, how Linux answers today
UNION ALL SELECT 191, '## 2. What every thing needs' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'natures-of-things-and-their-questions' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 192, '### The kinds of thing' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'natures-of-things-and-their-questions' AND aspect = 'kinds') || chr(10) || chr(10)
    || string_agg('**' || name || '.** ' || coalesce(world, what) || ' *In a machine: ' || lower(left(what, 1)) || substr(what, 2) || '*' || chr(10) || chr(10)
                  || coalesce((SELECT md FROM ex WHERE ex.about = nats.id), ''), '' ORDER BY pos) FROM nats
UNION ALL SELECT 193, '### The questions' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'natures-of-things-and-their-questions' AND aspect = 'questions') || chr(10) || chr(10)
    || string_agg(pos || '. **' || name || '** ' || coalesce(world, what) || coalesce(' *(' || also_called || ')*', ''), chr(10) ORDER BY pos) || chr(10) FROM qs
UNION ALL SELECT 194, '### How they come together' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'natures-of-things-and-their-questions' AND aspect = 'map') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10) || '    t(["any thing"])' || chr(10)
    || string_agg('    t -->|"' || replace(q.name, ',', '') || '"| n_' || replace(n.id, '-', '_') || '["' || n.name || '"]', chr(10) ORDER BY q.pos) || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: seven of the eleven questions are answered by pointing at another thing, which can be asked in turn. The other four - which one, what, how to ask, still true - the thing answers about itself.*' || chr(10)
    FROM qs q JOIN notions n ON n.id = q.answer_is
UNION ALL SELECT 195, '### How Linux answers today' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'natures-of-things-and-their-questions' AND aspect = 'grid') || chr(10) || chr(10)
    || '| | ' || (SELECT string_agg(pos || ' ' || short, ' | ' ORDER BY pos) FROM qs) || ' |' || chr(10)
    || '|---|' || (SELECT string_agg(':-:', '|' ORDER BY pos) FROM qs) || '|' || chr(10)
    || (SELECT string_agg('| **' || n.name || '** | ' || (SELECT string_agg(CASE a.form WHEN 'asked' THEN '●' WHEN 'text' THEN '◐' WHEN 'scattered' THEN '◔' ELSE '○' END, ' | ' ORDER BY q.pos)
                                                           FROM qs q JOIN answers a ON a.question = q.id AND a.nature = n.id) || ' |', chr(10) ORDER BY n.pos) FROM nats n) || chr(10) || chr(10)
    || '● can be asked, and answers as data (' || (SELECT n FROM forms WHERE form = 'asked') || ') - ◐ only as text for people (' || (SELECT n FROM forms WHERE form = 'text')
    || ') - ◔ in pieces, each asked differently (' || (SELECT n FROM forms WHERE form = 'scattered') || ') - ○ nobody holds it (' || (SELECT n FROM forms WHERE form = 'nobody') || ')' || chr(10) || chr(10)
    || '*What to see: read down the columns, not along the rows. A full dot is rare, and some questions have none under them, whatever the kind of thing.*' || chr(10)
UNION ALL SELECT 196, '```mermaid' || chr(10) || 'xychart-beta horizontal' || chr(10) || '    title "Of seven kinds of thing, how many can answer each question as data"' || chr(10)
    || '    x-axis [' || string_agg('"' || q.pos || ' ' || q.short || '"', ', ' ORDER BY q.pos) || ']' || chr(10) || '    y-axis "kinds of thing" 0 --> 7' || chr(10)
    || '    bar [' || string_agg(CAST((SELECT count(*) FROM answers a WHERE a.question = q.id AND a.form = 'asked') AS VARCHAR), ', ' ORDER BY q.pos) || ']' || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: no question is answered as data for every kind of thing, and several are answered for none.*' || chr(10) FROM qs q
UNION ALL SELECT 197 + n.pos / 100.0, '<details><summary>' || n.name || ': each question, what it comes to, and who answers today</summary>' || chr(10) || chr(10)
    || '| Question | For this kind of thing it means | Who answers today, and how | Form | Checked |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || q.name || ' | ' || replace(a.means, '|', '/') || ' | ' || replace(a.today, '|', '/') || ' | ' || a.form || ' | ' || a.checked || ' |', chr(10) ORDER BY q.pos) || chr(10) || chr(10)
    || 'Checked: run = tried on our lab machine on ' || CAST(max(a.day) AS VARCHAR) || '; standard = the tool''s documented use, not run. Ask: `tad q answers --nature ' || n.id || '`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM nats n JOIN answers a ON a.nature = n.id JOIN qs q ON q.id = a.question GROUP BY n.pos, n.name, n.id
UNION ALL SELECT 198, '### The troubles, read again' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'natures-of-things-and-their-questions' AND aspect = 'roots') || chr(10) || chr(10)
    || '| The trouble | The question that went unanswered |' || chr(10) || '|---|---|' || chr(10)
    || string_agg('| ' || r.name || ' | **' || q.name || '** |', chr(10) ORDER BY q.pos, r.id) || chr(10) FROM notions r JOIN qs q ON q.id = r.lacks WHERE r.kind = 'root'
UNION ALL SELECT 199, '<details><summary>The whole finding, with its sources and its limits</summary>' || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'natures-of-things-and-their-questions') || chr(10) || chr(10)
    || 'Read for it: ' || (SELECT string_agg('[' || s.title || '](' || s.url || ')', '; ' ORDER BY s.id) FROM sources s WHERE s.id IN ('w3c-prov-dm', 'w3c-prov-overview', 'wikipedia-zachman', 'wikipedia-dmtf-cim', 'opentelemetry-resources')) || '.' || chr(10) || chr(10) || '</details>' || chr(10)

-- 3: the ideal
UNION ALL SELECT 200, '## 3. The ideal: one' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 201, string_agg('**' || name || '.** ' || coalesce(world, what) || coalesce(' *Elsewhere this is called ' || also_called || '.*', '') || chr(10) || chr(10)
    || coalesce((SELECT md FROM ex WHERE ex.about = props.id), ''), '' ORDER BY pos) FROM props
UNION ALL SELECT 202, '<details><summary>The author''s words that started this, and each property in detail</summary>' || chr(10) || chr(10)
    || (SELECT 'The author (' || left("at", 10) || '), ' || text FROM turns WHERE id = '2026-12-02-research-toward-one') || chr(10) || chr(10)
    || '| Property | In our terms | Which of our tools carries it today | Read for the wider picture |' || chr(10) || '|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || n.name || '** | ' || replace(n.what, '|', '/') || ' | ' || coalesce((SELECT string_agg(o.name, ', ' ORDER BY o.name) FROM ours o WHERE o.carries = n.id), 'nothing yet')
                          || ' | ' || coalesce((SELECT links FROM cited c WHERE c.id = n.id), '') || ' |', chr(10) ORDER BY n.pos) FROM props n) || chr(10) || chr(10)
    || 'Ask: `tad q notions --kind property`' || chr(10) || chr(10) || '</details>' || chr(10)

-- 4: a wider view: who in the world grasps each notion best - practice, science, mathematics, traditions
UNION ALL SELECT 250, '## 4. A wider view: not only computers' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'who-grasps-each-notion-best' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 251, '### Who grasps it best' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'who-grasps-each-notion-best' AND aspect = 'map') || chr(10) || chr(10)
    || '| The notion | Grasped best by | Then by |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || i.name || ' | **' || coalesce((SELECT t.name || '** (' || d.label || ')' FROM teachings t JOIN dom d ON d.id = t.domain WHERE t.feeds = i.id AND t.rank = 1), '-**')
                  || ' | ' || coalesce((SELECT string_agg(t.name, '; ' ORDER BY t.rank) FROM teachings t WHERE t.feeds = i.id AND t.rank IN (2, 3)), '') || ' |', chr(10) ORDER BY i.pos) || chr(10) || chr(10)
    || '*What to see: the first column is ours; the second is almost never a philosopher. It is a trade, a law, a measurement rule or a proof - something that had to work.*' || chr(10)
    FROM ins i
UNION ALL SELECT 252, '```mermaid' || chr(10) || 'pie showData title What kind of thing grasps a notion best (the top three of each)' || chr(10)
    || string_agg('    "' || label || '" : ' || n, chr(10) ORDER BY n DESC) || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: of the top three graspers of every notion, most are practices, standards and sciences; philosophy and the old traditions state the notions early and well, but rarely hold them best.*' || chr(10)
    FROM (SELECT d.label, count(*) AS n FROM teachings t JOIN dom d ON d.id = t.domain WHERE t.rank <= 3 GROUP BY d.label)
UNION ALL SELECT 253 + i.pos / 100.0,
       CASE WHEN i.pos = 1 THEN '### The notions, one by one' || chr(10) || chr(10) || '#### What the world confirms' || chr(10) || chr(10)
            WHEN i.pos = 7 THEN '#### What the world adds' || chr(10) || chr(10) WHEN i.pos = 13 THEN '#### What the world cautions' || chr(10) || chr(10) ELSE '' END
    || '**' || i.name || '.** ' || coalesce(i.world, i.what) || chr(10) || chr(10)
    || coalesce((SELECT string_agg('- *' || t.name || '.* ' || t.says || coalesce(' *(' || t.standing || ')*', ''), chr(10) ORDER BY t.rank) FROM teachings t WHERE t.feeds = i.id AND t.rank <= 3) || chr(10) || chr(10), '')
    || coalesce('*Where it may be wrong:* ' || (SELECT string_agg(t.name || ' - ' || lower(left(substr(t.says, 10), 1)) || substr(t.says, 11), ' ' ORDER BY t.id) FROM teachings t WHERE t.feeds = i.id AND t.says LIKE 'AGAINST: %') || chr(10) || chr(10), '')
    || '**For us.** ' || coalesce(i.explained, '') || chr(10) || chr(10)
    || '<details><summary>Everyone found who grasps this, ranked where we judged, with why and where it was read (' || (SELECT count(*) FROM teachings t WHERE t.feeds = i.id) || ')</summary>' || chr(10) || chr(10)
    || '| Rank | Who | Field | How it holds it | What it does or says | Since when, how widely | Its limit | Why ranked there | Read from |' || chr(10) || '|---|---|---|---|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| ' || coalesce(CAST(t.rank AS VARCHAR), '') || ' | **' || replace(t.name, '|', '/') || '** | ' || t.tradition || ' | ' || coalesce(t.mode, '') || ' | ' || replace(t.says, '|', '/')
                          || ' | ' || replace(coalesce(t.standing, ''), '|', '/') || ' | ' || replace(coalesce(t.limits, t.relates, ''), '|', '/') || ' | ' || replace(coalesce(t.why, ''), '|', '/')
                          || ' | ' || coalesce((SELECT links FROM tcited c WHERE c.id = t.id), '') || ' |', chr(10) ORDER BY coalesce(t.rank, 99), t.tradition, t.id)
          FROM teachings t WHERE t.feeds = i.id) || chr(10) || chr(10)
    || 'Ask: `tad q teachings --feeds ' || i.id || '`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM ins i
UNION ALL SELECT 256, '### One example at length: the wolves and the rivers' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'a-wider-view-things-relations-processes' AND aspect = 'story') || chr(10)
UNION ALL SELECT 257, '### Are our own lists complete?' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'who-grasps-each-notion-best' AND aspect = 'questions') || chr(10)
UNION ALL SELECT 258, '### What we take from it' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'who-grasps-each-notion-best' AND aspect = 'caution') || chr(10)
UNION ALL SELECT 259, '<details><summary>The whole finding: how it was searched, the claims checked, the counter-positions, the completeness test, the limits</summary>' || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'who-grasps-each-notion-best') || chr(10) || chr(10)
    || '**The first reading, of the three traditions named** (' || (SELECT brief FROM research WHERE id = 'a-wider-view-things-relations-processes') || '):' || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'a-wider-view-things-relations-processes') || chr(10) || chr(10)
    || 'The readings themselves, whole: [working practices and standards](research/one/2026-12-02/who-grasps-it-best-practices.md); [sciences, mathematics and traditions](research/one/2026-12-02/who-grasps-it-best-sciences-and-traditions.md); [Hegel, Heidegger, the Buddhist texts and the wolves](research/one/2026-12-02/wider-view-philosophy-and-wolves.md); [the two texts the author pasted](research/one/2026-12-02/author-pasted-2026-12-02-existential-questions-and-deep-space.md).' || chr(10) || chr(10) || '</details>' || chr(10)

-- 5: another side: the stages a thing passes through, and what a machine's boundaries are made of
UNION ALL SELECT 270, '## 5. Another side: what is baked, and what a machine is' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'stages-and-machines' AND aspect = 'plainly') || chr(10)
UNION ALL SELECT 271, '### The stages' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'stages-and-machines' AND aspect = 'kinds') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || (SELECT string_agg('  ' || left(track, 1) || pos || '["' || replace(name, '"', '') || '"]', chr(10) ORDER BY track DESC, pos) FROM stages) || chr(10)
    || (SELECT string_agg('  ' || left(track, 1) || pos || ' --> ' || left(track, 1) || (pos + 1), chr(10) ORDER BY track DESC, pos) FROM stages WHERE pos < 8) || chr(10)
    || '  m7 -. is what runs it .-> s7' || chr(10) || '```' || chr(10) || chr(10)
    || '**A program**' || chr(10) || chr(10) || '| Stage | Settles | Drops | Adds | What carries the earlier knowledge across |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || pos || '. ' || name || '**' || CASE WHEN basis = 'known' THEN ' *' ELSE '' END || ' | ' || settles || ' | ' || drops || ' | ' || coalesce(adds, '-') || ' | ' || coalesce(carried_by, 'nothing') || ' |', chr(10) ORDER BY pos) FROM stages WHERE track = 'software') || chr(10) || chr(10)
    || '**A machine**' || chr(10) || chr(10) || '| Stage | Settles | Drops | Adds | What carries the earlier knowledge across |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || pos || '. ' || name || '**' || CASE WHEN basis = 'known' THEN ' *' ELSE '' END || ' | ' || settles || ' | ' || drops || ' | ' || coalesce(adds, '-') || ' | ' || coalesce(carried_by, 'nothing') || ' |', chr(10) ORDER BY pos) FROM stages WHERE track = 'machine') || chr(10) || chr(10)
    || '*Rows marked \* are general knowledge of the craft, not read from a source on the day (' || (SELECT count(*) FROM stages WHERE basis = 'known') || ' of ' || (SELECT count(*) FROM stages) || '). Ask: `tad q stages`*' || chr(10)
UNION ALL SELECT 272, '### Which lines are in matter, and which are agreements' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'stages-and-machines' AND aspect = 'map') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'pie showData title What the ' || (SELECT count(*) FROM boundaries) || ' lines are made of' || chr(10)
    || (SELECT string_agg('  "' || CASE made_of WHEN 'physical' THEN 'in matter' WHEN 'convention' THEN 'an agreement kept by a mechanism' ELSE 'both' END || '" : ' || n, chr(10) ORDER BY made_of) FROM (SELECT made_of, count(*) AS n FROM boundaries GROUP BY made_of)) || chr(10) || '```' || chr(10) || chr(10)
    || '| The line | Made of | What it is | Where it gives, or what it costs |' || chr(10) || '|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || name || '** | ' || CASE made_of WHEN 'physical' THEN 'matter' WHEN 'convention' THEN 'agreement' ELSE 'both' END || ' | ' || says || ' | ' || coalesce(shows, '') || coalesce(' *With us: ' || ours || '*', '') || ' |', chr(10) ORDER BY CASE made_of WHEN 'convention' THEN 1 WHEN 'both' THEN 2 ELSE 3 END, pos) FROM boundaries) || chr(10) || chr(10)
    || 'Ask: `tad q boundaries`' || chr(10)
UNION ALL SELECT 273, '### The notions, one by one' || chr(10) || chr(10)
    || (SELECT string_agg('**' || n.name || '.** ' || n.what || chr(10) || chr(10)
          || '<details><summary>Who says or shows it (' || (SELECT count(*) FROM teachings t WHERE t.feeds = n.id AND t.id LIKE 'm-%') || ')</summary>' || chr(10) || chr(10)
          || '| Who | What they say or do | Where it fails, or what it costs |' || chr(10) || '|---|---|---|' || chr(10)
          || (SELECT string_agg('| ' || replace(t.name, '|', '/') || ' | ' || replace(t.says, '|', '/') || ' | ' || coalesce(replace(t.limits, '|', '/'), '') || ' |', chr(10) ORDER BY t.id) FROM teachings t WHERE t.feeds = n.id AND t.id LIKE 'm-%') || chr(10) || chr(10)
          || 'Ask: `tad q teachings --feeds ' || n.id || '`' || chr(10) || chr(10) || '</details>' || chr(10), chr(10) ORDER BY o.pos)
        FROM notions n JOIN (VALUES ('a-chain-of-bindings', 1), ('the-reasons-stay-in-people', 2), ('each-stage-also-adds', 3), ('the-shadow-that-rides-along', 4), ('unbaking-must-be-prepared', 5), ('it-answers-or-is-described', 6), ('a-description-that-is-read-becomes-law', 7), ('layers-are-weak-coupling-not-walls', 8), ('this-unit-is-not-its-specification', 9), ('forgetting-and-looking-cost', 10)) o(id, pos) ON o.id = n.id)
UNION ALL SELECT 274, '### Our own troubles, read again' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'stages-and-machines' AND aspect = 'roots') || chr(10)
UNION ALL SELECT 275, '### What it changes' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'stages-and-machines' AND aspect = 'caution') || chr(10) || chr(10)
    || '**Decided:** ' || (SELECT brief FROM decisions WHERE id = '2026-12-03-an-answer-comes-from-the-thing-or-its-one-origin') || '.' || chr(10)
UNION ALL SELECT 276, '<details><summary>The whole finding, and what was not read</summary>' || chr(10) || chr(10)
    || (SELECT found FROM research WHERE id = 'stages-and-machines') || chr(10) || chr(10)
    || '**Not read.** ' || (SELECT says FROM plain WHERE about = 'stages-and-machines' AND aspect = 'open') || chr(10) || chr(10)
    || 'The reading itself, whole: [stages and machines](research/one/2026-12-03/stages-and-machines-reader.md).' || chr(10) || chr(10) || '</details>' || chr(10)

-- 5: the world
UNION ALL SELECT 300, '## 6. What the world already has' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'how-the-pieces-fit' AND aspect = 'plainly') || chr(10)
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
UNION ALL SELECT 400, '## 7. What we already have' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'our-own-thinking-toward-one' AND aspect = 'plainly') || chr(10) || chr(10)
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
UNION ALL SELECT 500, '## 8. The direction, and the next steps' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = direction.id AND aspect = 'plainly') || chr(10) || chr(10)
    || 'The steps, in order:' || chr(10) || chr(10)
    || (SELECT string_agg(pos || '. ' || coalesce(plainly, title), chr(10) ORDER BY pos) FROM steps) || chr(10) FROM direction
UNION ALL SELECT 501, '```mermaid' || chr(10) || 'flowchart TD' || chr(10)
    || (SELECT string_agg('    s_' || replace(b.id, '-', '_') || '["step ' || b.pos || ': ' || b.id || '"] -->|answers| n_' || replace(n.id, '-', '_') || '(["' || n.name || '"])', chr(10) ORDER BY b.pos) FROM steps b JOIN notions n ON n.id = b.about) || chr(10)
    || coalesce((SELECT string_agg('    s_' || replace(trim(w.dep), '-', '_') || ' -.->|must come before| s_' || replace(w.id, '-', '_'), chr(10) ORDER BY w.id, trim(w.dep)) FROM (SELECT id, unnest(string_split(blocked_by, ',')) AS dep FROM backlog WHERE blocked_by IS NOT NULL) w) || chr(10), '')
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
UNION ALL SELECT 600, '## 9. What we will not do now' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = direction.id AND aspect = 'not-now') || chr(10) || chr(10)
    || '<details><summary>Each road not taken, with its reason and what would reopen it</summary>' || chr(10) || chr(10) || rejected || chr(10) || chr(10) || '</details>' || chr(10) FROM direction

-- 7: open
UNION ALL SELECT 700, '## 10. What is still open' || chr(10) || chr(10) || (SELECT says FROM plain WHERE about = 'one' AND aspect = 'open') || chr(10) || chr(10)
    || string_agg('- ' || q.question || coalesce(' *(about: ' || (SELECT lower(name) FROM notions n WHERE n.id = q.about) || ')*', ''), chr(10) ORDER BY q.asked, q.id) || chr(10) || chr(10)
    || 'Ask: `tad q questions`' || chr(10)
    FROM questions q WHERE q.status = 'open'
UNION ALL SELECT 800, '---' || chr(10) || chr(10) || 'How this stands for those working on it: `tad q about --subject one`. The readers'' reports behind the findings, whole: [research/one/2026-12-02/](research/one/2026-12-02/README.md). The research pages, each composed whole from the rows: [docs/composed/](docs/composed/README.md). Every table, as a page on your own machine: `tad render` writes one per table into docs/.' || chr(10)
)
SELECT ord, md FROM blocks ORDER BY ord;
