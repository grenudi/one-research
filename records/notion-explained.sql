-- A notion explained plainly, for a reader who was not there: what happens, what it cost, what cures it (at most 1500 characters).
-- --id         string   the notion
-- --explained  string   the explanation
UPDATE notions SET explained = $explained WHERE id = $id;
