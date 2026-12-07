-- A program's surface, as one document for any reader: the question in plain words, the answer, the author's
-- thesis drawn beside what survives of it, every surface of a Linux program on two axes (what crosses, when) with
-- how each is contracted today and whether a region plus a schema describes it, the layers protocols ride on, what
-- a running desktop holds, the systems that tried (by where the network lives and what crosses) with their rulings,
-- the findings, the decision with what was rejected, the next steps with their proofs, the author's words and every
-- source - each line made from the rows about question a-programs-surface. One row per block, in order:
--   tad q a-programs-surface --format json | jq -r '.[].md' > docs/composed/a-programs-surface.md
WITH
qid AS (SELECT 'a-programs-surface' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid) AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p JOIN d ON p.about = d.id),
s AS (SELECT * FROM surfaces),
grps AS (SELECT * FROM (VALUES
        ('copied', 1, 'Bytes copied', 'read, write, send: the bytes are copied in or out'),
        ('shared', 2, 'Pages shared', 'the same pages mapped in both: mmap, memfd, rings, device buffers'),
        ('authority', 3, 'Rights passed', 'a descriptor, a credential, a capability: what the receiver may then do'),
        ('event', 4, 'Events and synchronisation', 'that something happened, or wait until it does: no payload, or one word'),
        ('ambient', 5, 'Context', 'inherited or imposed state that changes what the other surfaces mean'),
        ('code', 6, 'Code loaded', 'behaviour put into the program: the loader, libraries, filters')) AS g(grp, pos, label, says)),
phases AS (SELECT * FROM (VALUES ('birth', 1, 'at birth (exec)'), ('life', 2, 'while it runs'), ('death', 3, 'at death'), ('imposed', 4, 'done to it')) AS p(phase, pos, label)),
contracts AS (SELECT * FROM (VALUES ('none', 1, 'none'), ('convention', 2, 'a convention'), ('abi', 3, 'a kernel C struct'), ('schema', 4, 'a schema that can be asked')) AS c(contract, pos, label)),
fitsv AS (SELECT * FROM (VALUES ('yes', 1, 'yes - a region and a schema say it all'), ('partly', 2, 'partly - order, failure or authority left out'), ('no', 3, 'no - not data at all')) AS f(fits, pos, label)),
tools AS (SELECT * FROM candidates WHERE transport IS NOT NULL),
trans AS (SELECT * FROM (VALUES
        ('os-plug', 1, 'A part of the OS', 'the program never sees the wire: Plan 9, QNX, Mach, Erlang, Fuchsia''s Overnet, socket activation'),
        ('library', 2, 'A library in each program', 'one API, local or remote by configuration'),
        ('broker', 3, 'A broker between programs', 'a daemon or sidecar in the path'),
        ('none', 4, 'Local only', 'no network at all')) AS t(transport, pos, label, says)),
passv AS (SELECT * FROM (VALUES ('copy', 1, 'a copy'), ('shared', 2, 'a shared region'), ('handle', 3, 'a handle (capability)'), ('stream', 4, 'a stream')) AS v(passes, pos, label)),
rul AS (SELECT * FROM rulings WHERE question = (SELECT id FROM qid)),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
cited AS (
    SELECT DISTINCT trim(x) AS sid FROM (
        SELECT unnest(string_split(sources, ',')) AS x FROM research WHERE about = (SELECT id FROM qid) AND sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM tools WHERE sources IS NOT NULL
        UNION ALL SELECT unnest(string_split(sources, ',')) FROM s WHERE sources IS NOT NULL)),
ord_of AS (SELECT * FROM (VALUES (1, 'argenv-declares-offered-doors'), (2, 'argenv-renders-its-doors'), (3, 'surfaces-held-is-a-table'), (4, 'our-programs-surfaces-counted'), (5, 'remote-door-measured')) AS o(n, item)),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), coalesce((SELECT n FROM ord_of WHERE item = backlog.id), 99), opened, id) AS pos FROM backlog
           WHERE status IN ('open', 'in-progress') AND (about = (SELECT id FROM qid) OR id IN (SELECT tracked_by FROM d)))

