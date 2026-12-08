-- nini for directories, as one design for any reader: the question in plain words, the answer, what comes next; a
-- directory as nini keeps it (disk, vocabulary, navigator) and the two programs over one core, drawn; a level's
-- nini.edn as it would be written; the findings with what was measured, the decisions with what was rejected, the
-- steps ahead with their proofs, what goes to argenv's owner, the questions left open, the author's words and every
-- source - each line made from the rows about question name-is-not-identity. The concept itself has its own page,
-- concepts/nini.md (tad q concept --of nini).
-- One row per block:
--   tad q name-is-not-identity --format json | jq -r '.[].md' > docs/composed/name-is-not-identity.md
WITH
qid AS (SELECT 'name-is-not-identity' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p WHERE p.about = '2026-12-08-nini-name-is-not-identity'),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research
         WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
ups AS (SELECT * FROM upstream_items WHERE about = (SELECT id FROM qid)),
open_q AS (SELECT * FROM questions WHERE about = 'nini' AND id <> (SELECT id FROM qid)),
n AS (SELECT * FROM notions WHERE id = 'nini'),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# nini for directories: a thing is its id, a name is how you reach it' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. A design, not a build: nothing here is made yet, and nothing on the page is written by hand - it is composed from the research database (`tad q name-is-not-identity`): '
    || (SELECT count(*) FROM res) || ' findings, ' || (SELECT count(*) FROM d) || ' decisions, ' || (SELECT count(*) FROM steps) || ' steps ahead, '
    || (SELECT count(*) FROM ups) || ' findings for argenv''s owner, ' || (SELECT count(*) FROM cited) || ' sources each read on the day it names.*' || chr(10) || chr(10)
    || '*The word.* **' || (SELECT name FROM n) || '** - the concept on its own page: [concepts/nini.md](concepts/nini.md). Directories are its first application, not its limit.' || chr(10) AS md

-- 1: a directory as nini keeps it
UNION ALL SELECT 100, '## 1. A directory as nini keeps it' || chr(10) || chr(10)
    || 'On disk every thing is its id; the directory''s vocabulary, `nini.edn`, says what each id is called. The navigator reads the vocabulary and shows names; a program that does not know nini sees the ids. A file keeps its extension after the id, so programs still open it by type, and a file a program finds by its name (here `Cargo.toml`) is pinned: it keeps its name on disk and still gets an id.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph disk["On disk: ~/Projects/trial"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        f0["nini_0000/"]' || chr(10)
    || '        f1["nini_0001.md"]' || chr(10)
    || '        f2["Cargo.toml (pinned)"]' || chr(10)
    || '        v["nini.edn"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph voc["nini.edn, loaded: two hash maps"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        e0["0 -> research<br/>also: findings"]' || chr(10)
    || '        e1["1 -> plan<br/>a description"]' || chr(10)
    || '        e2["2 -> Cargo.toml"]' || chr(10)
    || '        r["research -> 0, plan -> 1, ...<br/>the reverse map: a name checked in one lookup"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph see["What each sees"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        nav["the navigator<br/>nini_0000 small, research large"]' || chr(10)
    || '        sh["the shell, Zed, git<br/>nini_0000 until adapted"]' || chr(10)
    || '    end' || chr(10)
    || '    v --> voc' || chr(10)
    || '    voc --> nav' || chr(10)
    || '    disk --> sh' || chr(10)
    || '    classDef id fill:#d7e6f7,stroke:#1f4e79,color:#000' || chr(10)
    || '    classDef name fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    class f0,f1,f2 id' || chr(10)
    || '    class e0,e1,e2,r name' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: a rename touches only the green side. The blue side - the disk and everything that holds an id - never changes when a name does.*' || chr(10) || chr(10)
    || 'The vocabulary of that directory, as nini would write it (decision `2026-12-08-nini-vocabulary-is-nini-edn`):' || chr(10) || chr(10)
    || '```clojure' || chr(10)
    || '{:nini/style :safe        ; names: a lowercase letter, then a-z, 0-9 and _' || chr(10)
    || ' :nini/width 4            ; ids written at least 4 digits; more when the number needs them' || chr(10)
    || ' :nini/max-width 13       ; freed ids are taken again only past this' || chr(10)
    || ' :nini/next 3' || chr(10)
    || ' :nini/wrapped 0' || chr(10)
    || ' :nini/entries' || chr(10)
    || ' {:nini_0000 {:name "research" :description "what was found" :also #{"findings"}}' || chr(10)
    || '  :nini_0001 {:name "plan" :description "the next steps" :ext "md"}' || chr(10)
    || '  :nini_0002 {:name "cargo_manifest" :also #{"Cargo.toml"} :ext "toml" :pinned true}}' || chr(10)
    || ' :nini/gone {}}' || chr(10)
    || '```' || chr(10)

