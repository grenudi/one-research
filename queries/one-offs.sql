-- The one-offs met in our own work (there-is-no-one-offs): what was done with no owner, end or record, what it cost
-- later and who paid, what replaced it and what guards against it now - oldest first.
-- --kind   string?  one kind: script | manual-fix | temporary-workaround | experiment-left | hand-edit | hand-moved-value | copied-snippet | uncommitted-work
-- --guard  string?  hook | check | practice | none
SELECT seen, kind, id, act, cost, paid_by, replaced_by, guard FROM one_offs
 WHERE ($kind IS NULL OR kind = $kind) AND ($guard IS NULL OR guard = $guard)
 ORDER BY seen, id;
