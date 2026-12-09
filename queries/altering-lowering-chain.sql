-- Altering the lowering chain, as one document for any reader: the question in plain words, the answer, the chain
-- drawn with every hook a Rust program has into it (stable ones solid, nightly ones dashed), a table of the stages by
-- hook with what our own run counted, the Oxur round trip that came first, the findings, the decisions with what was
-- rejected, the next steps with their proofs, the author's words and every source - each line made from the rows
-- about question altering-lowering-chain (table stage_hooks) and backlog item oxur-weighed. One row per block:
--   tad q altering-lowering-chain --format json | jq -r '.[].md' > docs/composed/altering-lowering-chain.md
WITH
qid AS (SELECT 'altering-lowering-chain' AS id),
d AS (SELECT * FROM decisions WHERE (about = (SELECT id FROM qid) OR research = 'oxur-round-trip-counted')
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
names AS (SELECT * FROM (VALUES ('tokens', 'tokens'), ('lossless-tree', 'the lossless tree, beside rustc'), ('ast-expansion', 'AST and macro expansion'),
        ('hir', 'HIR'), ('thir', 'THIR'), ('mir', 'MIR'), ('codegen-backend', 'the codegen backend'), ('llvm-ir', 'LLVM IR and its passes'),
        ('machine-code', 'machine code'), ('linker', 'the linker'), ('binary', 'the binary')) AS t(stage, label)),
h AS (SELECT s.*, n.label FROM stage_hooks s JOIN names n USING (stage)),
st AS (SELECT stage, label, min(pos) AS pos,
              CASE WHEN bool_or(writes = 'yes' AND channel IN ('stable', 'crate')) THEN 'open'
                   WHEN bool_or(writes = 'chooses' AND channel IN ('stable', 'crate')) THEN 'chosen' ELSE 'closed' END AS state
         FROM h GROUP BY stage, label),
res AS (SELECT *, row_number() OVER (ORDER BY CASE about WHEN 'oxur-weighed' THEN 0 ELSE 1 END, date, id) AS pos FROM research
         WHERE (about = (SELECT id FROM qid) OR about = 'oxur-weighed') AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE (about = (SELECT id FROM qid) OR id IN ('oxur-weighed', 'oxur-gaps-told', 'skin-round-trip-measured'))),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM stage_hooks WHERE sources IS NOT NULL AND stage IS NOT NULL))

SELECT 0 AS ord, '# Altering the lowering chain with Rust itself' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q altering-lowering-chain`, '
    || (SELECT CAST(max(observed_on) AS VARCHAR) FROM stage_hooks WHERE stage IS NOT NULL) || ') - ' || (SELECT count(*) FROM stage_hooks WHERE stage IS NOT NULL) || ' hooks into '
    || (SELECT count(*) FROM st) || ' stages, ' || (SELECT count(*) FROM stage_hooks WHERE measured IS NOT NULL AND stage IS NOT NULL) || ' of them tried on the author''s desktop, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names. '
    || 'It builds on [a program''s composition](a-program-composition.md) (every layer printed for one function) and [hardware-aware Rust](hardware-aware-rust.md) (capabilities as needs, adapters chosen per machine); the rows are `tad q stage-hooks`.*' || chr(10) AS md

-- 1: the chain and where Rust enters
UNION ALL SELECT 100, '## 1. The chain, and where a Rust program enters' || chr(10) || chr(10)
    || 'Down the middle, the stages from text to the binary. Beside each, the hooks a Rust program has into it: a solid arrow is stable (or a crate on stable), a dashed one needs nightly. A green stage can be altered on stable, a yellow one only chosen among what is there, a red one is closed to a stable program.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || (SELECT string_agg('    s_' || replace(stage, '-', '_') || '["' || label || '"]', chr(10) ORDER BY pos) FROM st) || chr(10)
    || (SELECT '    ' || string_agg('s_' || replace(stage, '-', '_'), ' ==> ' ORDER BY pos) FROM st) || chr(10)
    || (SELECT string_agg('    h_' || replace(id, '-', '_') || '(["' || id || ' - ' || channel || ', ' || writes || '"]) '
            || CASE WHEN channel IN ('stable', 'crate') THEN '-->' ELSE '-.->' END || ' s_' || replace(stage, '-', '_'), chr(10) ORDER BY pos) FROM h) || chr(10)
    || '    classDef open fill:#cdeccd,stroke:#2e7d32' || chr(10) || '    classDef chosen fill:#fff1bf,stroke:#b58900' || chr(10)
    || '    classDef closed fill:#f6d0d0,stroke:#b71c1c' || chr(10)
    || (SELECT string_agg('    class s_' || replace(stage, '-', '_') || ' ' || state, chr(10) ORDER BY pos) FROM st) || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the green runs only at the two ends. From the expanded AST to the codegen backend every arrow is dashed: nightly, rustc_private, and on this machine not even linkable. Per-machine tuning enters at machine code, where a flag or a run-time check chooses the instructions.*' || chr(10)

-- 2: the stages by hook
UNION ALL SELECT 200, '## 2. The stages by hook' || chr(10) || chr(10)
    || 'Reads: yes (as data), text (printed only), no. Writes: yes, own-copy (the tool''s copy, not rustc''s), chooses (among what is there), suggests (text for a person), no. In rustc: whether the hook runs inside the compiler or around it. Counted: what our own small program did on the day named, or why it could not run.' || chr(10) || chr(10)
    || '| Stage | Hook | Channel | Reads | Writes | In rustc | Who uses it | Counted here |' || chr(10) || '|---|---|---|:-:|:-:|:-:|---|---|' || chr(10)
    || string_agg('| ' || label || ' | ' || replace(hook, '|', '/') || ' | ' || channel || ' | ' || reads || ' | ' || writes || ' | ' || CASE WHEN inside_rustc THEN 'yes' ELSE 'no' END || ' | '
        || replace(coalesce(users, '-'), '|', '/') || ' | ' || replace(coalesce(measured, 'not measured yet'), '|', '/') || coalesce(' (' || CAST(observed_on AS VARCHAR) || ')', '') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || '*Observed on:* ' || (SELECT string_agg(DISTINCT observed_from, '; ' ORDER BY observed_from) FROM h WHERE observed_from IS NOT NULL AND observed_from NOT LIKE '%;%') || '; the programs are in [stages/](../../research/altering-lowering-chain/2026-12-08/stages/).' || chr(10)
    FROM h

-- 3: the findings
UNION ALL SELECT 300, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 300 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 4: the decisions
UNION ALL SELECT 400 + row_number() OVER (ORDER BY CASE WHEN d.about = (SELECT id FROM qid) THEN 0 ELSE 1 END, d.date, d.id),
    CASE WHEN d.about = (SELECT id FROM qid) THEN '## 4. The decisions' || chr(10) || chr(10) ELSE '' END || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR)
    || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 5: next
UNION ALL SELECT 500, '## 5. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about altering-lowering-chain`' || chr(10) FROM steps

-- 6: where it came from
UNION ALL SELECT 600, '## 6. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(tu.text, chr(10), ' ') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*He named it the-lowering-chain altered; a purpose''s name is held to 24 characters, so it was handed on as altering-lowering-chain.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 601, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
