-- A program's composition, as one document for any reader: the question in plain words, the answer, the author's
-- thesis drawn beside what survives of it, one Rust function followed through every layer from text to the CPU with
-- the real artifact of each (read from the research's material), the other backends, Rust beside C and Go, the
-- languages by the layer where they join a shared one, what each layer keeps and loses, the systems that made syntax
-- a view, the findings, the decision with what was rejected, the next steps with their proofs, the author's words
-- and every source - each line made from the rows about question a-program-composition. One row per block, in order:
--   tad q a-program-composition --format json | jq -r '.[].md' > docs/composed/a-program-composition.md
WITH
qid AS (SELECT 'a-program-composition' AS id),
da AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
d AS (SELECT * FROM da WHERE amends IS NULL),
di AS (SELECT * FROM da WHERE amends IS NOT NULL),
ipl AS (SELECT p.aspect, p.says FROM plain p JOIN di ON p.about = di.id),
parts AS (SELECT *, 'p_' || replace(id, '-', '_') AS nid FROM idea_parts),
rels AS (SELECT * FROM idea_relations),
sides AS (SELECT * FROM (VALUES ('why', 1, 'Why', 'what it is for and what it asks'), ('what', 2, 'What', 'what it is about'), ('whether', 3, 'Whether', 'what holds it up, what speaks against, what was chosen'), ('how', 4, 'How', 'how it is made so, and known to be so')) AS s(side, pos, label, says)),
itools AS (SELECT * FROM candidates WHERE family = 'idea-model'),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
l AS (SELECT *, replace(id, '-', '_') AS nid FROM layers WHERE toolchain LIKE 'rustc-%' OR toolchain = 'linux'),
main AS (SELECT * FROM l WHERE toolchain IN ('rustc-llvm', 'linux')),
ex AS (SELECT filename, string_split(rtrim(content, chr(10)), chr(10)) AS lines, rtrim(content, chr(10)) AS content FROM read_text('research/a-program-composition/2026-12-07/*/*')),
cstages AS (SELECT * FROM (VALUES
        ('front', 1, 'Front end - rustc''s own', 'text to a checked, typed program'),
        ('middle', 2, 'Middle - Rust''s own IR', 'control flow, borrows, rustc''s optimisations'),
        ('back', 3, 'Back end - LLVM, shared with other languages', 'IR, passes, instruction selection, machine code'),
        ('object', 4, 'Object', 'bytes with holes'),
        ('link', 5, 'Link', 'one file'),
        ('load', 6, 'Load - the kernel and ld.so', 'the file made a process'),
        ('run', 7, 'Run', 'the CPU')) AS s(stage, pos, label, says)),
revv AS (SELECT * FROM (VALUES ('yes', 1, 'exactly'), ('partly', 2, 'a readable program, not the one written'), ('no', 3, 'no')) AS r(reverse, pos, label)),
langs AS (SELECT * FROM languages),
joins AS (SELECT * FROM (VALUES
        ('llvm-ir', 1, 'LLVM IR', 'the same typed SSA IR, the same passes and targets'),
        ('mlir', 2, 'MLIR, then LLVM IR', 'a dialect of its own above LLVM IR - one IR is not enough'),
        ('gcc', 3, 'GCC: GENERIC and GIMPLE', 'GCC''s middle and back end'),
        ('bytecode', 4, 'A VM''s bytecode', 'JVM or CLR, then a JIT'),
        ('wasm', 5, 'WebAssembly', 'a portable format, then an engine'),
        ('none', 6, 'Its own backend', 'no shared layer below the language')) AS j(joins_at, pos, label, says)),
tools AS (SELECT * FROM candidates WHERE (views IS NOT NULL OR id = 'rustc-public') AND family <> 'idea-model'),
viewsv AS (SELECT * FROM (VALUES
        ('round-trip', 1, 'Round-trip', 'two or more syntaxes, each printed and parsed back into one structure'),
        ('one-way', 2, 'One-way', 'many surfaces lowered into one core; nothing prints it back as another'),
        ('one', 3, 'One surface, kept exact', 'a lossless tree, or names kept beside the structure'),
        ('read-only', 4, 'Read-only, across languages', 'one structure read for analysis; nobody edits back through it')) AS v(views, pos, label, says)),
rul AS (SELECT * FROM rulings WHERE question = (SELECT id FROM qid)),
res AS (SELECT *, row_number() OVER (ORDER BY CASE id WHEN 'rust-to-bytes-followed' THEN 1 WHEN 'languages-by-where-they-join' THEN 2 WHEN 'the-front-end-thesis-tested' THEN 3 WHEN 'syntax-as-a-view-systems' THEN 4 WHEN 'ideas-as-structure-systems' THEN 5 WHEN 'the-parts-of-an-idea' THEN 6 ELSE 7 END, id) AS pos
          FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(x) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS x FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM l WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM languages WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM tools WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM itools WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM idea_parts WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM idea_relations WHERE sources IS NOT NULL)),
