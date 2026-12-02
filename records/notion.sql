-- A notion: a concept as it emerges (a notion of that id is renewed; its explanation, if it has one, is kept) -
-- a root cause behind our pains, a property of the one system, a mechanism seen elsewhere, a risk.
-- --id    string   a-short-name
-- --name  string   what it is called
-- --what  string   what it means, in a line or two
-- --kind  string   root | property | mechanism | risk | nature | question | insight
INSERT INTO notions (id, name, what, kind, noted) SELECT $id, $name, $what, $kind, current_date WHERE NOT EXISTS (SELECT 1 FROM notions WHERE id = $id);
UPDATE notions SET name = $name, what = $what, kind = $kind WHERE id = $id;
