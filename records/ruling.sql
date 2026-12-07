-- A ruling on a group of candidates for one question: the whole group in or out, with its reason (a ruling of
-- that question, dimension and value is replaced).
-- --question   string    the question it answers (tad q questions)
-- --dimension  string    the field the group is by: memory | purpose | lineage | maturity | typing | satisfied_by | with_rust | boundary | swap | passes | contract | transport | views | cli
-- --value      string    the field's value that makes the group
-- --stance     string    adopt | contribute | learn | leave | unknown
-- --why        string    why: what the whole group gives or costs for the question
DELETE FROM rulings WHERE question = $question AND dimension = $dimension AND value = $value;
INSERT INTO rulings (question, dimension, value, stance, why, decided) VALUES ($question, $dimension, $value, $stance, $why, current_date);