ord_of AS (SELECT * FROM (VALUES (1, 'skin-round-trip-measured'), (2, 'layer-views-asked-of-rustc'), (3, 'rustc-public-read-on-stable'), (4, 'other-backends-run'), (5, 'ideas-encoded-measured'), (6, 'realised-by-rust-checked'), (7, 'idea-gaps-proposed-to-idealkb')) AS o(n, item)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), coalesce((SELECT n FROM ord_of WHERE item = backlog.id), 99), opened, id) AS pos FROM backlog
           WHERE status IN ('open', 'in-progress') AND (about = (SELECT id FROM qid) OR id IN (SELECT tracked_by FROM da)))

SELECT 0 AS ord, '# A program''s composition' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q a-program-composition`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM l) || ' layers, ' || (SELECT count(*) FROM langs) || ' languages, '
    || (SELECT count(*) FROM tools) || ' entries of systems that made syntax a view (some name a family), ' || (SELECT count(*) FROM cited) || ' sources, each read on the day it names; every code block is the real output of a run kept in [the material](../../research/a-program-composition/2026-12-07/). '
    || 'It is the pair of [a program''s surface](a-programs-surface.md) - how a program meets others, where this is how it is made - and builds on [a Lisp for one](lisp.md).*' || chr(10) AS md

-- 1: the thesis drawn
UNION ALL SELECT 100, '## 1. The thesis, and what survives of it' || chr(10) || chr(10)
    || 'The author''s picture: languages are front ends that lower into the same structures, so the syntax a person sees could be switched like a theme while the program stays one. Left, as he drew it; right, what holds after one program was followed down and thirty systems were read.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph thesis["The thesis"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        a1["Lisp-like view"] & a2["Rust-like view"] & a3["Haskell-like view"] <--> core1[("one coherent structure,<br/>shared by every language")]' || chr(10)
    || '        core1 --> be1["shared backend<br/>LLVM"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph kept["What survives"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        s1["skins: Lisp-like, Rust-like notation"] <-->|"print + parse,<br/>round-trip law"| top[("lossless syntax tree<br/>+ semantic model<br/>one semantics: Rust''s")]' || chr(10)
    || '        top --> mid["HIR, THIR, MIR<br/>Rust''s own meaning"]' || chr(10)
    || '        mid --> low[("LLVM IR - shared,<br/>C and Rust the same here")]' || chr(10)
    || '        low --> bytes["machine code"]' || chr(10)
    || '        bytes -. "decompilers: C,<br/>never the program" .-> low' || chr(10)
    || '        hs["Haskell-like meaning:<br/>laziness, purity"] -. "another language,<br/>not a view" .-> x(("✗"))' || chr(10)
    || '    end' || chr(10)
    || '    thesis ==>|"tested on 21 layers,<br/>18 languages, 30 systems"| kept' || chr(10)
    || '    classDef broke fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    classDef shared fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    class core1,hs,x broke' || chr(10) || '    class top,s1 new' || chr(10) || '    class low,be1 shared' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the shared structure is real (green) but sits low, below names, types and ownership; the red one - a single structure under different semantics - is where the thesis breaks. Views live at the top (blue), over one semantics, where nothing has been lost yet.*' || chr(10)

-- 2: the pipeline drawn
UNION ALL SELECT 200, '## 2. From text to the CPU: one function, every layer' || chr(10) || chr(10)
    || 'One small program - `sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() }` called on `vec![1, 2, 3, 4]`, exit status 30 - compiled on the author''s machine and printed at every layer. Each box is a layer; its colour says whether the layer above can be had back from it.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || (SELECT string_agg('    subgraph st_' || st.stage || '["' || st.label || '"]' || chr(10) || '        direction LR' || chr(10)
            || (SELECT string_agg('        ' || m.nid || '["' || m.pos || '. ' || m.name || '"]', chr(10) ORDER BY m.pos) FROM main m WHERE m.stage = st.stage) || chr(10) || '    end', chr(10) ORDER BY st.pos) FROM cstages st) || chr(10)
    || (SELECT string_agg('    ' || a.nid || ' --> ' || b.nid, chr(10) ORDER BY a.pos) FROM (SELECT *, row_number() OVER (ORDER BY pos) AS k FROM main WHERE id <> 'llvm-globalisel') a JOIN (SELECT *, row_number() OVER (ORDER BY pos) AS k FROM main WHERE id <> 'llvm-globalisel') b ON b.k = a.k + 1) || chr(10)
    || '    llvm_ir_optimised -. "or, the default on AArch64 at -O0" .-> llvm_globalisel -.-> llvm_machineinstr' || chr(10)
    || (SELECT string_agg('    ' || x.nid || '["' || x.name || '<br/><i>not run here</i>"]' || chr(10) || '    rust_mir_optimised -.-> ' || x.nid || ' -.-> elf_object', chr(10) ORDER BY x.toolchain) FROM l x WHERE x.toolchain NOT IN ('rustc-llvm', 'linux')) || chr(10)
    || '    classDef yes fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    classDef partly fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    classDef no fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || (SELECT string_agg('    class ' || ids || ' ' || reverse, chr(10) ORDER BY '    class ' || ids || ' ' || reverse) FROM (SELECT reverse, string_agg(nid, ',' ORDER BY pos) AS ids FROM l GROUP BY reverse)) || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: green gives the program back exactly, amber gives a readable program but not the one written, red gives nothing back. Only the text itself is green. Red first appears at macro expansion - what was written as a macro cannot be had back - and holds from the hand-over to LLVM down to machine code; the object file and below are amber again only because a disassembler reads instructions back. GlobalISel (dashed) is the other way to select instructions; x86 takes the SelectionDAG.*' || chr(10) || chr(10)
    || '| # | Layer | What it looks like for this function | Made and shown by | Defined in | Back up? |' || chr(10)
    || '|---|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| ' || m.pos || ' | **' || m.name || '** | ' || replace(replace(m.form, '|', '\|'), '<', '&lt;') || ' | ' || replace(replace(m.performed_by, '|', '\|'), '<', '&lt;') || ' | ' || replace(m.defined_in, '|', '\|') || ' | ' || m.reverse || ' |', chr(10) ORDER BY m.pos) FROM main m) || chr(10) || chr(10)
    || 'Ask: `tad q layers` (`--stage S`, `--toolchain T`)' || chr(10)

UNION ALL SELECT 210 + m.pos, '<details><summary><b>' || m.pos || '. ' || m.name || '</b> - ' || m.defined || '</summary>' || chr(10) || chr(10)
    || '*Made by:* `' || m.performed_by || '`. *Defined in:* ' || m.defined_in || '.' || chr(10) || chr(10)
    || coalesce('*Keeps:* ' || m.keeps || '. ', '') || coalesce('*Loses:* ' || m.loses || '. ', '') || '*Back up:* ' || (SELECT r.label FROM revv r WHERE r.reverse = m.reverse) || '.' || chr(10) || chr(10)
    || coalesce('```' || CASE WHEN m.excerpt LIKE '%.rs' THEN 'rust' WHEN m.excerpt LIKE '%.ll' THEN 'llvm' WHEN m.excerpt LIKE '%.s' THEN 'asm' ELSE 'text' END || chr(10)
        || array_to_string(list_slice(e.lines, 1, 40), chr(10)) || chr(10) || '```' || chr(10) || chr(10)
        || '*The first ' || least(40, len(e.lines)) || ' of ' || len(e.lines)
        || ' lines of [' || regexp_extract(m.excerpt, '[^/]+$') || '](../../' || m.excerpt || ').* ', '')
    || '*Seen on:* ' || coalesce(m.observed, 'not said') || '. Ask: `tad q row --id ' || m.id || '`' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM main m LEFT JOIN ex e ON e.filename = m.excerpt

