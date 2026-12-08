-- The graphs that live along Rust's lowering chain, from a survey, at once: a file of JSON Lines a research's
-- material holds (one object per line: id, pos, step, name, holds, graph, goes_in, comes_out, entry, how, live,
-- cost, nodes, edges, observed_on, observed_from, sources). A graph of the same id is replaced.
-- --survey   string   the JSON Lines file, a path in research/SUBJECT/DATE/
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT * FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', pos: 'INTEGER', step: 'VARCHAR', name: 'VARCHAR', holds: 'VARCHAR', graph: 'VARCHAR',
    goes_in: 'VARCHAR', comes_out: 'VARCHAR', entry: 'VARCHAR', how: 'VARCHAR', live: 'VARCHAR', cost: 'VARCHAR',
    nodes: 'BIGINT', edges: 'BIGINT', observed_on: 'DATE', observed_from: 'VARCHAR', sources: 'VARCHAR'});
DELETE FROM chain_graphs WHERE id IN (SELECT id FROM survey);
INSERT INTO chain_graphs (id, pos, step, name, holds, graph, goes_in, comes_out, entry, how, live, cost, nodes, edges, observed_on, observed_from, sources)
SELECT id, pos, step, name, holds, graph, goes_in, comes_out, entry, how, live, cost, nodes, edges,
       observed_on, nullif(observed_from, ''), nullif(sources, '') FROM survey;
