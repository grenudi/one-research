-- A kernel driver's names spelled out, as one experiment for any reader: the question in plain words, the answer,
-- what comes next; the findings with what was measured, the decisions with what was rejected, the steps ahead with
-- their proofs, what goes to another project's owner, the author's words and every source - each line made from the
-- rows about question kernel-names-spelled-out. The experiment's code is its own repository, named by its source row.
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

-- 1: the findings
UNION ALL SELECT 200, '## 1. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 200 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 2: the decisions
UNION ALL SELECT 300 + row_number() OVER (ORDER BY d.date, d.id),
    CASE WHEN row_number() OVER (ORDER BY d.date, d.id) = 1 THEN '## 2. The decisions' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(coalesce(d.rejected, 'not said'), chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 3: next
UNION ALL SELECT 400, '## 3. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' (`' || id || '`) | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about kernel-names-spelled-out`' || chr(10) FROM steps
UNION ALL SELECT 450, '**For other projects'' owners** (upstream items, carried by the Top):' || chr(10) || chr(10)
    || string_agg('- ' || u.title || ' (`' || u.id || '`, to ' || u.upstream || ', ' || u.form || ', ' || u.state || ')', chr(10) ORDER BY u.id) || chr(10) || chr(10)
    || 'Ask: `tad q upstream`' || chr(10) FROM ups u

-- 4: where it came from
UNION ALL SELECT 500, '## 4. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(replace(tu.text, chr(10), ' '), '<', '&lt;') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at", tu.id) || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 501, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
