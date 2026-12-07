-- The tree of needs: every need of a program, under its parent, with what provides it here and how many duplicate it.
-- --under  string?  only the needs under this one (its id), itself included
WITH RECURSIVE t AS (
  SELECT id, parent, pos, name, icon, provided_here, providers, observed_on, 0 AS depth, lpad(CAST(pos AS VARCHAR), 3, '0') AS path
    FROM program_needs WHERE ($under IS NULL AND parent IS NULL) OR id = $under
  UNION ALL
  SELECT n.id, n.parent, n.pos, n.name, n.icon, n.provided_here, n.providers, n.observed_on, t.depth + 1, t.path || '.' || lpad(CAST(n.pos AS VARCHAR), 3, '0')
    FROM program_needs n JOIN t ON n.parent = t.id)
SELECT repeat('  ', depth) || coalesce(icon || ' ', '') || name AS need, id, providers, provided_here, observed_on FROM t ORDER BY path;
