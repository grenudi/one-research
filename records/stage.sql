-- A stage: one step in the life of a thing, and what it settles, drops, adds and carries (replaced).
-- --track       string   software | machine
-- --pos         integer  its place in the order
-- --name        string   what the stage is called
-- --settles     string   what it fixes that was open before
-- --drops       string   what was known before and is not in its result
-- --adds        string = ''   what its result holds that no earlier stage had
-- --carried-by  string = ''   what carries the earlier knowledge across, where anything does
-- --basis       string = known   read (from the sources named) | known (general knowledge, not read that day)
-- --sources     string = ''   ids of sources
DELETE FROM stages WHERE track = $track AND pos = $pos;
INSERT INTO stages (track, pos, name, settles, drops, adds, carried_by, basis, sources) VALUES ($track, $pos, $name, $settles, $drops, nullif($adds, ''), nullif($carried_by, ''), $basis, nullif($sources, ''));
