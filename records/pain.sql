-- A pain: a gap, sign, drift or workaround met in our own work, read off our records (a pain of that id is replaced).
-- --id     string   a-short-name
-- --title  string   the pain in a line
-- --what   string   what happened and what it cost
-- --where  string   where our records show it: base and pull request, decision or row ids
-- --root   string   the notion (kind root) it grows from
-- --seen   date     the day it showed (YYYY-MM-DD)
DELETE FROM pains WHERE id = $id;
INSERT INTO pains (id, title, what, where_seen, root, seen) VALUES ($id, $title, $what, $where, $root, $seen);
