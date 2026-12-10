-- The names in a piece of code by who depends on them - its own, renamed; the ones other code, the device tree or
-- people read, kept - from a survey, at once: a file of JSON Lines a research's material holds (one object per line:
-- id, about, pos, group_name, renamed, depended_on_by, names, count, how_counted). A group of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', about: 'VARCHAR', pos: 'INTEGER', group_name: 'VARCHAR', renamed: 'BOOLEAN', depended_on_by: 'VARCHAR',
    names: 'VARCHAR', count: 'INTEGER', how_counted: 'VARCHAR'});
DELETE FROM name_groups WHERE id IN (SELECT id FROM survey);
INSERT INTO name_groups (id, about, pos, group_name, renamed, depended_on_by, names, count, how_counted, checked_on)
SELECT id, about, pos, group_name, renamed, depended_on_by, names, count, how_counted, current_date FROM survey;
