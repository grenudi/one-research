-- A need of a computer program: one node of the tree of needs, under the need it is a case of, with what provides it on this machine as observed - the day and the command - and how many do the same job (a need of that id is replaced).
-- --id             string    a-short-name
-- --parent         string?   the need it is a case of (its id); none for the root
-- --pos            integer   its place among its siblings
-- --name           string    what it is called, plainly
-- --icon           string?   one emoji that shows it
-- --meaning        string    what the program needs, in a line
-- --named-by       string?   which of the world's taxonomies name it: syscalls, portal, android, wasi, fidl, w3c, systemd, wayland
-- --provided-here  string?   what provides it on this machine: the library, daemon or kernel interface
-- --providers      integer?  how many distinct providers here do the same job
-- --duplicates     string?   their names
-- --observed-on    date?     the day it was observed
-- --observed-from  string?   the command it was observed with
-- --sources        string?   ids of the sources it was read from, comma-separated
DELETE FROM program_needs WHERE id = $id;
INSERT INTO program_needs (id, parent, pos, name, icon, meaning, named_by, provided_here, providers, duplicates, observed_on, observed_from, sources, checked_on)
VALUES ($id, $parent, $pos, $name, $icon, $meaning, $named_by, $provided_here, $providers, $duplicates, $observed_on, $observed_from, $sources, current_date);
