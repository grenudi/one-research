-- Our pains by the root they grow from: each root (a notion) with how many pains it carries, then the pains.
-- --root  string?  one root (every root when not given)
SELECT p.root, n.name AS root_name, p.id, p.seen, p.title, p.where_seen FROM pains p JOIN notions n ON n.id = p.root
 WHERE ($root IS NULL OR p.root = $root) ORDER BY (SELECT count(*) FROM pains q WHERE q.root = p.root) DESC, p.root, p.seen;
