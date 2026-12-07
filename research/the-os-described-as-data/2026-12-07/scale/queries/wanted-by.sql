-- Every unit that wants UNIT, directly or through others, with its host and package: a recursive view.
--   tad q wanted-by --unit u-0
-- --unit  string  the unit wanted
WITH RECURSIVE up(id, depth) AS (
  SELECT id, 1 FROM units WHERE wants = $unit
  UNION ALL SELECT u.id, up.depth + 1 FROM units u JOIN up ON u.wants = up.id WHERE up.depth < 64)
SELECT up.id, up.depth, u.host, n.arch, u.package, p.repo
FROM up JOIN units u USING (id) JOIN nodes n ON n.id = u.host LEFT JOIN packages p ON p.id = u.package
ORDER BY up.depth, up.id
