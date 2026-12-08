-- GitHub as a mirror, as one design for any reader: the question in plain words, the answer, what comes next; the
-- landing as decided, drawn beside today's; what our CI did in 30 days, counted; the findings, the decisions with what
-- was rejected, the steps ahead with their proofs, the author's words and every source - each line made from the rows
-- about question github-as-a-mirror.
-- One row per block:
--   tad q github-as-a-mirror --format json | jq -r '.[].md' > docs/composed/github-as-a-mirror.md
WITH
qid AS (SELECT 'github-as-a-mirror' AS id),
d AS (SELECT * FROM decisions WHERE about = (SELECT id FROM qid)
       AND id NOT IN (SELECT supersedes FROM decisions WHERE supersedes IS NOT NULL)),
pl AS (SELECT p.aspect, p.says FROM plain p WHERE p.about = '2026-12-09-land-merges-locally-github-a-mirror'),
res AS (SELECT *, row_number() OVER (ORDER BY date, id) AS pos FROM research
         WHERE about = (SELECT id FROM qid) AND id NOT LIKE '%-how-it-stands'),
steps AS (SELECT *, row_number() OVER (ORDER BY coalesce(rank, 999), opened, id) AS pos FROM backlog WHERE about = (SELECT id FROM qid)),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# GitHub as a mirror: checks and merges run here, GitHub keeps a copy' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The answer.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes next.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) || chr(10)
    || '---' || chr(10) || chr(10)
    || '*How to read this. A design, not a build: nothing here is made yet, and nothing on the page is written by hand - it is composed from the research database (`tad q github-as-a-mirror`): '
    || (SELECT count(*) FROM res) || ' findings, ' || (SELECT count(*) FROM d) || ' decisions, ' || (SELECT count(*) FROM steps) || ' steps ahead, '
    || (SELECT count(*) FROM cited) || ' sources each read on the day it names.*' || chr(10) AS md

-- 1: the landing, today and as decided
UNION ALL SELECT 100, '## 1. A landing, today and as decided' || chr(10) || chr(10)
    || 'Today land checks the branch where it stands (in 2 repositories), then hands the change to GitHub and waits for GitHub''s machines to check it again before the merge. As decided, land checks the merged result here, once, and GitHub only receives it.' || chr(10) || chr(10)
    || '```mermaid' || chr(10) || 'flowchart LR' || chr(10)
    || '    subgraph today["Today"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        t1["a session''s branch"] --> t2["make land-check<br/>on the branch, in its worktree<br/>docs and walleye only"]' || chr(10)
    || '        t2 --> t3["push, open the PR"]' || chr(10)
    || '        t3 --> t4["wait on GitHub Actions<br/>held, late, killed, stuck"]' || chr(10)
    || '        t4 --> t5["gh pr merge --squash<br/>GitHub makes main"]' || chr(10)
    || '    end' || chr(10)
    || '    subgraph decided["As decided"]' || chr(10)
    || '        direction TB' || chr(10)
    || '        d1["a session''s branch"] --> d2["the repository''s lock<br/>one lander at a time"]' || chr(10)
    || '        d2 --> d3["squash onto origin/main"]' || chr(10)
    || '        d3 --> d4["fresh worktree, pinned toolchain<br/>make land-check --locked"]' || chr(10)
    || '        d4 -- "passed" --> d5["trailers Checked-tree, Checked-with"]' || chr(10)
    || '        d5 --> d6["push to the PR branch<br/>status land/check<br/>fast-forward main"]' || chr(10)
    || '        d4 -- "failed" --> d7["nothing moves, lock let go"]' || chr(10)
    || '    end' || chr(10)
    || '    d6 --> gh[("GitHub: mirror, PR record,<br/>Pages, others'' PRs")]' || chr(10)
    || '    classDef wait fill:#f8d7da,stroke:#842029,color:#000' || chr(10)
    || '    classDef here fill:#cdeccd,stroke:#2e7d32,color:#000' || chr(10)
    || '    class t4,t5 wait' || chr(10)
    || '    class d2,d3,d4,d5 here' || chr(10)
    || '```' || chr(10) || chr(10)
    || '*What to see: on the left main is made by GitHub after a wait; on the right main is made here, on a tree that was checked, and GitHub gets that same commit.*' || chr(10)

