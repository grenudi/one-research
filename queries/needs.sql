-- What a script needs, as one document for any reader: the question in plain words, the answer, the whole field
-- of tools that let a script or program declare what it needs, by who makes the need true (a picture, then one
-- table per group with its ruling), our own cases, the shape decided, the decision with what was rejected, the
-- next steps with their proofs, and every source with the day it was read - each line made from the rows about
-- question a-script-that-declares-its-needs. One row per block, in order:
--   tad q needs --format json | jq -r '.[].md' > docs/composed/needs.md
WITH
qid AS (SELECT 'a-script-that-declares-its-needs' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
tools AS (SELECT * FROM candidates WHERE satisfied_by IS NOT NULL),
ways AS (SELECT * FROM (VALUES
        ('own-store', 1, 'Its own store', 'the tool installs from a store or collection of its own, beside the distro'),
        ('distro-manager', 2, 'Drives the distro''s manager', 'the tool calls apt, dnf or pacman, naming each package per distro'),
        ('distro-package', 3, 'Becomes a distro package', 'the declaration is built into a package; the distro satisfies its dependencies'),
        ('container-or-image', 4, 'A container or an image', 'the need is met inside a separate world, not on the machine itself'),
        ('checks-only', 5, 'Only checks', 'it says whether the need is met, and installs nothing'),
        ('reads-only', 6, 'Only reads', 'it reports what is: the read side of the join')) AS w(satisfied_by, pos, label, says)),
maturities AS (SELECT * FROM (VALUES ('production', 1), ('stable', 2), ('young', 3), ('experimental', 4), ('dormant', 5), ('historical', 6)) AS t(maturity, pos)),
rul AS (SELECT * FROM rulings WHERE question = (SELECT id FROM qid)),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM tools WHERE sources IS NOT NULL)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE about = (SELECT id FROM qid) AND status IN ('open', 'in-progress'))

SELECT 0 AS ord, '# What a script needs' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q needs`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM tools) || ' tools in ' || (SELECT count(DISTINCT satisfied_by) FROM tools)
    || ' groups, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names. It grew out of [a Lisp for one](lisp.md).*' || chr(10) AS md

-- 1: the ways, as a picture
UNION ALL SELECT 100, '## 1. Who makes a need true' || chr(10) || chr(10)
    || 'A script or a program says "I need command X, library Y, user Z, this service running". Something must make that true. The whole field falls into six groups by *who* does it - and that decides whether the machine ends up with one owner of each fact, or two.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    need(["a script or program:<br/>I need X"])' || chr(10)
    || string_agg('    need --> ' || replace(w.satisfied_by, '-', '_') || '["' || w.label || '<br/>' || (SELECT count(*) FROM tools t WHERE t.satisfied_by = w.satisfied_by) || ' tools<br/><i>'
                  || coalesce((SELECT r.stance FROM rul r WHERE r.dimension = 'satisfied_by' AND r.value = w.satisfied_by), '-') || '</i>"]', chr(10) ORDER BY w.pos) || chr(10)
    || '    own_store -. "a second owner of programs" .- distro[("the distro''s<br/>package database")]' || chr(10)
    || '    distro_manager --> distro' || chr(10) || '    distro_package --> distro' || chr(10) || '    checks_only -. asks .-> distro' || chr(10) || '    reads_only -. asks .-> distro' || chr(10)
    || '    classDef adopt fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827' || chr(10)
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' adopt' FROM rul WHERE dimension = 'satisfied_by' AND stance = 'adopt') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' learn' FROM rul WHERE dimension = 'satisfied_by' AND stance = 'learn') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' leave' FROM rul WHERE dimension = 'satisfied_by' AND stance = 'leave') || chr(10), '')
    || '```' || chr(10) || chr(10)
    || '*What to see: only the ways that end in the distro''s own database keep one owner of "is X installed". A store of its own makes a script feel at home - by making a second owner.*' || chr(10) FROM ways w

-- 2: one table per group, its ruling first
UNION ALL SELECT 200 + w.pos, '### ' || w.pos || '. ' || w.label || ' (' || count(t.id) || ')' || chr(10) || chr(10)
    || '*' || w.says || '.* ' || coalesce('**Ruled: ' || (SELECT r.stance || '.** ' || r.why FROM rul r WHERE r.dimension = 'satisfied_by' AND r.value = w.satisfied_by), '') || chr(10) || chr(10)
    || '| Tool | Written in | For | Maturity | Seen | What it declares, and where it breaks | Stance |' || chr(10)
    || '|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN t.home IS NOT NULL THEN '[' || t.name || '](' || t.home || ')' ELSE t.name END
        || ' | ' || replace(coalesce(t.runtime, ''), '|', '/') || ' | ' || coalesce(t.purpose, '') || ' | ' || coalesce(t.maturity, '')
        || ' | ' || replace(coalesce(t.activity, ''), '|', '/') || ' | ' || replace(t.types || coalesce('; used by ' || t.users, ''), '|', '/')
        || ' | ' || t.stance || CASE WHEN t.why NOT LIKE 'by its group%' THEN ' ★' ELSE '' END || ' |', chr(10)
        ORDER BY (SELECT m.pos FROM maturities m WHERE m.maturity = t.maturity) NULLS LAST, t.name) || chr(10) || chr(10)
    FROM ways w JOIN tools t ON t.satisfied_by = w.satisfied_by GROUP BY w.pos, w.label, w.says, w.satisfied_by
UNION ALL SELECT 299, '★ weighed one by one; the rest take their group''s ruling. Ask: `tad q candidates --family declared-needs`, `tad q rulings --question a-script-that-declares-its-needs`' || chr(10)

-- 3: the shape decided, as a picture
UNION ALL SELECT 300, '## 2. The shape: declared once, made true by each owner' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TD' || chr(10)
    || '    prog["a program of ours, in Rust<br/>argenv: what it is given<br/>+ what it needs: commands, libraries,<br/>users, files, services, setup steps"]' || chr(10)
    || '    prog -->|"needs become depends"| pkg["its distro package<br/>(the conveyor: PKGBUILD, apk)"]' || chr(10)
    || '    prog -->|"users, files, steps become drop-ins"| drop["sysusers.d, tmpfiles.d,<br/>units that ask before they act"]' || chr(10)
    || '    pkg --> pm[("pacman / apk:<br/>owner of what is installed")]' || chr(10)
    || '    drop --> sd[("systemd:<br/>owner of users, files, services")]' || chr(10)
    || '    check["PROGRAM needs --check:<br/>ask each owner, say what is unmet"] -. asks .-> pm' || chr(10)
    || '    check -. asks .-> sd' || chr(10) || '    prog --- check' || chr(10)
    || '    cargo["cargo"] -. "crates only, never the system" .- prog' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: no script and no new owner. The program says it once; each fact stays with the owner that already holds it.*' || chr(10)

-- 4: the findings
UNION ALL SELECT 400, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 400 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 5: the decision
UNION ALL SELECT 500, '## 4. The decision' || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || coalesce('*Still uncertain.* ' || (SELECT says FROM pl WHERE aspect = 'caution') || chr(10), '') FROM d

-- 6: next
UNION ALL SELECT 600, '## 5. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about a-script-that-declares-its-needs`' || chr(10) FROM steps

-- 7: where it came from
UNION ALL SELECT 700, '## 6. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || left(t.text, 700) || CASE WHEN length(t.text) > 700 THEN ' ...' ELSE '' END || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.id = '2026-12-07-044511' -- the turn that opened this question (recorded about the Lisp decision it deepened)
UNION ALL SELECT 701, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
