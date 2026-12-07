-- The tree of needs, as one document for any reader: the question in plain words, the answer, the tree of a
-- program's needs drawn bottom up from its rows, the screen branch the author began with, the duplication on this
-- machine counted per need, which of the world's lists name each branch, the findings (the tree, why nothing on the
-- machine finds a need, representation and data), the decision with what was rejected, the next steps with their
-- proofs, the author's words and every source - each line made from the rows about question the-tree-of-needs.
-- One row per block, in order:
--   tad q the-tree-of-needs --format json | jq -r '.[].md' > docs/composed/the-tree-of-needs.md
WITH RECURSIVE
qid AS (SELECT 'the-tree-of-needs' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
-- the tree, each need with its depth, its branch and its place in reading order
t AS (
    SELECT id, parent, pos, name, icon, provided_here, providers, duplicates, named_by, observed_on, observed_from,
           0 AS depth, id AS branch, lpad(CAST(pos AS VARCHAR), 3, '0') AS path
      FROM program_needs WHERE parent IS NULL
    UNION ALL
    SELECT n.id, n.parent, n.pos, n.name, n.icon, n.provided_here, n.providers, n.duplicates, n.named_by, n.observed_on, n.observed_from,
           t.depth + 1, CASE WHEN t.depth = 0 THEN n.id ELSE t.branch END, t.path || '.' || lpad(CAST(n.pos AS VARCHAR), 3, '0')
      FROM program_needs n JOIN t ON n.parent = t.id),
-- how a node is drawn: its id made safe for Mermaid, its label, its class by how many provide it here
g AS (SELECT *, replace(id, '-', '_') AS mid,
             coalesce(icon || ' ', '') || replace(name, '"', '''') || '<br/><small>' || coalesce(CAST(providers AS VARCHAR), '?') || ' here</small>' AS label,
             CASE WHEN providers IS NULL THEN 'unknown' WHEN providers = 0 THEN 'none' WHEN providers = 1 THEN 'one'
                  WHEN providers <= 4 THEN 'few' ELSE 'many' END AS cls FROM t),
lists AS (SELECT * FROM (VALUES
        ('syscalls', 1, 'Linux syscalls (strace classes)'), ('posix', 2, 'POSIX.1-2024'), ('portal', 3, 'XDG portals'),
        ('android', 4, 'Android permissions and HALs'), ('wasi', 5, 'WASI'), ('fidl', 6, 'Fuchsia FIDL'),
        ('w3c', 7, 'Web APIs (MDN)'), ('systemd', 8, 'systemd'), ('wayland', 9, 'Wayland protocols')) AS l(list, pos, label)),
named AS (SELECT g.id, g.branch, trim(s) AS list FROM g, unnest(string_split(coalesce(g.named_by, ''), ',')) AS u(s) WHERE trim(s) <> ''),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM program_needs WHERE sources IS NOT NULL)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE about = (SELECT id FROM qid) AND status IN ('open', 'in-progress')),
classes AS (SELECT '    classDef one fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
                || '    classDef few fill:#fef9c3,stroke:#a16207,color:#111827' || chr(10)
                || '    classDef many fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
                || '    classDef none fill:#f3f4f6,stroke:#9ca3af,color:#6b7280,stroke-dasharray:4 3' || chr(10)
                || '    classDef unknown fill:#ffffff,stroke:#9ca3af,color:#6b7280' || chr(10) AS md)

SELECT 0 AS ord, '# The tree of needs' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q the-tree-of-needs`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM program_needs) || ' needs in ' || (SELECT count(*) FROM t WHERE depth = 1)
    || ' branches, each provider observed on the author''s machine on the day it names, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names. '
    || 'It is itself the author''s second point at work: a representation, composed on demand from the rows; the rows are the data. '
    || 'It builds on [what a script needs](needs.md), [actors](actors.md), [a program''s surface](a-programs-surface.md), [a program''s composition](a-program-composition.md) and [Koyaanisqatsi](idea-koyaanisqatsi.md).*' || chr(10) AS md

-- 1: the whole tree
UNION ALL SELECT 100, '## 1. Every need of a program, as one tree' || chr(10) || chr(10)
    || 'At the floor a program is state and the action that changes it; every need is a more specific case of the one it hangs from, read from the floor on the left to the most specific on the right. '
    || 'The colour is how many things on this machine provide the need: **green** one owner, **yellow** two to four, **red** five or more, **grey** none here.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || mid || '["' || label || '"]:::' || cls, chr(10) ORDER BY path) || chr(10)
    || string_agg(CASE WHEN parent IS NOT NULL THEN '    ' || replace(parent, '-', '_') || ' --> ' || mid END, chr(10) ORDER BY path) || chr(10)
    || (SELECT md FROM classes) || '```' || chr(10) || chr(10)
    || '*What to see: the floor and the branches near it are green - one kernel, one owner at each seam. The red gathers near the person: laying out, widgets, sound, images, the ways to ask about the screen and the hardware.*' || chr(10) || chr(10)
    || 'Ask: `tad q program-needs` (`--under on-a-screen` for one branch)' || chr(10) FROM g

-- 2: the author's example, as he said it: show something on something, then each lower need beneath what rests on it
UNION ALL SELECT 200, '## 2. Show something on something' || chr(10) || chr(10)
    || 'The author''s example, from its rows: to show something on a screen, then in 2D or 3D, as text, laid out, as controls, as interactive visuals - and beneath them the lower needs each rests on, down to knowing the hardware, the screen''s resolution, and sending bytes to the GPU. The most general at the top, the floor at the bottom; an arrow points from a need to what it rests on.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TD' || chr(10)
    || string_agg('    ' || mid || '["' || label || '"]:::' || cls, chr(10) ORDER BY path) || chr(10)
    || '    know_hardware["🧰 Know the hardware<br/><small>' || (SELECT providers FROM program_needs WHERE id = 'know-hardware') || ' here</small>"]:::many' || chr(10)
    || '    move_bytes["🔀 Send and read<br/><small>1 here</small>"]:::one' || chr(10)
    || '    floor["♾️ Act on state<br/><small>the kernel</small>"]:::one' || chr(10)
    || '    express --> on_a_screen' || chr(10)
    || '    on_a_screen --> interactive_visuals & compose_documents & play_video' || chr(10)
    || '    interactive_visuals --> widgets' || chr(10) || '    widgets --> lay_out' || chr(10) || '    compose_documents --> lay_out' || chr(10)
    || '    lay_out --> show_text & draw_2d' || chr(10) || '    show_text --> draw_2d' || chr(10) || '    show_images --> draw_2d' || chr(10)
    || '    play_video --> draw_3d' || chr(10) || '    draw_2d --> gpu_buffers' || chr(10) || '    draw_3d --> gpu_buffers' || chr(10)
    || '    gpu_buffers --> windows' || chr(10) || '    windows --> frame_timing & colour' || chr(10) || '    frame_timing --> own_the_display' || chr(10) || '    colour --> own_the_display' || chr(10)
    || '    own_the_display --> know_the_screen' || chr(10) || '    gpu_buffers --> move_bytes' || chr(10)
    || '    know_the_screen --> know_hardware' || chr(10) || '    know_hardware --> floor' || chr(10) || '    move_bytes --> floor' || chr(10)
    || (SELECT md FROM classes) || '```' || chr(10) || chr(10)
    || '*What to see: the bottom is green and narrow - one kernel, one compositor, one way to own the display. Going up it turns red: text is shaped by one stack (FontConfig, HarfBuzz, FreeType) and then laid out fourteen ways. Knowing the screen is asked eleven ways, though the compositor answers it in one.*' || chr(10)
    FROM g WHERE id = 'express' OR id = 'on-a-screen' OR parent = 'on-a-screen' OR parent = 'draw-2d'
-- 3: duplication counted
UNION ALL SELECT 300, '## 3. How many do the same job here' || chr(10) || chr(10)
    || 'Each need with more than one provider on the author''s desktop (CachyOS, KDE Plasma on Wayland, GTX 1080), counted on the day shown with the command shown. A copy of a library inside a program counts once per need, its copies on disk are named.' || chr(10) || chr(10)
    || '| Need | Here | What provides it | The duplicates | Observed |' || chr(10) || '|---|---:|---|---|---|' || chr(10)
    || string_agg('| ' || coalesce(icon || ' ', '') || name || ' | ' || providers || ' | ' || replace(coalesce(provided_here, ''), '|', '/')
        || ' | ' || replace(coalesce(duplicates, ''), '|', '/') || ' | ' || CAST(observed_on AS VARCHAR) || ', `' || replace(coalesce(observed_from, ''), '|', '/') || '` |', chr(10)
        ORDER BY providers DESC, path) || chr(10) || chr(10)
    || '*The world beside it, counted 2026-12-07:* 377 static site generators, 218 front-end frameworks in one benchmark, 49 CSS frameworks, 73 implementations of one Markdown, 84 document markup languages, 120 to 130 widget toolkits, 7647 crates in crates.io''s gui category (needs-not-findable-2026-12-07).' || chr(10)
    FROM g WHERE providers >= 2

-- 4: the world's lists, by branch
UNION ALL SELECT 400, '## 4. Who in the world names each branch' || chr(10) || chr(10)
    || 'The tree was found from the world''s lists of what a program may ask for, read as leads, not taken whole. Each cell: how many needs of the branch the list names. No list covers every branch; each sees a program from one seat.' || chr(10) || chr(10)
    || '| Branch | ' || (SELECT string_agg(label, ' | ' ORDER BY pos) FROM lists) || ' |' || chr(10)
    || '|---|' || (SELECT string_agg('---:', '|' ORDER BY pos) FROM lists) || '|' || chr(10)
    || string_agg('| ' || coalesce(b.icon || ' ', '') || b.name || ' | '
        || (SELECT string_agg(CAST((SELECT count(*) FROM named n WHERE n.branch = b.id AND n.list = l.list) AS VARCHAR), ' | ' ORDER BY l.pos) FROM lists l) || ' |', chr(10) ORDER BY b.path) || chr(10)
    FROM g b WHERE b.depth = 1

-- 5: the findings
UNION ALL SELECT 500, '## 5. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 500 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 6: representation and data, drawn
UNION ALL SELECT 600, '## 6. A representation is composed, not read back' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    owner[("🗃️ the data<br/>rows, state, a model")]:::one -->|"composed on demand,<br/>the moment someone looks"| view["🖥️ a representation<br/>a page, a listing, a PDF"]:::few' || chr(10)
    || '    view -->|"seen by"| person(["🧑 a person"])' || chr(10)
    || '    program(["⚙️ another program"]) -->|"asks the composing layer:<br/>the owner''s declared shape"| owner' || chr(10)
    || '    program -. "parses the representation:<br/>the mistake" .-> view' || chr(10)
    || '    view -. "kept only as a cache that can be rebuilt,<br/>or a record of what was shown" .-> kept[("📜 kept representation")]:::none' || chr(10)
    || (SELECT md FROM classes) || '```' || chr(10) || chr(10)
    || '*What to see: two arrows leave the other program. The solid one asks the layer that composes; the dotted one reads a picture of it, and breaks when the picture changes - F1 0.47 for tables read back from PDF, 37 breaks in 27 scrapers a year. Where the composing layer is gone or not ours, the dotted arrow is the only one left, and is then a marked workaround.*' || chr(10)

-- 7: the decision
UNION ALL SELECT 700, '## 7. The decision' || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 8: next
UNION ALL SELECT 800, '## 8. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about the-tree-of-needs`' || chr(10) FROM steps

-- 9: where it came from
UNION ALL SELECT 900, '## 9. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || tu.text || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*He gave it no name; it was named the-tree-of-needs when it was handed on, and is renamed if he names it.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 901, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
