-- Every program an actor with declared inputs, as one document for any reader: the question in plain words, the
-- answer, the shape as a picture, the field of 25 systems by what isolates a program (a picture, then one table per
-- group with its ruling), how far each lets an input be swapped (a grid), the findings, the decision with what was
-- rejected, the next steps as a picture and a table with their proofs, the author's words and every source - each
-- line made from the rows about question every-program-an-actor-with-declared-inputs. One row per block, in order:
--   tad q actors --format json | jq -r '.[].md' > docs/composed/actors.md
WITH
qid AS (SELECT 'every-program-an-actor-with-declared-inputs' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
tools AS (SELECT * FROM candidates WHERE boundary IS NOT NULL),
bounds AS (SELECT * FROM (VALUES
        ('vm', 1, 'A virtual machine per program', 'a hypervisor keeps each program or group in a machine of its own'),
        ('own-kernel', 2, 'An OS of its own', 'a microkernel or Plan 9: programs are written or ported for it, and a parent routes what each gets'),
        ('linux-namespaces', 3, 'Its own view of Linux', 'mount, user and pid namespaces: the program sees a tree built for it from binds of the one tree'),
        ('policy-only', 4, 'A filter on the one tree', 'a UID, SELinux, Landlock: the program sees everything and may touch less'),
        ('language-runtime', 5, 'Inside one runtime', 'wasm or the BEAM: programs written for it, inputs typed by it'),
        ('none', 6, 'No boundary', 'what a program takes is declared or typed, but nothing keeps it to that')) AS b(boundary, pos, label, says)),
swaps AS (SELECT * FROM (VALUES ('live', 1, 'live'), ('restart', 2, 'on restart'), ('rebuild', 3, 'on rebuild'), ('test-only', 4, 'in tests only'), ('none', 5, 'never')) AS s(swap, pos, label)),
rul AS (SELECT * FROM rulings WHERE question = (SELECT id FROM qid)),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM tools WHERE sources IS NOT NULL)),
ord_of AS (SELECT * FROM (VALUES (1, 'actor-view-is-a-table'), (2, 'needs-bound-to-providers'), (3, 'systemd-renders-the-actor-view'), (4, 'walleye-kernel-has-actor-views')) AS o(n, item)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), coalesce((SELECT n FROM ord_of WHERE item = backlog.id), 99), opened, id) AS pos FROM backlog
           WHERE status IN ('open', 'in-progress') AND (about = (SELECT id FROM qid) OR id IN (SELECT tracked_by FROM d)))

SELECT 0 AS ord, '# Every program an actor with declared inputs' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q actors`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM tools) || ' systems in ' || (SELECT count(DISTINCT boundary) FROM tools)
    || ' groups, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names. It builds on [what a script needs](needs.md) and [the OS described as data](os-data.md).*' || chr(10) AS md

-- 1: the shape
UNION ALL SELECT 100, '## 1. The shape' || chr(10) || chr(10)
    || (SELECT says FROM pl WHERE aspect = 'plainly') || ' A program declares what it needs (already decided). One new row per need says who answers it. systemd, which already runs the program, builds what the program sees from those rows - and can change it while the program runs.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    needs["needs, declared once in Rust<br/>(argenv grown)<br/>/etc/app.conf, libfoo, a D-Bus name"]' || chr(10)
    || '    subgraph rows["tad rows"]' || chr(10)
    || '        bind[("binding: actor · need · provider")]' || chr(10)
    || '    end' || chr(10)
    || '    needs --> bind' || chr(10)
    || '    real["the real one"] -.-> bind' || chr(10) || '    mock["a mock"] -.-> bind' || chr(10)
    || '    pinned["a pinned version<br/>(an extension image)"] -.-> bind' || chr(10) || '    other["another actor<br/>(a socket, a varlink interface)"] -.-> bind' || chr(10)
    || '    subgraph sd["the systemd crate: render, read, check"]' || chr(10)
    || '        render["render the view<br/>BindReadOnlyPaths, TemporaryFileSystem,<br/>ExtensionImages, DynamicUser, sockets"]' || chr(10)
    || '        read[["read: what the actor sees<br/>(actor_view - nobody answers it yet)"]]' || chr(10)
    || '    end' || chr(10)
    || '    bind --> render --> actor["the actor: a program that sees<br/>an ordinary FHS, only what is bound"]' || chr(10)
    || '    actor --> read --> drift{{"drift: bound vs seen"}}' || chr(10)
    || '    bind --> drift' || chr(10)
    || '    live["change a binding live:<br/>systemctl bind, socket activation"] --> actor' || chr(10)
    || '    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10) || '    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    class read gap' || chr(10) || '    class bind new' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the blue row is the one new thing; the amber box is what no tool answers today, so it is the first step. A mock and a pinned version are not two features - they are two values of the same row.*' || chr(10)

-- 2: the field, by what isolates a program
UNION ALL SELECT 200, '## 2. The field, by what keeps a program from the others' || chr(10) || chr(10)
    || 'Each system answers five things: what it isolates, where a program says what it takes, whether a dependency can be swapped for a mock or a pinned version while it runs, what it costs, and where it broke for the people who used it.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || string_agg('    ' || replace(b.boundary, '-', '_') || '["' || b.label || '<br/>' || (SELECT count(*) FROM tools t WHERE t.boundary = b.boundary) || ' systems<br/><i>'
                  || coalesce((SELECT r.stance FROM rul r WHERE r.dimension = 'boundary' AND r.value = b.boundary), '-') || '</i>"]', chr(10) ORDER BY b.pos) || chr(10)
    || '    classDef adopt fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827' || chr(10)
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' adopt' FROM rul WHERE dimension = 'boundary' AND stance = 'adopt') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' learn' FROM rul WHERE dimension = 'boundary' AND stance = 'learn') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' leave' FROM rul WHERE dimension = 'boundary' AND stance = 'leave') || chr(10), '')
    || '```' || chr(10) FROM bounds b

