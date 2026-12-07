-- A one-off met in our own work: a change or act with no owner, no end and no record, read off our records - what it
-- was, what it cost later and who paid, what replaced it and what guards against it now (a one-off of that id is
-- replaced). The kinds and guards are tables.toml's; tad q one-offs reads them.
-- --id           string   a-short-name
-- --kind         string   script | manual-fix | temporary-workaround | experiment-left | hand-edit | hand-moved-value | copied-snippet | uncommitted-work
-- --act          string   what was done, once, with no owner, end or record
-- --seen         date     the day it was done or first seen (YYYY-MM-DD)
-- --cost         string   what it cost later, counted where the record counts it
-- --paid-by      string   who paid: a role, a session, the author, another project
-- --replaced-by  string   what stands in its place now (a decision, practice, tool or pull request), or "nothing yet"
-- --guard        string   hook | check | practice | none: what stops it happening again
-- --pain         string?  the pain row it is, when it is one (tad q pains)
-- --where        string   where our records show it: base and ids
DELETE FROM one_offs WHERE id = $id;
INSERT INTO one_offs (id, kind, act, seen, cost, paid_by, replaced_by, guard, pain, where_seen, checked_on)
VALUES ($id, $kind, $act, $seen, $cost, $paid_by, $replaced_by, $guard, $pain, $where, current_date);
