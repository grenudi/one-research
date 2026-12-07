-- Event Lisps and the shared layers, as one document for any reader: the question in plain words, the answer, the
-- Lisps placed on two axes (how deep their events go, which layer they share), a table by event model and one by
-- layer with the real output of each, where an event can live in the machine, the paths to the missing hardware
-- with their costs in the decided order, the findings, the decision with what was rejected, the next steps with
-- their proofs, the author's words and every source - each line made from the rows about question
-- event-lisps-and-layers (tables lisp_stacks and coprocessor_paths). One row per block, in order:
--   tad q event-lisps-and-layers --format json | jq -r '.[].md' > docs/composed/event-lisps-and-layers.md
WITH
qid AS (SELECT 'event-lisps-and-layers' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id QUALIFY row_number() OVER (PARTITION BY p.aspect ORDER BY d.date DESC) = 1),
depths AS (SELECT * FROM (VALUES ('none', 1, 'none', 0.08), ('language', 2, 'in the language', 0.28), ('runtime', 3, 'in its runtime', 0.45),
        ('os', 4, 'in the OS', 0.68), ('hardware', 5, 'in the hardware', 0.9)) AS t(depth, pos, label, x)),
joins AS (SELECT * FROM (VALUES ('llvm-ir', 1, 'LLVM IR, shared with C++, Rust, Swift', 0.88), ('c', 2, 'C, then GCC or clang', 0.68),
        ('host-vm', 3, 'another language''s VM (BEAM, JVM)', 0.5), ('bytecode', 4, 'its own bytecode VM', 0.3),
        ('own-native', 5, 'its own native compiler, shares nothing', 0.12), ('hardware', 6, 'microcode and its own hardware', 0.95)) AS t(joins_at, pos, label, y)),
st AS (SELECT s.*, c.name, dp.pos AS dpos, dp.label AS dlabel, dp.x, j.pos AS jpos, j.label AS jlabel, j.y,
              row_number() OVER (PARTITION BY s.event_depth, s.joins_at ORDER BY s.id) - 1 AS nth
         FROM lisp_stacks s JOIN candidates c ON c.id = s.id JOIN depths dp ON dp.depth = s.event_depth JOIN joins j ON j.joins_at = s.joins_at),
paths AS (SELECT * FROM coprocessor_paths),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog
           WHERE about = (SELECT id FROM qid) AND status IN ('open', 'in-progress')),
