-- The lines drawn in and around a machine, and what each is made of: matter, an agreement kept by a mechanism, or both.
-- --made-of  string?  physical | convention | both (all when not given)
SELECT name, made_of, says, shows, ours, sources FROM boundaries WHERE ($made_of IS NULL OR made_of = $made_of) ORDER BY pos;