-- 2: two programs over one core
UNION ALL SELECT 150, '## 2. Two programs over one core' || chr(10) || chr(10)
    || 'The core holds the vocabulary and its rules and knows no file, format or command line; each of those is an adapter on a port (decision `2026-12-08-nini-two-programs-ports-and-adapters`). The nini command is declared with argenv and touches nothing on disk but `nini.edn`; the navigator links the core in as a rhizcut, with no command line between.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart TB' || chr(10)
    || '    subgraph core["nini core: one Rust crate"]' || chr(10)
    || '        model["the vocabulary<br/>id -> entry, name -> id<br/>next, add, rename, also, remove, move, drift"]' || chr(10)
    || '        ps(["port: store"])' || chr(10)
    || '        pf(["port: format"])' || chr(10)
    || '        pl(["port: listing"])' || chr(10)
    || '        model --- ps' || chr(10)
    || '        model --- pf' || chr(10)
    || '        model --- pl' || chr(10)
    || '    end' || chr(10)
    || '    fs["file store<br/>nini.edn under a lock"] --> ps' || chr(10)
    || '    edn["EDN"] --> pf' || chr(10)
    || '    json["JSON"] --> pf' || chr(10)
    || '    dir["a directory''s listing"] --> pl' || chr(10)
    || '    cli["the nini command<br/>declared with argenv<br/>answers --format edn, json, text"] --> model' || chr(10)
    || '    navi["the navigator<br/>takes the core in as a rhizcut"] --> model' || chr(10)
    || '    navi -- "makes folders and files under their ids" --> disk[("the disk")]' || chr(10)
    || '    classDef c fill:#fff3c4,stroke:#8a6d00,color:#000' || chr(10)
    || '    class model c' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: only the navigator writes to the disk beyond `nini.edn`; the command gives ids and names and leaves making things to whoever calls it.*' || chr(10)

-- 3: the findings
UNION ALL SELECT 200, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 200 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 4: the decisions
UNION ALL SELECT 300 + row_number() OVER (ORDER BY d.date, CASE d.id
        WHEN '2026-12-08-nini-name-is-not-identity' THEN 0 WHEN '2026-12-08-nini-ids-are-crockford-counters' THEN 1
        WHEN '2026-12-08-nini-ids-grow-one-digit-and-wrap-at-the-cap' THEN 2 WHEN '2026-12-08-nini-names-unique-with-description-and-also' THEN 3
        WHEN '2026-12-08-nini-vocabulary-is-nini-edn' THEN 4 WHEN '2026-12-08-nini-two-programs-ports-and-adapters' THEN 5 ELSE 6 END, d.id),
    CASE WHEN d.id = '2026-12-08-nini-name-is-not-identity' THEN '## 4. The decisions' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 5: next, and what goes to argenv
UNION ALL SELECT 400, '## 5. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The id as decided and the failing test of the core are in [nini/](../../research/name-is-not-identity/2026-12-08/nini/): `cargo test` passes `tests/id.rs` and fails `tests/vocabulary.rs` until the core is built. Ask: `tad q next --about name-is-not-identity`' || chr(10) FROM steps
UNION ALL SELECT 450, '**For argenv''s owner** (upstream items, carried by the Top; argenv''s own base takes them only through its owner):' || chr(10) || chr(10)
    || string_agg('- ' || u.title || ' (`' || u.id || '`, ' || u.form || ', ' || u.state || ')', chr(10) ORDER BY u.id) || chr(10) || chr(10)
    || 'Ask: `tad q upstream --upstream argenv`' || chr(10) FROM ups u

-- 6: open
UNION ALL SELECT 480, '## 6. Still open' || chr(10) || chr(10)
    || string_agg('- ' || q.question || ' (`' || q.id || '`)', chr(10) ORDER BY q.id) || chr(10) FROM open_q q

-- 7: where it came from
UNION ALL SELECT 500, '## 7. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(replace(tu.text, chr(10), ' '), '<', '&lt;') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*Between his turns the Top relayed the concept back in its own words; his quotes of it are marked by his quotation marks, and the last "yes, lets go with it" started this research.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 501, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
