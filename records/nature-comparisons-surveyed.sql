-- A system of theirs set beside one of ours by nature, aspect by aspect, from a survey, at once: a file of JSON Lines
-- a research's material holds (one object per line: id, pos, theirs_is, ours_is, aspect, theirs, ours, better -
-- theirs | ours | both | neither | differ - take, sources). Each checked on the day the survey is recorded. A row
-- of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --about    string   the question it answers
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', pos: 'INTEGER', theirs_is: 'VARCHAR', ours_is: 'VARCHAR', aspect: 'VARCHAR', theirs: 'VARCHAR',
    ours: 'VARCHAR', better: 'VARCHAR', take: 'VARCHAR', sources: 'VARCHAR'});
DELETE FROM nature_comparisons WHERE id IN (SELECT id FROM survey);
INSERT INTO nature_comparisons (id, about, pos, theirs_is, ours_is, aspect, theirs, ours, better, take, sources, checked_on)
SELECT id, $about, pos, theirs_is, ours_is, aspect, theirs, ours, better, nullif(take, ''), nullif(sources, ''), current_date
  FROM survey;
