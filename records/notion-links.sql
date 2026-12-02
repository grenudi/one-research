-- What a notion points at: for a question, the nature its answer is; for a root, the question left unanswered there.
-- --id         string    the notion
-- --answer-is  string?   for a question: the nature of thing its answer is
-- --lacks      string?   for a root: the question that was left unanswered
UPDATE notions SET answer_is = coalesce($answer_is, answer_is), lacks = coalesce($lacks, lacks) WHERE id = $id;