-- 3: the other backends
UNION ALL SELECT 300, '## 3. The other backends' || chr(10) || chr(10)
    || 'rustc''s back end is a seam: after monomorphic MIR, `rustc_codegen_ssa` hands the program to a backend crate. LLVM is the default; two others exist.' || chr(10) || chr(10)
    || '| Backend | What it does | Defined in | Made by | Gains, loses | Seen |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || x.name || '** | ' || x.defined || ' | ' || x.defined_in || ' | `' || x.performed_by || '` | ' || coalesce(x.loses, '') || ' | ' || coalesce(x.observed, '') || ' |', chr(10) ORDER BY x.toolchain) || chr(10)
    FROM l x WHERE x.toolchain IN ('rustc-cranelift', 'rustc-gcc')

-- 4: beside C and Go
UNION ALL SELECT 400, '## 4. The same function in C and in Go' || chr(10) || chr(10)
    || 'The same loop written in C (clang -O2) and in Go (go build), on the same machine the same day. C goes through LLVM like Rust; Go has its own compiler all the way down.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    rs["Rust<br/>sum.rs"] --> mir["HIR, THIR, MIR"] --> ir[("LLVM IR<br/>mul &lt;4 x i32&gt;<br/>vector.reduce.add")]' || chr(10)
    || '    c["C<br/>sum.c"] --> cast["Clang AST"] --> ir' || chr(10)
    || '    ir --> x86a["x86: pmuludq, paddd<br/>4 numbers per step"]' || chr(10)
    || '    go["Go<br/>sum.go"] --> gossa["types2, IR,<br/>SSA: 26 phases"] --> x86b["x86: imull<br/>1 number per step"]' || chr(10)
    || '    classDef shared fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    class ir shared' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: from LLVM IR down, nothing tells the Rust from the C - the shared structure of the thesis, measured. Go never joins it, and does not vectorise the loop.*' || chr(10) || chr(10)
    || '<details><summary>C''s LLVM IR, beside Rust''s in layer 10</summary>' || chr(10) || chr(10) || '```llvm' || chr(10)
    || (SELECT content FROM ex WHERE filename = 'research/a-program-composition/2026-12-07/beside/sum-c-llvm-ir.ll') || chr(10) || '```' || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '<details><summary>Go''s machine code, from its own assembler</summary>' || chr(10) || chr(10) || '```text' || chr(10)
    || (SELECT content FROM ex WHERE filename = 'research/a-program-composition/2026-12-07/beside/go-loop.txt') || chr(10) || '```' || chr(10) || chr(10) || '</details>' || chr(10)

