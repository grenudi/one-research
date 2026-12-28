-- Sun Chuanqi's projects beside ours, for a reader with a few minutes: the question and the answer in plain words, one
-- table over the four works, each work as read (what it is, the same, further, elsewhere), what our own people answered,
-- what it left open (closed as discarded), the author's words and the sources - each line made from the rows about sun-chuanqi-and-one.
-- One row per block:
--   tad q sun-chuanqi-and-one --format json | jq -r '.[].md' > docs/composed/sun-chuanqi-and-one.md
WITH
works AS (
  SELECT * FROM (VALUES
    (1, 'sun-canvas-read', 'continuous-ui'),
    (2, 'sun-upstream-read', 'sun-upstream'),
    (3, 'sun-spaceship-read', 'spaceship'),
    (4, 'sun-thesis-read', 'hold-that-thought')
  ) AS w (pos, research, candidate)
),
res AS (SELECT * FROM research WHERE about = 'sun-chuanqi-and-one'),
pl AS (SELECT p.aspect, p.says FROM plain p WHERE p.about = 'sun-owners-answered'),
cited AS (SELECT DISTINCT trim(s) AS sid FROM (SELECT unnest(string_split(sources, ',')) AS s FROM res WHERE sources IS NOT NULL))

SELECT 0 AS ord, '**discarded-archived-fruitless-chuanqisun-tryout: tried and found of no use for us; view only, do not change, fix or build on it.**' || chr(10) || chr(10) || '# Sun Chuánqí''s projects beside ours' || chr(10) || chr(10)
    || '**The question.** ' || (SELECT says FROM pl WHERE aspect = 'problem') || chr(10) || chr(10)
    || '**The verdict.** ' || (SELECT says FROM pl WHERE aspect = 'idea') || chr(10) || chr(10)
    || '**What comes of it.** ' || (SELECT says FROM pl WHERE aspect = 'next') || chr(10) AS md

UNION ALL SELECT 100, '| Work | Licence | For us | Why |' || chr(10) || '|---|---|---|---|' || chr(10)
    || string_agg('| [' || c.name || '](' || c.home || ') | ' || c.licence || ' | ' || c.stance || ' | ' || replace(c.why, '|', '/') || ' |', chr(10) ORDER BY w.pos) || chr(10)
    FROM works w JOIN candidates c ON c.id = w.candidate

UNION ALL SELECT 200 + w.pos, '## ' || w.pos || '. ' || c.name || chr(10) || chr(10)
    || replace(r.found, chr(10), chr(10) || chr(10)) || chr(10)
    FROM works w JOIN res r ON r.id = w.research JOIN candidates c ON c.id = w.candidate

UNION ALL SELECT 300, '## 5. What those whose parts it touches say' || chr(10) || chr(10)
    || replace(found, chr(10), chr(10) || chr(10)) || chr(10) FROM res WHERE id = 'sun-owners-answered'

UNION ALL SELECT 400, '## 6. What it left open, now closed as discarded' || chr(10) || chr(10)
    || string_agg('- ' || q.question || ' (`' || q.id || '`)', chr(10) ORDER BY w.pos) || chr(10)
    FROM questions q JOIN works w ON w.candidate = q.about

UNION ALL SELECT 500, '<details><summary>What was looked at, what was left out</summary>' || chr(10) || chr(10)
    || replace(found, chr(10), chr(10) || chr(10)) || chr(10) || chr(10)
    || 'File by file, with the commits: [what was read](../../' || material || 'README.md).' || chr(10) || chr(10) || '</details>' || chr(10)
    FROM res WHERE id = 'sun-left-out'

UNION ALL SELECT 501, '<details><summary>The author''s words, and the ' || (SELECT count(*) FROM cited) || ' sources</summary>' || chr(10) || chr(10)
    || (SELECT string_agg('*The author, ' || CAST(CAST(tu."at" AS DATE) AS VARCHAR) || ':* "' || replace(replace(trim(tu.text), chr(10), ' '), '<', '&lt;') || '"', chr(10) || chr(10) ORDER BY tu."at") FROM turns tu WHERE tu.about = 'sun-chuanqi-and-one')
    || chr(10) || chr(10)
    || string_agg('- [' || s.title || '](' || s.url || '): ' || coalesce(s.takes, ''), chr(10) ORDER BY s.id) || chr(10) || chr(10) || '</details>' || chr(10)
    FROM sources s JOIN cited c ON c.sid = s.id
ORDER BY ord;
