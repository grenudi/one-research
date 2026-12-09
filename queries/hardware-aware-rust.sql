-- Hardware-aware Rust, as one document for any reader: the question in plain words, the answer, the stack bottom up
-- with where each kind of adapter sits, what Rust's toolchain gives and when it chooses, what was measured on the
-- author's desktop, who composed a program with its OS per machine and how each stands to Linux, the findings, the
-- decision with what was rejected, the next steps with their proofs, the author's words and every source - each line
-- made from the rows about question hardware-aware-rust (tables hardware_ways and program_needs). One row per block:
--   tad q hardware-aware-rust --format json | jq -r '.[].md' > docs/composed/hardware-aware-rust.md
WITH
qid AS (SELECT 'hardware-aware-rust' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id AND d.amends IS NULL QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
strata AS (SELECT * FROM (VALUES
        ('whole-system', 8, 'A program and its OS built as one'), ('program', 7, 'The program: ports as traits, adapters as impls'),
        ('toolchain', 6, 'Rust''s toolchain: compile time'), ('link-load', 5, 'Linking and loading'),
        ('distro', 4, 'The distribution''s builds'), ('beside-kernel', 3, 'Beside the kernel: a device given to one program'),
        ('kernel', 2, 'The Linux kernel'), ('hardware', 1, 'The hardware: CPU extensions, devices')) AS t(layer, pos, label)),
whens AS (SELECT * FROM (VALUES ('run', 1, 'at run time', 0.1), ('load', 2, 'at load time', 0.3), ('link', 3, 'at link time', 0.45),
        ('compile', 4, 'at compile time', 0.6), ('boot', 5, 'at boot', 0.7), ('build-of-whole', 6, 'when the whole is built', 0.88)) AS t(chosen_at, pos, label, y)),
stands AS (SELECT * FROM (VALUES ('any', 0.05), ('on', 0.1), ('inside', 0.25), ('beside', 0.45), ('runs-its-programs', 0.68), ('replaces', 0.88)) AS t(linux, x)),
hw AS (SELECT h.*, l.pos AS lpos, l.label AS llabel, w.pos AS wpos, w.label AS wlabel, w.y, s.x,
              row_number() OVER (PARTITION BY h.linux, h.chosen_at ORDER BY h.id) - 1 AS nth, row_number() OVER (PARTITION BY h.chosen_at ORDER BY s.x, h.id) - 1 AS band
         FROM hardware_ways h JOIN strata l ON l.layer = h.layer JOIN whens w ON w.chosen_at = h.chosen_at JOIN stands s ON s.linux = h.linux),
caps AS (SELECT * FROM program_needs WHERE parent = 'run-instructions'),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE about = (SELECT id FROM qid) AND status IN ('open', 'in-progress')),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM hardware_ways WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(r.sources, ',')) FROM layer_reach r JOIN layers l ON l.id = r.layer WHERE r.sources IS NOT NULL AND (l.toolchain LIKE 'rustc-%' OR l.toolchain = 'linux')))