-- 5: the map of languages
UNION ALL SELECT 500, '## 5. Languages by the layer where they join a shared one' || chr(10) || chr(10)
    || 'Every language keeps its own front layers; the question is where it hands over, and to what. ' || (SELECT count(*) FROM langs) || ' languages and backends, each to the first layer it shares.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || (SELECT string_agg('    j_' || replace(j.joins_at, '-', '_') || '[("' || j.label || '")]', chr(10) ORDER BY j.pos) FROM joins j) || chr(10)
    || (SELECT string_agg('    ' || replace(g.id, '-', '_') || '["' || replace(g.name, '"', '') || '"] --> j_' || replace(g.joins_at, '-', '_'), chr(10) ORDER BY g.joins_at, g.id) FROM langs g) || chr(10)
    || '    j_mlir --> j_llvm_ir' || chr(10)
    || '    classDef join fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    classDef own fill:#f3f4f6,stroke:#6b7280,color:#111827' || chr(10)
    || '    class ' || (SELECT string_agg('j_' || replace(joins_at, '-', '_'), ',' ORDER BY 'j_' || replace(joins_at, '-', '_')) FROM joins WHERE joins_at <> 'none') || ' join' || chr(10)
    || '    class j_none own' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: most compiled languages now meet at LLVM IR; the ones that stay out (Go, GHC, OCaml, Cranelift) do it for compile speed or for a runtime LLVM cannot express; and the newest arrivals (Flang, ClangIR) put a layer of their own on top, because LLVM IR alone lost what they needed.*' || chr(10) || chr(10)
    || 'Ask: `tad q languages` (`--joins-at J`)' || chr(10)

UNION ALL SELECT 500 + j.pos, '<details><summary><b>' || j.label || '</b> (' || count(g.id) || ') - ' || j.says || '</summary>' || chr(10) || chr(10)
    || '| Language | Its own layers | Backends | Why | Gains | Loses | State |' || chr(10) || '|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || g.name || '** | ' || replace(g.front_irs, '|', '/') || ' | ' || replace(g.backends, '|', '/') || ' | ' || replace(coalesce(g.why, ''), '|', '/')
        || ' | ' || replace(replace(coalesce(g.gains, ''), '|', '/'), '<', '&lt;') || ' | ' || replace(coalesce(g.loses, ''), '|', '/') || ' | ' || replace(coalesce(g.state, ''), '|', '/') || ' |', chr(10) ORDER BY g.name) || chr(10) || chr(10)
    || '</details>' || chr(10)
    FROM joins j JOIN langs g ON g.joins_at = j.joins_at GROUP BY j.pos, j.label, j.says

-- 6: the thesis tested
UNION ALL SELECT 600, '## 6. What each layer keeps, and whether it reverses' || chr(10) || chr(10)
    || '**' || r.brief || '**' || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || '| Layer | Keeps | Loses | Back up? |' || chr(10) || '|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| ' || m.pos || '. ' || m.name || ' | ' || replace(coalesce(m.keeps, ''), '|', '/') || ' | ' || replace(coalesce(m.loses, ''), '|', '/') || ' | ' || m.reverse || ' |', chr(10) ORDER BY m.pos) FROM main m) || chr(10) || chr(10)
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10)
    FROM research r WHERE r.id = 'the-front-end-thesis-tested'

