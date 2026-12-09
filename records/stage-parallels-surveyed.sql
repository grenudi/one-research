-- The parallels between the stages of one lowering chain and Rust's, from a survey, at once: a file of JSON Lines a
-- research's material holds (one object per line: id, from_step, to_step, kind, alike, differs, sources; to_step empty
-- for kind none, and only then). A parallel of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', from_step: 'VARCHAR', to_step: 'VARCHAR', kind: 'VARCHAR', alike: 'VARCHAR', differs: 'VARCHAR', sources: 'VARCHAR'});
SELECT CASE WHEN count(*) > 0 THEN error('kind none, and only none, leaves to_step empty: ' || string_agg(id, ', ')) END
  FROM survey WHERE (kind = 'none') <> (nullif(to_step, '') IS NULL);
DELETE FROM stage_parallels WHERE id IN (SELECT id FROM survey);
INSERT INTO stage_parallels (id, from_step, to_step, kind, alike, differs, sources, checked_on)
SELECT id, from_step, nullif(to_step, ''), kind, nullif(alike, ''), differs, nullif(sources, ''), current_date FROM survey;
