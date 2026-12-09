-- The hooks into the stages of a lowering chain, from a survey, at once: a file of JSON Lines a research's
-- material holds (one object per line: id, pos, stage (a Rust stage) or step (a stage of another chain, in pipeline_stages), layer, hook, channel, reads, writes, inside_rustc, users,
-- measured, observed_on, observed_from, sources). A hook of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', pos: 'INTEGER', stage: 'VARCHAR', step: 'VARCHAR', layer: 'VARCHAR', hook: 'VARCHAR', channel: 'VARCHAR',
    reads: 'VARCHAR', writes: 'VARCHAR', inside_rustc: 'BOOLEAN', users: 'VARCHAR', measured: 'VARCHAR',
    observed_on: 'DATE', observed_from: 'VARCHAR', sources: 'VARCHAR'});
SELECT CASE WHEN count(*) > 0 THEN error('a hook names a Rust stage or a step of another chain, one of the two: ' || string_agg(id, ', ')) END
  FROM survey WHERE (nullif(stage, '') IS NULL) = (nullif(step, '') IS NULL);
DELETE FROM stage_hooks WHERE id IN (SELECT id FROM survey);
INSERT INTO stage_hooks (id, pos, stage, step, layer, hook, channel, reads, writes, inside_rustc, users, measured, observed_on, observed_from, sources)
SELECT id, pos, nullif(stage, ''), nullif(step, ''), nullif(layer, ''), hook, channel, reads, writes, inside_rustc, nullif(users, ''), nullif(measured, ''),
       observed_on, nullif(observed_from, ''), nullif(sources, '') FROM survey;
