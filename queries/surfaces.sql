-- The surfaces of a program as Linux has them: what crosses, when, how far, how its shape is declared today, and
-- whether a region of memory plus how to read it describes it.
-- --group     string?  one kind of what crosses: copied | shared | authority | event | ambient | code
-- --contract  string?  one way of declaring: none | convention | abi | schema
-- --fits      string?  yes | partly | no
SELECT "group", phase, id, name, reach, contract, fits, defined FROM surfaces
 WHERE ($group IS NULL OR "group" = $group) AND ($contract IS NULL OR contract = $contract) AND ($fits IS NULL OR fits = $fits)
 ORDER BY "group", phase, id;
