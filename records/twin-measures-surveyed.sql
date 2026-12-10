-- The measures of two twins of one piece of code - abbreviated and spelled out - from a survey, at once: a file of JSON
-- Lines a research's material holds (one object per line: id, about, pos, measure, abbreviated, spelled_out, chart -
-- bars when both are numbers worth drawing side by side, else none - and how, the command or method). Each counted on
-- the day the survey is recorded. A measure of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', about: 'VARCHAR', pos: 'INTEGER', measure: 'VARCHAR', abbreviated: 'VARCHAR', spelled_out: 'VARCHAR',
    chart: 'VARCHAR', how: 'VARCHAR'});
SELECT CASE WHEN count(*) > 0 THEN error('chart bars needs two numbers: ' || string_agg(id, ', ')) END
  FROM survey WHERE chart = 'bars' AND (try_cast(abbreviated AS DOUBLE) IS NULL OR try_cast(spelled_out AS DOUBLE) IS NULL);
DELETE FROM twin_measures WHERE id IN (SELECT id FROM survey);
INSERT INTO twin_measures (id, about, pos, measure, abbreviated, spelled_out, chart, how, counted_on)
SELECT id, about, pos, measure, abbreviated, spelled_out, chart, how, current_date FROM survey;
