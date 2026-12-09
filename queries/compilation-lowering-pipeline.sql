-- How Rust compiles, as one document for any reader: the lowering pipeline top to bottom - from Cargo's build plan
-- through rustc's front end, middle and back end (LLVM) to the object files and the linker, with rust-analyzer beside
-- rustc - each stage and substage in plain words: what lives there, what happens there, what comes in and goes out,
-- what does it with where it is in the world, what puts it on the pipeline, the form it makes (layers) and every
-- abbreviation spelled out. Each line is made from the rows of pipeline_stages (and layers); the diagrams too.
-- One row per block:
--   tad q compilation-lowering-pipeline --format json | jq -r '.[].md' > docs/composed/how-is/compilation-lowering-pipeline.md
WITH
st AS (
  SELECT p.*,
         replace(p.id, '-', '_') AS nid,
         replace(replace(p.name, '"', ''''), ';', ',') AS lab,
         replace(replace(p.goes_out, '"', ''''), ';', ',') AS outlab,
         replace(replace(p.comes_in, '"', ''''), ';', ',') AS inlab,
         lower(regexp_replace(regexp_replace(p.name, '[^A-Za-z0-9 _-]', '', 'g'), ' ', '-', 'g')) AS anchor,
         CASE WHEN p.guide_url IS NULL THEN ''
              ELSE ' *Explained in* [' || CASE WHEN p.guide_url LIKE '%rustc-dev-guide%' THEN 'the rustc-dev-guide, ' || regexp_replace(regexp_extract(p.guide_url, 'rust-lang\.org/(.+)\.html$', 1), '/', ': ', 'g')
                    WHEN p.guide_url LIKE '%doc.crates.io/contrib%' THEN 'the Cargo contributor guide, ' || regexp_extract(p.guide_url, '/([a-z-]+)\.html$', 1)
                    WHEN p.guide_url LIKE '%doc.rust-lang.org/cargo%' THEN 'the Cargo book, ' || regexp_extract(p.guide_url, '/([a-z-]+)\.html$', 1)
                    WHEN p.guide_url LIKE '%llvm.org/docs%' THEN 'LLVM''s documentation, ' || regexp_extract(p.guide_url, '/([A-Za-z/]+)\.html$', 1)
                    WHEN p.guide_url LIKE '%lld.llvm.org%' THEN 'LLD''s documentation'
                    WHEN p.guide_url LIKE '%refspecs%' THEN 'the System V ABI''s ELF chapters (gABI)'
                    WHEN p.guide_url LIKE '%salsa-rs%' THEN 'the salsa book'
                    WHEN p.guide_url LIKE '%rust-analyzer%' THEN 'rust-analyzer''s architecture'
                    ELSE p.guide_url END || '](' || p.guide_url || ').' END
         || CASE WHEN p.api_url IS NULL THEN ''
              ELSE ' *Its API:* [' || CASE WHEN p.api_url LIKE '%docs.rs/%' THEN regexp_extract(p.api_url, 'docs\.rs/([^/]+)', 1) || ' on docs.rs'
                    WHEN p.api_url LIKE '%nightly-rustc%' THEN regexp_replace(regexp_extract(p.api_url, 'nightly-rustc/(.+)/index\.html$', 1), '/', '::', 'g') || ' in rustc''s API docs'
                    WHEN p.api_url LIKE '%llvm.org/doxygen%' THEN 'llvm::' || regexp_extract(p.api_url, 'classllvm_1_1([A-Za-z]+)\.html', 1) || ' in LLVM''s API docs'
                    ELSE p.api_url END || '](' || p.api_url || ').' END AS refs
    FROM pipeline_stages p WHERE p.chain = 'rust'),
top AS (SELECT *, row_number() OVER (ORDER BY pos) AS n FROM st WHERE parent IS NULL),
chain AS (SELECT * FROM top WHERE id <> 'beside'),
sub AS (SELECT s.*, row_number() OVER (PARTITION BY s.parent ORDER BY s.pos) AS k,
               lag(s.nid) OVER (PARTITION BY s.parent, s.flow ORDER BY s.pos) AS prev_nid,
               lag(s.outlab) OVER (PARTITION BY s.parent, s.flow ORDER BY s.pos) AS prev_out
          FROM st s WHERE s.parent IS NOT NULL),
lay AS (SELECT * FROM layers),
-- the stages of other chains laid beside a Rust stage (stage_parallels), linked into the page that walks that chain;
-- the same rows the JVM's page reads from its side
jvm AS (SELECT p.*, f.pos AS fpos,
               CASE p.kind WHEN 'same' THEN 'the same' WHEN 'alike' THEN 'alike' ELSE 'differs in kind' END AS klabel,
               '[' || f.name || '](clojure-jvm-lowering-pipeline.md#' || lower(regexp_replace(regexp_replace(f.name, '[^A-Za-z0-9 _-]', '', 'g'), ' ', '-', 'g')) || ')' AS jlink
          FROM stage_parallels p JOIN pipeline_stages f ON f.id = p.from_step AND f.chain = 'clojure-jvm' WHERE p.to_step IS NOT NULL),
cited AS (SELECT DISTINCT trim(x) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS x FROM pipeline_stages WHERE sources IS NOT NULL AND chain = 'rust'))

SELECT 0 AS ord, '# How Rust compiles: the lowering pipeline, stage by stage' || chr(10) || chr(10)
    || 'A Rust program starts as text and ends as bytes a CPU runs. Between the two, each stage takes the program in one form and hands it on in a form closer to the machine - it *lowers* it; the whole chain is the lowering pipeline. This page walks it from the top: Cargo, which plans the build; rustc, the compiler, with its front end, middle and back end (LLVM); the object files; the linker; and, beside rustc, rust-analyzer, which does the front end''s work again for editors. For each stage and each of its steps: what lives there, what happens there, what comes in and what goes out, which program or crate does it and where that is in the world, and what puts it on the pipeline.' || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q compilation-lowering-pipeline`) - '
    || (SELECT count(*) FROM top) || ' stages and ' || (SELECT count(*) FROM sub) || ' steps (table pipeline_stages, `tad q pipeline-stages`), the forms they make (table layers, `tad q layers`), '
    || (SELECT count(*) FROM cited) || ' sources. Names of crates and programs are exact and linked to where they live; every name was checked on '
    || (SELECT CAST(max(observed_on) AS VARCHAR) FROM pipeline_stages WHERE chain = 'rust') || ' against rust-lang/rust, rust-lang/cargo, llvm-project and rust-analyzer as they stood. '
    || 'The graphs that live along this pipeline, and how a Rust program can hold each, are on their own page: [the graph in the lowering chain](../graph-in-lowering-chain.md). '
    || 'Where a stage has a parallel on the JVM, a line *On the JVM* names it, from the ' || (SELECT count(*) FROM jvm) || ' rows of stage_parallels that [How Clojure runs on the JVM](clojure-jvm-lowering-pipeline.md) reads from its side; [the two chains side by side](#beside-the-jvm-the-two-chains-side-by-side) are at the end.*' || chr(10) AS md

-- 1: the whole, top to bottom
UNION ALL SELECT 100, '## The whole, top to bottom' || chr(10) || chr(10)
    || 'Each box is a stage; each arrow says what the next stage receives. The large box is one run of rustc, the compiler: Cargo starts one per crate. The dotted box is rust-analyzer: it reads the same crates and does the same front-end work, for an editor, and makes no code.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    start(["`' || (SELECT inlab FROM top WHERE id = 'build') || '`"])' || chr(10)
    || string_agg(CASE WHEN c.id NOT IN ('driver', 'front', 'middle', 'back') THEN '    ' || c.nid || '["`**' || c.lab || '**`"]' END, chr(10) ORDER BY c.pos) || chr(10)
    || '    subgraph rustc["`rustc: one process per crate`"]' || chr(10) || '        direction TB' || chr(10)
    || string_agg(CASE WHEN c.id IN ('driver', 'front', 'middle', 'back') THEN '        ' || c.nid || '["`**' || c.lab || '**`"]' END, chr(10) ORDER BY c.pos) || chr(10)
    || '    end' || chr(10)
    || '    start --> build' || chr(10)
    || string_agg(CASE WHEN nx.nid IS NOT NULL THEN '    ' || c.nid || ' -- "`' || nx.inlab || '`" --> ' || nx.nid END, chr(10) ORDER BY c.pos) || chr(10)
    || '    done(["`' || (SELECT outlab FROM top WHERE id = 'link') || '`"])' || chr(10)
    || '    link --> done' || chr(10)
    || '    beside["`**' || (SELECT lab FROM top WHERE id = 'beside') || '**`"]' || chr(10)
    || '    build -. "`' || (SELECT inlab FROM top WHERE id = 'beside') || '`" .-> beside' || chr(10)
    || '    beside -. "`the same front-end work, apart, sharing some of rustc''s crates`" .- front' || chr(10)
    || '    classDef stage fill:#e8eef8,stroke:#33518a,color:#000' || chr(10)
    || '    classDef beside fill:#f4f4f4,stroke:#777,stroke-dasharray: 4 3,color:#000' || chr(10)
    || '    class ' || string_agg(c.nid, ',' ORDER BY c.pos) || ' stage' || chr(10)
    || '    class beside beside' || chr(10)
    || '```' || chr(10)
    FROM chain c LEFT JOIN chain nx ON nx.n = c.n + 1

-- 2: the stages at a glance
UNION ALL SELECT 200, '## The stages at a glance' || chr(10) || chr(10)
    || '| Stage | What lives there | What comes in | What goes out | Done by | Put on the pipeline by |' || chr(10)
    || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| [' || t.name || '](#' || t.anchor || ') | ' || replace(t.lives, '|', '/') || ' | ' || replace(t.comes_in, '|', '/') || ' | ' || replace(t.goes_out, '|', '/')
        || ' | [' || replace(t.done_by, '|', '/') || '](' || t.where_url || ') | ' || replace(t.started_by, '|', '/') || ' |', chr(10) ORDER BY t.pos) || chr(10)
    FROM top t

-- 3: each stage, its steps drawn, then each step
UNION ALL SELECT 300 + t.n * 10, '## ' || t.name || chr(10) || chr(10)
    || coalesce('**' || t.short || '** - ' || t.short_for || '.' || chr(10) || chr(10), '')
    || '*What lives there.* ' || t.lives || chr(10) || chr(10)
    || '*What happens.* ' || t.happens || chr(10) || chr(10)
    || '*Done by* [' || t.done_by || '](' || t.wh || ').' || t.refs || ' *Put on the pipeline by* ' || t.started_by || '.' || chr(10) || chr(10)
    || coalesce((SELECT string_agg('*On the JVM:* ' || j.jlink || ', ' || j.klabel || '. ' || coalesce(j.alike || ' ', '') || j.differs, chr(10) || chr(10) ORDER BY j.fpos, j.id) FROM jvm j WHERE j.to_step = t.id) || chr(10) || chr(10), '')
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
    FROM (SELECT *, where_url AS wh FROM top) t LEFT JOIN sub s ON s.parent = t.id
    GROUP BY t.n, t.id, t.nid, t.name, t.short, t.short_for, t.lives, t.happens, t.done_by, t.wh, t.refs, t.started_by, t.inlab, t.outlab
UNION ALL SELECT 300 + t.n * 10 + 1, string_agg(
       '### ' || s.name || chr(10) || chr(10)
    || coalesce('**' || s.short || '** - ' || s.short_for || '.' || chr(10) || chr(10), '')
    || '*What lives there.* ' || s.lives || chr(10) || chr(10)
    || '*What happens.* ' || s.happens || chr(10) || chr(10)
    || '*Comes in:* ' || s.comes_in || '. *Goes out:* ' || s.goes_out || '.' || chr(10) || chr(10)
    || '*Done by* [' || s.done_by || '](' || s.where_url || ').' || s.refs || ' *Put on the pipeline by* ' || s.started_by || '.' || chr(10)
    || coalesce(chr(10) || '*The form it makes:* ' || l.name || ' - ' || l.form || ' (`tad q row --id ' || l.id || '`)' || chr(10), '')
    || coalesce(chr(10) || (SELECT string_agg('*On the JVM:* ' || j.jlink || ', ' || j.klabel || '. ' || coalesce(j.alike || ' ', '') || j.differs, chr(10) || chr(10) ORDER BY j.fpos, j.id) FROM jvm j WHERE j.to_step = s.id) || chr(10), ''),
    chr(10) ORDER BY s.pos)
    FROM top t JOIN sub s ON s.parent = t.id LEFT JOIN lay l ON l.id = s.layer
    GROUP BY t.n

-- 3b: beside the JVM, side by side
UNION ALL SELECT 700, '## Beside the JVM: the two chains side by side' || chr(10) || chr(10)
    || 'Each Rust stage with the stages of [How Clojure runs on the JVM](clojure-jvm-lowering-pipeline.md) laid beside it, from the rows of stage_parallels. A Rust stage with no row has no JVM stage laid beside it; the JVM stages with no Rust counterpart at all - profiles, tiers, deoptimization, the collector, safepoints - are listed on that page.' || chr(10) || chr(10)
    || '| Rust and rustc | Clojure and the JVM | How | What differs |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| [' || s.name || '](#' || s.anchor || ') | ' || j.jlink || ' | ' || j.klabel || ' | ' || replace(j.differs, '|', '/') || ' |', chr(10) ORDER BY s.pos, j.fpos, j.id) || chr(10)
    FROM st s JOIN jvm j ON j.to_step = s.id

-- 4: the abbreviations
UNION ALL SELECT 800, '## The abbreviations and short names' || chr(10) || chr(10)
    || '| Short | Stands for | Where it lives | Explained in |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || short || '** | ' || replace(short_for, '|', '/') || ' | [' || name || '](' || where_url || ') | ' || coalesce('[guide](' || guide_url || ')', '-') || coalesce(', [API](' || api_url || ')', '') || ' |', chr(10) ORDER BY pos) || chr(10)
    FROM st WHERE short IS NOT NULL

-- 5: what brings it together
UNION ALL SELECT 900, '## What brings the pipeline together' || chr(10) || chr(10)
    || 'Four joints hold the whole together: Cargo starts rustc once per crate; inside rustc the driver and its queries call every step; the codegen backend is where MIR leaves Rust''s own crates for LLVM; and the linker driver joins every crate''s objects into one program.' || chr(10) || chr(10)
    || string_agg('- **' || CASE id WHEN 'build' THEN 'Across crates' WHEN 'driver' THEN 'Within one crate' WHEN 'back' THEN 'From MIR to machine code' ELSE 'Into one program' END || ': [' || name || '](#' || anchor || ').** ' || happens || ' *Done by* [' || done_by || '](' || where_url || ').' || refs, chr(10) ORDER BY pos) || chr(10)
    FROM top WHERE id IN ('build', 'driver', 'back', 'link')
UNION ALL SELECT 990, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
