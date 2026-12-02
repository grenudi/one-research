-- A question answered: the answer in a line and the research or decision that gives it.
-- --id      string   the question
-- --answer  string   the answer, in a line or two
-- --by      string   the research or decision id that gives it
UPDATE questions SET status = 'answered', answer = $answer, answered_by = $by WHERE id = $id;
