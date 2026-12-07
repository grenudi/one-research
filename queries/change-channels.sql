-- The ways a change of state reaches those it affects: whether they are told or must ask, and what the change
-- carries of who, when and why.
-- --layer  string?  only one layer: hardware | kernel | service | database | language | model
-- --tells  string?  only those that tell, ask, both, or none
SELECT name, layer, tells, who, "at" AS "when", why, orders, carries, misses, id
  FROM change_channels
 WHERE ($layer IS NULL OR layer = $layer) AND ($tells IS NULL OR tells = $tells)
 ORDER BY CASE layer WHEN 'hardware' THEN 1 WHEN 'kernel' THEN 2 WHEN 'service' THEN 3 WHEN 'database' THEN 4
          WHEN 'language' THEN 5 ELSE 6 END, lower(name);