SELECT 0 AS ord, '# A program''s surface' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. Nothing here is written by hand: the page is printed from the research database (`tad q a-programs-surface`, '
    || (SELECT CAST(max(day) AS VARCHAR) FROM (SELECT date AS day FROM research UNION ALL SELECT date FROM decisions)) || ') - ' || (SELECT count(*) FROM s) || ' surfaces, ' || (SELECT count(*) FROM candidates WHERE transport IS NOT NULL OR cli IS NOT NULL) || ' systems, '
    || (SELECT count(*) FROM cited) || ' sources, each read on the day it names. It builds on [what a script needs](needs.md), [the OS described as data](os-data.md) and [every program an actor](actors.md).*' || chr(10) AS md

-- 1: the thesis drawn
UNION ALL SELECT 100, '## 1. The thesis, and what survives of it' || chr(10) || chr(10)
    || 'The author''s picture: every surface is a piece of memory plus how to read it, and reaching another machine is a plug of the OS, not of the program. Left, as he drew it; right, what holds after the field was read.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph thesis["The thesis"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        p1["a program"] --> r1[("a region of memory<br/>+ how to read it")]' || chr(10)
    || '        r1 --> plug1{{"one plug of the OS<br/>local or network,<br/>the program never knows"}}' || chr(10)
    || '        plug1 --> o1["any other program,<br/>here or far"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph kept["What survives"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        p2["a program declares once, in Rust<br/>(argenv grown)"] --> doors["doors of one key"]' || chr(10)
    || '        doors --> v["value<br/>sealed region"]' || chr(10)
    || '        doors --> st["stream<br/>order + backpressure + end"]' || chr(10)
    || '        doors --> cap["capability<br/>a reference you call"]' || chr(10)
    || '        sem[["semantics on every door:<br/>order · on failure · who releases · who may read"]]' || chr(10)
    || '        v & st & cap --- sem' || chr(10)
    || '        sem --> loc["locally: sealed memfd, descriptor,<br/>varlink call - the kernel''s own plug"]' || chr(10)
    || '        sem --> rem["remotely: an explicit binding<br/>that says how it fails"]' || chr(10)
    || '        other["events, context, code<br/>(not data)"] -.-> needs["declared as needs,<br/>bound as actors"]' || chr(10)
    || '    end' || chr(10)
    || '    thesis ==>|"tested against<br/>62 surfaces, 32 systems"| kept' || chr(10)
    || '    classDef broke fill:#fee2e2,stroke:#b91c1c,color:#111827' || chr(10)
    || '    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10)
    || '    classDef gap fill:#fef3c7,stroke:#b45309,color:#111827' || chr(10)
    || '    class plug1 broke' || chr(10) || '    class sem,doors new' || chr(10) || '    class rem gap' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the red plug is where the thesis breaks - a network can fail halfway, be slow, and lose who is asking, and memory cannot. The blue part is new: the semantics a region alone does not carry. The amber binding is decided later, by a measure.*' || chr(10)

-- 2: the surfaces map
UNION ALL SELECT 200, '## 2. Every surface of a program, on two axes' || chr(10) || chr(10)
    || 'Rows: what crosses between the program and the rest. Columns: when. ' || (SELECT count(*) FROM s) || ' surfaces as Linux has them, families merged; each lands in about one cell. Two axes rather than one list because the cells say what to do: the birth column is what can be bound before a program starts; the rows below the first two are not data, so a region cannot carry them.' || chr(10) || chr(10)
    || '| what crosses \ when | ' || (SELECT string_agg(p.label, ' | ' ORDER BY p.pos) FROM phases p) || ' |' || chr(10)
    || '|---|' || (SELECT string_agg('---|', '' ORDER BY p.pos) FROM phases p) || chr(10)
    || string_agg('| **' || g.label || '** | ' || (SELECT string_agg(coalesce((SELECT string_agg(x.name, ' · ' ORDER BY x.name) FROM s x WHERE x."group" = g.grp AND x.phase = p.phase), '-'), ' | ' ORDER BY p.pos) FROM phases p) || ' |', chr(10) ORDER BY g.pos) || chr(10)
    FROM grps g

UNION ALL SELECT 210, '### Is each a region plus how to read it?' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'pie showData title The thesis, surface by surface' || chr(10)
    || string_agg('    "' || f.label || '" : ' || (SELECT count(*) FROM s WHERE s.fits = f.fits), chr(10) ORDER BY f.pos) || chr(10) || '```' || chr(10) || chr(10)
    || '| what crosses | ' || (SELECT string_agg(f2.fits, ' | ' ORDER BY f2.pos) FROM fitsv f2) || ' | contract today: ' || (SELECT string_agg(c.label, ' / ' ORDER BY c.pos) FROM contracts c) || ' |' || chr(10)
    || '|---|' || (SELECT string_agg('---|', '' ORDER BY f2.pos) FROM fitsv f2) || '---|' || chr(10)
    || (SELECT string_agg('| ' || g.label || ' | ' || (SELECT string_agg(CAST((SELECT count(*) FROM s WHERE s."group" = g.grp AND s.fits = f3.fits) AS VARCHAR), ' | ' ORDER BY f3.pos) FROM fitsv f3)
        || ' | ' || (SELECT string_agg(CAST((SELECT count(*) FROM s WHERE s."group" = g.grp AND s.contract = c.contract) AS VARCHAR), ' / ' ORDER BY c.pos) FROM contracts c) || ' |', chr(10) ORDER BY g.pos) FROM grps g) || chr(10) || chr(10)
    || '*What to see: only the first two rows are data; of those, most surfaces leave something out - order, failure, who may read. And only ' || (SELECT count(*) FROM s WHERE contract = 'schema') || ' of ' || (SELECT count(*) FROM s) || ' carry a shape a tool can ask; arguments, environment, files, pipes, sockets and shared memory carry none.*' || chr(10)
    FROM fitsv f

UNION ALL SELECT 220 + g.pos, '<details><summary><b>' || g.label || '</b> (' || count(x.id) || ') - ' || g.says || '</summary>' || chr(10) || chr(10)
    || '| Surface | What it is | Held by | Reach | Contract today | Region + schema? | What it carries beyond |' || chr(10)
    || '|---|---|---|---|---|---|---|' || chr(10)
    || string_agg('| **' || x.name || '** | ' || replace(x.defined, '|', '/') || ' | ' || replace(coalesce(x.mediator, ''), '|', '/') || ' | ' || x.reach
        || ' | ' || x.contract || coalesce(': ' || replace(x.contract_how, '|', '/'), '') || ' | ' || x.fits || ' | ' || replace(coalesce(x.beyond, ''), '|', '/') || ' |', chr(10)
        ORDER BY (SELECT p.pos FROM phases p WHERE p.phase = x.phase), x.name) || chr(10) || chr(10)
    || '</details>' || chr(10)
    FROM grps g JOIN s x ON x."group" = g.grp GROUP BY g.pos, g.label, g.says

-- 3: layers
UNION ALL SELECT 300, '## 3. Few transports, many protocols - and where the schemas live' || chr(10) || chr(10)
    || 'The kernel gives a handful of ways to move bytes; every protocol with a declared shape rides on top of one, in userspace. Arrows: rides on.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart BT' || chr(10)
    || (SELECT string_agg('    ' || replace(t.id, '-', '_') || '["' || t.name || '<br/><i>' || t.contract || '</i>"]', chr(10) ORDER BY t.id) FROM s t WHERE t.id IN (SELECT rides_on FROM s WHERE rides_on IS NOT NULL)) || chr(10)
    || string_agg('    ' || replace(x.id, '-', '_') || '["' || x.name || '<br/><i>' || x.contract || '</i>"] --> ' || replace(x.rides_on, '-', '_'), chr(10) ORDER BY x.rides_on, x.id) || chr(10)
    || '    classDef schema fill:#dcfce7,stroke:#15803d,color:#111827' || chr(10)
    || '    classDef bare fill:#f3f4f6,stroke:#6b7280,color:#111827' || chr(10)
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',' ORDER BY replace(id, '-', '_')) || ' schema' FROM s WHERE contract = 'schema' AND (rides_on IS NOT NULL OR id IN (SELECT rides_on FROM s))) || chr(10), '')
    || coalesce((SELECT '    class ' || string_agg(replace(id, '-', '_'), ',' ORDER BY replace(id, '-', '_')) || ' bare' FROM s WHERE contract <> 'schema' AND (rides_on IS NOT NULL OR id IN (SELECT rides_on FROM s))) || chr(10), '')
    || '```' || chr(10) || chr(10)
    || '*What to see: green has a schema that can be asked, grey has none. The schemas are all above the line; the transports under them carry bytes nobody declared.*' || chr(10)
    FROM s x WHERE x.rides_on IS NOT NULL

