-- The parts of an idea, above any rendering of it: what each is, who names it, and whether this base holds it.
-- --held  string?  yes | partly | no
SELECT side, pos, id, name, held, held_in, defined FROM idea_parts
 WHERE ($held IS NULL OR held = $held) ORDER BY pos;
