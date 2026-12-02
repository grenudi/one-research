-- The questions: the open ones (the research queue) first, then the answered with their answer.
SELECT status, id, question, answer, answered_by FROM questions ORDER BY status = 'open' DESC, asked, id;
