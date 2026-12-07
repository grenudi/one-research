-- A language laid beside Rust: its own forms, the first layer it shares with other languages, and why (a language
-- of that id is replaced). Read from its own documents, never guessed; what is not checked says so.
-- --id         string    a-short-name
-- --name       string    what it is called
-- --front-irs  string    its own forms, in order
-- --joins-at   string    llvm-ir | mlir | gcc | bytecode | wasm | none: the first layer it shares
-- --backends   string    what can take it from there
-- --why        string?   why it joins there
-- --gains      string?   what that gives
-- --loses      string?   what that costs
-- --state      string?   how it stands, with the date of what was seen
-- --sources    string?   ids of the sources it was read from, comma-separated
DELETE FROM languages WHERE id = $id;
INSERT INTO languages (id, name, front_irs, joins_at, backends, why, gains, loses, state, sources, checked_on)
VALUES ($id, $name, $front_irs, $joins_at, $backends, $why, $gains, $loses, $state, $sources, current_date);
