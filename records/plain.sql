-- Plain words for a record: what it says, for a reader with no knowledge of our projects (a row of that thing and aspect is replaced).
-- --about   string   the notion, backlog item, decision or research it speaks for
-- --aspect  string = plainly   plainly | problem | idea | next | mechanisms | map | risks | not-now | open | kinds | questions | grid | roots | story | caution
-- --says    string   the plain words (at most 1500 characters)
DELETE FROM plain WHERE about = $about AND aspect = $aspect;
INSERT INTO plain (about, aspect, says) VALUES ($about, $aspect, $says);
