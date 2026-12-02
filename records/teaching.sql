-- A teaching: one notion of a tradition outside our field, as its own text has it (a teaching of that id is replaced).
-- --id         string    a-short-name
-- --tradition  string    hegel | heidegger | buddhism | zen | ecology | neighbour
-- --name       string    what the tradition calls it
-- --says       string    what it says, in plain words (a paraphrase)
-- --relates    string?   how it stands to its neighbouring notions there
-- --feeds      string?   the insight of ours it feeds (a notion of kind insight)
-- --sources    string    ids of the sources it was read from, comma-separated
DELETE FROM teachings WHERE id = $id;
INSERT INTO teachings (id, tradition, name, says, relates, feeds, sources, read_on) VALUES ($id, $tradition, $name, $says, $relates, $feeds, $sources, current_date);
