-- A measure: one count in one place on one day (a measure of that place, day and kind is replaced).
-- --place  string   the repository or lane counted (google-walleye-lab, docs, lab-tools, ...)
-- --day    date     the day it was counted (YYYY-MM-DD)
-- --kind   string   logic-shell | shell-total | model-rederived | version-copies | name-joins
-- --count  integer  the count
-- --how    string   the command or method, so it can be counted again
DELETE FROM measures WHERE place = $place AND day = $day AND kind = $kind;
INSERT INTO measures (place, day, kind, count, how) VALUES ($place, $day, $kind, $count, $how);
