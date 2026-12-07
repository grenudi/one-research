-- A Lisp for one, as one document for any reader: the question in plain words, the answer, the whole field of
-- Lisps by how they hold memory (one table per group, its ruling above it) and by purpose (a grid), how the
-- nearest would sit beside Rust, what they take in practice, the declared OS value weighed against live values,
-- the decision with what was rejected, the next steps with their proofs, and every source with the day it was
-- read - each line made from the rows about question a-lisp-for-one. One row per block, in order:
--   tad q lisp --format json | jq -r '.[].md' > docs/composed/lisp.md
WITH
d AS (SELECT * FROM decisions WHERE about = 'a-lisp-for-one' AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
lisps AS (SELECT * FROM candidates WHERE family = 'lisp'),
mem AS (SELECT * FROM (VALUES
        ('no-gc', 1, 'No collector, no virtual machine', 'compiled to native code or C; memory freed by ownership, regions or by hand'),
        ('gc-native', 2, 'Native code with a collector', 'compiled to machine code, memory reclaimed by a garbage collector'),
        ('own-vm', 3, 'Its own virtual machine', 'a bytecode VM of its own (sometimes with a JIT), usually written in C'),
        ('host-runtime', 4, 'On another platform''s runtime', 'lives on the JVM, JavaScript, Lua, BEAM, Python, Go, .NET or Dart'),
        ('interpreter', 5, 'A small interpreter inside a host program', 'a library a C, Go or Rust program embeds')) AS m(memory, pos, label, says)),
purposes AS (SELECT * FROM (VALUES ('systems', 1, 'systems'), ('general', 2, 'general'), ('scripting', 3, 'scripting'),
        ('embedded-in-host', 4, 'embedded'), ('data-and-facts', 5, 'data, facts'), ('configuration-and-os', 6, 'config, OS'),
        ('teaching-and-research', 7, 'teaching, research'), ('proof-and-types', 8, 'proof, types')) AS p(purpose, pos, label)),
maturities AS (SELECT * FROM (VALUES ('production', 1), ('stable', 2), ('young', 3), ('experimental', 4), ('dormant', 5), ('historical', 6)) AS t(maturity, pos)),
rul AS (SELECT * FROM rulings WHERE question = 'a-lisp-for-one'),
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
                                ('none', 4, 'No practical way')) AS h(with_rust, pos, says)),
neighbours AS (SELECT * FROM candidates WHERE id IN ('rust-datalog', 'datomic-family', 'xtdb', 'cozo', 'unison', 'guix-system', 'nushell')),
weighed AS (SELECT * FROM lisps WHERE with_rust IS NOT NULL)

SELECT 0 AS ord, '# A Lisp for one' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q lisp`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM lisps) || ' Lisps and Lisp-like systems in '
    || (SELECT count(DISTINCT memory) FROM lisps WHERE memory IS NOT NULL) || ' groups, ' || (SELECT count(*) FROM cited)
    || ' sources each read on the day it names. The evidence is folded under lines you can open. The scripts question that grew out of this one has its own page: [what a script needs](needs.md).*' || chr(10) AS md

-- 1: the whole field, as pictures
UNION ALL SELECT 100, '## 1. The whole field' || chr(10) || chr(10)
    || 'Every Lisp worth knowing, found from lists, registries and threads, not only the names we started with - grouped first by how it holds memory, because that decides how it could live beside Rust.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'xychart-beta' || chr(10) || '    title "Lisps by how they hold memory"' || chr(10)
    || '    x-axis [' || string_agg('"' || m.label || '"', ', ' ORDER BY m.pos) || ']' || chr(10)
    || '    y-axis "Lisps" 0 --> ' || (SELECT max(n) + 5 FROM (SELECT count(*) AS n FROM lisps GROUP BY memory)) || chr(10)
    || '    bar [' || string_agg(CAST((SELECT count(*) FROM lisps l WHERE l.memory = m.memory) AS VARCHAR), ', ' ORDER BY m.pos) || ']' || chr(10)
    || '```' || chr(10) FROM mem m
