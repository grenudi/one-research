-- A kernel driver's names spelled out, as one experiment for any reader: the question in plain words, the answer,
-- what comes next; the naming frame drawn as the questions its parts answer, the driver's own names by nature; the
-- boundary drawn - which names other code depends on and were kept; the code before and after, side by side; the
-- measures as bars; the findings with what was measured, the decisions with what was rejected, the steps ahead with
-- their proofs, what goes to another project's owner, the author's words and every source - each line made from the
-- rows about question kernel-names-spelled-out (frame_parts, name_renames, name_groups, code_excerpts, twin_measures
-- and the standing records). The experiment's code is its own repository, named by its source row.
-- One row per block:
--   tad q kernel-names-spelled-out --format json | jq -r '.[].md' > docs/composed/kernel-names-spelled-out.md
WITH
qid AS (SELECT 'kernel-names-spelled-out' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p WHERE p.about = '2026-12-10-spelled-out-names-wait-for-a-gain'),
q AS (SELECT * FROM questions WHERE id = (SELECT id FROM qid)),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research
         WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
ups AS (SELECT * FROM upstream_items WHERE about = (SELECT id FROM qid)),
fp AS (SELECT f.*, t.ask, t.seq FROM frame_parts f JOIN thing_questions t ON t.id = f.answers WHERE f.about = (SELECT id FROM qid)),
-- each own name once, with the nature's name
nm AS (SELECT r.abbreviated, r.spelled_out, r.kind, r.nature, n.name AS nature_name,
              string_agg(DISTINCT r.scope, ', ' ORDER BY r.scope) AS scopes, min(r.declared_at) AS first_line, count(*) AS declarations
         FROM name_renames r JOIN notions n ON n.id = r.nature WHERE r.about = (SELECT id FROM qid)
        GROUP BY r.abbreviated, r.spelled_out, r.kind, r.nature, n.name),
