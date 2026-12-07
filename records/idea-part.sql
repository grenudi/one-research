-- A part of an idea: one kind of element an idea is made of, above any rendering of it (a part of that id is replaced).
-- --id        string    a-short-name
-- --pos       integer   its place in the order of parts
-- --side      string    why | what | whether | how
-- --name      string    what it is called
-- --defined   string    what it is, in a line
-- --named-by  string    the traditions that name it, in their own words
-- --example   string?   the part as this research itself shows it
-- --held-in   string?   where this base already holds it: a table or a field
-- --held      string    yes | partly | no
-- --sources   string?   ids of the sources it was read from, comma-separated
DELETE FROM idea_parts WHERE id = $id;
INSERT INTO idea_parts (id, pos, side, name, defined, named_by, example, held_in, held, sources, checked_on)
VALUES ($id, $pos, $side, $name, $defined, $named_by, $example, $held_in, $held, $sources, current_date);
