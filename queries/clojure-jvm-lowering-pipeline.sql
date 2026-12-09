-- How Clojure runs on the JVM, as one document for any reader: the chain from a namespace loaded to machine code and
-- the collector - Clojure's compiler (reader, macros, analyzer, bytecode), then the JVM (loading and verifying,
-- the interpreter, the JIT in tiers, deoptimization, the heap) - each stage and step in plain words, with the graph it
-- holds (chain_graphs), how a program reaches into it (stage_hooks), the form it makes (layers), and beside each the
-- stage of Rust's chain it parallels (stage_parallels), linked into how-is/compilation-lowering-pipeline.md, which
-- reads the same rows from the other side. Every line is made from rows of pipeline_stages with chain clojure-jvm.
-- One row per block:
--   tad q clojure-jvm-lowering-pipeline --format json | jq -r '.[].md' > docs/composed/how-is/clojure-jvm-lowering-pipeline.md
WITH
anchors AS (SELECT p.*, replace(p.id, '-', '_') AS nid,
                   replace(replace(p.name, '"', ''''), ';', ',') AS lab,
                   replace(replace(p.goes_out, '"', ''''), ';', ',') AS outlab,
                   replace(replace(p.comes_in, '"', ''''), ';', ',') AS inlab,
                   lower(regexp_replace(regexp_replace(p.name, '[^A-Za-z0-9 _-]', '', 'g'), ' ', '-', 'g')) AS anchor
              FROM pipeline_stages p),
st AS (SELECT * FROM anchors WHERE chain = 'clojure-jvm'),
rs AS (SELECT * FROM anchors WHERE chain = 'rust'),
top AS (SELECT *, row_number() OVER (ORDER BY pos) AS n FROM st WHERE parent IS NULL),
chain AS (SELECT * FROM top WHERE id <> 'cj-beside'),
sub AS (SELECT s.*, row_number() OVER (PARTITION BY s.parent ORDER BY s.pos) AS k,
               lag(s.nid) OVER (PARTITION BY s.parent, s.flow ORDER BY s.pos) AS prev_nid,
               lag(s.outlab) OVER (PARTITION BY s.parent, s.flow ORDER BY s.pos) AS prev_out
          FROM st s WHERE s.parent IS NOT NULL),
-- a parallel, with the Rust stage's name and its place on the Rust page
par AS (SELECT p.*, r.name AS rname, r.anchor AS ranchor, f.pos AS fpos,
               CASE p.kind WHEN 'same' THEN 'the same' WHEN 'alike' THEN 'alike' WHEN 'differs-in-kind' THEN 'differs in kind' ELSE 'no counterpart' END AS klabel,
               CASE WHEN r.id IS NULL THEN '-' ELSE '[' || r.name || '](compilation-lowering-pipeline.md#' || r.anchor || ')' END AS rlink
          FROM stage_parallels p JOIN st f ON f.id = p.from_step LEFT JOIN rs r ON r.id = p.to_step),
hooks AS (SELECT * FROM stage_hooks WHERE step IN (SELECT id FROM st)),
graphs AS (SELECT * FROM chain_graphs WHERE step IN (SELECT id FROM st)),
cited AS (SELECT DISTINCT trim(x) AS sid FROM (
            SELECT unnest(string_split(sources, ',')) AS x FROM st WHERE sources IS NOT NULL
            UNION ALL SELECT unnest(string_split(sources, ',')) FROM par WHERE sources IS NOT NULL
            UNION ALL SELECT unnest(string_split(sources, ',')) FROM hooks WHERE sources IS NOT NULL
            UNION ALL SELECT unnest(string_split(sources, ',')) FROM graphs WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# How Clojure runs on the JVM: the lowering chain, stage by stage' || chr(10) || chr(10)
    || 'A Clojure program starts as text and ends as machine code a CPU runs - but, unlike a Rust program, it gets there while it runs. Clojure''s own compiler reads the text as data, lets macros rewrite it, analyses it and writes JVM bytecode, one class per function, straight into the running Java Virtual Machine. The JVM then checks and links each class, interprets it, watches how it runs, and compiles the hot parts to machine code in tiers - throwing that code away again when a guess turns out wrong - over a heap whose garbage collector runs beneath every stage. This page walks that chain from the top, as [How Rust compiles](compilation-lowering-pipeline.md) walks Rust''s, and lays each stage beside the Rust stage it parallels: what is alike, what differs, and which stages have no counterpart at all.' || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q clojure-jvm-lowering-pipeline`) - '
    || (SELECT count(*) FROM top) || ' stages and ' || (SELECT count(*) FROM sub) || ' steps (table pipeline_stages, chain clojure-jvm), '
    || (SELECT count(*) FROM graphs) || ' graphs they hold (chain_graphs), ' || (SELECT count(*) FROM hooks) || ' ways a program reaches in (stage_hooks), '
    || (SELECT count(*) FROM par) || ' parallels with Rust''s chain (stage_parallels) - the same rows [the Rust page](compilation-lowering-pipeline.md) reads for its lines on the JVM - and '
    || (SELECT count(*) FROM cited) || ' sources. Names are exact and linked to Clojure 1.12.8 and OpenJDK jdk-27-ga; every name was checked on '
    || (SELECT CAST(max(observed_on) AS VARCHAR) FROM st) || '. One function went through the whole chain on the author''s desktop: [layers.txt](../../../research/clojure-lowering-chain/2026-12-09/layers/layers.txt). '
    || 'What the chain means for The ONE is on [Clojure and the JVM, seen through our lowering chain](../clojure-lowering-chain.md).*' || chr(10) AS md

-- 1: the whole, top to bottom
UNION ALL SELECT 100, '## The whole, top to bottom' || chr(10) || chr(10)
    || 'Each box is a stage; each arrow says what the next stage receives. The left box is Clojure''s compiler, inside the running program; the right box is the JVM. The dotted box is what reads Clojure beside the compiler, as rust-analyzer does for Rust. The heap and its collector sit under every stage below bytecode.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    start(["`' || (SELECT inlab FROM top WHERE id = 'cj-load') || '`"])' || chr(10)
    || '    subgraph clj["`Clojure''s compiler, in the running program`"]' || chr(10) || '        direction TB' || chr(10)
    || string_agg(CASE WHEN c.id LIKE 'cj-%' THEN '        ' || c.nid || '["`**' || c.lab || '**`"]' END, chr(10) ORDER BY c.pos) || chr(10)
    || '    end' || chr(10)
    || '    subgraph jvm["`the JVM: HotSpot`"]' || chr(10) || '        direction TB' || chr(10)
    || string_agg(CASE WHEN c.id LIKE 'jvm-%' THEN '        ' || c.nid || '["`**' || c.lab || '**`"]' END, chr(10) ORDER BY c.pos) || chr(10)
    || '    end' || chr(10)
    || '    start --> cj_load' || chr(10)
    || string_agg(CASE WHEN nx.nid IS NOT NULL AND nx.id <> 'jvm-runtime' THEN '    ' || c.nid || ' -- "`' || nx.inlab || '`" --> ' || nx.nid END, chr(10) ORDER BY c.pos) || chr(10)
    || '    jvm_runtime -. "`' || (SELECT inlab FROM top WHERE id = 'jvm-runtime') || '`" .- jvm_run' || chr(10)
    || '    jvm_runtime -. "`under the compiled code too`" .- jvm_jit' || chr(10)
    || '    done(["`' || (SELECT outlab FROM top WHERE id = 'jvm-jit') || '`"])' || chr(10) || '    jvm_jit --> done' || chr(10)
    || '    jvm_jit -. "`a guess failed: deoptimize`" .-> jvm_run' || chr(10)
    || '    beside["`**' || (SELECT lab FROM top WHERE id = 'cj-beside') || '**`"]' || chr(10)
    || '    start -. "`' || (SELECT inlab FROM top WHERE id = 'cj-beside') || '`" .-> beside' || chr(10)
    || '    beside -. "`the compiler''s analysis again, as data`" .- cj_front' || chr(10)
    || '    classDef stage fill:#e8eef8,stroke:#33518a,color:#000' || chr(10)
    || '    classDef runtime fill:#fdf3dc,stroke:#a07a1c,color:#000' || chr(10)
    || '    classDef beside fill:#f4f4f4,stroke:#777,stroke-dasharray: 4 3,color:#000' || chr(10)
    || '    class ' || string_agg(CASE WHEN c.id <> 'jvm-runtime' THEN c.nid END, ',' ORDER BY c.pos) || ' stage' || chr(10)
    || '    class jvm_runtime runtime' || chr(10) || '    class beside beside' || chr(10)
    || '```' || chr(10)
    FROM chain c LEFT JOIN chain nx ON nx.n = c.n + 1

-- 2: side by side, the whole chain
UNION ALL SELECT 200, '## Side by side: the JVM''s chain and Rust''s' || chr(10) || chr(10)
    || 'Every stage and step of this chain, in order, with the Rust stage it parallels and how. *Alike*: the same idea, done another way. *Differs in kind*: the stage answers the Rust stage''s question in a way of another kind. *No counterpart*: Rust''s chain has nothing there. The Rust stages link to [How Rust compiles](compilation-lowering-pipeline.md).' || chr(10) || chr(10)
    || '| Clojure and the JVM | Rust and rustc | How | What differs |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| [' || s.name || '](#' || s.anchor || ') | ' || coalesce(p.rlink, '*not laid beside one*') || ' | ' || coalesce(p.klabel, '-') || ' | ' || replace(coalesce(p.differs, '-'), '|', '/') || ' |',
        chr(10) ORDER BY s.pos, p.id) || chr(10) || chr(10)
    || '*What to see: the top half pairs off - reading, macros, analysis, bytecode, the object - each alike with a difference of degree. The middle of Rust''s chain, MIR and its borrow checker, has no Clojure stage: Clojure goes from its analysis straight to bytecode. And the bottom half of the JVM''s chain - profiles, tiers, deoptimization, the collector, safepoints - has nothing in Rust''s at all: it is work Rust does once before the run, or proves unneeded, done again in every run.*' || chr(10)
    FROM st s LEFT JOIN par p ON p.from_step = s.id

-- 3: side by side, where a stage differs in kind or has no counterpart
UNION ALL SELECT 210, '## Side by side: where the chains differ in kind' || chr(10) || chr(10)
    || 'The stages whose Rust counterpart is of another kind, or missing: the JIT''s tiers and profiles, deoptimization, the heap and its collector. Each row says what the JVM does at that point, and how Rust settles the same question - or why it never has it.' || chr(10) || chr(10)
    || '| The JVM does | When | Rust instead | What differs |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| [' || f.name || '](#' || f.anchor || ') | at run time, in every run | ' || CASE WHEN p.to_step IS NULL THEN '*nothing: no counterpart*' ELSE p.rlink || ', before the run' END || ' | ' || replace(p.differs, '|', '/') || ' |',
        chr(10) ORDER BY f.pos, p.id) || chr(10)
    FROM par p JOIN st f ON f.id = p.from_step WHERE p.kind IN ('differs-in-kind', 'none') AND f.id LIKE 'jvm-%'

-- 4: the stages at a glance
UNION ALL SELECT 250, '## The stages at a glance' || chr(10) || chr(10)
    || '| Stage | What lives there | What comes in | What goes out | Done by | Put on the chain by |' || chr(10)
    || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| [' || t.name || '](#' || t.anchor || ') | ' || replace(t.lives, '|', '/') || ' | ' || replace(t.comes_in, '|', '/') || ' | ' || replace(t.goes_out, '|', '/')
        || ' | [' || replace(t.done_by, '|', '/') || '](' || t.where_url || ') | ' || replace(t.started_by, '|', '/') || ' |', chr(10) ORDER BY t.pos) || chr(10)
    FROM top t

-- 5: each stage, its steps drawn, then each step
UNION ALL SELECT 300 + t.n * 10, '## ' || t.name || chr(10) || chr(10)
    || coalesce('**' || t.short || '** - ' || t.short_for || '.' || chr(10) || chr(10), '')
    || '*What lives there.* ' || t.lives || chr(10) || chr(10)
    || '*What happens.* ' || t.happens || chr(10) || chr(10)
    || '*Done by* [' || t.done_by || '](' || t.where_url || ').' || coalesce(' *Explained in* [' || t.guide_url || '](' || t.guide_url || ').', '') || ' *Put on the chain by* ' || t.started_by || '.' || chr(10) || chr(10)
    || coalesce((SELECT string_agg('*Beside Rust:* ' || p.klabel || ' - ' || p.rlink || '. ' || coalesce(p.alike || ' ', '') || p.differs, chr(10) || chr(10) ORDER BY p.id) FROM par p WHERE p.from_step = t.id) || chr(10) || chr(10), '')
    || CASE WHEN count(s.id) = 0 THEN ''
       ELSE 'Its steps, top to bottom; a step drawn to the side serves the whole stage rather than following the one before:' || chr(10) || chr(10)
         || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
         || '    in_' || t.nid || '(["`' || t.inlab || '`"])' || chr(10)
         || string_agg('    ' || s.nid || '["`**' || s.lab || '**' || coalesce('<br/>' || replace(s.short, ';', ','), '') || '`"]', chr(10) ORDER BY s.pos) || chr(10)
         || coalesce(string_agg(CASE WHEN s.flow = 'next' AND s.prev_nid IS NULL THEN '    in_' || t.nid || ' --> ' || s.nid
                            WHEN s.flow = 'next' THEN '    ' || s.prev_nid || ' -- "`' || s.prev_out || '`" --> ' || s.nid
                            END, chr(10) ORDER BY s.pos) || chr(10), '')
         || coalesce(string_agg(CASE WHEN s.flow = 'under' THEN '    in_' || t.nid || ' -. "`asks`" .-> ' || s.nid END, chr(10) ORDER BY s.pos) || chr(10), '')
         || '    out_' || t.nid || '(["`' || t.outlab || '`"])' || chr(10)
         || '    ' || coalesce(max(CASE WHEN s.flow = 'next' AND s.k = (SELECT max(k) FROM sub s2 WHERE s2.parent = t.id AND s2.flow = 'next') THEN s.nid END), 'in_' || t.nid) || ' --> out_' || t.nid || chr(10)
         || '    classDef step fill:#e8eef8,stroke:#33518a,color:#000' || chr(10)
         || '    classDef under fill:#fdf3dc,stroke:#a07a1c,color:#000' || chr(10)
         || coalesce('    class ' || string_agg(CASE WHEN s.flow = 'next' THEN s.nid END, ',' ORDER BY s.pos) || ' step' || chr(10), '')
         || coalesce('    class ' || string_agg(CASE WHEN s.flow = 'under' THEN s.nid END, ',' ORDER BY s.pos) || ' under' || chr(10), '')
         || '```' || chr(10)
       END
    FROM top t LEFT JOIN sub s ON s.parent = t.id
    GROUP BY t.n, t.id, t.nid, t.name, t.short, t.short_for, t.lives, t.happens, t.done_by, t.where_url, t.guide_url, t.started_by, t.inlab, t.outlab
UNION ALL SELECT 300 + t.n * 10 + 1, string_agg(
       '### ' || s.name || chr(10) || chr(10)
    || coalesce('**' || s.short || '** - ' || s.short_for || '.' || chr(10) || chr(10), '')
    || '*What lives there.* ' || s.lives || chr(10) || chr(10)
    || '*What happens.* ' || s.happens || chr(10) || chr(10)
    || '*Comes in:* ' || s.comes_in || '. *Goes out:* ' || s.goes_out || '.' || chr(10) || chr(10)
    || '*Done by* [' || s.done_by || '](' || s.where_url || ').' || coalesce(' *Explained in* [' || s.guide_url || '](' || s.guide_url || ').', '') || ' *Put on the chain by* ' || s.started_by || '.' || chr(10)
    || coalesce(chr(10) || '*The form it makes:* ' || l.name || ' - `' || replace(l.form, '`', '''') || '` (`tad q row --id ' || l.id || '`)' || chr(10), '')
    || coalesce(chr(10) || (SELECT string_agg('*The graph it holds:* **' || g.name || '** - ' || g.graph || ' *Reached:* ' || g.entry || ', ' || g.live || ' - ' || g.how || '.'
            || coalesce(' Counted here: ' || CAST(g.nodes AS VARCHAR) || ' nodes, ' || CAST(g.edges AS VARCHAR) || ' edges.', ''), chr(10) || chr(10) ORDER BY g.pos) FROM graphs g WHERE g.step = s.id) || chr(10), '')
    || coalesce(chr(10) || (SELECT string_agg('*A program reaches in:* ' || h.hook || ' - ' || h.channel || ', reads ' || h.reads || ', writes ' || h.writes || '.'
            || coalesce(' Counted here: ' || h.measured || '.', ''), chr(10) || chr(10) ORDER BY h.pos) FROM hooks h WHERE h.step = s.id) || chr(10), '')
    || coalesce(chr(10) || (SELECT string_agg('*Beside Rust:* ' || p.klabel || ' - ' || p.rlink || '. ' || coalesce(p.alike || ' ', '') || p.differs, chr(10) || chr(10) ORDER BY p.id) FROM par p WHERE p.from_step = s.id) || chr(10), ''),
    chr(10) ORDER BY s.pos)
    FROM top t JOIN sub s ON s.parent = t.id LEFT JOIN layers l ON l.id = s.layer
    GROUP BY t.n

-- 6: the abbreviations
UNION ALL SELECT 800, '## The abbreviations and short names' || chr(10) || chr(10)
    || '| Short | Stands for | Where it lives |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| **' || short || '** | ' || replace(short_for, '|', '/') || ' | [' || name || '](' || where_url || ') |', chr(10) ORDER BY pos) || chr(10)
    FROM st WHERE short IS NOT NULL

UNION ALL SELECT 990, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