UNION ALL SELECT 200 + b.pos, '### 2.' || b.pos || ' ' || b.label || ' (' || count(t.id) || ')' || chr(10) || chr(10)
    || '*' || b.says || '.* ' || coalesce('**Ruled: ' || (SELECT r.stance || '.** ' || r.why FROM rul r WHERE r.dimension = 'boundary' AND r.value = b.boundary), '') || chr(10) || chr(10)
    || '| Name | What it isolates and relates | Where needs are declared | Swap | Cost | Where it broke | Stance |' || chr(10)
    || '|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN t.home IS NOT NULL THEN '[' || t.name || '](' || t.home || ')' ELSE t.name END
        || ' | ' || replace(t.types, '|', '/') || ' | ' || replace(coalesce(t.declares, ''), '|', '/')
        || ' | ' || coalesce((SELECT s.label FROM swaps s WHERE s.swap = t.swap), 'not known') || ' | ' || replace(coalesce(t.cost, 'not measured'), '|', '/')
        || ' | ' || replace(coalesce(t.broke, ''), '|', '/') || ' | **' || t.stance || '** ' || replace(coalesce(t.why, ''), '|', '/') || ' |', chr(10)
        ORDER BY t.name) || chr(10)
    FROM bounds b JOIN tools t ON t.boundary = b.boundary GROUP BY b.pos, b.label, b.says, b.boundary

-- 3: swap, as a grid
UNION ALL SELECT 300, '## 3. Can an input be swapped - and when?' || chr(10) || chr(10)
    || 'Rows: what isolates the program. Columns: when a dependency can be replaced by a mock, a pinned version or another provider. Each cell names the systems.' || chr(10) || chr(10)
    || '| | ' || (SELECT string_agg(s.label, ' | ' ORDER BY s.pos) FROM swaps s) || ' |' || chr(10)
    || '|---|' || (SELECT string_agg('---|', '' ORDER BY s.pos) FROM swaps s) || chr(10)
    || string_agg('| **' || b.label || '** | ' || (SELECT string_agg(coalesce((SELECT string_agg(t.name, ', ' ORDER BY t.name) FROM tools t WHERE t.boundary = b.boundary AND t.swap = s.swap), '-'), ' | ' ORDER BY s.pos) FROM swaps s) || ' |', chr(10) ORDER BY b.pos) || chr(10) || chr(10)
    || (SELECT string_agg('- **' || s.label || '** - ' || r.stance || ': ' || r.why, chr(10) ORDER BY s.pos) FROM swaps s JOIN rul r ON r.dimension = 'swap' AND r.value = s.swap) || chr(10) || chr(10)
    || 'Ask: `tad q candidates`, `tad q rulings --question every-program-an-actor-with-declared-inputs`' || chr(10)
    FROM bounds b

-- 4: the findings
UNION ALL SELECT 400, '## 4. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 400 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 5: the decision
UNION ALL SELECT 500, '## 5. The decision' || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || coalesce('*Not now.* ' || (SELECT says FROM pl WHERE aspect = 'not-now') || chr(10), '') FROM d

-- 6: next
UNION ALL SELECT 600, '## 6. Next, and what proves each done' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || replace(id, '-', '_') || '["' || replace(id, '-', ' ') || '"]', chr(10) ORDER BY pos) || chr(10)
    || coalesce((SELECT string_agg('    ' || replace(trim(b), '-', '_') || ' --> ' || replace(s.id, '-', '_'), chr(10) ORDER BY '    ' || replace(trim(b), '-', '_') || ' --> ' || replace(s.id, '-', '_'))
                 FROM steps s, unnest(string_split(s.blocked_by, ',')) AS u(b) WHERE s.blocked_by IS NOT NULL), '') || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | For | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || CASE WHEN title LIKE 'lab-tools%' THEN 'lab-tools' WHEN title LIKE 'argenv%' THEN 'argenv' WHEN title LIKE 'walleye%' THEN 'walleye lane' WHEN title LIKE 'tad-engine%' THEN 'tad-engine' ELSE '-' END
        || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test: [actor_view.rs](../../research/every-program-an-actor-with-declared-inputs/2026-12-07/actor_view.rs). Ask: `tad q next --about every-program-an-actor-with-declared-inputs`' || chr(10) FROM steps

-- 7: where it came from
UNION ALL SELECT 700, '## 7. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || t.text || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = (SELECT id FROM qid)
UNION ALL SELECT 701, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
