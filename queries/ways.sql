-- The proposals of the research for the ways agents and people learn from, as one document in Markdown, every line made
-- from the rows (proposals, proposal_changes, plain, examples): summary first, then per proposal the idea in the
-- world's words, our case, what changes tomorrow, an everyday example, and - folded - each exact change with the text
-- now beside the text proposed. One row per block, in order; the document is the md column, top to bottom:
--   tad q ways --format json | jq -r '.[].md' > docs/composed/ways.md
WITH
fence AS (SELECT chr(96) || chr(96) || chr(96) AS f),
changes AS (
    SELECT c.proposal, c.place,
           '<details><summary>' || c.kind || ' - ' || c.how || ': ' || c.place || '</summary>' || chr(10) || chr(10)
        || CASE WHEN c.current IS NOT NULL THEN '*Now (read from main at ' || c.read_at || '):*' || chr(10) || chr(10) || (SELECT f FROM fence) || 'text' || chr(10) || c.current || chr(10) || (SELECT f FROM fence) || chr(10) || chr(10) ELSE '' END
        || '*' || CASE WHEN c.how = 'add' THEN 'Proposed, new:' ELSE 'Proposed:' END || '*' || chr(10) || chr(10) || (SELECT f FROM fence) || 'text' || chr(10) || c.proposed || chr(10) || (SELECT f FROM fence) || chr(10) || chr(10)
        || '</details>' || chr(10) AS md
      FROM proposal_changes c),
per AS (
    SELECT p.id, p.rank,
           '## ' || p.rank || '. ' || p.title || chr(10) || chr(10)
        || '*' || p.finding || ' - would have prevented ' || p.pains || ' of ' || (SELECT count(*) FROM pains) || ' recorded pains; status: ' || p.status || '*' || chr(10) || chr(10)
        || '**The idea, in the world.** ' || p.world || chr(10) || chr(10)
        || '**Our case.** ' || p.pains_of || '.' || chr(10) || chr(10)
        || '**Tomorrow.** ' || p.tomorrow || chr(10) || chr(10)
        || coalesce('*For example.* ' || e.says || chr(10) || chr(10), '')
        || '**What changes, place by place** (' || (SELECT count(*) FROM proposal_changes c WHERE c.proposal = p.id) || '):' || chr(10) || chr(10)
        || coalesce((SELECT string_agg(ch.md, chr(10) ORDER BY ch.place) FROM changes ch WHERE ch.proposal = p.id), '') AS md
      FROM proposals p LEFT JOIN examples e ON e.about = p.example)
SELECT 0 AS ord,
       '# The ways, from one-research' || chr(10) || chr(10)
    || (SELECT says FROM plain WHERE about = 'ways-from-one-research' AND aspect = 'plainly') || chr(10) || chr(10)
    || '| # | Proposal | Pains it would have prevented | Places changed | Status |' || chr(10) || '|---|---|---|---|---|' || chr(10)
    || (SELECT string_agg('| ' || p.rank || ' | ' || p.title || ' | ' || p.pains || ' | ' || (SELECT count(*) FROM proposal_changes c WHERE c.proposal = p.id) || ' | ' || p.status || ' |', chr(10) ORDER BY p.rank) FROM proposals p) || chr(10) || chr(10)
    || 'A pain may count for more than one finding, so the numbers are not added up. Each proposal below says the idea as the world knows it, then our case, then the exact change; the text now and the text proposed are folded under each place.' || chr(10) AS md
UNION ALL SELECT rank, md FROM per
UNION ALL SELECT 90, '## Not carried' || chr(10) || chr(10) || says || chr(10) FROM plain WHERE about = 'ways-from-one-research' AND aspect = 'not-now'
UNION ALL SELECT 91, '## What happens next' || chr(10) || chr(10) || says || chr(10) FROM plain WHERE about = 'ways-from-one-research' AND aspect = 'next'
ORDER BY ord;
