-- The relations between the parts of an idea, and down to code: who names each, and whether this base carries it.
-- --held  string?  yes | partly | no
SELECT from_part, relation, to_part, held, held_in, named_by FROM idea_relations
 WHERE ($held IS NULL OR held = $held) ORDER BY from_part, relation, to_part;
