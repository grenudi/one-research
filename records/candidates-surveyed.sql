-- The candidates of a survey of a whole field, at once, from a file of JSON Lines a research's material holds
-- (one object per line: id, name, lineage, memory, host, typing, purpose, maturity, seen, users, note, url,
-- licence, satisfied_by). A candidate already in the base keeps its own weighing - its types, stance and why -
-- and only gains the group fields it lacks; a new one takes its stance from the ruling on its group for the
-- question (tad q rulings), the ruling's reason as its why. Every row names the survey's source.
-- --survey      string    the JSON Lines file, a path in research/SUBJECT/DATE/
-- --family      string    the family of the new rows: lisp | declared-needs | ...
-- --question    string    the question whose rulings give a new row its stance
-- --ruled-by    string    the field the rulings are by: memory | purpose | lineage | maturity | typing | satisfied_by
-- --sources     string    the survey's source id (tad r source), and any others, comma-separated
SELECT CASE WHEN $survey NOT LIKE 'research/%' THEN error('a survey is a research''s material: ' || $survey) END;
SELECT CASE WHEN NOT EXISTS (SELECT 1 FROM rulings WHERE question = $question AND dimension = $ruled_by)
            THEN error('no rulings for ' || $question || ' by ' || $ruled_by || ': record them first (ikb ruling)') END;
CREATE OR REPLACE TEMP TABLE survey AS
SELECT id, name, nullif(lineage, '') AS lineage, nullif(memory, '') AS memory, host, nullif(typing, '') AS typing,
       nullif(purpose, '') AS purpose, nullif(maturity, '') AS maturity, seen, users, note, url, licence,
       nullif(satisfied_by, '') AS satisfied_by
  FROM read_json($survey, format = 'newline_delimited', columns = {
    id: 'VARCHAR', name: 'VARCHAR', lineage: 'VARCHAR', memory: 'VARCHAR', host: 'VARCHAR', typing: 'VARCHAR',
    purpose: 'VARCHAR', maturity: 'VARCHAR', seen: 'VARCHAR', users: 'VARCHAR', note: 'VARCHAR', url: 'VARCHAR',
    licence: 'VARCHAR', satisfied_by: 'VARCHAR'});
-- the ones already weighed by hand: only the group fields they lack
UPDATE candidates c SET
    lineage = coalesce(c.lineage, s.lineage), memory = coalesce(c.memory, s.memory), typing = coalesce(c.typing, s.typing),
    purpose = coalesce(c.purpose, s.purpose), maturity = coalesce(c.maturity, s.maturity),
    users = coalesce(c.users, nullif(s.users, '')), home = coalesce(c.home, nullif(s.url, '')),
    satisfied_by = coalesce(c.satisfied_by, s.satisfied_by), runtime = coalesce(c.runtime, s.host)
  FROM survey s WHERE s.id = c.id;
-- the new ones: stance from their group's ruling
INSERT INTO candidates (id, name, family, types, licence, activity, stance, why, sources, runtime, lineage, memory, typing,
                        purpose, maturity, users, home, satisfied_by, checked_on)
SELECT s.id, s.name, $family, coalesce(nullif(s.note, ''), s.name), nullif(s.licence, ''), s.seen || ' (seen ' || CAST(current_date AS VARCHAR) || ')',
       r.stance, 'by its group (' || $ruled_by || ': ' || r.value || '): ' || r.why, $sources, s.host, s.lineage, s.memory, s.typing,
       s.purpose, s.maturity, nullif(s.users, ''), nullif(s.url, ''), s.satisfied_by, current_date
  FROM survey s
  JOIN rulings r ON r.question = $question AND r.dimension = $ruled_by
                AND r.value = CASE $ruled_by WHEN 'memory' THEN s.memory WHEN 'purpose' THEN s.purpose WHEN 'lineage' THEN s.lineage
                                             WHEN 'maturity' THEN s.maturity WHEN 'typing' THEN s.typing WHEN 'satisfied_by' THEN s.satisfied_by END
 WHERE s.id NOT IN (SELECT id FROM candidates);
SELECT CASE WHEN EXISTS (SELECT 1 FROM survey s WHERE s.id NOT IN (SELECT id FROM candidates))
            THEN error('rows with no ruling for their group: ' || (SELECT string_agg(s.id, ', ') FROM survey s WHERE s.id NOT IN (SELECT id FROM candidates))) END;
