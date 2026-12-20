-- The causes of a program's slowness, from a survey, at once: a file of JSON Lines a research's material holds (one
-- object per line: id, pos, part, cause, nature - inherent | fixable | fixed - evidence, measured, observed_from,
-- sources). A cause with a measure is observed on the day the survey is recorded. A cause of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --about    string   the question it answers
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', pos: 'INTEGER', part: 'VARCHAR', cause: 'VARCHAR', nature: 'VARCHAR', evidence: 'VARCHAR',
    measured: 'VARCHAR', observed_from: 'VARCHAR', sources: 'VARCHAR'});
SELECT CASE WHEN count(*) > 0 THEN error('a measure says what it was observed from: ' || string_agg(id, ', ')) END
  FROM survey WHERE coalesce(measured, '') <> '' AND coalesce(observed_from, '') = '';
DELETE FROM slowness_causes WHERE id IN (SELECT id FROM survey);
INSERT INTO slowness_causes (id, about, pos, part, cause, nature, evidence, measured, observed_on, observed_from, sources)
SELECT id, $about, pos, part, cause, nature, evidence, nullif(measured, ''),
       CASE WHEN coalesce(measured, '') <> '' THEN current_date END, nullif(observed_from, ''), nullif(sources, '')
  FROM survey;
