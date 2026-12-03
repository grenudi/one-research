-- The stages a thing passes through, and what each settles, drops, adds and carries; one track or both.
-- --track  string?  software | machine (both when not given)
SELECT track, pos, name, settles, drops, adds, carried_by, basis, sources FROM stages WHERE ($track IS NULL OR track = $track) ORDER BY track DESC, pos;
