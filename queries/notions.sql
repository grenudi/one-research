-- The notions as they emerged, by kind: roots of our pains, properties of the one system, mechanisms, risks.
-- --kind  string?  one kind: root | property | mechanism | risk
SELECT kind, id, name, what FROM notions WHERE ($kind IS NULL OR kind = $kind) ORDER BY kind, id;