-- 7: syntax as a view
UNION ALL SELECT 700, '## 7. Who made syntax a view, and how far it goes back' || chr(10) || chr(10)
    || 'Rows: how a system''s views go back into its one structure. Each row names its systems and carries the ruling on its whole group.' || chr(10) || chr(10)
    || '| How the views go | Systems | Ruling |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| **' || v.label || '** - ' || v.says || ' | ' || coalesce((SELECT string_agg(c.name, ' · ' ORDER BY c.name) FROM tools c WHERE c.views = v.views), '-')
        || ' | **' || coalesce((SELECT r.stance FROM rul r WHERE r.dimension = 'views' AND r.value = v.views), '-') || '**: ' || replace(coalesce((SELECT r.why FROM rul r WHERE r.dimension = 'views' AND r.value = v.views), ''), '|', '/') || ' |', chr(10) ORDER BY v.pos) || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    idea(["one program, many syntaxes"])' || chr(10)
    || '    idea --> p1["a second syntax over one AST<br/><i>Reason, camlp5, Scala 3, Lean</i><br/>proven"]' || chr(10)
    || '    idea --> p2["names and layout as metadata<br/><i>Unison, Lamdu</i><br/>proven"]' || chr(10)
    || '    idea --> p3["projection over a typed model<br/><i>MPS, Hazel, Enso</i><br/>proven, off text"]' || chr(10)
    || '    idea --> p4["exact text to tree to text<br/><i>Roslyn, rowan, tree-sitter</i><br/>proven"]' || chr(10)
    || '    idea --> p5["one structure under<br/>different semantics<br/><i>Intentional, Isomorf, UAST</i>"]' || chr(10)
    || '    p5 --> stop["never shown;<br/>shared trees stayed read-only"]' || chr(10)
    || '    classDef ok fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10) || '    classDef broke fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    class p1,p2,p3,p4 ok' || chr(10) || '    class p5,stop broke' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: every proven branch is over one semantics. The branch the author drew - Rust-, Haskell- and Lisp-like views of one program - is the red one.*' || chr(10) || chr(10)
    || 'Ask: `tad q candidates --family syntax-view`, `tad q rulings --question a-program-composition`' || chr(10)
    FROM viewsv v

UNION ALL SELECT 700 + v.pos, '<details><summary><b>' || v.label || '</b> (' || count(c.id) || ')</summary>' || chr(10) || chr(10)
    || '| Name | The one structure | What it shows | Where it stopped, or what was learned | Stance |' || chr(10)
    || '|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN c.home IS NOT NULL THEN '[' || c.name || '](' || c.home || ')' ELSE c.name END
        || ' | ' || replace(coalesce(c.holds, ''), '|', '/') || ' | ' || replace(c.types, '|', '/')
        || ' | ' || replace(coalesce(c.broke, ''), '|', '/') || ' | **' || c.stance || '** ' || replace(coalesce(c.why, ''), '|', '/') || ' |', chr(10) ORDER BY c.name) || chr(10) || chr(10)
    || '</details>' || chr(10)
    FROM viewsv v JOIN tools c ON c.views = v.views GROUP BY v.pos, v.label

-- 8: the idea layers
UNION ALL SELECT 800, '## 8. Above the text: the idea layers' || chr(10) || chr(10)
    || (SELECT says FROM ipl WHERE aspect = 'plainly') || chr(10) || chr(10)
    || 'The parts and their relations, as the traditions name them. Colour says whether this base already holds a part as a row of its own (green), only inside other records'' text (amber), or nowhere (red); a solid edge is carried by a field that links two rows, a dashed one only in text or not at all.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || (SELECT string_agg('    subgraph s_' || sd.side || '["' || sd.label || ' - ' || sd.says || '"]' || chr(10) || '        direction TB' || chr(10)
            || (SELECT string_agg('        ' || p.nid || '["' || p.name || '"]', chr(10) ORDER BY p.pos) FROM parts p WHERE p.side = sd.side) || chr(10) || '    end', chr(10) ORDER BY sd.pos) FROM sides sd) || chr(10)
    || '    p_code[["code: the lossless tree"]]' || chr(10) || '    p_bytes[["bytes: 21 layers down"]]' || chr(10)
    || (SELECT string_agg('    p_' || replace(r.from_part, '-', '_') || CASE WHEN r.held = 'yes' THEN ' -->|"' ELSE ' -.->|"' END || r.relation || '"| p_' || replace(r.to_part, '-', '_'), chr(10) ORDER BY r.id) FROM rels r) || chr(10)
    || '    classDef yes fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    classDef partly fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    classDef no fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || (SELECT string_agg('    class ' || ids || ' ' || held, chr(10) ORDER BY '    class ' || ids || ' ' || held) FROM (SELECT held, string_agg(nid, ',' ORDER BY pos) AS ids FROM parts GROUP BY held)) || chr(10)
    || '    linkStyle ' || (SELECT string_agg(CAST(k - 1 AS VARCHAR), ',' ORDER BY k) FROM (SELECT id, held, row_number() OVER (ORDER BY id) AS k FROM rels) WHERE held = 'no') || ' stroke:#b91c1c,stroke-width:2px' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: ' || (SELECT count(*) FROM parts WHERE held = 'yes') || ' of ' || (SELECT count(*) FROM parts) || ' parts are rows here already, ' || (SELECT count(*) FROM parts WHERE held = 'partly') || ' live inside other records'' text, ' || (SELECT count(*) FROM parts WHERE held = 'no') || ' nowhere (' || (SELECT string_agg(lower(name), '; ' ORDER BY pos) FROM parts WHERE held = 'no') || '). '
    || (SELECT count(*) FROM rels WHERE held = 'yes') || ' of ' || (SELECT count(*) FROM rels) || ' relations are carried by a field. The red edges into code are the gap that matters most: nothing links an idea down to what realises it.*' || chr(10) || chr(10)
    || 'Ask: `tad q idea-parts` (`--held yes|partly|no`), `tad q idea-relations`' || chr(10)

