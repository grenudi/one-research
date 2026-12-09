-- The stages of a lowering chain and their substages - Rust's, or Clojure's and the JVM's - from a survey, at once: a file of JSON Lines a research's
-- material holds (one object per line: id, pos, parent, name, flow, short, short_for, lives, happens, comes_in, goes_out,
-- done_by, where_url, guide_url, api_url, started_by, layer, observed_on, observed_from, sources, chain: rust or clojure-jvm, rust when absent - the
-- surveys made before chain was a field). A stage of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', pos: 'INTEGER', parent: 'VARCHAR', name: 'VARCHAR', flow: 'VARCHAR', short: 'VARCHAR', short_for: 'VARCHAR',
    lives: 'VARCHAR', happens: 'VARCHAR', comes_in: 'VARCHAR', goes_out: 'VARCHAR', done_by: 'VARCHAR',
    where_url: 'VARCHAR', guide_url: 'VARCHAR', api_url: 'VARCHAR', started_by: 'VARCHAR', layer: 'VARCHAR', observed_on: 'DATE', observed_from: 'VARCHAR',
    sources: 'VARCHAR', chain: 'VARCHAR'});
DELETE FROM pipeline_stages WHERE id IN (SELECT id FROM survey);
INSERT INTO pipeline_stages (id, chain, pos, parent, name, flow, short, short_for, lives, happens, comes_in, goes_out, done_by, where_url, guide_url, api_url, started_by, layer, observed_on, observed_from, sources)
SELECT id, coalesce(nullif(chain, ''), 'rust'), pos, nullif(parent, ''), name, flow, nullif(short, ''), nullif(short_for, ''), lives, happens, comes_in, goes_out,
       done_by, where_url, nullif(guide_url, ''), nullif(api_url, ''), started_by, nullif(layer, ''), observed_on, nullif(observed_from, ''), nullif(sources, '') FROM survey;
