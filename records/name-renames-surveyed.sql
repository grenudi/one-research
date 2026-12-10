-- The names a piece of code owns and what each became, from a survey, at once: a file of JSON Lines a research's
-- material holds (one object per line: id, about, abbreviated, spelled_out, scope, kind, nature, declared_at - the
-- line of its declaration in the abbreviated file). A rename of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', about: 'VARCHAR', abbreviated: 'VARCHAR', spelled_out: 'VARCHAR', scope: 'VARCHAR', kind: 'VARCHAR',
    nature: 'VARCHAR', declared_at: 'INTEGER'});
DELETE FROM name_renames WHERE id IN (SELECT id FROM survey);
INSERT INTO name_renames (id, about, abbreviated, spelled_out, scope, kind, nature, declared_at, checked_on)
SELECT id, about, abbreviated, spelled_out, scope, kind, nature, declared_at, current_date FROM survey;