UNION ALL SELECT 800 + sd.pos, '<details><summary><b>' || sd.label || '</b> (' || count(p.id) || ') - ' || sd.says || '</summary>' || chr(10) || chr(10)
    || '| Part | What it is | Named by | In this research | Held here | |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || p.name || '** | ' || replace(p.defined, '|', '/') || ' | ' || replace(p.named_by, '|', '/') || ' | ' || replace(coalesce(p.example, ''), '|', '/')
        || ' | ' || replace(coalesce(p.held_in, '-'), '|', '/') || ' | ' || p.held || ' |', chr(10) ORDER BY p.pos) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sides sd JOIN parts p ON p.side = sd.side GROUP BY sd.pos, sd.label, sd.says

UNION ALL SELECT 805, '<details><summary><b>The ' || count(*) || ' relations</b>, each with who names it and the field that carries it here</summary>' || chr(10) || chr(10)
    || '| From | Relation | To | Named by | Carried by | Held |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || r.from_part || ' | **' || r.relation || '** | ' || r.to_part || ' | ' || replace(replace(r.named_by, '|', '/'), '\', '') || ' | ' || replace(coalesce(r.held_in, '-'), '|', '/') || ' | ' || r.held || ' |', chr(10) ORDER BY r.from_part, r.relation) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM rels r

UNION ALL SELECT 810, '### Who held ideas as structure' || chr(10) || chr(10)
    || '| System | The structure it holds | Where it stopped, or what was learned | Stance |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN c.home IS NOT NULL THEN '[' || c.name || '](' || c.home || ')' ELSE c.name END || ' | ' || replace(coalesce(c.holds, ''), '|', '/') || ' - ' || replace(c.types, '|', '/')
        || ' | ' || replace(coalesce(c.broke, ''), '|', '/') || ' | **' || c.stance || '** ' || replace(coalesce(c.why, ''), '|', '/') || ' |', chr(10) ORDER BY c.stance, c.name) || chr(10) || chr(10)
    || '*What to see: reasoning, goals and meaning are all modelled apart from words somewhere; only the Lean blueprints carry an idea down to code and let the machine check the link.* Ask: `tad q candidates --family idea-model`' || chr(10)
    FROM itools c

