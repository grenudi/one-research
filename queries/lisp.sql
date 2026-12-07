-- A Lisp for one, as one document for any reader: the question in plain words, the answer, how each Lisp would
-- sit beside Rust (a diagram), our stance on each, the six themes, the claims checked, the decision with what
-- was rejected, the next steps with their proofs, and every source with the day it was read - each line made
-- from the rows about question a-lisp-for-one. One row per block, in order; the document is the md column:
--   tad q lisp --format json | jq -r '.[].md' > docs/lisp.md
WITH
q AS (SELECT * FROM questions WHERE id = 'a-lisp-for-one'),
d AS (SELECT * FROM decisions WHERE about = 'a-lisp-for-one' AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
lisps AS (SELECT *, row_number() OVER (ORDER BY id) AS pos FROM candidates WHERE family = 'lisp'),
neighbours AS (SELECT * FROM candidates WHERE id IN ('rust-datalog', 'datomic-family', 'xtdb', 'cozo', 'unison', 'guix-system', 'nushell')),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = 'a-lisp-for-one' AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = 'a-lisp-for-one' AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM candidates WHERE family = 'lisp' AND sources IS NOT NULL)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE about IN ('a-lisp-for-one', 'crius') AND status IN ('open', 'in-progress')),
holds AS (SELECT * FROM (VALUES ('inside', 1, 'Inside the Rust program: its values are Rust values, one runtime'),
                                ('through-c', 2, 'Through C: compiled to C or a C library, values rebuilt at the boundary'),
                                ('beside', 3, 'Beside it: a runtime of its own, reached over a process boundary'),
                                ('none', 4, 'No practical way')) AS h(with_rust, pos, says))

SELECT 0 AS ord, '# A Lisp for one' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q lisp`, '
    || CAST(current_date AS VARCHAR) || ') - ' || (SELECT count(*) FROM lisps) || ' Lisps and ' || (SELECT count(*) FROM neighbours)
    || ' neighbours weighed, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names. The evidence is folded under lines you can open.*' || chr(10) AS md

-- 1: the fit to Rust, as a picture
UNION ALL SELECT 100, '## 1. How each Lisp would sit beside Rust' || chr(10) || chr(10)
    || 'Our programs are Rust. A Lisp can live *inside* a Rust program, sharing its values; it can be compiled to C and linked in, so every value crossing over is copied and rebuilt; or it can run *beside* it as a runtime of its own. crius - typed data passed live between running programs - exists to remove that copy, so where a Lisp lives matters more than which Lisp it is.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    rust(["a Rust program of ours<br/>(crius'' shell, a tool)"])' || chr(10)
    || (SELECT string_agg('    subgraph ' || replace(h.with_rust, '-', '_') || '["' || h.says || '"]' || chr(10)
            || (SELECT string_agg('        ' || replace(l.id, '-', '_') || '["' || l.name || '<br/><i>' || l.stance || '</i>"]', chr(10) ORDER BY l.id) FROM lisps l WHERE l.with_rust = h.with_rust)
            || chr(10) || '    end' || chr(10)
            || '    rust ' || CASE h.with_rust WHEN 'inside' THEN '=== ' WHEN 'through-c' THEN '-. C ABI, values rebuilt .- ' ELSE '-. a process boundary .- ' END || replace(h.with_rust, '-', '_'), chr(10) ORDER BY h.pos)
        FROM holds h WHERE EXISTS (SELECT 1 FROM lisps l WHERE l.with_rust = h.with_rust)) || chr(10)
    || '    classDef learn fill:#dbeafe,stroke:#1d4ed8' || chr(10) || '    classDef leave fill:#f3f4f6,stroke:#6b7280' || chr(10) || '    classDef unknown fill:#fef9c3,stroke:#a16207' || chr(10)
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',') || ' learn' FROM lisps WHERE stance = 'learn') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',') || ' leave' FROM lisps WHERE stance = 'leave') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',') || ' unknown' FROM lisps WHERE stance = 'unknown') || chr(10), '')
    || '```' || chr(10) || chr(10)
    || '*What to see: only ' || (SELECT string_agg(name, ' and ') FROM lisps WHERE with_rust = 'inside' AND stance <> 'leave')
    || ' lives inside a Rust program and is alive; Carp, the Lisp nearest to Rust''s ideas, is reached only through C.*' || chr(10)

-- 2: our stance, as a chart and a table
UNION ALL SELECT 200, '## 2. Each Lisp, as read' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'pie showData title Our stance on ' || sum(n) || ' Lisps' || chr(10)
    || string_agg('    "' || stance || '" : ' || n, chr(10) ORDER BY stance) || chr(10) || '```' || chr(10) || chr(10)
    || '*learn: take its ideas; leave: not for us; unknown: not read far enough. None is adopted.*' || chr(10)
    FROM (SELECT stance, count(*) AS n FROM lisps GROUP BY stance)
UNION ALL SELECT 201, '| Lisp | How it runs | Beside Rust | Alive (as seen) | Stance | Why |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(coalesce(runtime, ''), '|', '/') || ' | ' || coalesce(with_rust, '') || ' | ' || replace(coalesce(activity, 'not read'), '|', '/')
                  || ' | ' || stance || ' | ' || replace(coalesce(why, ''), '|', '/') || ' |', chr(10) ORDER BY CASE stance WHEN 'adopt' THEN 1 WHEN 'learn' THEN 2 WHEN 'unknown' THEN 3 ELSE 4 END, id) || chr(10) || chr(10)
    || 'Ask: `tad q candidates --family lisp`' || chr(10) FROM lisps
UNION ALL SELECT 202, '<details><summary>The neighbours that answer the same wishes without a Lisp</summary>' || chr(10) || chr(10)
    || '| System | What it holds | Stance | Why |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(types, '|', '/') || ' | ' || stance || ' | ' || replace(coalesce(why, ''), '|', '/') || ' |', chr(10) ORDER BY family, id) || chr(10) || chr(10)
    || '</details>' || chr(10) FROM neighbours

-- 3: the findings, each in a line, its whole folded
UNION ALL SELECT 300, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 300 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 4: the decision, with what was rejected
UNION ALL SELECT 400, '## 4. The decision' || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || coalesce('*Still uncertain.* ' || (SELECT says FROM pl WHERE aspect = 'caution') || chr(10), '') FROM d

-- 5: what comes next, each with the proof that closes it
UNION ALL SELECT 500, '## 5. Next, and what proves each done' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TD' || chr(10) || '    dec(["decision: not yet"])' || chr(10)
    || string_agg('    dec --> s' || pos || '["' || replace(replace(left(title, 90) || CASE WHEN length(title) > 90 THEN '...' ELSE '' END, '"', ''''), chr(10), ' ') || '"]'
                  || coalesce(chr(10) || '    s' || pos || ' -.- w' || pos || '(["waits: ' || replace(left(waits, 60), '"', '''') || CASE WHEN length(waits) > 60 THEN '...' ELSE '' END || '"])', ''), chr(10) ORDER BY pos) || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'No test is written yet: the measure needs crius'' first shell, which does not exist; its test is the first step''s proof. Ask: `tad q next --about a-lisp-for-one`' || chr(10) FROM steps

-- 6: the author's words, and the sources
UNION ALL SELECT 600, '## 6. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || left(text, 520) || CASE WHEN length(text) > 520 THEN ' ...' ELSE '' END || '" (`tad q row --id ' || id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = 'a-lisp-for-one'
UNION ALL SELECT 601, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
