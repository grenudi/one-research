-- Racket, DrRacket and Scribble seen from where one-research stands, as one document for any reader: the question in
-- plain words, the answer, Rust's chain beside Racket's and Chez Scheme's coloured by how a program of each reaches its
-- layers, a table of those layers, Racket among the other Lisps and languages, why it is slow (timings and causes),
-- DrRacket's features with their screenshots, Scribble beside tad and ikb, the findings, the decision with what was
-- rejected, the next steps with their proof, the author's words and every source - each line made from the rows about
-- question racket-and-drracket (tables layers and layer_reach, toolchains racket and chez-scheme; lisp_stacks;
-- languages; timings; slowness_causes; ide_features; nature_comparisons). One row per block:
--   tad q racket-and-drracket --format json | jq -r '.[].md' > docs/composed/racket-and-drracket.md
WITH
qid AS (SELECT 'racket-and-drracket' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
l AS (SELECT l.*, r.how, r.tools, r.stable, r.users, replace(l.id, '-', '_') AS nid,
             CASE r.stable WHEN 'stable' THEN 'open' WHEN 'crate' THEN 'open' WHEN 'unstable-api' THEN 'peek' WHEN 'nightly' THEN 'nightly' ELSE 'closed' END AS state
        FROM layers l LEFT JOIN layer_reach r ON r.layer = l.id),
ours AS (SELECT * FROM l WHERE toolchain IN ('racket', 'chez-scheme')),
rust AS (SELECT * FROM l WHERE toolchain = 'rustc-llvm'),
jvm AS (SELECT * FROM l WHERE toolchain IN ('clojure', 'hotspot')),
-- the order a reader meets the findings in: the chain, what a program reaches, the runtime, the slowness, the IDE's
-- features, Scribble, what carries over
ord AS (SELECT * FROM (VALUES ('racket-chain-printed', 1), ('racket-layers-from-inside', 2), ('racket-runtime-beside', 3),
        ('racket-slowness-measured', 4), ('drracket-features-shown', 5), ('scribble-beside-tad', 6), ('racket-and-the-one', 7)) AS t(id, n)),
res AS (SELECT r.*, row_number() OVER (ORDER BY coalesce(o.n, 99), r.date, r.id) AS pos FROM research r LEFT JOIN ord o USING (id)
         WHERE r.about = (SELECT id FROM qid) AND r.id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
tm AS (SELECT * FROM timings WHERE about = (SELECT id FROM qid)),
sc AS (SELECT * FROM slowness_causes WHERE about = (SELECT id FROM qid)),
fe AS (SELECT * FROM ide_features WHERE about = (SELECT id FROM qid)),
nc AS (SELECT * FROM nature_comparisons WHERE about = (SELECT id FROM qid)),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM ours WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(l2.sources, ',')) FROM layer_reach l2 JOIN ours o ON o.id = l2.layer WHERE l2.sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM sc WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM nc WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM languages WHERE id = 'racket-cs' AND sources IS NOT NULL))