UNION ALL SELECT 820, '### This research, as an idea graph' || chr(10) || chr(10)
    || 'The same idea as the prose of this page, drawn from the rows alone - turns, the question, research, decisions, backlog, tests - with no sentence re-read. The prose is one rendering; this is another.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    q(("question:<br/>' || (SELECT id FROM qid) || '"))' || chr(10)
    || (SELECT string_agg('    t_' || replace(t.id, '-', '_') || '[/"the author, ' || substr(CAST(t."at" AS VARCHAR), 12, 5) || '"/] -->|asks| q', chr(10) ORDER BY t."at") FROM turns t WHERE t.about = (SELECT id FROM qid)) || chr(10)
    || coalesce((SELECT string_agg('    t_' || replace(t.after, '-', '_') || ' -.->|then| t_' || replace(t.id, '-', '_'), chr(10) ORDER BY '    t_' || replace(t.after, '-', '_') || ' -.->|then| t_' || replace(t.id, '-', '_')) FROM turns t WHERE t.about = (SELECT id FROM qid) AND t.after IS NOT NULL), '') || chr(10)
    || (SELECT string_agg('    r_' || replace(r.id, '-', '_') || '["research:<br/>' || replace(r.id, '-', ' ') || '"] -->|evidence for| q', chr(10) ORDER BY r.pos) FROM res r) || chr(10)
    || (SELECT string_agg('    r_' || replace(x.research, '-', '_') || ' ==>|supports| d_' || replace(x.id, '-', '_'), chr(10) ORDER BY '    r_' || replace(x.research, '-', '_') || ' ==>|supports| d_' || replace(x.id, '-', '_')) FROM da x WHERE x.research IS NOT NULL) || chr(10)
    || (SELECT string_agg('    d_' || replace(x.id, '-', '_') || '{{"decision:<br/>' || replace(substr(x.id, 12), '-', ' ') || '"}}', chr(10) ORDER BY '    d_' || replace(x.id, '-', '_') || '{{"decision:<br/>' || replace(substr(x.id, 12), '-', ' ') || '"}}') FROM da x) || chr(10)
    || coalesce((SELECT string_agg('    d_' || replace(x.id, '-', '_') || ' -->|amends| d_' || replace(x.amends, '-', '_'), chr(10) ORDER BY '    d_' || replace(x.id, '-', '_') || ' -->|amends| d_' || replace(x.amends, '-', '_')) FROM da x WHERE x.amends IS NOT NULL), '') || chr(10)
    || coalesce((SELECT '    d_' || replace(answered_by, '-', '_') || ' ==>|answers| q' FROM questions WHERE id = (SELECT id FROM qid) AND answered_by IS NOT NULL), '') || chr(10)
    || (SELECT string_agg('    d_' || replace(x.id, '-', '_') || ' -->|carried out by| b_' || replace(x.tracked_by, '-', '_'), chr(10) ORDER BY '    d_' || replace(x.id, '-', '_') || ' -->|carried out by| b_' || replace(x.tracked_by, '-', '_')) FROM da x WHERE x.tracked_by IS NOT NULL) || chr(10)
    || (SELECT string_agg('    b_' || replace(st.id, '-', '_') || '["work:<br/>' || replace(st.id, '-', ' ') || '"]', chr(10) ORDER BY st.pos) FROM steps st) || chr(10)
    || coalesce((SELECT string_agg('    b_' || replace(trim(b), '-', '_') || ' -.->|before| b_' || replace(st.id, '-', '_'), chr(10) ORDER BY '    b_' || replace(trim(b), '-', '_') || ' -.->|before| b_' || replace(st.id, '-', '_')) FROM steps st, unnest(string_split(st.blocked_by, ',')) AS u(b) WHERE st.blocked_by IS NOT NULL), '') || chr(10)
    || coalesce((SELECT string_agg('    b_' || replace(st.id, '-', '_') || ' -->|proved by| f_' || replace(regexp_extract(st.proof, '([a-z_]+)\.rs', 1), '-', '_') || '[["test:<br/>' || regexp_extract(st.proof, '([a-z_]+\.rs)', 1) || '"]]', chr(10) ORDER BY '    b_' || replace(st.id, '-', '_') || ' -->|proved by| f_' || replace(regexp_extract(st.proof, '([a-z_]+)\.rs', 1), '-', '_') || '[["test:<br/>' || regexp_extract(st.proof, '([a-z_]+\.rs)', 1) || '"]]') FROM steps st WHERE st.proof LIKE '%.rs%'), '') || chr(10)
    || '    classDef dec fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    classDef tst fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    class ' || (SELECT string_agg('d_' || replace(id, '-', '_'), ',' ORDER BY 'd_' || replace(id, '-', '_')) FROM da) || ' dec' || chr(10)
    || coalesce('    class ' || (SELECT string_agg('f_' || regexp_extract(proof, '([a-z_]+)\.rs', 1), ',' ORDER BY 'f_' || regexp_extract(proof, '([a-z_]+)\.rs', 1)) FROM steps WHERE proof LIKE '%.rs%') || ' tst' || chr(10), '')
    || '```' || chr(10) || chr(10)
    || '*What to see: every edge here is a field of a row (turns.about and after, decisions.research, amends and tracked_by, questions.answered_by, backlog.blocked_by and proof). The red tests fail today - the leaves still to be realised.*' || chr(10)