-- 4: what a desktop holds
UNION ALL SELECT 400, '## 4. What a running machine holds' || chr(10) || chr(10)
    || '**' || r.brief || '**' || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || 'The counts and the commands: [measure.txt](../../' || r.material || 'measure.txt). Ask: `tad q row --id ' || r.id || '`' || chr(10)
    FROM research r WHERE r.id = 'a-desktop-holds-regions-uncontracted'

-- 5: the thesis tested
UNION ALL SELECT 500, '## 5. The thesis tested, dimension by dimension' || chr(10) || chr(10)
    || '**' || r.brief || '**' || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10)
    FROM research r WHERE r.id = 'the-region-thesis-tested'

-- 6: the systems that tried
UNION ALL SELECT 600, '## 6. Who tried, by where the network lives and what crosses' || chr(10) || chr(10)
    || 'Rows: where reaching another machine lives. Columns: what crosses between programs. Each cell names the systems; each row and column carries the ruling on its whole group.' || chr(10) || chr(10)
    || '| | ' || (SELECT string_agg(v.label || coalesce(' *(' || (SELECT r.stance FROM rul r WHERE r.dimension = 'passes' AND r.value = v.passes) || ')*', ''), ' | ' ORDER BY v.pos) FROM passv v) || ' |' || chr(10)
    || '|---|' || (SELECT string_agg('---|', '' ORDER BY v.pos) FROM passv v) || chr(10)
    || string_agg('| **' || t.label || '** *(' || coalesce((SELECT r.stance FROM rul r WHERE r.dimension = 'transport' AND r.value = t.transport), '-') || ')* | '
        || (SELECT string_agg(coalesce((SELECT string_agg(c.name, ' · ' ORDER BY c.name) FROM tools c WHERE c.transport = t.transport AND c.passes = v.passes), '-'), ' | ' ORDER BY v.pos) FROM passv v) || ' |', chr(10) ORDER BY t.pos) || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    q(["these bytes, with this schema,<br/>served here or far"])' || chr(10)
    || '    q --> zen["Zenoh + iceoryx2<br/>one API, shm or network<br/><i>a library, no schema</i>"]' || chr(10)
    || '    q --> fu["Fuchsia FIDL + VMO + Overnet<br/><i>an OS; VMOs could not cross,<br/>replaced by an explicit remote end</i>"]' || chr(10)
    || '    q --> ar["Arrow IPC / Dissociated IPC<br/><i>schema travels with the bytes;<br/>a draft</i>"]' || chr(10)
    || '    q --> an["Android Binder + FMQ<br/><i>typed call sets up a shared ring;<br/>local only</i>"]' || chr(10)
    || '    q --> si["Singularity<br/><i>typed channels, one owner;<br/>a safe language, no network</i>"]' || chr(10)
    || '    q --> p9["Plan 9, QNX, Mach, Erlang<br/><i>the OS plug - on trusted<br/>machines, or hiding failure</i>"]' || chr(10)
    || '    classDef near fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    class zen,fu,ar,an,si near' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: none of the ' || (SELECT count(*) FROM tools) || ' made schema''d regions plus a network plug part of an OS. The ones that came nearest are drawn above, each with the piece it lacked.*' || chr(10) || chr(10)
    || (SELECT string_agg('- **' || coalesce((SELECT t2.label FROM trans t2 WHERE t2.transport = r.value), coalesce((SELECT v2.label FROM passv v2 WHERE v2.passes = r.value), r.value)) || '** (' || r.dimension || ') - ' || r.stance || ': ' || r.why, chr(10) ORDER BY r.dimension DESC, r.value) FROM rul r WHERE r.dimension IN ('transport', 'passes', 'contract')) || chr(10) || chr(10)
    || 'Ask: `tad q candidates --family ipc-and-transport`, `tad q rulings --question a-programs-surface`' || chr(10)
    FROM trans t

