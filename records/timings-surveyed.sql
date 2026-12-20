-- Timings our own runs counted, from a survey, at once: a file of JSON Lines a research's material holds (one object
-- per line: id, series, pos, what, ms, rss_kb, note, how - the command, so it can be counted again - observed_from).
-- Each observed on the day the survey is recorded. A timing of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --about    string   the question it answers
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', series: 'VARCHAR', pos: 'INTEGER', what: 'VARCHAR', ms: 'INTEGER', rss_kb: 'INTEGER',
    note: 'VARCHAR', how: 'VARCHAR', observed_from: 'VARCHAR'});
DELETE FROM timings WHERE id IN (SELECT id FROM survey);
INSERT INTO timings (id, about, series, pos, what, ms, rss_kb, note, how, observed_on, observed_from)
SELECT id, $about, series, pos, what, ms, rss_kb, nullif(note, ''), how, current_date, observed_from FROM survey;
