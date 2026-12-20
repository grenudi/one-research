-- An IDE's features, from a survey, at once: a file of JSON Lines a research's material holds (one object per line:
-- id, ide, pos, feature, what, touches, notion, shot, docs_url, shown - shot | run | read - and observed_from). Each
-- checked on the day the survey is recorded. A feature of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --about    string   the question it answers
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', ide: 'VARCHAR', pos: 'INTEGER', feature: 'VARCHAR', what: 'VARCHAR', touches: 'VARCHAR',
    notion: 'VARCHAR', shot: 'VARCHAR', docs_url: 'VARCHAR', shown: 'VARCHAR', observed_from: 'VARCHAR'});
SELECT CASE WHEN count(*) > 0 THEN error('a feature shown as shot names its shot: ' || string_agg(id, ', ')) END
  FROM survey WHERE shown = 'shot' AND coalesce(shot, '') = '';
DELETE FROM ide_features WHERE id IN (SELECT id FROM survey);
INSERT INTO ide_features (id, about, ide, pos, feature, what, touches, notion, shot, docs_url, shown, observed_from, checked_on)
SELECT id, $about, ide, pos, feature, what, touches, nullif(notion, ''), nullif(shot, ''), nullif(docs_url, ''), shown,
       nullif(observed_from, ''), current_date FROM survey;