SELECT 0 AS ord, '# Hardware-aware Rust' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q hardware-aware-rust`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM hardware_ways) || ' ways a program meets its hardware ('
    || (SELECT count(*) FILTER (WHERE family IN ('rust-mechanism', 'rust-port')) FROM hardware_ways) || ' in Rust, '
    || (SELECT count(*) FILTER (WHERE family IN ('system', 'distro', 'bypass')) FROM hardware_ways) || ' systems, distros and ways around the kernel), '
    || (SELECT count(*) FROM caps) || ' CPU capabilities as needs of the tree, measured on the author''s desktop, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names. '
    || 'It builds on [the tree of needs](the-tree-of-needs.md) (a capability is a need with providers), [a program''s composition](a-program-composition.md) (Rust''s layers, measured), [a program''s surface](a-programs-surface.md) (doors declared once in Rust), [every program an actor](actors.md) (needs bound to providers) and [event Lisps and layers](event-lisps-and-layers.md) (the CPU''s own events first).*' || chr(10) AS md

-- 1: the stack bottom up
UNION ALL SELECT 100, '## 1. The stack, bottom up, and where the adapters sit' || chr(10) || chr(10)
    || 'Each box is a layer of the machine, the hardware at the bottom; inside it, the ways found there. An arrow is a capability passed up. The CPU''s extensions reach a program without the kernel in between; a device does not.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart BT' || chr(10)
    || string_agg('    subgraph ' || layer || '["' || llabel || '"]' || chr(10) || '      ' || layer || '_w["' || names || '"]' || chr(10) || '    end', chr(10) ORDER BY lpos) || chr(10)
    || '    hardware -->|"instruction-set extensions, asked by cpuid: no kernel in the way"| toolchain' || chr(10)
    || '    hardware -->|"devices: through drivers"| kernel' || chr(10)
    || '    hardware -.->|"a device handed over by VFIO, outside the kernel''s sharing"| beside_kernel' || chr(10)
    || '    kernel -->|"syscalls, the auxv HWCAP on ARM"| distro' || chr(10)
    || '    beside_kernel --> program' || chr(10)
    || '    distro --> link_load' || chr(10) || '    link_load --> toolchain' || chr(10) || '    toolchain --> program' || chr(10)
    || '    program -.->|"the program and its OS built as one"| whole_system' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: an instruction-set extension is the one capability a program can take with no one between it and the hardware, so its adapters are the cheapest to have. Every device capability passes the kernel, which also shares it among programs; going beside the kernel gives it to one program only.*' || chr(10)
    FROM (SELECT replace(l.layer, '-', '_') AS layer, l.pos AS lpos, l.label AS llabel,
                 coalesce(string_agg(replace(replace(h.name, '"', ''''), '#', ''), '<br/>' ORDER BY h.id), CASE l.layer WHEN 'hardware' THEN 'the CPU answers cpuid and runs its extensions<br/>devices answer only their drivers' ELSE 'no way recorded here' END) AS names
            FROM strata l LEFT JOIN hardware_ways h ON l.layer = h.layer GROUP BY l.layer, l.pos, l.label)

-- 2: what Rust gives
UNION ALL SELECT 200, '## 2. What Rust''s toolchain gives, by when it chooses' || chr(10) || chr(10)
    || 'A port is a trait or a function signature; an adapter is one implementation for one capability. The question for each mechanism is when the adapter is picked, and what happens where the capability is missing.' || chr(10) || chr(10)
    || '| Way | Chosen | One adapter is | Missing capability | Status | What it does | Its limits |' || chr(10) || '|---|---|---|:-:|---|---|---|' || chr(10)
    || string_agg('| **' || replace(name, '|', '/') || '** | ' || wlabel || ' | ' || replace(unit, '|', '/') || ' | ' || CASE fallback WHEN 'yes' THEN 'stood in for' WHEN 'partly' THEN 'partly' ELSE 'refused' END || ' | ' || status || ' | '
        || replace(what, '|', '/') || ' | ' || replace(coalesce(limits, '-'), '|', '/') || ' |', chr(10) ORDER BY wpos, family, id) || chr(10)
    FROM hw WHERE family IN ('rust-mechanism', 'rust-port')

-- 2b: the lowering chain, reached by a Rust program
UNION ALL SELECT 250, '## 3. A program on its own layers: the lowering chain' || chr(10) || chr(10)
    || 'The 21 layers of [a program''s composition](a-program-composition.md), from the text the author writes to the bytes the CPU runs, with the two other backends beside LLVM. The world has no one word for the whole: *toolchain* and *compiler pipeline* stop at the linker, *lowering* names each step down to the object file, *binding time* names when each is fixed, through run time. This page calls it **the lowering chain**. For each layer: how a Rust program, as a Rust program, reads or acts on it with what exists, and whether that is stable.' || chr(10) || chr(10)
    || '| Layer | Toolchain | How a Rust program reaches it | With | Stable | Who does it already |' || chr(10) || '|---|---|---|---|:-:|---|' || chr(10)
    || string_agg('| ' || CAST(l.pos AS VARCHAR) || '. ' || replace(l.name, '|', '/') || ' | ' || l.toolchain || ' | ' || replace(r.how, '|', '/') || ' | ' || replace(r.tools, '|', '/') || ' | '
        || CASE r.stable WHEN 'stable' THEN 'stable' WHEN 'crate' THEN 'a stable crate' WHEN 'unstable-api' THEN 'published, API unstable' WHEN 'nightly' THEN 'nightly only' ELSE 'no way' END || ' | ' || replace(coalesce(r.users, '-'), '|', '/') || ' |', chr(10) ORDER BY l.pos, l.toolchain) || chr(10) || chr(10)
    || '*What to see: the top (tokens, a syntax tree) and the bottom (objects, linking, the loader, the CPU) are open to a stable Rust program; the middle - expanded AST, HIR, THIR, MIR - is open only to nightly, and rustc''s own instruction selection to nobody. Ask: `tad q row --id lowering-chain-2026-12-07`.*' || chr(10)
    FROM layers l JOIN layer_reach r ON r.layer = l.id WHERE l.toolchain LIKE 'rustc-%' OR l.toolchain = 'linux'

-- 3b: dialects on the chain
UNION ALL SELECT 260, '### Other languages as dialects of it' || chr(10) || chr(10) || p.says || chr(10) || chr(10)
    || '*Where a dialect enters, by layer: a reader of its own over the lossless tree (source text, any notation, rustc still checks all) or a proc macro over tokens (inside one file, inside Rust''s lexer); never HIR, THIR or MIR (closed, and below type and borrow checking). What no notation changes: ownership, strict evaluation, static types, Result and panic. The test is [a program''s composition](a-program-composition.md)''s skin round trip, tried first on Oxur. Ask: `tad q row --id dialects-over-rust-2026-12-07`.*' || chr(10)
    FROM plain p JOIN decisions dd ON dd.id = p.about WHERE dd.about = (SELECT id FROM qid) AND dd.amends IS NOT NULL AND p.aspect = 'plainly'

-- 3: measured here
UNION ALL SELECT 300, '## 4. Measured on the author''s desktop' || chr(10) || chr(10)
    || 'The CPU''s capabilities as needs of the tree, under *run instructions*, each with what provides it here and its fallback. Ask: `tad q program-needs --under run-instructions`.' || chr(10) || chr(10)
    || '| Need | What the program needs | Provided here | Observed |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || coalesce(icon || ' ', '') || '**' || name || '** | ' || replace(meaning, '|', '/') || ' | ' || replace(coalesce(provided_here, '-'), '|', '/') || ' | ' || coalesce(CAST(observed_on AS VARCHAR), 'not known yet') || ' |', chr(10) ORDER BY pos) || chr(10)
    FROM caps

-- 4: who composed a program with its OS
UNION ALL SELECT 400, '## 5. Who composed a program and its OS per machine' || chr(10) || chr(10)
    || 'Across: how it stands to Linux, from running on it to replacing it. Up: when the parts are chosen, from at run time to when the whole is built. The author''s picture is a program that moves from the left to the right over time, with its parts chosen when the whole is built.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'quadrantChart' || chr(10)
    || '    title Who composed a program with its OS' || chr(10)
    || '    x-axis Runs on Linux --> Replaces Linux' || chr(10)
    || '    y-axis Chosen at run time --> Chosen when the whole is built' || chr(10)
    || '    quadrant-1 One build that replaces the kernel' || chr(10) || '    quadrant-2 One build on Linux' || chr(10)
    || '    quadrant-3 Adapters at run time on Linux' || chr(10) || '    quadrant-4 Replaces it, picks at run time' || chr(10)
    || string_agg('    ' || regexp_replace(regexp_replace(regexp_replace(name, ' \(.*\)', ''), ' repositories$', ''), '[^A-Za-z0-9 .+-]', '', 'g') || ': [' || CAST(round(least(0.95, x + nth * 0.03), 3) AS VARCHAR) || ', ' || CAST(round(greatest(0.03, least(0.97, CASE WHEN y > 0.5 THEN 0.95 - (band % 5) * 0.08 ELSE 0.05 + (band % 5) * 0.08 END)), 3) AS VARCHAR) || ']', chr(10) ORDER BY id) || chr(10)
    || '```' || chr(10)
    FROM hw WHERE family IN ('system', 'distro', 'bypass')
