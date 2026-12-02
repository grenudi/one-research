-- A notion: a concept as it emerges (a notion of that id is replaced) - a root cause behind our pains, a
-- property of the one system, a mechanism seen elsewhere, a risk.
-- --id    string   a-short-name
-- --name  string   what it is called
-- --what  string   what it means, in a line or two
-- --kind  string   root | property | mechanism | risk
DELETE FROM notions WHERE id = $id;
INSERT INTO notions (id, name, what, kind, noted) VALUES ($id, $name, $what, $kind, current_date);
