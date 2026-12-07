-- A Lisp's stack: its event model and how deep it goes, and its composition layers with the first one it shares, as observed (a stack of that id is replaced).
-- --id             string   the Lisp's candidate id (tad q candidates --family lisp)
-- --event-model    string   how it tells a change or waits for one: CML events, CSP channels, actors, fibers, threads, none
-- --event-depth    string   none | language | runtime | os | hardware: the lowest layer that tells without being asked
-- --sees-actors    string   yes | partly | no: whether a program can see who acts on a state (registry, monitors, custodians)
-- --rests-on       string?  what it waits on at the bottom: epoll, OS threads, its own scheduler
-- --polls          string?  how compiled code notices an event: the safe-point check seen in its output
-- --layers         string   its own forms in order, from text down, as printed
-- --joins-at       string   llvm-ir | c | own-native | host-vm | bytecode | hardware: the first layer it shares or its own end
-- --printable      string   every | some | none | not-measured: whether its toolchain prints each layer by a flag
-- --excerpt        string?  the real output: a folder in the research's material
-- --observed-on    date?    the day it was observed
-- --observed-from  string?  the tool versions and commands it was observed with
-- --sources        string?  ids of the sources it was read from, comma-separated
DELETE FROM lisp_stacks WHERE id = $id;
INSERT INTO lisp_stacks (id, event_model, event_depth, sees_actors, rests_on, polls, layers, joins_at, printable, excerpt, observed_on, observed_from, sources, checked_on)
VALUES ($id, $event_model, $event_depth, $sees_actors, $rests_on, $polls, $layers, $joins_at, $printable, $excerpt, $observed_on, $observed_from, $sources, current_date);
