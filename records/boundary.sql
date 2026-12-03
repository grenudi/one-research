-- A boundary: a line drawn in or around a machine, and what it is made of (replaced).
-- --id        string   a-short-name
-- --pos       integer  its place in the list
-- --name      string   what the line is called
-- --made-of   string   physical | convention | both
-- --says      string   what the line is
-- --shows     string = ''   where it was seen not to hold, or what it costs
-- --ours      string = ''   where we met it
-- --sources   string = ''   ids of sources
DELETE FROM boundaries WHERE id = $id;
INSERT INTO boundaries (id, pos, name, made_of, says, shows, ours, sources) VALUES ($id, $pos, $name, $made_of, $says, nullif($shows, ''), nullif($ours, ''), nullif($sources, ''));