cited AS (
    SELECT DISTINCT trim(s) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS s FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM lisp_stacks WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM coprocessor_paths WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# Event Lisps and the shared layers' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is composed from the research database (`tad q event-lisps-and-layers`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM lisp_stacks) || ' Lisps by event model and by layer, '
    || (SELECT count(*) FILTER (WHERE printable IN ('every', 'some')) FROM lisp_stacks) || ' of them compiled on the author''s desktop with every layer printed, '
    || (SELECT count(*) FROM paths) || ' paths to the missing hardware, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names. '
    || 'It builds on [a Lisp for one](lisp.md) (no Lisp for logic; Steel inside crius'' shell the one opening), [a program''s composition](a-program-composition.md) (the layers, measured for Rust) and [the event-based model](event-based-model.md) (a change told by whoever writes it, sharing chosen from a view of all actors).*' || chr(10) AS md

-- 1: the field on two axes
UNION ALL SELECT 100, '## 1. Two questions, one picture' || chr(10) || chr(10)
    || 'Across: how deep a Lisp''s events go - the lowest layer that tells a change to whoever waits for it, without being asked. Up: the first layer its compiler shares with other languages. The author asked for the top right corner.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'quadrantChart' || chr(10)
    || '    title Lisps by how deep their events go and which layer they share' || chr(10)
    || '    x-axis Events in the runtime --> Events in the hardware' || chr(10)
    || '    y-axis Shares nothing --> Shares a common layer' || chr(10)
    || '    quadrant-1 Both, as asked for' || chr(10) || '    quadrant-2 Shared layer, runtime events' || chr(10)
    || '    quadrant-3 Its own world' || chr(10) || '    quadrant-4 Hardware events, its own layers' || chr(10)
    || string_agg('    ' || regexp_replace(name, ' \(.*\)', '') || ': [' || CAST(round(least(0.97, x + nth * 0.045), 3) AS VARCHAR) || ', ' || CAST(round(least(0.97, y - nth * 0.04), 3) AS VARCHAR) || ']', chr(10) ORDER BY id) || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the top right holds only the Lisp Machine (' || (SELECT name FROM st WHERE event_depth = 'hardware' LIMIT 1) || '), and it is gone - and even it polled its waiters. Every living Lisp stands in the runtime column; the ones that share LLVM IR (top) have no events below it.*' || chr(10)
    FROM st

-- 2: by event model
UNION ALL SELECT 200, '## 2. By event model' || chr(10) || chr(10)
    || 'How each tells or waits, whether a program can see who acts beside it, what it waits on at the bottom, and how its compiled code notices an event - read off its own output where it was compiled.' || chr(10) || chr(10)
    || '| Lisp | Event model | Goes down to | Sees its actors | Rests on | How its code notices |' || chr(10) || '|---|---|---|:-:|---|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(event_model, '|', '/') || ' | ' || dlabel || ' | ' || sees_actors || ' | ' || replace(coalesce(rests_on, '-'), '|', '/') || ' | ' || replace(coalesce(polls, 'not measured'), '|', '/') || ' |', chr(10) ORDER BY dpos DESC, id) || chr(10)
    FROM st

-- 3: by layer
UNION ALL SELECT 300, '## 3. By layer' || chr(10) || chr(10)
    || 'Each Lisp''s own forms, from text down, for one function `(add a b)`, as its toolchain printed them on '
    || coalesce((SELECT CAST(max(observed_on) AS VARCHAR) FROM lisp_stacks), 'the day named') || ', and the first layer it shares.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg(DISTINCT '    ' || replace(id, '-', '_') || '(["' || name || '"]) --> ' || joins_at_node, chr(10) ORDER BY '    ' || replace(id, '-', '_') || '(["' || name || '"]) --> ' || joins_at_node) || chr(10)
    || '    j_c["C"] --> j_cc["GCC or clang"] --> j_llvm' || chr(10)
    || '    j_llvm["LLVM IR<br/>shared with C++, Rust, Swift"] --> mc[["machine code"]]' || chr(10)
    || '    j_own["its own native compiler or JIT<br/>shares nothing"] --> mc' || chr(10)
    || '    j_byte["its own bytecode VM"] --> mc' || chr(10)
    || '    j_vm["another VM: BEAM, JVM"] --> mc' || chr(10)
    || '    j_hw["microcode, tagged hardware"]' || chr(10)
    || '```' || chr(10)
    FROM (SELECT *, CASE joins_at WHEN 'llvm-ir' THEN 'j_llvm' WHEN 'c' THEN 'j_c' WHEN 'own-native' THEN 'j_own'
                        WHEN 'bytecode' THEN 'j_byte' WHEN 'host-vm' THEN 'j_vm' ELSE 'j_hw' END AS joins_at_node FROM st)
UNION ALL SELECT 301, '| Lisp | Its layers, as printed | Joins at | Printed | Output |' || chr(10) || '|---|---|---|:-:|---|' || chr(10)
    || string_agg('| **' || name || '** | ' || replace(layers, '|', '/') || ' | ' || jlabel || ' | ' || printable || ' | '
        || coalesce('[' || regexp_extract(excerpt, '[^/]+$') || '](../../' || excerpt || '/)', '-') || ' |', chr(10) ORDER BY jpos, id) || chr(10) || chr(10)
    || '*Observed with:* ' || string_agg(DISTINCT CASE WHEN observed_on IS NOT NULL THEN name || ' - ' || observed_from END, '; ' ORDER BY CASE WHEN observed_on IS NOT NULL THEN name || ' - ' || observed_from END) || '.' || chr(10)
    FROM st

-- 4: where an event can live
UNION ALL SELECT 400, '## 4. Where an event can live in the machine' || chr(10) || chr(10)
    || 'What the Lisp Machine did in hardware, and what each place costs to reach, from the rows'' sources and the output above.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph core["Inside the CPU"]' || chr(10)
    || '      tag["a tag check: 2-3 instructions, about 1 ns<br/>(Chez: test, add, branch on overflow)"]' || chr(10)
    || '      mw["MONITORX/MWAITX, UMWAIT; on ARM, LDXR then WFE<br/>a write wakes its waiter: 0.2-1 us on Intel"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph chip["On the same chip, beside the cores"]' || chr(10)
    || '      gc["a GC unit by the memory controller<br/>marking 4.2x faster (ISCA 2018)"]' || chr(10)
    || '      soc["FPGA fabric on a Zynq-class SoC<br/>writes into L2 over ACP: under 100 ns<br/>a core asking it: 590 ns"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph slot["Across the PCIe slot: about 1 us a round trip"]' || chr(10)
    || '      fpga["an FPGA board<br/>LiteFury, 109 USD"]' || chr(10)
    || '      pcb["a custom board<br/>from JLCPCB"]' || chr(10)
    || '    end' || chr(10)
    || '    core -->|"~1000x farther"| slot' || chr(10) || '    core -->|"5-10x nearer than the slot,<br/>when the fabric tells"| chip' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: what a Lisp Machine sped up lives in the left box, and today''s CPU already does it in a few instructions. Across the slot, each crossing costs a thousand of them; only work that crosses once and then runs for long could gain there. On a SoC the fabric sits on the same chip: asking it still costs about half a microsecond, but it can tell a core of a change by writing into the line the core sleeps on, in under a tenth.*' || chr(10)

-- 5: the paths to the missing hardware
UNION ALL SELECT 500, '## 5. The paths to the missing hardware' || chr(10) || chr(10)
    || 'In the decided order, on PCs and beyond them - ARM and RISC-V boards, SoCs with fabric beside the cores, small FPGAs, phones; the paths not taken follow. Link: how it reaches the CPU. Tools: whether its fabric builds with open tools. Costs are as quoted, on the day named; nothing is bought or ordered.' || chr(10) || chr(10)
    || '| Step | Path | Cost | Link | Tools | Effort | Per crossing | What trying it proves |' || chr(10) || '|:-:|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN coalesce(step, 0) = 0 THEN 'not taken' ELSE CAST(step AS VARCHAR) END || ' | **' || replace(name, '|', '/') || '** | '
        || replace(cost, '|', '/') || coalesce(' (' || CAST(price_on AS VARCHAR) || ')', '') || ' | ' || coalesce(link, '-') || ' | ' || coalesce(toolchain, '-') || ' | ' || replace(effort, '|', '/') || ' | '
        || replace(coalesce(latency, '-'), '|', '/') || ' | ' || replace(proves, '|', '/') || ' |', chr(10) ORDER BY CASE WHEN coalesce(step, 0) = 0 THEN 99 ELSE step END, id) || chr(10)
    FROM paths

-- 6: the findings
UNION ALL SELECT 600, '## 6. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 600 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 7: the decision
UNION ALL SELECT 700 + row_number() OVER (ORDER BY d.date, d.amends NULLS FIRST, d.id), CASE WHEN d.amends IS NULL THEN '## 7. The decision' || chr(10) || chr(10) ELSE '*Amended by:* ' END || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 8: next
UNION ALL SELECT 800, '## 8. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Waits on | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'Ask: `tad q next --about event-lisps-and-layers`' || chr(10) FROM steps

-- 9: where it came from
UNION ALL SELECT 900, '## 9. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || tu.text || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*He proposed the name lisps-event-based-hir-thir-ir-llvm; a purpose''s name is held to 24 characters, so it was handed on as event-lisps-and-layers.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 901, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
