-- A parallel between a stage of one lowering chain and a stage of Rust's (question clojure-lowering-chain): what is
-- alike and what differs (a parallel of that id is replaced). kind none says the stage has no counterpart: then, and
-- only then, --to-step is left out.
-- --id          string    a-short-name
-- --from-step   string    the stage laid beside Rust's: a row of pipeline_stages (chain clojure-jvm)
-- --to-step     string?   the Rust stage it is laid beside (pipeline_stages, chain rust); empty only for kind none
-- --kind        string    same | alike | differs-in-kind | none
-- --alike       string?   what is the same idea, in plain words
-- --differs     string    what differs, in plain words
-- --sources     string?   ids of the sources it was read from, comma-separated
SELECT CASE WHEN ($kind = 'none') <> ($to_step IS NULL) THEN error('kind none, and only none, leaves --to-step out: ' || $id) END;
DELETE FROM stage_parallels WHERE id = $id;
INSERT INTO stage_parallels (id, from_step, to_step, kind, alike, differs, sources, checked_on)
VALUES ($id, $from_step, $to_step, $kind, $alike, $differs, $sources, current_date);
