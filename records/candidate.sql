-- A candidate: a system of the world that holds a piece of "one" (a candidate of that id is replaced). Every
-- field read from a source; what was not read is left out, never guessed.
-- --id          string    a-short-name
-- --name        string    what it is called
-- --family      string    store-and-build | capability-os | language-os | image-system | single-level-store | typed-shell | namespace-os | fact-database | dataflow | code-database | structure-editor | live-environment | local-first | component-model | system-model | lisp | other
-- --types       string    what it types and relates
-- --kernel      string?   its kernel and the hardware it runs on
-- --phone-fit   string?   how it fits a phone and our Qualcomm bring-up
-- --licence     string?   its licence
-- --governance  string?   who decides
-- --activity    string?   how alive it is, with the date of what was seen
-- --cost        string?   what it would cost us
-- --stance      string    adopt | contribute | learn | leave | unknown
-- --why         string?   why that stance
-- --sources     string?   ids of the sources it was read from, comma-separated
-- --runtime     string?   how it runs: garbage collector or not, VM, native code, JVM
-- --with-rust   string?   inside | through-c | beside | none: how a Rust program of ours would hold it
DELETE FROM candidates WHERE id = $id;
INSERT INTO candidates (id, name, family, types, kernel, phone_fit, licence, governance, activity, cost, stance, why, sources, runtime, with_rust, checked_on)
VALUES ($id, $name, $family, $types, $kernel, $phone_fit, $licence, $governance, $activity, $cost, $stance, $why, $sources, $runtime, $with_rust, current_date);
