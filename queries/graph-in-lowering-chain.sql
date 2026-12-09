-- The graph in the lowering chain, as one document for any reader: where a graph like the rhizome's lives along
-- Rust's pipeline, how a Rust program holds each graph (live in its own process, from a file, or not at all), what
-- each costs to take in, and how the pipeline comes into the project - drawn on the same rows as the pipeline's own
-- page (pipeline_stages), with the graphs (chain_graphs) placed at their steps; then the findings, the decisions with
-- what was rejected, the next steps with their proofs, the author's words and every source.
-- One row per block:
--   tad q graph-in-lowering-chain --format json | jq -r '.[].md' > docs/composed/graph-in-lowering-chain.md
WITH
qid AS (SELECT 'graph-in-lowering-chain' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research
         WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
st AS (
  SELECT p.*,
         replace(p.id, '-', '_') AS nid,
         replace(replace(p.name, '"', ''''), ';', ',') AS lab,
         replace(replace(p.goes_out, '"', ''''), ';', ',') AS outlab,
         replace(replace(p.comes_in, '"', ''''), ';', ',') AS inlab,
         lower(regexp_replace(regexp_replace(p.name, '[^A-Za-z0-9 _-]', '', 'g'), ' ', '-', 'g')) AS anchor
    FROM pipeline_stages p WHERE p.chain = 'rust'),
top AS (SELECT *, row_number() OVER (ORDER BY pos) AS n FROM st WHERE parent IS NULL),
chain AS (SELECT * FROM top WHERE id <> 'beside'),
sub AS (SELECT s.*, row_number() OVER (PARTITION BY s.parent ORDER BY s.pos) AS k,
               lag(s.nid) OVER (PARTITION BY s.parent, s.flow ORDER BY s.pos) AS prev_nid,
               lag(s.outlab) OVER (PARTITION BY s.parent, s.flow ORDER BY s.pos) AS prev_out
          FROM st s WHERE s.parent IS NOT NULL),
g AS (SELECT c.*, replace(c.id, '-', '_') AS gid, replace(replace(c.name, '"', ''''), ';', ',') AS glab,
             coalesce(p.parent, p.id) AS top_id, p.nid AS step_nid,
             CASE c.live WHEN 'in-process' THEN 'live' WHEN 'written-out' THEN 'file' ELSE 'none' END AS cls,
             CASE c.live WHEN 'in-process' THEN 'held live, in our process' WHEN 'written-out' THEN 'read from a file rustc writes' ELSE 'not reached' END AS held,
             CASE WHEN c.nodes IS NULL THEN 'not measured yet' ELSE format('{:,} nodes', c.nodes) || coalesce(format(', {:,} edges', c.edges), '') END AS counted
        FROM chain_graphs c JOIN st p ON p.id = c.step),
cited AS (SELECT DISTINCT trim(x) AS sid FROM (
            SELECT unnest(string_split(sources, ',')) AS x FROM res WHERE sources IS NOT NULL
            UNION ALL SELECT unnest(string_split(sources, ',')) FROM chain_graphs WHERE sources IS NOT NULL AND step IN (SELECT id FROM st)))

SELECT 0 AS ord, '# The graph in the lowering chain: where a graph like the rhizome''s lives, and how a Rust program holds it' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q graph-in-lowering-chain`) - '
    || (SELECT count(*) FROM chain_graphs WHERE step IN (SELECT id FROM st)) || ' graphs (table chain_graphs, `tad q chain-graphs`), ' || (SELECT count(*) FROM res) || ' findings, ' || (SELECT count(*) FROM d) || ' decisions, ' || (SELECT count(*) FROM steps) || ' steps ahead, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names. '
    || 'The stages are the rows the pipeline''s own page is made of: what lives and happens at each step, with exact names and where each lives, is on [how Rust compiles](how-is/compilation-lowering-pipeline.md); here each graph is placed at its step. '
    || 'It builds on [the lens into the lowering chain](lens-into-lowering-chain.md) (rust-analyzer''s tree held live) and [altering the lowering chain](altering-lowering-chain.md) (where a Rust program can enter at all).*' || chr(10) AS md

-- 1: the pipeline and its graphs
UNION ALL SELECT 100, '## 1. The pipeline, and the graphs that live on it' || chr(10) || chr(10)
    || 'The stages as on [the pipeline''s page](how-is/compilation-lowering-pipeline.md#the-whole-top-to-bottom); each rounded box holds the graphs living at that stage, with what was counted and how each reaches our program: live (held in our own process), a file (only as a file rustc wrote), or not reached. A box is green when one of its graphs is held live, amber when the best is a file, red when none is reached.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || string_agg(CASE WHEN c.id NOT IN ('driver', 'front', 'middle', 'back') THEN '    ' || c.nid || '["`**' || c.lab || '**`"]' END, chr(10) ORDER BY c.pos) || chr(10)
    || '    subgraph rustc["`rustc: one process per crate`"]' || chr(10) || '        direction TB' || chr(10)
    || string_agg(CASE WHEN c.id IN ('driver', 'front', 'middle', 'back') THEN '        ' || c.nid || '["`**' || c.lab || '**`"]' END, chr(10) ORDER BY c.pos) || chr(10)
    || '    end' || chr(10)
    || string_agg(CASE WHEN nx.nid IS NOT NULL THEN '    ' || c.nid || ' -- "`' || nx.inlab || '`" --> ' || nx.nid END, chr(10) ORDER BY c.pos) || chr(10)
    || '    beside["`**' || (SELECT lab FROM top WHERE id = 'beside') || '**`"]' || chr(10)
    || '    build -. "`cargo metadata`" .-> beside' || chr(10)
    || (SELECT string_agg('    g_' || replace(top_id, '-', '_') || '("`' || lines || '`")' || chr(10) || '    ' || replace(top_id, '-', '_') || ' -.-> g_' || replace(top_id, '-', '_'), chr(10) ORDER BY first_pos)
          FROM (SELECT top_id, min(pos) AS first_pos,
                       string_agg('**' || glab || '**: ' || counted || ', ' || CASE cls WHEN 'live' THEN 'live' WHEN 'file' THEN 'a file' ELSE 'not reached' END, '<br/>' ORDER BY pos) AS lines
                  FROM g GROUP BY top_id)) || chr(10)
    || '    classDef stage fill:#e8eef8,stroke:#33518a,color:#000' || chr(10)
    || '    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000' || chr(10)
    || '    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000' || chr(10)
    || '    class ' || string_agg(c.nid, ',' ORDER BY c.pos) || ',beside stage' || chr(10)
    || (SELECT string_agg('    class ' || ids || ' ' || best, chr(10) ORDER BY best) FROM (
          SELECT best, string_agg('g_' || replace(top_id, '-', '_'), ',' ORDER BY top_id) AS ids FROM (
            SELECT top_id, CASE WHEN bool_or(cls = 'live') THEN 'live' WHEN bool_or(cls = 'file') THEN 'file' ELSE 'none' END AS best FROM g GROUP BY top_id)
          GROUP BY best)) || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the program''s own graph - definitions and what each uses - is made at name resolution, and only rust-analyzer''s is held live on stable Rust; rustc''s graphs below need rustc''s own crates (rustc-dev); LLVM''s and the linker''s reach us as files.*' || chr(10)
    FROM chain c LEFT JOIN chain nx ON nx.n = c.n + 1

-- 2: the graphs at a glance
UNION ALL SELECT 200, '## 2. The graphs at a glance' || chr(10) || chr(10)
    || 'Entry is how a Rust program reaches the graph: **stable** (any Rust), **crate** (a published crate linked in, on stable), **nightly**, **rustc-dev** (rustc''s own crates, compiled against with `RUSTC_BOOTSTRAP=1` or a nightly), **file** (only as a file written out), **none**. Counted on grenudi/rust-ide-one, 8,336 lines of ours.' || chr(10) || chr(10)
    || '| Stage | Graph | What holds it | Goes in | Comes out | Entry | Held | Cost to take in | Counted |' || chr(10)
    || '|---|---|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| [' || t.name || '](how-is/compilation-lowering-pipeline.md#' || t.anchor || ') | **' || g.name || '** - ' || replace(g.graph, '|', '/') || ' | ' || replace(g.holds, '|', '/')
        || ' | ' || replace(g.goes_in, '|', '/') || ' | ' || replace(g.comes_out, '|', '/') || ' | ' || g.entry || ' | ' || g.held || ' | ' || replace(g.cost, '|', '/') || ' | ' || g.counted || ' |', chr(10) ORDER BY g.pos) || chr(10)
    FROM g JOIN top t ON t.id = g.top_id

-- 3: each stage with graphs, its steps drawn with the graphs at their step
UNION ALL SELECT 300, '## 3. Stage by stage: where each graph sits, and how to hold it' || chr(10) || chr(10)
    || 'Each stage''s steps as on the pipeline''s page, with the graphs hung on the step that makes them.' || chr(10)
UNION ALL SELECT 300 + t.n * 10, '### ' || t.name || chr(10) || chr(10)
    || 'What lives and happens at each step: [' || t.name || '](how-is/compilation-lowering-pipeline.md#' || t.anchor || ').' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    in_' || t.nid || '(["`' || t.inlab || '`"])' || chr(10)
    || coalesce(string_agg('    ' || s.nid || '["`**' || s.lab || '**`"]', chr(10) ORDER BY s.pos) || chr(10), '')
    || coalesce(string_agg(CASE WHEN s.flow = 'next' AND s.prev_nid IS NULL THEN '    in_' || t.nid || ' --> ' || s.nid
                                WHEN s.flow = 'next' THEN '    ' || s.prev_nid || ' --> ' || s.nid END, chr(10) ORDER BY s.pos) || chr(10), '')
    || coalesce(string_agg(CASE WHEN s.flow = 'under' THEN '    in_' || t.nid || ' -.-> ' || s.nid END, chr(10) ORDER BY s.pos) || chr(10), '')
    || (SELECT string_agg('    ' || gid || '{{"`' || glab || '<br/>' || entry || ', ' || counted || '`"}}' || chr(10)
                          || '    ' || CASE WHEN step_nid = t.nid THEN 'in_' || t.nid ELSE step_nid END || ' -.- ' || gid, chr(10) ORDER BY pos) FROM g WHERE g.top_id = t.id) || chr(10)
    || '    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    classDef file fill:#fbe7c0,stroke:#a07a1c,color:#000' || chr(10)
    || '    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000' || chr(10)
    || (SELECT string_agg('    class ' || ids || ' ' || cls, chr(10) ORDER BY cls) FROM (SELECT cls, string_agg(gid, ',' ORDER BY pos) AS ids FROM g WHERE g.top_id = t.id GROUP BY cls)) || chr(10)
    || '```' || chr(10) || chr(10)
    || (SELECT string_agg('**' || name || '.** ' || graph || chr(10) || chr(10) || '*How a Rust program reaches it* (' || entry || ', ' || held || '): ' || how || '. *Cost to take in:* ' || cost || '. *Counted:* ' || counted || coalesce(' - ' || observed_from, '') || coalesce(', ' || CAST(observed_on AS VARCHAR), '') || '.', chr(10) || chr(10) ORDER BY pos) FROM g WHERE g.top_id = t.id) || chr(10)
    FROM top t LEFT JOIN sub s ON s.parent = t.id
    WHERE t.id IN (SELECT top_id FROM g)
    GROUP BY t.n, t.id, t.nid, t.name, t.anchor, t.inlab

-- 4: the rhizome's graph across the chain
UNION ALL SELECT 400, '## 4. The rhizome''s graph is smeared across the chain' || chr(10) || chr(10)
    || 'The rhizome needs three things of a graph: its nodes and edges (definitions, and which uses which), an identity per node (a fingerprint of its structure and of what it uses), and a store of built results per node. Each lives at a different place, or nowhere; a definition''s path is what names one thing at every stage.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    subgraph need["`What the rhizome needs`"]' || chr(10) || '        direction LR' || chr(10)
    || '        n1["`**nodes and edges**<br/>definitions, and which uses which`"]' || chr(10)
    || '        n2["`**identity**<br/>a fingerprint of structure and of what it uses`"]' || chr(10)
    || '        n3["`**built results per node**<br/>kept by fingerprint`"]' || chr(10)
    || '    end' || chr(10)
    || '    ra{{"`' || (SELECT glab || '<br/>' || counted FROM g WHERE id = 'ra-reference-graph') || '`"}}' || chr(10)
    || '    rr{{"`' || (SELECT glab FROM g WHERE id = 'rustc-name-resolution') || '<br/>rustc-dev`"}}' || chr(10)
    || '    fp["`**ours to make**: over rust-analyzer''s body of each definition<br/>every hash along the chain keeps names`"]' || chr(10)
    || '    cache["`**per crate today**: cargo''s fingerprint, rustc''s incremental cache inside one crate<br/>per definition: ours, later`"]' || chr(10)
    || '    n1 --> ra' || chr(10) || '    n1 -.-> rr' || chr(10) || '    n2 --> fp' || chr(10) || '    n3 --> cache' || chr(10)
    || '    subgraph join["`One thing, named at each stage by its path`"]' || chr(10) || '        direction LR' || chr(10)
    || '        j1["`rust-analyzer''s definition`"] --- j2["`rustc''s DefPath and DefPathHash`"] --- j3["`the symbol the linker sees, mangled from the path`"]' || chr(10)
    || '    end' || chr(10)
    || '    ra --- j1' || chr(10) || '    cache -.- j3' || chr(10)
    || '    classDef live fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    classDef none fill:#f6d0d0,stroke:#b71c1c,color:#000' || chr(10)
    || '    classDef ours fill:#e8eef8,stroke:#33518a,color:#000' || chr(10)
    || '    class ra live' || chr(10) || '    class rr none' || chr(10) || '    class fp,cache ours' || chr(10)
    || '```' || chr(10)

-- 5: taking the pipeline in
UNION ALL SELECT 500, '## 5. Taking the pipeline into the project' || chr(10) || chr(10)
    || 'What we change comes in as a rhizoid cutting, its crates taken by their own names at a cut tag; what is published comes from crates.io as it is; what we only run is prebuilt; rustc''s own crates come from Arch''s package when the author says so. The counts of what a change rebuilds are in the finding *' || (SELECT brief FROM res WHERE id = 'pipeline-intake-measured') || '*.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    ours["`**our Rust program**<br/>one process: the graph held live`"]' || chr(10)
    || '    subgraph cut["`a rhizoid cutting: what we change`"]' || chr(10) || '        direction LR' || chr(10)
    || '        ra["`grenudi/rust-analyzer at a cut tag<br/>hir, hir-def, ide-db, load-cargo, syntax ...`"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph pub["`crates.io: what we use as it is`"]' || chr(10) || '        direction LR' || chr(10)
    || '        c1["`salsa`"]' || chr(10) || '        c2["`ra-ap-rustc_* (rustc''s own crates, published for rust-analyzer)`"]' || chr(10) || '        c3["`llvm-sys, object, cargo`"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph pre["`prebuilt by Arch: what we only run`"]' || chr(10) || '        direction LR' || chr(10)
    || '        p1["`librustc_driver.so, which rustc is`"]' || chr(10) || '        p2["`libLLVM.so.23.1, which rustc and llvm-sys link`"]' || chr(10)
    || '    end' || chr(10)
    || '    dev["`rustc-dev: rustc''s crates to compile against<br/>Arch package, installed 2026-12-08, kept at rust''s version`"]' || chr(10)
    || '    ra -- "`by tag, or a worktree while we change it (rhizoid use-worktree)`" --> ours' || chr(10)
    || '    pub --> ours' || chr(10) || '    p2 --> ours' || chr(10)
    || '    dev -. "`to hold rustc''s own graphs`" .-> ours' || chr(10) || '    dev -.- p1' || chr(10)
    || '    classDef ourcls fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    classDef wait fill:#f6d0d0,stroke:#b71c1c,color:#000' || chr(10)
    || '    class ours ourcls' || chr(10) || '    class dev wait' || chr(10)
    || '```' || chr(10)

-- 6: the findings
UNION ALL SELECT 600, '## 6. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 600 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 7: the decisions
UNION ALL SELECT 700 + row_number() OVER (ORDER BY d.date, CASE WHEN d.id LIKE '%rhizome%' THEN 0 ELSE 1 END, d.id),
    CASE WHEN d.id LIKE '%rhizome%' THEN '## 7. The decisions' || chr(10) || chr(10) ELSE '' END || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR)
    || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 8: next
UNION ALL SELECT 800, '## 8. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The tests are in [graphs/tests](../../research/graph-in-lowering-chain/2026-12-08/graphs/tests/). Ask: `tad q next --about graph-in-lowering-chain`' || chr(10) FROM steps

-- 9: where it came from
UNION ALL SELECT 900, '## 9. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(replace(tu.text, chr(10), ' '), '<', '&lt;') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*Between his first and second turns the Top relayed his asks back as a list; the second turn quotes it.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 901, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
