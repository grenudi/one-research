-- The parts of a naming frame, from a survey, at once: a file of JSON Lines a research's material holds (one object
-- per line: id, about, pos, part, answers - the one of the eleven questions it answers (thing_questions), written -
-- where it is written, example - the part in one name, says - what it holds, decided_by - the decision). A part of the
-- same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', about: 'VARCHAR', pos: 'INTEGER', part: 'VARCHAR', answers: 'VARCHAR', written: 'VARCHAR',
    example: 'VARCHAR', says: 'VARCHAR', decided_by: 'VARCHAR'});
DELETE FROM frame_parts WHERE id IN (SELECT id FROM survey);
INSERT INTO frame_parts (id, about, pos, part, answers, written, example, says, decided_by)
SELECT id, about, pos, part, answers, written, example, says, decided_by FROM survey;