UNION ALL SELECT 101, '**By purpose and memory** - how many in each cell; the last column is our ruling on the purpose.' || chr(10) || chr(10)
    || '| Purpose | ' || (SELECT string_agg(label, ' | ' ORDER BY pos) FROM mem) || ' | all | ruling |' || chr(10)
    || '|---|' || (SELECT string_agg(':-:', '|' ORDER BY pos) FROM mem) || '|:-:|---|' || chr(10)
    || string_agg('| **' || p.label || '** | '
        || (SELECT string_agg(coalesce(nullif(CAST((SELECT count(*) FROM lisps l WHERE l.purpose = p.purpose AND l.memory = m.memory) AS VARCHAR), '0'), '·'), ' | ' ORDER BY m.pos) FROM mem m)
        || ' | ' || (SELECT count(*) FROM lisps l WHERE l.purpose = p.purpose) || ' | '
        || coalesce((SELECT r.stance FROM rul r WHERE r.dimension = 'purpose' AND r.value = p.purpose), '-') || ' |', chr(10) ORDER BY p.pos) || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'pie showData title Maturity across the field' || chr(10)
    || (SELECT string_agg('    "' || t.maturity || '" : ' || (SELECT count(*) FROM lisps l WHERE l.maturity = t.maturity), chr(10) ORDER BY t.pos) FROM maturities t
         WHERE EXISTS (SELECT 1 FROM lisps l WHERE l.maturity = t.maturity)) || chr(10) || '```' || chr(10) || chr(10)
    || '*What to see: the column on the left - no collector, no VM, the ground Rust stands on - is thin and young; the field''s weight is in collectors and other platforms'' runtimes.*' || chr(10)
    FROM purposes p

-- 2: one table per memory group, its ruling first
UNION ALL SELECT 200 + m.pos, '### ' || m.pos || '. ' || m.label || ' (' || count(l.id) || ')' || chr(10) || chr(10)
    || '*' || m.says || '.* ' || coalesce('**Ruled: ' || (SELECT r.stance || '.** ' || r.why FROM rul r WHERE r.dimension = 'memory' AND r.value = m.memory), '') || chr(10) || chr(10)
    || '| Lisp | Family | Runs on | Types | For | Maturity | Seen | Who uses it, or what is notable | Stance |' || chr(10)
    || '|---|---|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN l.home IS NOT NULL THEN '[' || l.name || '](' || l.home || ')' ELSE l.name END
        || ' | ' || coalesce(l.lineage, '') || ' | ' || replace(coalesce(l.runtime, ''), '|', '/') || ' | ' || coalesce(l.typing, '')
        || ' | ' || coalesce(l.purpose, '') || ' | ' || coalesce(l.maturity, '') || ' | ' || replace(coalesce(l.activity, ''), '|', '/')
        || ' | ' || replace(coalesce(l.users || '. ', '') || l.types, '|', '/')
        || ' | ' || l.stance || CASE WHEN l.why NOT LIKE 'by its group%' THEN ' ★' ELSE '' END || ' |', chr(10)
        ORDER BY (SELECT t.pos FROM maturities t WHERE t.maturity = l.maturity) NULLS LAST, l.name) || chr(10) || chr(10)
    FROM mem m JOIN lisps l ON l.memory = m.memory GROUP BY m.pos, m.label, m.says, m.memory
UNION ALL SELECT 299, '★ weighed one by one (section 3); the rest take their group''s ruling. Ask: `tad q candidates --family lisp`'
    || coalesce(chr(10) || chr(10) || '*Not yet grouped:* ' || (SELECT string_agg(name, ', ' ORDER BY name) FROM lisps WHERE memory IS NULL) || '.', '') || chr(10)

-- 3: the nearest ones, and how they would sit beside Rust
UNION ALL SELECT 300, '## 2. The nearest, and how they would sit beside Rust' || chr(10) || chr(10)
    || 'Our programs are Rust. A Lisp can live *inside* a Rust program, sharing its values; it can be compiled to C and linked in, so every value crossing over is copied and rebuilt; or it can run *beside* it as a runtime of its own. crius - typed data passed live between running programs - exists to remove that copy, so where a Lisp lives matters more than which Lisp it is.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    rust(["a Rust program of ours<br/>(crius'' shell, a tool)"])' || chr(10)
    || (SELECT string_agg('    subgraph ' || replace(h.with_rust, '-', '_') || '["' || h.says || '"]' || chr(10)
            || (SELECT string_agg('        ' || replace(w.id, '-', '_') || '["' || w.name || '<br/><i>' || w.stance || '</i>"]', chr(10) ORDER BY w.id) FROM weighed w WHERE w.with_rust = h.with_rust)
            || chr(10) || '    end' || chr(10)
            || '    rust ' || CASE h.with_rust WHEN 'inside' THEN '=== ' WHEN 'through-c' THEN '-. C ABI, values rebuilt .- ' ELSE '-. a process boundary .- ' END || replace(h.with_rust, '-', '_'), chr(10) ORDER BY h.pos)
        FROM holds h WHERE EXISTS (SELECT 1 FROM weighed w WHERE w.with_rust = h.with_rust)) || chr(10)
    || '    classDef learn fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    classDef leave fill:#f3f4f6,stroke:#6b7280,color:#111827' || chr(10) || '    classDef unknown fill:#fef9c3,stroke:#a16207,color:#111827' || chr(10)
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',' ORDER BY replace(id, '-', '_')) || ' learn' FROM weighed WHERE stance = 'learn') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',' ORDER BY replace(id, '-', '_')) || ' leave' FROM weighed WHERE stance = 'leave') || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',' ORDER BY replace(id, '-', '_')) || ' unknown' FROM weighed WHERE stance = 'unknown') || chr(10), '')
    || '```' || chr(10) || chr(10)
    || '| Lisp | How it runs | Beside Rust | Alive (as seen) | Stance | Why |' || chr(10) || '|---|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || name || '** | ' || replace(coalesce(runtime, ''), '|', '/') || ' | ' || with_rust || ' | ' || replace(coalesce(activity, 'not read'), '|', '/')
                  || ' | ' || stance || ' | ' || replace(coalesce(why, ''), '|', '/') || ' |', chr(10) ORDER BY CASE stance WHEN 'adopt' THEN 1 WHEN 'learn' THEN 2 WHEN 'unknown' THEN 3 ELSE 4 END, id) FROM weighed) || chr(10)

