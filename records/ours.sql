-- One of ours: a part of "one" that already exists among our tools (a row of that id is replaced).
-- --id       string   a-short-name
-- --name     string   what it is called
-- --home     string   the repository it lives in
-- --types    string   what it types and relates today
-- --strings  string   where it still meets the others by strings, copies or conventions
-- --carries  string   the property of the one system it carries (a notion of kind property)
DELETE FROM ours WHERE id = $id;
INSERT INTO ours (id, name, home, types, strings, carries, checked_on) VALUES ($id, $name, $home, $types, $strings, $carries, current_date);
