-- A question the probing holds open (a question of that id is replaced).
-- --id        string    a-short-name
-- --question  string    the question
-- --about     string?   the notion, candidate or pain it is about
DELETE FROM questions WHERE id = $id;
INSERT INTO questions (id, question, status, about, asked) VALUES ($id, $question, 'open', $about, current_date);