UNION ALL SELECT 302, '<details><summary>The neighbours that answer the same wishes without a Lisp</summary>' || chr(10) || chr(10)
    || '| System | What it holds | Stance | Why |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(types, '|', '/') || ' | ' || stance || ' | ' || replace(coalesce(why, ''), '|', '/') || ' |', chr(10) ORDER BY family, id) || chr(10) || chr(10)
    || '</details>' || chr(10) FROM neighbours

-- 4: the declared OS value and the live values, as a picture
UNION ALL SELECT 400, '## 3. What should be, and what is' || chr(10) || chr(10)
    || (SELECT '**' || brief || '.** ' || found FROM research WHERE id = 'declared-value-and-live-values') || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph declared["What should be - declared"]' || chr(10)
    || '        guix["Guix / NixOS:<br/>the whole OS as one value,<br/>in Guile or Nix; the store owns it"]' || chr(10)
    || '        ours["one: each owner''s own declaration<br/>(argenv, a package, lab.toml, units)<br/>read by Rust"]' || chr(10) || '    end' || chr(10)
    || '    subgraph live["What is - live"]' || chr(10)
    || '        crius["crius: typed values<br/>between running programs"]' || chr(10)
    || '        owners["each owner answers:<br/>pacman, systemd, osctrl, postgres"]' || chr(10) || '    end' || chr(10)
    || '    rec{{"a reconciler in Rust:<br/>ask, compare, act only where they differ"}}' || chr(10)
    || '    ours --> rec' || chr(10) || '    owners --> rec' || chr(10) || '    crius -.-> owners' || chr(10)
    || '    guix -. "/var, databases:<br/>left to hand steps" .-> owners' || chr(10)
    || '    rec -->|acts through the owner| owners' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: Guix and NixOS fill the left box in one language and own it all; one keeps each owner and adds the arrow in the middle - which needs no second language.*' || chr(10)

-- 5: the findings, each in a line, its whole folded
UNION ALL SELECT 500, '## 4. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 500 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 6: the decision, with what was rejected
UNION ALL SELECT 600, '## 5. The decision' || chr(10) || chr(10) || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', replacing `' || d.supersedes || '`', '') || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || coalesce('*Still uncertain.* ' || (SELECT says FROM pl WHERE aspect = 'caution') || chr(10), '') FROM d
UNION ALL SELECT 601, '<details><summary>Every ruling on a group, and why</summary>' || chr(10) || chr(10)
    || '| By | Group | Ruled | Why |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || dimension || ' | ' || value || ' | ' || stance || ' | ' || replace(why, '|', '/') || ' |', chr(10) ORDER BY dimension, CASE stance WHEN 'adopt' THEN 1 WHEN 'learn' THEN 2 ELSE 3 END, value) || chr(10) || chr(10)
    || 'Ask: `tad q rulings --question a-lisp-for-one`' || chr(10) || chr(10) || '</details>' || chr(10) FROM rul

-- 7: what comes next, each with the proof that closes it
UNION ALL SELECT 700, '## 6. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'No test is written yet: the measure needs crius'' first shell, which does not exist; its test is that step''s proof. Ask: `tad q next --about a-lisp-for-one`' || chr(10) FROM steps

-- 8: the author's words, and the sources
UNION ALL SELECT 800, '## 7. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || left(t.text, 520) || CASE WHEN length(t.text) > 520 THEN ' ...' ELSE '' END || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = 'a-lisp-for-one' OR t.about IN (SELECT id FROM decisions WHERE about = 'a-lisp-for-one')
UNION ALL SELECT 801, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
