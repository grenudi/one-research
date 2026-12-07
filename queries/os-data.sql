-- The OS described as data, as one document for any reader: the question in plain words, the answer, the stack as
-- a picture, the names the author asked for, the field of formats and engines by how Rust holds them (a picture,
-- then one table per group with its ruling), the findings, the decision with what was rejected, the next steps as
-- a picture and a table with their proofs, the author's words and every source - each line made from the rows
-- about question the-os-described-as-data. One row per block, in order:
--   tad q os-data --format json | jq -r '.[].md' > docs/composed/os-data.md
WITH
qid AS (SELECT 'the-os-described-as-data' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
-- the field of this question: the formats, the fact and graph engines, and the whole-OS models weighed for it
tools AS (SELECT * FROM candidates WHERE with_rust IS NOT NULL
           AND (family = 'fact-database'
                OR id IN ('edn', 'cue', 'nickel', 'dhall', 'pkl', 'kdl', 'jsonnet', 'nixos-modules', 'guix-system', 'mgmt'))),
holds AS (SELECT * FROM (VALUES
        ('inside', 1, 'Inside our Rust process', 'a Rust crate, or a text format read by one: its values are Rust values'),
        ('through-c', 2, 'Through C', 'a C or C++ library linked in, or an extension of DuckDB, which tad already runs'),
        ('beside', 3, 'Beside Rust', 'its own runtime or server - a JVM, Go, Guile, Nix, Postgres - reached over a boundary')) AS h(with_rust, pos, label, says)),
families AS (SELECT * FROM (VALUES ('other', 'format'), ('lisp', 'format'), ('fact-database', 'facts or graph'), ('system-model', 'whole-OS model'), ('declared-needs', 'whole-OS model')) AS f(family, label)),
rul AS (SELECT * FROM rulings WHERE question = (SELECT id FROM qid)),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM tools WHERE sources IS NOT NULL)),
-- the order the decision gives: tad-engine's edges first, then the first owner
ord_of AS (SELECT * FROM (VALUES (1, 'tad-joins-another-owners-answer'), (2, 'tad-reference-in-a-list'), (3, 'tad-pull-and-inbound'), (4, 'tad-declared-views'),
        (5, 'os-declared-rows-rendered-by-their-owner'), (6, 'systemd-answers-as-a-table'), (7, 'osquery-5-24-on-arch'), (8, 'os-drift-is-a-query')) AS o(n, item)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), coalesce((SELECT n FROM ord_of WHERE item = backlog.id), 99), opened, id) AS pos FROM backlog
           WHERE status IN ('open', 'in-progress')
             AND (about = (SELECT id FROM qid) OR id IN (SELECT tracked_by FROM d)))

SELECT 0 AS ord, '# The OS described as data' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q os-data`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM tools) || ' formats and engines in ' || (SELECT count(DISTINCT with_rust) FROM tools)
    || ' groups, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names. It builds on [a Lisp for one](lisp.md) and [what a script needs](needs.md).*' || chr(10) AS md

-- 1: the stack, as a picture
UNION ALL SELECT 100, '## 1. The stack' || chr(10) || chr(10)
    || 'What a person decides about a machine is written once, as rows. What the machine is doing stays with the program that owns it, and is read when asked. One Rust crate per owner does three things: it writes the owner''s files from the rows, reads the owner''s live state back as rows, and holds the owner''s checks.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph tad["tad: one graph of typed rows, references by id"]' || chr(10)
    || '        decl[("declared rows<br/>units, users, folders,<br/>packages, kernel fragment")]' || chr(10)
    || '        ikb[("ikb bases<br/>decisions, research, backlog")]' || chr(10)
    || '        live[["tables answered by their owner<br/>read when asked, never stored"]]' || chr(10)
    || '        decl -- "reference into another base" --> ikb' || chr(10)
    || '        drift{{"drift: a named query<br/>declared vs observed"}}' || chr(10)
    || '        decl --> drift' || chr(10) || '        live --> drift' || chr(10)
    || '    end' || chr(10)
    || '    subgraph crate["one Rust crate per owner"]' || chr(10)
    || '        render["render"]' || chr(10) || '        read["read (adapter)"]' || chr(10) || '        check["fixed checks<br/>(ascent where a fixpoint is needed)"]' || chr(10)
    || '    end' || chr(10)
    || '    decl --> render' || chr(10)
    || '    render --> files["native files<br/>units, drop-ins, sysusers.d,<br/>tmpfiles.d, PKGBUILD, .config"]' || chr(10)
    || '    files --> owners[("the owners<br/>systemd, pacman, the kernel")]' || chr(10)
    || '    owners -- "osquery tables first:<br/>systemd_units, users, kernel, mounts" --> osq[["osqueryi --json<br/>(installed, enrolled via osctrl)"]]' || chr(10)
    || '    osq --> live' || chr(10)
    || '    owners -- "where osquery lacks: libalpm,<br/>argenv, kernel .config" --> read' || chr(10)
    || '    read --> live' || chr(10) || '    check -.-> drift' || chr(10)
    || '    classDef edge fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    class live edge' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: one store for what is decided, none for what is observed. The amber box and the reference into another base are what tad does not do yet - the first two steps.*' || chr(10)

-- 2: the names
UNION ALL SELECT 200, '## 2. The names for the "graph, EDN, Lisp" world' || chr(10) || chr(10)
    || (SELECT says FROM pl WHERE aspect = 'plainly') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    row["a tad row<br/>{id: sshd, host: walleye,<br/>wants: [network-online]}"]' || chr(10)
    || '    row -- "unfolded" --> f1["sshd · host · walleye"]' || chr(10)
    || '    row -- "unfolded" --> f2["sshd · wants · network-online"]' || chr(10)
    || '    f1 -- "reference: an id" --> n["walleye<br/>{arch: arm64}"]' || chr(10)
    || '    p["pull: sshd read with<br/>walleye nested inside"] -.-> row' || chr(10)
    || '    i["inbound: what points at walleye?<br/>sshd, network-online"] -.-> n' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the EDN map the author was shown and a tad row are the same thing - an id, attributes, and ids of other things. The facts (datoms) are the row unfolded; pull and inbound are two ways of reading it.*' || chr(10)

-- 3: the field, by how Rust holds it
UNION ALL SELECT 300, '## 3. The field, by how a Rust program would hold it' || chr(10) || chr(10)
    || 'The same ruling as for a Lisp: what lives beside Rust owns our values in a second runtime, so every fact crosses a boundary and gets a second shape - the translator the author wants gone.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || replace(h.with_rust, '-', '_') || '["' || h.label || '<br/>' || (SELECT count(*) FROM tools t WHERE t.with_rust = h.with_rust) || ' formats and engines<br/><i>'
                  || coalesce((SELECT r.stance FROM rul r WHERE r.dimension = 'with_rust' AND r.value = h.with_rust), '-') || '</i>"]', chr(10) ORDER BY h.pos) || chr(10)
    || '    classDef adopt fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827' || chr(10)
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' adopt' FROM rul WHERE dimension = 'with_rust' AND stance = 'adopt') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' learn' FROM rul WHERE dimension = 'with_rust' AND stance = 'learn') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(value, '-', '_'), ',' ORDER BY replace(value, '-', '_')) || ' leave' FROM rul WHERE dimension = 'with_rust' AND stance = 'leave') || chr(10), '')
    || '```' || chr(10) FROM holds h

