-- A symptom of software's mess: one way bloat or disorder shows, explained, with its evidence, a measure on our own machine where one was taken, its cost and who pays, and the cause the evidence points to (a symptom of that id is replaced).
-- --id             string    a-short-name
-- --pos            integer   its place in the list
-- --name           string    what it is called
-- --explained      string    what happens, plainly
-- --evidence       string    what the world shows: a number, a study, an incident, with its year
-- --measured-here  string?   a count on our own machine: the value, the day, the command
-- --cost           string    what it costs
-- --who-pays       string    who carries the cost
-- --root           string    ignorance | no-contract | incentive | necessary: the cause the evidence points to
-- --root-why       string    why that cause and not the others
-- --sources        string?   ids of the sources it was read from, comma-separated
DELETE FROM symptoms WHERE id = $id;
INSERT INTO symptoms (id, pos, name, explained, evidence, measured_here, cost, who_pays, root, root_why, sources, checked_on)
VALUES ($id, $pos, $name, $explained, $evidence, $measured_here, $cost, $who_pays, $root, $root_why, $sources, current_date);