SELECT 0 AS ord, '# Racket, DrRacket and Scribble, seen from where we stand' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q racket-and-drracket`, '
    || (SELECT CAST(max(checked_on) AS VARCHAR) FROM ours) || ') - ' || (SELECT count(*) FROM ours WHERE toolchain = 'racket') || ' layers of Racket''s and '
    || (SELECT count(*) FROM ours WHERE toolchain = 'chez-scheme') || ' of Chez Scheme''s, printed for one function on the author''s desktop; '
    || (SELECT count(*) FROM tm) || ' timings; ' || (SELECT count(*) FROM fe) || ' features of DrRacket, ' || (SELECT count(*) FROM fe WHERE shown = 'shot') || ' of them shot; '
    || (SELECT count(*) FROM nc) || ' aspects of Scribble beside tad; ' || (SELECT count(*) FROM res) || ' findings; ' || (SELECT count(*) FROM cited) || ' sources, each read on the day it names. '
    || 'It builds on [how Rust compiles](how-is/compilation-lowering-pipeline.md), [Clojure and the JVM](clojure-lowering-chain.md) (the JVM open at bytecode, closed at its JIT), '
    || '[altering the lowering chain](altering-lowering-chain.md) (Rust open at its ends), [the lens](concepts/lens.md) (join where a shape is made), '
    || '[a program''s composition](a-program-composition.md) (a dialect is a notation over one meaning), [event Lisps](event-lisps-and-layers.md) and [a Lisp for one](lisp.md) (not yet). '
    || 'Everything was run on Racket 9.3 [cs] as Arch packages it, with nothing installed; the material - printouts, scripts, screenshots - is in [research/racket-and-drracket/2026-12-20](../../research/racket-and-drracket/2026-12-20/).*' || chr(10) AS md

-- 1: the chains side by side
UNION ALL SELECT 100, '## 1. Three chains, and where a program enters its own' || chr(10) || chr(10)
    || 'Left, Rust''s chain as rustc and LLVM have it; middle, Racket''s own layers handing over to Chez Scheme''s at the schemified lambda; right, Clojure''s and the JVM''s, from [the Clojure page](clojure-lowering-chain.md). Each layer is coloured by how a program of that chain reaches it from inside: green on stable, yellow only watched (an undocumented debug variable, an internal class), orange on nightly, red not at all.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    subgraph R["Rust: rustc and LLVM"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY pos) FROM rust) || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY pos) FROM rust) || chr(10) || '    end' || chr(10)
    || '    subgraph K["Racket 9.3 CS"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY pos) FROM ours WHERE toolchain = 'racket') || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY pos) FROM ours WHERE toolchain = 'racket') || chr(10) || '    end' || chr(10)
    || '    subgraph C["Chez Scheme 10.5, inside Racket"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY pos) FROM ours WHERE toolchain = 'chez-scheme') || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY pos) FROM ours WHERE toolchain = 'chez-scheme') || chr(10) || '    end' || chr(10)
    || '    subgraph J["Clojure on the JVM"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY toolchain, pos) FROM jvm) || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY CASE toolchain WHEN 'clojure' THEN 0 ELSE 1 END, pos) FROM jvm) || chr(10) || '    end' || chr(10)
    || '    rkt_schemified ==> chez_cp0' || chr(10)
    || '    langs(["Typed Racket, Scribble, Rhombus, the teaching languages: each a #lang"]) ==> rkt_read_syntax' || chr(10)
    || '    classDef open fill:#cdeccd,stroke:#2e7d32' || chr(10) || '    classDef peek fill:#fff1bf,stroke:#b58900' || chr(10)
    || '    classDef nightly fill:#ffd8b0,stroke:#e65100' || chr(10) || '    classDef closed fill:#f6d0d0,stroke:#b71c1c' || chr(10)
    || (SELECT string_agg('    class ' || nid || ' ' || state, chr(10) ORDER BY toolchain, pos) FROM l WHERE toolchain IN ('rustc-llvm', 'racket', 'chez-scheme', 'clojure', 'hotspot')) || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: Racket is open from the top all the way through its expansion - the reader, the macros, the fully expanded program with every binding - and again at the linklet, which a program may write by hand; below that it is yellow, watched by debug variables but changed by nothing. Rust keeps the same middle (expansion, name resolution) inside rustc, behind nightly; the JVM is closed at the top of its own chain and open at bytecode. Racket''s many languages all enter at the same green box: the reader.*' || chr(10)

-- 2: the layers
UNION ALL SELECT 200, '## 2. Racket''s layers and Chez Scheme''s, one function through them' || chr(10) || chr(10)
    || 'The function: `#lang racket/base (provide add) (define (add a b) (+ a b))`, printed at each layer into [layers/](../../research/racket-and-drracket/2026-12-20/layers/) by the `PLT_LINKLET_SHOW` variables of `racket/src/cs/README.txt`, `raco expand` and the scripts beside the printouts. Paths are in [racket/racket at v9.3](https://github.com/racket/racket/tree/v9.3/racket/src). Back: whether the layer above can be had back from it. Reached: how a Racket program reaches the layer from inside, and with what.' || chr(10) || chr(10)
    || '| Layer | What it is | Seen as | Defined in | Back | Reached from inside | With | Who does it |' || chr(10) || '|---|---|---|---|:-:|---|---|---|' || chr(10)
    || string_agg('| ' || CASE toolchain WHEN 'racket' THEN 'Racket ' ELSE 'Chez ' END || CAST(pos AS VARCHAR) || '. **' || replace(name, '|', '/') || '** | ' || replace(defined, '|', '/') || ' | `'
        || replace(replace(form, '|', '/'), '`', '''') || '` | ' || replace(defined_in, '|', '/') || ' | ' || reverse || ' | '
        || CASE stable WHEN 'stable' THEN 'stable: ' WHEN 'unstable-api' THEN 'watched only: ' ELSE 'no: ' END || replace(coalesce(how, 'not known yet'), '|', '/') || ' | '
        || replace(coalesce(tools, '-'), '|', '/') || ' | ' || replace(coalesce(users, '-'), '|', '/') || ' |', chr(10) ORDER BY CASE toolchain WHEN 'racket' THEN 0 ELSE 1 END, pos) || chr(10) || chr(10)
    || '*Observed on:* ' || (SELECT string_agg(DISTINCT observed, '; ' ORDER BY observed) FROM ours WHERE observed IS NOT NULL) || '.' || chr(10)
    FROM ours

-- 3: beside the other Lisps and languages
UNION ALL SELECT 300, '## 3. Racket beside the other Lisps and languages' || chr(10) || chr(10)
    || 'The Lisps whose layers were printed for one add in [event Lisps](event-lisps-and-layers.md), with the layer each shares with other languages:' || chr(10) || chr(10)
    || '| Lisp | Its layers | First shared layer | Each layer printable |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN id = 'racket' THEN '**' || id || '**' ELSE id END || ' | ' || replace(layers, '|', '/') || ' | ' || joins_at || ' | ' || printable || ' |', chr(10) ORDER BY CASE WHEN id = 'racket' THEN 0 ELSE 1 END, id) || chr(10) || chr(10)
    || (SELECT 'And beside the languages of [a program''s composition](a-program-composition.md) (`tad q languages`): **' || name || '** - its own forms: ' || front_irs || '; joins others at: ' || joins_at || '; back end: ' || backends || '. *Why:* ' || why || '. *Gains:* ' || gains || '. *Loses:* ' || loses || ' (' || state || ').' FROM languages WHERE id = 'racket-cs') || chr(10)
    FROM lisp_stacks

-- 4: why it is slow
UNION ALL SELECT 400, '## 4. Why it is slow - measured, and by nature' || chr(10) || chr(10)
    || 'Start-up on the author''s desktop, each the middle of three runs (`tad q row --id ID` gives the command):' || chr(10) || chr(10)
    || '| What ran | Wall time | Peak memory | Note |' || chr(10) || '|---|--:|--:|---|' || chr(10)
    || (SELECT string_agg('| ' || replace(what, '|', '/') || ' | ' || coalesce(CAST(ms AS VARCHAR) || ' ms', '-') || ' | ' || coalesce(CAST(round(rss_kb / 1024) AS VARCHAR) || ' MB', '-') || ' | ' || replace(coalesce(note, ''), '|', '/') || ' |', chr(10) ORDER BY pos) FROM tm WHERE series = 'start-up') || chr(10) || chr(10)
    || 'Check Syntax, which DrRacket runs again in the background after every edit, timed without the GUI by [syncheck-time.rkt](../../research/racket-and-drracket/2026-12-20/measure/syncheck-time.rkt):' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'xychart-beta' || chr(10) || '    title "Check Syntax on one module (ms), by its lines"' || chr(10)
    || '    x-axis [' || (SELECT string_agg('"' || regexp_extract(what, '([0-9,]+) lines', 1) || '"', ', ' ORDER BY pos) FROM tm WHERE series = 'check-syntax') || ']' || chr(10)
    || '    bar [' || (SELECT string_agg(CAST(ms AS VARCHAR), ', ' ORDER BY pos) FROM tm WHERE series = 'check-syntax') || ']' || chr(10) || '```' || chr(10) || chr(10)
    || '| Module | Check Syntax | What it found |' || chr(10) || '|---|--:|---|' || chr(10)
    || (SELECT string_agg('| ' || replace(what, '|', '/') || ' | ' || CAST(ms AS VARCHAR) || ' ms | ' || replace(coalesce(note, ''), '|', '/') || ' |', chr(10) ORDER BY pos) FROM tm WHERE series = 'check-syntax') || chr(10) || chr(10)
    || 'The causes, each inherent (it comes with the design), fixable (a defect the design allows to be fixed) or fixed:' || chr(10) || chr(10)
    || '| Where | Cause | Nature | Evidence | Measured here |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| ' || replace(part, '|', '/') || ' | ' || replace(cause, '|', '/') || ' | **' || nature || '** | ' || replace(evidence, '|', '/') || ' | ' || replace(coalesce(measured, '-'), '|', '/') || ' |', chr(10) ORDER BY pos) FROM sc) || chr(10) || chr(10)
    || '*Observed on:* ' || (SELECT string_agg(DISTINCT observed_from, '; ' ORDER BY observed_from) FROM tm) || ' (' || (SELECT CAST(max(observed_on) AS VARCHAR) FROM tm) || ').' || chr(10)

-- 5: DrRacket's features
UNION ALL SELECT 500, '## 5. DrRacket''s features, run and shot' || chr(10) || chr(10)
    || 'Each feature was run in DrRacket 9.3 on the author''s desktop, under a fresh profile, by [drive.rkt](../../research/racket-and-drracket/2026-12-20/shots/drive.rkt) - a program that starts DrRacket in its own process and presses its buttons - on a [small demo](../../research/racket-and-drracket/2026-12-20/demo/), and by [drive-scribble.rkt](../../research/racket-and-drracket/2026-12-20/shots/drive-scribble.rkt) on the Racket authors'' own code: a read-only checkout of [racket/scribble](https://github.com/racket/scribble) at 7d6a114b, left unchanged. Shown: shot (run and shot here), run (run here, not shot), read (from its documentation).' || chr(10) || chr(10)
    || '| Feature | What it does | What it touches of ours | Shown |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || CAST(pos AS VARCHAR) || '. **' || replace(feature, '|', '/') || '** | ' || replace(what, '|', '/') || ' | ' || replace(touches, '|', '/') || coalesce(' (notion `' || notion || '`)', '') || ' | '
        || CASE WHEN docs_url IS NOT NULL THEN '[' || shown || '](' || docs_url || ')' ELSE shown END || ' |', chr(10) ORDER BY pos) || chr(10)
    FROM fe
UNION ALL SELECT 500 + row_number() OVER (ORDER BY f.pos), '<details><summary>' || f.feature || '</summary>' || chr(10) || chr(10)
    || '![' || replace(f.feature, ']', ')') || '](../../' || f.shot || ')' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM (SELECT feature, min(pos) AS pos, shot FROM fe WHERE shot IS NOT NULL GROUP BY feature, shot) f

-- 6: Scribble beside tad and ikb
UNION ALL SELECT 600, '## 6. Scribble beside tad and ikb' || chr(10) || chr(10)
    || 'A small [Scribble document](../../research/racket-and-drracket/2026-12-20/scribble/circles.scrbl) was built here to check the claims ([its output](../../research/racket-and-drracket/2026-12-20/scribble/out/circles.html)). Better: which does the aspect better - theirs (Scribble), ours (tad and ikb), both, neither, or differ (another kind, not better or worse).' || chr(10) || chr(10)
    || '| Aspect | Scribble | tad and ikb | Better | What one could take |' || chr(10) || '|---|---|---|:-:|---|' || chr(10)
    || string_agg('| **' || replace(aspect, '|', '/') || '** | ' || replace(theirs, '|', '/') || ' | ' || replace(ours, '|', '/') || ' | '
        || CASE better WHEN 'theirs' THEN 'Scribble' WHEN 'ours' THEN 'ours' ELSE better END || ' | ' || replace(coalesce(take, '-'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10)
    FROM nc

-- 7: the findings
UNION ALL SELECT 700, '## 7. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 700 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 8: the decisions
UNION ALL SELECT 800 + row_number() OVER (ORDER BY d.date, d.id),
    CASE WHEN row_number() OVER (ORDER BY d.date, d.id) = 1 THEN '## 8. The decision' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 9: next
UNION ALL SELECT 900, '## 9. Next, and what proves it done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test is [arrows](../../research/racket-and-drracket/2026-12-20/arrows/): `cargo test` passes `the_arrows_come_from_the_bindings` and fails `the_arrows_follow_an_edit_without_the_whole_text` (206 bytes handed for a 6-byte edit). Ask: `tad q next --about racket-and-drracket`' || chr(10) FROM steps

-- 10: where it came from
UNION ALL SELECT 1000, '## 10. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(tu.text, chr(10), ' ') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 1001, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
