-- A teaching: one way some field of the world grasps a notion of ours, as its own text or rule has it (replaced by id).
-- --id         string    a-short-name
-- --tradition  string    the field, in a word: aviation, metrology, hegel, buddhism, linguistics ...
-- --name       string    what the field calls it
-- --says       string    what it does or says, in plain words (a paraphrase)
-- --relates    string?   how it stands to its neighbouring notions there, or how it is known
-- --feeds      string?   the insight of ours it grasps (a notion of kind insight)
-- --sources    string    ids of the sources it was read from, comma-separated
-- --domain     string?   practice | standard | science | mathematics | philosophy | tradition
-- --mode       string?   practised | standardised | tested | stated
-- --standing   string?   since when, how widely, how enforced
-- --limits     string?   its cost or limit
DELETE FROM teachings WHERE id = $id;
INSERT INTO teachings (id, tradition, name, says, relates, feeds, sources, read_on, domain, mode, standing, limits)
VALUES ($id, $tradition, $name, $says, $relates, $feeds, $sources, current_date, $domain, $mode, $standing, $limits);
