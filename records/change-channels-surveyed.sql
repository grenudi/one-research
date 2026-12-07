-- The ways a change of state reaches those it affects, from a survey, at once: a file of JSON Lines a research's
-- material holds (one object per line: id, name, layer, watches, tells, who, at, why, carries, orders, misses,
-- sources). A way of the same id is replaced; every row names the survey's source.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --sources  string?  the survey's own source ids, comma-separated, added to each row's own
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', name: 'VARCHAR', layer: 'VARCHAR', watches: 'VARCHAR', tells: 'VARCHAR', who: 'VARCHAR', "at": 'VARCHAR',
    why: 'VARCHAR', carries: 'VARCHAR', orders: 'VARCHAR', misses: 'VARCHAR', sources: 'VARCHAR'});
DELETE FROM change_channels WHERE id IN (SELECT id FROM survey);
INSERT INTO change_channels (id, name, layer, watches, tells, who, "at", why, carries, orders, misses, sources, checked_on)
SELECT id, name, layer, watches, tells, who, "at", why, carries, orders, nullif(misses, ''),
       CASE WHEN $sources IS NULL THEN sources ELSE sources || ', ' || $sources END, current_date
  FROM survey;