-- 9: from idea to bytes
UNION ALL SELECT 900, '## 9. From idea to bytes, in one drawing' || chr(10) || chr(10)
    || 'Every layer this research found, from the idea down to the CPU, with the relations between them. It can be drawn honestly only with its seams marked: the step from idea to code is made by people and is held nowhere today; the steps from code to bytes are computed; and the reasons do not travel below the source text.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    subgraph idea["The idea - its parts and relations (tad rows)"]' || chr(10) || '        direction LR' || chr(10)
    || (SELECT string_agg('        i_' || sd.side || '["<b>' || sd.label || '</b><br/>' || (SELECT string_agg(lower(p.name), '<br/>' ORDER BY p.pos) FROM parts p WHERE p.side = sd.side) || '"]', chr(10) ORDER BY sd.pos) FROM sides sd) || chr(10)
    || '        i_why -->|asks for| i_what' || chr(10) || '        i_what -->|weighed in| i_whether' || chr(10) || '        i_whether -->|decides| i_how' || chr(10)
    || '    end' || chr(10)
    || '    subgraph code["The program written"]' || chr(10) || '        src["source text<br/>held as the lossless tree"]' || chr(10) || '    end' || chr(10)
    || (SELECT string_agg('    subgraph g_' || st.stage || '["' || st.label || '"]' || chr(10) || '        n_' || st.stage || '["' || (SELECT string_agg(m.name, '<br/>' ORDER BY m.pos) FROM main m WHERE m.stage = st.stage AND m.pos > 0) || '"]' || chr(10) || '    end', chr(10) ORDER BY st.pos) FROM cstages st) || chr(10)
    || '    i_how -. "is realised by<br/>(made by people; checked as the Lean blueprints check it -<br/>held nowhere today)" .-> src' || chr(10)
    || '    src -->|"parsed, expanded,<br/>typed (rustc)"| n_front' || chr(10) || '    n_front --> n_middle' || chr(10) || '    n_middle -->|"hand-over to LLVM"| n_back' || chr(10)
    || '    n_back --> n_object --> n_link --> n_load --> n_run' || chr(10)
    || '    lost["does not travel down:<br/>' || (SELECT replace(replace(drops, '"', ''), ',', ',<br/>') FROM stages WHERE track = 'software' AND pos = 2) || '"]' || chr(10)
    || '    src -.- lost' || chr(10)
    || '    classDef seam fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10) || '    classDef ideaclass fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    class lost seam' || chr(10) || '    class i_why,i_what,i_whether,i_how ideaclass' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: blue is held as rows and rendered by queries; below the source text everything is computed (section 2). The dashed red seam is where the honesty of the drawing lies: the link from an idea to its code is not computed but made, and the reasons, the rejected ways and what was taken for granted stay above it - the base''s own stages table says so (stage 2, source text, drops them), after Naur: the theory of a program lives in people, and in rows if they are kept.*' || chr(10)

-- 10: the findings
UNION ALL SELECT 1050, '## 10. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 1050 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 9: the decision
UNION ALL SELECT 1100 + CASE WHEN d.amends IS NULL THEN 0 ELSE 1 END, CASE WHEN d.amends IS NULL THEN '## 11. The decisions' || chr(10) || chr(10) ELSE '' END || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || coalesce(' *Amends:* `' || d.amends || '`.', '') || chr(10) FROM da d

-- 10: next
UNION ALL SELECT 1200, '## 12. Next, and what proves each done' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || replace(id, '-', '_') || '["' || replace(id, '-', ' ') || '"]', chr(10) ORDER BY pos) || chr(10)
    || coalesce((SELECT string_agg('    ' || replace(trim(b), '-', '_') || ' --> ' || replace(st.id, '-', '_'), chr(10) ORDER BY '    ' || replace(trim(b), '-', '_') || ' --> ' || replace(st.id, '-', '_'))
                 FROM steps st, unnest(string_split(st.blocked_by, ',')) AS u(b) WHERE st.blocked_by IS NOT NULL), '') || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | For | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || CASE WHEN title LIKE 'rust-ide-one%' THEN 'rust-ide-one' WHEN title LIKE 'A blueprint%' THEN 'tad or rust-ide-one' WHEN needs = 'research' THEN 'one-research' ELSE 'its builder' END
        || ' | ' || replace(coalesce(waits, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing tests: [skin_round_trip.rs](../../research/a-program-composition/2026-12-07/skin_round_trip.rs), [idea_realised_by.rs](../../research/a-program-composition/2026-12-07/idea_realised_by.rs). Ask: `tad q next --about a-program-composition`' || chr(10) FROM steps

-- 11: where it came from
UNION ALL SELECT 1300, '## 13. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || t.text || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = (SELECT id FROM qid)
UNION ALL SELECT 1301, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || src.title || '](' || src.url || ') - ' || coalesce(src.takes, ''), chr(10) ORDER BY src.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources src JOIN cited c ON c.sid = src.id
ORDER BY ord;
