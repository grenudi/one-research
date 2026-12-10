-- Code excerpts of an experiment, before and after, from a survey, at once: a file of JSON Lines a research's material
-- holds (one object per line: id, about, pos, place, lines, before, after, shows, attribution, source), each pair
-- copied from the two files the source names, at the lines given; attribution says whose code it is and under what
-- terms - the files, the commit with a link, the licence and the authors - and is shown under the excerpt. An excerpt
-- of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', about: 'VARCHAR', pos: 'INTEGER', place: 'VARCHAR', lines: 'VARCHAR', before: 'VARCHAR', after: 'VARCHAR',
    shows: 'VARCHAR', attribution: 'VARCHAR', source: 'VARCHAR'});
SELECT CASE WHEN count(*) > 0 THEN error('an excerpt without its attribution: ' || string_agg(id, ', ')) END
  FROM survey WHERE coalesce(attribution, '') = '';
DELETE FROM code_excerpts WHERE id IN (SELECT id FROM survey);
INSERT INTO code_excerpts (id, about, pos, place, lines, before, after, shows, attribution, source, checked_on)
SELECT id, about, pos, place, lines, before, after, shows, attribution, source, current_date FROM survey;
