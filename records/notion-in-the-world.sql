-- A notion as the world at large knows it, in plain words for a reader who has never heard of our projects.
-- --id       string    the notion
-- --world    string    what it is, who meets it, why it keeps happening (at most 1500 characters)
-- --called   string?   the names it commonly goes by
-- --outside  string?   where it is seen outside us
-- --sources  string?   ids of the sources read for that, comma-separated
UPDATE notions SET world = $world, also_called = $called, outside = $outside, world_sources = $sources WHERE id = $id;