UNION ALL SELECT 401, '| System | Kind | Stands to Linux | Parts chosen | Missing capability | Status | What it does | Its limits |' || chr(10) || '|---|---|---|---|:-:|---|---|---|' || chr(10)
    || string_agg('| **' || replace(name, '|', '/') || '** | ' || family || ' | ' || replace(linux, '-', ' ') || ' | ' || wlabel || ' | ' || CASE fallback WHEN 'yes' THEN 'stood in for' WHEN 'partly' THEN 'partly' ELSE 'refused' END || ' | ' || status || ' | '
        || replace(what, '|', '/') || ' | ' || replace(coalesce(limits, '-'), '|', '/') || ' |', chr(10) ORDER BY CASE linux WHEN 'replaces' THEN 1 WHEN 'runs-its-programs' THEN 2 WHEN 'beside' THEN 3 WHEN 'inside' THEN 4 ELSE 5 END, id) || chr(10)
    FROM hw WHERE family IN ('system', 'distro', 'bypass')

-- 5: the findings
UNION ALL SELECT 500, '## 6. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 500 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 6: the decision
UNION ALL SELECT 600 + row_number() OVER (ORDER BY d.date, d.amends NULLS FIRST, d.id), CASE WHEN d.amends IS NULL THEN '## 7. The decision' || chr(10) || chr(10) ELSE '*Amended by:* ' END || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 7: next
UNION ALL SELECT 700, '## 8. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about hardware-aware-rust`' || chr(10) FROM steps

-- 8: where it came from
UNION ALL SELECT 800, '## 9. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || tu.text || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 801, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