ng AS (SELECT *, replace(group_name, '"', '''') AS lab, replace(depended_on_by, '"', '''') AS dep FROM name_groups WHERE about = (SELECT id FROM qid)),
ex AS (SELECT * FROM code_excerpts WHERE about = (SELECT id FROM qid)),
tm AS (SELECT *, CASE WHEN chart = 'bars' THEN greatest(CAST(abbreviated AS DOUBLE), CAST(spelled_out AS DOUBLE)) END AS top
         FROM twin_measures WHERE about = (SELECT id FROM qid)),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# A kernel driver''s names spelled out' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing on the page is written by hand - it is composed from the research database (`tad q kernel-names-spelled-out`): '
    || (SELECT count(*) FROM res) || ' findings, ' || (SELECT count(*) FROM d) || ' decisions, ' || (SELECT count(*) FROM steps) || ' steps ahead, '
    || (SELECT count(*) FROM ups) || ' finding for another project''s owner, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names.*' || chr(10) || chr(10)
    || '*The question as asked:* ' || (SELECT question FROM q) || chr(10) AS md

-- 1: the frame - its parts as the questions they answer, drawn on one name; the own names by nature
UNION ALL SELECT 100, '## 1. The frame: a name as short answers' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    name["' || string_agg(example, '__' ORDER BY pos) || '"]' || chr(10)
    || string_agg('    p' || pos || '["' || part || '<br/>' || example || '"]' || chr(10)
               || '    q' || pos || '(["' || ask || '"])' || chr(10)
               || '    name --> p' || pos || chr(10)
               || '    p' || pos || ' -- "' || replace(written, '"', '''') || '" --> q' || pos || chr(10), '' ORDER BY pos)
    || '```' || chr(10) || chr(10)
    || '| Part | Answers | Written | In the example | What it holds |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || part || ' | ' || ask || ' (`' || answers || '`) | ' || written || ' | `' || example || '` | ' || replace(says, '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || (SELECT says FROM pl WHERE aspect = 'map') || ' (`' || string_agg(DISTINCT decided_by, '`, `' ORDER BY decided_by) || '`)' || chr(10)
    FROM fp
UNION ALL SELECT 110, '```mermaid' || chr(10) || 'pie showdata title The driver''s ' || sum(c) || ' own names, by nature' || chr(10)
    || string_agg('    "' || nature_name || '" : ' || c, chr(10) ORDER BY c DESC, nature_name) || chr(10) || '```' || chr(10)
    FROM (SELECT nature_name, count(*) AS c FROM nm GROUP BY nature_name)
UNION ALL SELECT 120, '<details><summary>All ' || count(*) || ' own names, before and after, by nature</summary>' || chr(10) || chr(10)
    || '| Nature | Kind | Before | After | Where declared |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || nature_name || ' | ' || kind || ' | `' || abbreviated || '` | `' || spelled_out || '` | ' || scopes || ', line ' || first_line
               || CASE WHEN declarations > 1 THEN ' (' || declarations || ' declarations)' ELSE '' END || ' |', chr(10) ORDER BY nature, kind, first_line) || chr(10) || chr(10)
    || 'Ask: `tad sql "SELECT * FROM name_renames"`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM nm

-- 2: the boundary - who depends on which names, drawn
UNION ALL SELECT 130, '## 2. The boundary: what was renamed and what was kept' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph drv["' || (SELECT title FROM sources WHERE id = (SELECT min(source) FROM ex)) || '"]' || chr(10) || '        direction TB' || chr(10)
    || string_agg('        g' || pos || '["' || lab || '<br/>' || count || CASE WHEN renamed THEN ' - renamed' ELSE ' - kept' END || '"]', chr(10) ORDER BY pos) || chr(10)
    || '    end' || chr(10)
    || string_agg(CASE WHEN renamed THEN '' ELSE '    d' || pos || '(["' || dep || '"])' || chr(10) || '    g' || pos || ' --> d' || pos || chr(10) END, '' ORDER BY pos)
    || '    classDef own fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    classDef kept fill:#d7e6f7,stroke:#1f4e79,color:#000' || chr(10)
    || '    class ' || string_agg(CASE WHEN renamed THEN 'g' || pos END, ',' ORDER BY pos) || ' own' || chr(10)
    || '    class ' || string_agg(CASE WHEN NOT renamed THEN 'g' || pos END, ',' ORDER BY pos) || ' kept' || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Names | Count | Renamed | Who depends on them | How counted |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || group_name || ' | ' || count || ' | ' || CASE WHEN renamed THEN 'yes' ELSE 'no' END || ' | ' || replace(depended_on_by, '|', '/') || ' | ' || replace(how_counted, '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10)
    FROM ng
UNION ALL SELECT 130 + pos, '<details><summary>' || group_name || ': the ' || count || '</summary>' || chr(10) || chr(10)
    || replace(names, '|', '/') || chr(10) || chr(10) || '</details>' || chr(10) FROM ng

-- 3: the code, before and after, side by side
UNION ALL SELECT 150, '## 3. The code, before and after' || chr(10) || chr(10)
    || (SELECT says FROM pl WHERE aspect = 'story') || ' [' || (SELECT title FROM sources WHERE id = (SELECT min(source) FROM ex)) || '](' || (SELECT url FROM sources WHERE id = (SELECT min(source) FROM ex))
    || ')' || chr(10) FROM (SELECT 1)
UNION ALL SELECT 150 + e.pos, '### ' || e.place || ' (lines ' || e.lines || ')' || chr(10) || chr(10) || e.shows || chr(10) || chr(10)
    || '<table><tr><th>Abbreviated</th><th>Spelled out</th></tr><tr><td><pre lang="c">'
    || replace(replace(replace(replace(e.before, '&', '&amp;'), '<', '&lt;'), '>', '&gt;'), chr(10), '&#10;')
    || '</pre></td><td><pre lang="c">'
    || replace(replace(replace(replace(e.after, '&', '&amp;'), '<', '&lt;'), '>', '&gt;'), chr(10), '&#10;')
    || '</pre></td></tr></table>' || chr(10) || chr(10)
    || '<sub>' || regexp_replace(replace(replace(e.attribution, '<', '&lt;'), '>', '&gt;'), '(https://[^ ,)]+)', '<a href="\1">\1</a>') || '</sub>' || chr(10) FROM ex e

-- 4: the measures, as bars
UNION ALL SELECT 180, '## 4. The measures, fixed before the rename' || chr(10) || chr(10)
    || '| Measure | Abbreviated | Spelled out | Side by side | How |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || measure || ' | ' || abbreviated || ' | ' || spelled_out || ' | '
               || CASE WHEN chart = 'bars' AND top > 0 THEN
                    '`' || rpad(repeat('█', CAST(round(20 * CAST(abbreviated AS DOUBLE) / top) AS INTEGER)), 20, '·') || '`<br/>`'
                        || rpad(repeat('█', CAST(round(20 * CAST(spelled_out AS DOUBLE) / top) AS INTEGER)), 20, '·') || '`'
                  ELSE '' END
               || ' | ' || CASE WHEN how LIKE 'not a command:%' THEN replace(replace(replace(how, '|', '\|'), '<', '&lt;'), '>', '&gt;')
                                ELSE '`' || replace(how, '|', '\|') || '`' END || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || '*' || (SELECT says FROM pl WHERE aspect = 'grid') || ' Counted ' || CAST(max(counted_on) AS VARCHAR) || '.*' || chr(10)
    FROM tm

-- 5: the findings
UNION ALL SELECT 200, '## 5. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 200 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 6: the decisions
UNION ALL SELECT 300 + row_number() OVER (ORDER BY d.date, d.id),
    CASE WHEN row_number() OVER (ORDER BY d.date, d.id) = 1 THEN '## 6. The decisions' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(coalesce(d.rejected, 'not said'), chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 7: next
UNION ALL SELECT 400, '## 7. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' (`' || id || '`) | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about kernel-names-spelled-out`' || chr(10) FROM steps
UNION ALL SELECT 450, '**For other projects'' owners** (upstream items, carried by the Top):' || chr(10) || chr(10)
    || string_agg('- ' || u.title || ' (`' || u.id || '`, to ' || u.upstream || ', ' || u.form || ', ' || u.state || ')', chr(10) ORDER BY u.id) || chr(10) || chr(10)
    || 'Ask: `tad q upstream`' || chr(10) FROM ups u

-- 8: where it came from
UNION ALL SELECT 500, '## 8. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(replace(tu.text, chr(10), ' '), '<', '&lt;') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at", tu.id) || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid) OR tu.about IN (SELECT id FROM backlog WHERE about = (SELECT id FROM qid))
UNION ALL SELECT 501, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
