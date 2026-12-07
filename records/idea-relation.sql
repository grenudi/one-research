-- A relation between parts of an idea, or from a part down to code (a relation of that id is replaced).
-- --id         string    a-short-name
-- --from-part  string    the part it goes from (an idea_parts id, or code)
-- --relation   string    the relation, a verb phrase
-- --to-part    string    the part it goes to (an idea_parts id, or code)
-- --named-by   string    the traditions that name it
-- --held-in    string?   the field of this base that carries it, if any
-- --held       string    yes | partly | no
-- --sources    string?   ids of the sources it was read from, comma-separated
DELETE FROM idea_relations WHERE id = $id;
INSERT INTO idea_relations (id, from_part, relation, to_part, named_by, held_in, held, sources, checked_on)
VALUES ($id, $from_part, $relation, $to_part, $named_by, $held_in, $held, $sources, current_date);
