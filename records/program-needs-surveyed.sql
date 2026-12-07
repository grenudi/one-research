-- The needs of a survey of the tree, at once, from a file of JSON Lines a research's material holds (one object per
-- line: id, parent, pos, name, icon, meaning, named_by, provided_here, providers, duplicates, observed_on,
-- observed_from, sources). A need of the same id is replaced; every row names the survey's source.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
-- --sources  string   the survey's source ids, comma-separated, added to each row's own
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', parent: 'VARCHAR', pos: 'INTEGER', name: 'VARCHAR', icon: 'VARCHAR', meaning: 'VARCHAR',
    named_by: 'VARCHAR', provided_here: 'VARCHAR', providers: 'INTEGER', duplicates: 'VARCHAR', observed_on: 'DATE',
    observed_from: 'VARCHAR', sources: 'VARCHAR'});
DELETE FROM program_needs WHERE id IN (SELECT id FROM survey);
INSERT INTO program_needs (id, parent, pos, name, icon, meaning, named_by, provided_here, providers, duplicates, observed_on, observed_from, sources, checked_on)
SELECT id, nullif(parent, ''), pos, name, nullif(icon, ''), meaning, nullif(named_by, ''), nullif(provided_here, ''), providers,
       nullif(duplicates, ''), observed_on, nullif(observed_from, ''),
       CASE WHEN nullif(sources, '') IS NULL THEN $sources ELSE sources || ', ' || $sources END, current_date
  FROM survey;
