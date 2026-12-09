-- Clojure and the JVM seen through our lowering chain, as one document for any reader: the question in plain words,
-- the answer, Rust's chain beside Clojure's and the JVM's coloured by how a program of each reaches its layers, a table
-- of Clojure's and the JVM's layers with what each holds and how it is reached, the findings, the decision with what
-- was rejected, the next step with its proof, the author's words and every source - each line made from the rows
-- about question clojure-lowering-chain (tables layers and layer_reach, toolchains clojure and hotspot). One row per block:
--   tad q clojure-lowering-chain --format json | jq -r '.[].md' > docs/composed/clojure-lowering-chain.md
WITH
qid AS (SELECT 'clojure-lowering-chain' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
l AS (SELECT l.*, r.how, r.tools, r.stable, r.users, replace(l.id, '-', '_') AS nid,
             CASE r.stable WHEN 'stable' THEN 'open' WHEN 'crate' THEN 'open' WHEN 'unstable-api' THEN 'peek' WHEN 'nightly' THEN 'nightly' ELSE 'closed' END AS state
        FROM layers l LEFT JOIN layer_reach r ON r.layer = l.id),
ours AS (SELECT * FROM l WHERE toolchain IN ('clojure', 'hotspot')),
rust AS (SELECT * FROM l WHERE toolchain = 'rustc-llvm'),
-- the order a reader meets the findings in: what Clojure is made of, its chain, the JVM's doors, the JVM beside Rust,
-- dialects, OpenJDK's size, Clojure in Clojure, what carries over
ord AS (SELECT * FROM (VALUES ('clojure-writes-itself', 1), ('clojure-chain-printed', 2), ('jvm-layers-from-inside', 3), ('jvm-beside-rust-chain', 4),
        ('dialects-on-the-jvm', 5), ('openjdk-counted', 6), ('clojure-in-clojure', 7), ('clojure-unity-for-one', 8)) AS t(id, n)),
res AS (SELECT r.*, row_number() OVER (ORDER BY coalesce(o.n, 99), r.date, r.id) AS pos FROM research r LEFT JOIN ord o USING (id)
         WHERE r.about = (SELECT id FROM qid) AND r.id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM ours WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(l2.sources, ',')) FROM layer_reach l2 JOIN ours o ON o.id = l2.layer WHERE l2.sources IS NOT NULL))

