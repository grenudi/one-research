-- How a program reaches each layer of its own composition (a Rust program, or a Clojure program its own and the JVM's), from a survey, at once: a file of JSON Lines a
-- research's material holds (one object per line: layer, how, tools, stable, users, sources). A row of the same layer
-- is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    layer: 'VARCHAR', how: 'VARCHAR', tools: 'VARCHAR', stable: 'VARCHAR', users: 'VARCHAR', sources: 'VARCHAR'});
DELETE FROM layer_reach WHERE layer IN (SELECT layer FROM survey);
INSERT INTO layer_reach (layer, how, tools, stable, users, sources, checked_on)
SELECT layer, how, tools, stable, nullif(users, ''), nullif(sources, ''), current_date FROM survey;
