-- The lens into the lowering chain, as one document for any reader: the question in plain words, the answer, today's
-- seam (an editor and rust-analyzer as two programs, text over LSP) drawn beside the lens (one Rust program, one
-- shape), the findings with what was measured, the decisions with what was rejected, the next steps with their
-- proofs, the author's words and every source - each line made from the rows about question lens-into-lowering-chain.
-- One row per block:
--   tad q lens-into-lowering-chain --format json | jq -r '.[].md' > docs/composed/lens-into-lowering-chain.md
WITH
qid AS (SELECT 'lens-into-lowering-chain' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research
         WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
n AS (SELECT * FROM notions WHERE id = 'lens'),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# The lens into the lowering chain: one Rust program, one shape' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q lens-into-lowering-chain`) - '
    || (SELECT count(*) FROM res) || ' findings, ' || (SELECT count(*) FROM d) || ' decisions, ' || (SELECT count(*) FROM steps) || ' steps ahead, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names. '
    || 'It builds on [altering the lowering chain](altering-lowering-chain.md) (where a Rust program can enter the chain) and [a program''s composition](a-program-composition.md) (the lossless tree held, a skin measured).*' || chr(10) || chr(10)
    || '*The word.* **' || (SELECT name FROM n) || '** - ' || (SELECT what FROM n) || ' The concept on its own page: [concepts/lens.md](concepts/lens.md).' || chr(10) AS md

-- 1: today's seam beside the lens
UNION ALL SELECT 100, '## 1. Today''s seam, and the lens' || chr(10) || chr(10)
    || 'On the left, how an editor and rust-analyzer work today: two programs, text crossing between them. On the right, the lens as measured here: one Rust program whose document is the tree; text is drawn from it, and a file is written only for the compiler. The dotted arrow is the seam still left inside: rust-analyzer''s analysis links into the same program, but takes the whole text.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph today["Today: two programs, text between them"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        e1["editor<br/>a text buffer"] -- "text and text diffs, over LSP" --> r1["rust-analyzer, its own process<br/>text, then its own tree, then names and types"]' || chr(10)
    || '        r1 -- "answers as text and ranges" --> e1' || chr(10)
    || '    end' || chr(10)
    || '    subgraph lens["The lens: one Rust program, one shape"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        k["a keystroke or a typed edit"] --> t["the tree: ra_ap_syntax, lossless<br/>the editor''s document"]' || chr(10)
    || '        t -- "re-shapes only what was touched" --> t' || chr(10)
    || '        t -- "drawn when someone looks" --> p["text on screen, a projection"]' || chr(10)
    || '        t -. "today the whole text: the seam left" .-> a["analysis: ra_ap_ide, in-process<br/>names and types"]' || chr(10)
    || '        t -- "written only when the chain runs" --> f["a file, for rustc"]' || chr(10)
    || '    end' || chr(10)
    || '    today ~~~ lens' || chr(10)
    || '    classDef seam fill:#f6d0d0,stroke:#b71c1c,color:#000' || chr(10)
    || '    classDef shape fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    class e1,r1 seam' || chr(10)
    || '    class t shape' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: on the left the shape lives in one program and text crosses; on the right nothing crosses between an edit and the shape - the kernel counted no byte read or written while the tree was edited - and the one dotted arrow is what comes next.*' || chr(10)

-- 2: the findings
UNION ALL SELECT 200, '## 2. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 200 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 3: the decisions
UNION ALL SELECT 300 + row_number() OVER (ORDER BY d.date, CASE WHEN d.id LIKE '%joins%' THEN 0 ELSE 1 END, d.id),
    CASE WHEN d.id LIKE '%joins%' THEN '## 3. The decisions' || chr(10) || chr(10) ELSE '' END || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR)
    || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 4: next
UNION ALL SELECT 400, '## 4. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The tests are in [lens/tests](../../research/lens-into-lowering-chain/2026-12-08/lens/tests/). Ask: `tad q next --about lens-into-lowering-chain`' || chr(10) FROM steps

-- 5: where it came from
UNION ALL SELECT 500, '## 5. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(tu.text, chr(10), ' ') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*Between his turns the Top relayed the concept back in its own words; the last "yes" confirmed the relay and started this research.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 501, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