UNION ALL SELECT 300 + h.pos, '### ' || h.pos || '. ' || h.label || ' (' || count(t.id) || ')' || chr(10) || chr(10)
    || '*' || h.says || '.* ' || coalesce('**Ruled: ' || (SELECT r.stance || '.** ' || r.why FROM rul r WHERE r.dimension = 'with_rust' AND r.value = h.with_rust), '') || chr(10) || chr(10)
    || '| Name | Kind | Maturity | Seen | What it holds | Stance, and why |' || chr(10)
    || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN t.home IS NOT NULL THEN '[' || t.name || '](' || t.home || ')' ELSE t.name END
        || ' | ' || coalesce((SELECT f.label FROM families f WHERE f.family = t.family), t.family) || ' | ' || coalesce(t.maturity, '')
        || ' | ' || replace(coalesce(t.activity, ''), '|', '/') || ' | ' || replace(t.types, '|', '/')
        || ' | **' || t.stance || '**: ' || replace(coalesce(t.why, ''), '|', '/') || ' |', chr(10)
        ORDER BY t.family, t.name) || chr(10)
    FROM holds h JOIN tools t ON t.with_rust = h.with_rust GROUP BY h.pos, h.label, h.says, h.with_rust
UNION ALL SELECT 399, 'Ask: `tad q candidates --family fact-database`, `tad q candidates --family other`, `tad q rulings --question the-os-described-as-data`' || chr(10)

-- 4: the findings
UNION ALL SELECT 400, '## 4. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 400 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 5: the decision
UNION ALL SELECT 500 + CASE WHEN d.amends IS NULL THEN 0 ELSE 1 + (SELECT count(*) FROM d d2 WHERE d2.amends IS NOT NULL AND d2.id < d.id) END, CASE WHEN d.amends IS NULL THEN '## 5. The decision' ELSE '### Amended: ' || d.amends END || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || coalesce('*Not now.* ' || (SELECT says FROM pl WHERE aspect = 'not-now') || chr(10), '') FROM d

-- 6: next, as a picture of what waits on what, then the table with proofs
UNION ALL SELECT 600, '## 6. Next, and what proves each done' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || replace(id, '-', '_') || '["' || replace(id, '-', ' ') || '"]', chr(10) ORDER BY pos) || chr(10)
    || coalesce((SELECT string_agg('    ' || replace(trim(b), '-', '_') || ' --> ' || replace(s.id, '-', '_'), chr(10) ORDER BY '    ' || replace(trim(b), '-', '_') || ' --> ' || replace(s.id, '-', '_'))
                 FROM steps s, unnest(string_split(s.blocked_by, ',')) AS u(b) WHERE s.blocked_by IS NOT NULL), '') || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | For | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || CASE WHEN title LIKE 'tad-engine%' THEN 'tad-engine' WHEN title LIKE 'lab-tools%' THEN 'lab-tools' WHEN title LIKE 'osctrl-arch%' THEN 'osctrl-arch' ELSE '-' END
        || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about the-os-described-as-data`' || chr(10) FROM steps

-- 7: where it came from
UNION ALL SELECT 700, '## 7. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || left(t.text, 1200) || CASE WHEN length(t.text) > 1200 THEN ' ...' ELSE '' END || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at", t.id DESC) || chr(10)
    FROM turns t WHERE t.about = (SELECT id FROM qid)
UNION ALL SELECT 701, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
