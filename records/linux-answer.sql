-- An answer on Linux: how one question is answered for one nature of thing on an ordinary Linux machine today (replaced).
-- --nature    string   the kind of thing (a row of kinds, laid by idealkb)
-- --question  string   the question (a row of thing_questions, laid by idealkb)
-- --means     string   what the question comes to for this nature
-- --today     string   who answers today, and how
-- --form      string   asked | text | scattered | nobody
-- --checked   string = standard   run (tried on the lab machine today) | standard (documented use, not run)
DELETE FROM answers WHERE nature = $nature AND question = $question;
INSERT INTO answers (nature, question, means, today, form, checked, day) VALUES ($nature, $question, $means, $today, $form, $checked, current_date);