SELECT 0 AS ord, '# Clojure and the JVM, seen through our lowering chain' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q clojure-lowering-chain`, '
    || (SELECT CAST(max(checked_on) AS VARCHAR) FROM ours) || ') - ' || (SELECT count(*) FROM ours WHERE toolchain = 'clojure') || ' layers of Clojure''s and '
    || (SELECT count(*) FROM ours WHERE toolchain = 'hotspot') || ' of the JVM''s, printed for one function on the author''s desktop; '
    || (SELECT count(*) FROM res) || ' findings; ' || (SELECT count(*) FROM cited) || ' sources, each read on the day it names. '
    || 'The chain stage by stage, beside Rust''s, is on its own page: [How Clojure runs on the JVM](how-is/clojure-jvm-lowering-pipeline.md). It builds on [how Rust compiles](how-is/compilation-lowering-pipeline.md),[altering the lowering chain](altering-lowering-chain.md) (a Rust program alters its chain only at the ends), '
    || '[graphs in the lowering chain](graph-in-lowering-chain.md) (the rhizome''s graph held at rust-analyzer), [a program''s composition](a-program-composition.md) (languages meet below their meaning) and [a Lisp for one](lisp.md) (not yet). '
    || 'The rows are `tad q layers --toolchain clojure` and `--toolchain hotspot`; the counts are in [counts.md](../../research/clojure-lowering-chain/2026-12-09/counts.md).*' || chr(10) AS md

-- 1: the chains side by side
UNION ALL SELECT 100, '## 1. Three chains, and where a program enters its own' || chr(10) || chr(10)
    || 'Left, Rust''s chain as rustc and LLVM have it; right, Clojure''s own layers handing over to the JVM''s at bytecode. Each layer is coloured by how a program of that chain reaches it from inside: green on stable (or a stable crate), yellow only through an internal class by reflection or an unstable API, orange on nightly, red not at all - at most chosen by a flag at launch.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    subgraph R["Rust: rustc and LLVM"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY pos) FROM rust) || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY pos) FROM rust) || chr(10) || '    end' || chr(10)
    || '    subgraph C["Clojure 1.12.8"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY pos) FROM ours WHERE toolchain = 'clojure') || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY pos) FROM ours WHERE toolchain = 'clojure') || chr(10) || '    end' || chr(10)
    || '    subgraph J["the JVM: HotSpot, OpenJDK 27"]' || chr(10)
    || (SELECT string_agg('        ' || nid || '["' || replace(name, '"', '#quot;') || '"]', chr(10) ORDER BY pos) FROM ours WHERE toolchain = 'hotspot') || chr(10)
    || (SELECT '        ' || string_agg(nid, ' --> ' ORDER BY pos) FROM ours WHERE toolchain = 'hotspot') || chr(10) || '    end' || chr(10)
    || '    clj_bytecode ==> jvm_loaded_classes' || chr(10)
    || '    others(["Java, Kotlin, Scala: their own front layers"]) ==> jvm_loaded_classes' || chr(10)
    || '    classDef open fill:#cdeccd,stroke:#2e7d32' || chr(10) || '    classDef peek fill:#fff1bf,stroke:#b58900' || chr(10)
    || '    classDef nightly fill:#ffd8b0,stroke:#e65100' || chr(10) || '    classDef closed fill:#f6d0d0,stroke:#b71c1c' || chr(10)
    || (SELECT string_agg('    class ' || nid || ' ' || state, chr(10) ORDER BY toolchain, pos) FROM l WHERE toolchain IN ('rustc-llvm', 'clojure', 'hotspot')) || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the colours are mirrored. Rust is open at the top, nightly through its own middle (expanded AST to MIR), open again at the shared LLVM IR and at the bottom (objects, the linker, the binary), closed only inside LLVM''s instruction selection. Clojure and the JVM are open at the top and at the shared middle - bytecode and class loading, which anyone may write - and closed at the whole bottom: the interpreter, the JIT, the code cache and the collector, made anew in every run and only chosen by flags. Clojure''s own analyzer is yellow: Java behind a package-private interface.*' || chr(10)

-- 2: the layers
UNION ALL SELECT 200, '## 2. Clojure''s layers and the JVM''s, one function through them' || chr(10) || chr(10)
    || 'The function: `(defn sum-sq [xs] (let [sq (fn [x] (* x x))] (reduce + (map sq xs))))`, printed at each layer by [run.sh](../../research/clojure-lowering-chain/2026-12-09/layers/run.sh) into [layers.txt](../../research/clojure-lowering-chain/2026-12-09/layers/layers.txt). Back: whether the layer above can be had back from it. Reached: how a Clojure program reaches the layer from inside, and with what.' || chr(10) || chr(10)
    || '| Layer | What it is | Seen as | Defined in | Back | Reached from inside | With | Who does it |' || chr(10) || '|---|---|---|---|:-:|---|---|---|' || chr(10)
    || string_agg('| ' || CASE toolchain WHEN 'clojure' THEN 'Clojure ' ELSE 'JVM ' END || CAST(pos AS VARCHAR) || '. **' || replace(name, '|', '/') || '** | ' || replace(defined, '|', '/') || ' | `'
        || replace(replace(form, '|', '/'), '`', '''') || '` | ' || replace(defined_in, '|', '/') || ' | ' || reverse || ' | '
        || CASE stable WHEN 'stable' THEN 'stable: ' WHEN 'unstable-api' THEN 'by reflection only: ' ELSE 'no: ' END || replace(coalesce(how, 'not known yet'), '|', '/') || ' | '
        || replace(coalesce(tools, '-'), '|', '/') || ' | ' || replace(coalesce(users, '-'), '|', '/') || ' |', chr(10) ORDER BY CASE toolchain WHEN 'clojure' THEN 0 ELSE 1 END, pos) || chr(10) || chr(10)
    || '*Observed on:* ' || (SELECT string_agg(DISTINCT observed, '; ' ORDER BY observed) FROM ours WHERE observed IS NOT NULL) || '.' || chr(10)
    FROM ours

-- 3: the findings
UNION ALL SELECT 300, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 300 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 4: the decisions
UNION ALL SELECT 400 + row_number() OVER (ORDER BY d.date, d.id),
    CASE WHEN row_number() OVER (ORDER BY d.date, d.id) = 1 THEN '## 4. The decision' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 5: next
UNION ALL SELECT 500, '## 5. Next, and what proves it done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test is [edn-query](../../research/clojure-lowering-chain/2026-12-09/edn-query/): `cargo test` passes `the_query_is_data` and fails `the_query_answers_over_the_uses_graph`. Ask: `tad q next --about clojure-lowering-chain`' || chr(10) FROM steps

-- 6: where it came from
UNION ALL SELECT 600, '## 6. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(tu.text, chr(10), ' ') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 601, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
