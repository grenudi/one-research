-- A concept of ours as one page for any reader, composed from its notion's row and the rows that notion names: what
-- it is, in plain words, as the world knows it, the decisions it rests on (each decision named in the notion's line),
-- where it was first used (the questions those decisions answer, their pages and findings), the author's words that
-- brought it, and the sources. One query writes every page in docs/composed/concepts/; each page's row in
-- composed_pages gives the notion as its param. The research pages show the same rows - nothing is copied.
-- --of   string   the notion's id (tad q notions)
-- One row per block:
--   tad q concept --of lens --format json | jq -r '.[].md' > docs/composed/concepts/lens.md
WITH
n AS (SELECT * FROM notions WHERE id = $of),
dids AS (SELECT DISTINCT unnest(regexp_extract_all((SELECT what FROM n), '20[0-9]{2}-[0-9]{2}-[0-9]{2}-[a-z0-9-]*[a-z0-9]')) AS id),
d AS (SELECT dc.* FROM decisions dc JOIN dids ON dids.id = dc.id),
q AS (SELECT DISTINCT about AS id FROM d WHERE about IS NOT NULL),
res AS (SELECT r.*, row_number() OVER (ORDER BY r.date, r.id) AS pos FROM research r JOIN q ON q.id = r.about WHERE r.id NOT LIKE '%-how-it-stands'),
cited AS (SELECT DISTINCT trim(x) AS sid FROM (
            SELECT unnest(string_split((SELECT world_sources FROM n), ',')) AS x
            UNION ALL SELECT unnest(string_split(sources, ',')) FROM res WHERE sources IS NOT NULL))

SELECT 0 AS ord, '# ' || n.name || chr(10) || chr(10)
    || '**What it is.** ' || n.what || chr(10) || chr(10)
    || coalesce('**In plain words.** ' || n.explained || chr(10) || chr(10), '')
    || coalesce('**As the world knows it.** ' || n.world || chr(10) || chr(10), '')
    || coalesce('*Also called:* ' || n.also_called || '. ', '') || coalesce('*Seen outside us:* ' || n.outside || chr(10) || chr(10), '')
    || '---' || chr(10) || chr(10)
    || '*How to read this. A concept of ours, composed from the research database (`tad q concept --of ' || n.id || '`): its notion (`tad q row --id ' || n.id || '`), the '
    || (SELECT count(*) FROM d) || ' decisions it names, the ' || (SELECT count(*) FROM res) || ' findings of the question' || CASE WHEN (SELECT count(*) FROM q) > 1 THEN 's' ELSE '' END || ' it came out of, and the author''s words - the same rows the research pages show, nothing copied. Noted ' || CAST(n.noted AS VARCHAR) || '. The other concepts are listed at the end.*' || chr(10) AS md
    FROM n

-- 1: the decisions it rests on
UNION ALL SELECT 100 + row_number() OVER (ORDER BY d.date, d.id),
    CASE WHEN row_number() OVER (ORDER BY d.date, d.id) = 1 THEN '## What it rests on' || chr(10) || chr(10) ELSE '' END
    || '**' || d.brief || '** (`' || d.id || '`, ' || CAST(d.date AS VARCHAR) || coalesce(', amends `' || d.amends || '`', '') || ')' || chr(10) || chr(10)
    || replace(d.decision, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '*Why.* ' || d.why || chr(10) || chr(10)
    || coalesce('<details><summary>What was weighed and not chosen</summary>' || chr(10) || chr(10) || replace(d.rejected, chr(10), chr(10) || chr(10)) || chr(10) || chr(10) || '</details>' || chr(10) || chr(10), '')
    || '*Binds:* ' || coalesce(d.scope, 'not said') || '.' || chr(10)
    FROM d

-- 2: where it was first used
UNION ALL SELECT 200, '## Where it was first used' || chr(10) || chr(10)
    || string_agg('**' || coalesce(qq.question, q.id) || '** (`' || q.id || '`)' || chr(10) || chr(10)
        || coalesce('The whole of it: [' || replace(cp.page, 'docs/composed/', '') || '](../' || replace(cp.page, 'docs/composed/', '') || ').' || chr(10) || chr(10), '')
        || coalesce((SELECT string_agg('- ' || r.brief || ' (`tad q row --id ' || r.id || '`)', chr(10) ORDER BY r.pos) FROM res r WHERE r.about = q.id) || chr(10), ''),
        chr(10) ORDER BY q.id) || chr(10)
    FROM q LEFT JOIN questions qq ON qq.id = q.id LEFT JOIN composed_pages cp ON cp.about = q.id AND cp.param IS NULL AND cp.page NOT LIKE 'docs/composed/how-is/%'

-- 3: the author's words
UNION ALL SELECT 300, '## Where it came from' || chr(10) || chr(10)
    || string_agg('*The author, ' || CAST(tu."at" AS VARCHAR) || ':* "' || replace(replace(tu.text, chr(10), ' '), '<', '&lt;') || '" (`tad q row --id ' || tu.id || '`)', chr(10) || chr(10) ORDER BY tu."at") || chr(10)
    FROM turns tu JOIN q ON q.id = tu.about

-- 4: sources, and the other concepts
UNION ALL SELECT 400, '<details><summary>The ' || count(*) || ' sources, each with what was taken and the day it was read</summary>' || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || ') - ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
UNION ALL SELECT 500, '## The concepts' || chr(10) || chr(10)
    || string_agg('- ' || CASE WHEN cp.param = $of THEN '**' || nn.name || '** (this page)' ELSE '[' || nn.name || '](' || regexp_extract(cp.page, '[^/]+$') || ')' END || ' - ' || cp.brief, chr(10) ORDER BY nn.name) || chr(10)
    FROM composed_pages cp JOIN notions nn ON nn.id = cp.param WHERE cp.query = 'concept'
ORDER BY ord;
