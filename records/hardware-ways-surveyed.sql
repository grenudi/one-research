-- The ways a program meets the hardware it runs on, from a survey, at once: a file of JSON Lines a research's material
-- holds (one object per line: id, name, family, layer, chosen_at, unit, fallback, linux, status, what, limits, sources).
-- A way of the same id is replaced; every row names the survey's source.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --sources  string?  the survey's own source ids, comma-separated, added to each row's own
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', name: 'VARCHAR', family: 'VARCHAR', layer: 'VARCHAR', chosen_at: 'VARCHAR', unit: 'VARCHAR',
    fallback: 'VARCHAR', linux: 'VARCHAR', status: 'VARCHAR', what: 'VARCHAR', limits: 'VARCHAR', sources: 'VARCHAR'});
DELETE FROM hardware_ways WHERE id IN (SELECT id FROM survey);
INSERT INTO hardware_ways (id, name, family, layer, chosen_at, unit, fallback, linux, status, what, limits, sources, checked_on)
SELECT id, name, family, layer, chosen_at, unit, fallback, linux, status, what, nullif(limits, ''),
       CASE WHEN $sources IS NULL THEN nullif(sources, '') ELSE coalesce(nullif(sources, '') || ', ', '') || $sources END, current_date
  FROM survey;