UNION ALL SELECT 600 + t.pos, '<details><summary><b>' || t.label || '</b> (' || count(c.id) || ') - ' || t.says || '</summary>' || chr(10) || chr(10)
    || '| Name | What it passes and types | Crosses | Contract | Where it broke, or what was learned | Stance |' || chr(10)
    || '|---|---|---|---|---|---|' || chr(10)
    || string_agg('| ' || CASE WHEN c.home IS NOT NULL THEN '[' || c.name || '](' || c.home || ')' ELSE c.name END
        || ' | ' || replace(c.types, '|', '/') || ' | ' || coalesce(c.passes, '-') || ' | ' || coalesce(c.contract, '-')
        || ' | ' || replace(coalesce(c.broke, ''), '|', '/') || ' | **' || c.stance || '** ' || replace(coalesce(c.why, ''), '|', '/') || ' |', chr(10) ORDER BY c.name) || chr(10) || chr(10)
    || '</details>' || chr(10)
    FROM trans t JOIN tools c ON c.transport = t.transport GROUP BY t.pos, t.label, t.says

-- 6b (section 7): the command line - first door, or a rendering?
UNION ALL SELECT 650, '## 7. The command line: the first door, or a rendering?' || chr(10) || chr(10)
    || 'The author''s second point: putting arguments and environment first is a remnant of weak computers, and adds more friction than it gives. Tested the same way.' || chr(10) || chr(10)
    || '**' || r.brief || '**' || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || '**' || (SELECT m.brief FROM research m WHERE m.id = 'a-machines-cli-is-undeclared') || '** The counts: [measure-cli.txt](../../' || r.material || 'measure-cli.txt).' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    decl[("one declaration, in Rust<br/>key · type · domain · doors · semantics")]' || chr(10)
    || '    decl --> argv["argument and variable<br/>--help · man · completion"]' || chr(10)
    || '    decl --> vl["varlink interface<br/>same keys, typed"]' || chr(10)
    || '    decl --> agent["one door read alone<br/>by an agent"]' || chr(10)
    || '    decl --> verbs["hand-written verbs<br/>checked against the doors"]' || chr(10)
    || '    argv --> people["people, scripts, CI,<br/>ssh, strangers"]' || chr(10)
    || '    vl --> progs["programs, crius"]' || chr(10)
    || '    agent --> agents["agents"]' || chr(10)
    || '    text["printed text"] -.->|"a rendering, never the contract"| people' || chr(10)
    || '    classDef new fill:#dbeafe,stroke:#1d4ed8,color:#111827' || chr(10) || '    class decl new' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: the command line stays - it is what most callers use - but it is drawn from the declaration like every other door, so it cannot drift from it.*' || chr(10) || chr(10)
    || '| How the command line stands | Systems | Ruled |' || chr(10) || '|---|---|---|' || chr(10)
    || (SELECT string_agg('| **' || v.label || '** | ' || coalesce((SELECT string_agg(c.name, ' · ' ORDER BY c.name) FROM candidates c WHERE c.cli = v.cli), '-')
        || ' | ' || coalesce((SELECT ru.stance || ': ' || ru.why FROM rul ru WHERE ru.dimension = 'cli' AND ru.value = v.cli), '-') || ' |', chr(10) ORDER BY v.pos)
        FROM (VALUES ('first', 1, 'first - the CLI is the surface'), ('rendered', 2, 'rendered from a typed surface'), ('beside', 3, 'beside a typed surface, declared apart'), ('none', 4, 'none - no command line')) AS v(cli, pos, label)) || chr(10) || chr(10)
    || '**' || (SELECT t.brief FROM research t WHERE t.id = 'typed-surface-first-cli-rendered') || '**' || chr(10) || chr(10)
    || (SELECT t.found FROM research t WHERE t.id = 'typed-surface-first-cli-rendered') || chr(10) || chr(10)
    || 'Ask: `tad q rulings --question a-programs-surface`, `tad q candidates --family interaction-surface`' || chr(10)
    FROM research r WHERE r.id = 'the-cli-claim-tested'