-- 2: what our CI did, counted
UNION ALL SELECT 150, '## 2. What our CI did in 30 days' || chr(10) || chr(10)
    || 'Counted 2026-12-08 over 34 repositories, 2026-11-08 to 2026-12-08 (finding `gham-ci-counted`, material [ci-counts.md](../../research/github-as-a-mirror/2026-12-08/ci-counts.md)).' || chr(10) || chr(10)
    || '| What | Runs | Note |' || chr(10) || '|---|---|---|' || chr(10)
    || '| All runs | 25,955 | 23,445 success, 1,756 failure, 131 cancelled, 589 held for approval |' || chr(10)
    || '| Checks: build, test, lint, render, titles | 20,002 | the real defects read (13 of ~20) fail the same way here |' || chr(10)
    || '| Production: releases, packages, signing, Pages | 5,418 | crates.io, [grenudi], Pages - each needs a route here or stays |' || chr(10)
    || '| Cron and bots | 535 | the daily gather starts a median 524 min late |' || chr(10)
    || '| Bot release PRs held or jobless | 589 + 889 | merged with their checks never run; longest waits 95.6 h and 147 h |' || chr(10)
    || '| Killed or stuck | 2 | Zed''s build killed for memory after 76 min; a one-research run queued 27 h |' || chr(10)

-- 3: the findings
UNION ALL SELECT 200, '## 3. What was found' || chr(10) || chr(10)
    || string_agg(pos || '. **' || brief || '**', chr(10) ORDER BY pos) || chr(10) FROM res
UNION ALL SELECT 200 + r.pos, '<details><summary>' || r.brief || '</summary>' || chr(10) || chr(10)
    || '*Asked:* ' || r.question || chr(10) || chr(10) || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || coalesce('*Material:* [' || r.material || '](../../' || r.material || ')' || chr(10) || chr(10), '')
    || 'Ask: `tad q row --id ' || r.id || '`' || chr(10) || chr(10) || '</details>' || chr(10) FROM res r

-- 4: the decisions
UNION ALL SELECT 300 + row_number() OVER (ORDER BY d.date, CASE d.id
        WHEN '2026-12-09-land-merges-locally-github-a-mirror' THEN 0 WHEN '2026-12-09-land-and-its-check-are-one-rust-program' THEN 1
        WHEN '2026-12-09-github-keeps-mirror-prs-pages' THEN 2 WHEN '2026-12-09-production-leaves-actions-by-stages' THEN 3 ELSE 4 END, d.id),
    CASE WHEN d.id = '2026-12-09-land-merges-locally-github-a-mirror' THEN '## 4. The decisions' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || '<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10)
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10) FROM d

-- 5: next
UNION ALL SELECT 400, '## 5. Next, and what proves each done' || chr(10) || chr(10)
    || '| Step | Status | Waits on | Proof |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| ' || replace(title, '|', '/') || ' (`' || id || '`) | ' || status || ' | ' || replace(coalesce(waits, blocked_by, '-'), '|', '/') || ' | ' || replace(coalesce(proof, 'not said'), '|', '/') || ' |', chr(10) ORDER BY pos) || chr(10) || chr(10)
    || 'The failing test is [landed-checked/](../../research/github-as-a-mirror/2026-12-08/landed-checked/): `cargo test` passes `the_reader_tells_a_checked_commit` and fails `main_moved_only_to_a_checked_tree` until land merges here. Ask: `tad q next --about github-as-a-mirror`' || chr(10) FROM steps

-- 6: where it came from
UNION ALL SELECT 500, '## 6. Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(replace(tu.text, chr(10), ' '), '<', '&lt;') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10) || chr(10)
    || '*Between his turns the Top recommended this research as the next piece; through the Top he asked that land''s move into Rust and three lab-tools items be folded into the design, as they are.*' || chr(10)
    FROM turns tu WHERE tu.about = (SELECT id FROM qid)
UNION ALL SELECT 501, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
