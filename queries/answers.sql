-- How each question is answered today on an ordinary Linux machine, for one nature of thing or all: what the
-- question comes to there, who answers and how, in what form (asked, text, scattered, nobody), and whether it was run.
-- --nature  string?  one nature of thing (every nature when not given)
-- --form    string?  one form: asked | text | scattered | nobody
SELECT a.nature, a.question, a.form, a.checked, a.means, a.today FROM answers a
 WHERE ($nature IS NULL OR a.nature = $nature) AND ($form IS NULL OR a.form = $form) ORDER BY a.nature, a.question;