-- 7: the findings
UNION ALL SELECT 700, '## 8. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 700 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || r.found || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 8: the decisions - the first, then each that amends it
UNION ALL SELECT 800, '## 9. The decision' || chr(10) || chr(10) || (SELECT count(*) FROM d) || ' records: the decision, then what amends it in part.' || chr(10)
UNION ALL SELECT 800 + row_number() OVER (ORDER BY (d.amends IS NOT NULL), d.date, d.id),
    '### ' || CASE WHEN d.amends IS NULL THEN 'Decided' ELSE 'Amended' END || ': ' || d.brief || chr(10) || chr(10)
    || '(`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce('; amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || d.decision || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || d.rejected || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) || chr(10)
    || CASE WHEN d.amends IS NULL THEN coalesce('*Not now.* ' || (SELECT says FROM pl WHERE aspect = 'not-now') || chr(10), '') ELSE '' END FROM d

-- 9: next
UNION ALL SELECT 900, '## 10. Next, and what proves each done' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || string_agg('    ' || replace(id, '-', '_') || '["' || replace(id, '-', ' ') || '"]', chr(10) ORDER BY pos) || chr(10)
    || coalesce((SELECT string_agg('    ' || replace(trim(b), '-', '_') || ' --> ' || replace(st.id, '-', '_'), chr(10) ORDER BY '    ' || replace(trim(b), '-', '_') || ' --> ' || replace(st.id, '-', '_'))
                 FROM steps st, unnest(string_split(st.blocked_by, ',')) AS u(b) WHERE st.blocked_by IS NOT NULL), '') || chr(10)
    || '```' || chr(10) || chr(10)
    || '| Step | For | Proof |' || chr(10) || '|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || CASE WHEN title LIKE 'lab-tools%' THEN 'lab-tools' WHEN title LIKE 'argenv%' THEN 'argenv' WHEN needs = 'research' THEN 'one-research' ELSE '-' END
        || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test: [surface_doors.rs](../../research/a-programs-surface/2026-12-07/surface_doors.rs). Ask: `tad q next --about a-programs-surface`' || chr(10) FROM steps

-- 10: where it came from
UNION ALL SELECT 1000, '## 11. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(t."at" AS VARCHAR) || ':* "' || t.text || '" (`tad q row --id ' || t.id || '`)', chr(10) || chr(10) ORDER BY t."at") || chr(10)
    FROM turns t WHERE t.about = (SELECT id FROM qid)
UNION ALL SELECT 1001, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || src.title || '](' || src.url || ') - ' || coalesce(src.takes, ''), chr(10) ORDER BY src.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources src JOIN cited c ON c.sid = src.id
ORDER BY ord;
