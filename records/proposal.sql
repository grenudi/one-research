-- A proposal: one finding of the research offered for carrying into the ways agents and people learn from (a proposal of that id is replaced; it changes no text itself - the author approves, then each place's owner makes the change).
-- --id        string   a-short-name
-- --finding   string   F1 ... F10: the finding of research findings-ranked-by-pains-prevented
-- --rank      integer  1 = the most pains prevented
-- --title     string   the idea in a few words
-- --world     string   the idea in plain words as the world knows it, before our case (at most 1500 characters)
-- --pains     integer  how many of the recorded pains it would have prevented
-- --pains-of  string   which: the pains' roots or ids
-- --tomorrow  string   what a person or agent does differently tomorrow (at most 1500 characters)
-- --example   string?  the notion whose everyday example illustrates it (tad q notions)
-- --status    string = proposed   proposed | approved | changed | rejected | landed
DELETE FROM proposals WHERE id = $id;
INSERT INTO proposals (id, finding, rank, title, world, pains, pains_of, tomorrow, example, status)
VALUES ($id, $finding, $rank, $title, $world, $pains, $pains_of, $tomorrow, $example, $status);
