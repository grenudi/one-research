-- A layer of composition: one form a program takes between its source and the running bytes, as one toolchain has
-- it, seen on a real program (a layer of that id is replaced). Read from the artifact, never guessed.
-- --id            string    a-short-name
-- --pos           integer   its place in its toolchain's order
-- --stage         string    front | middle | back | object | link | load | run
-- --name          string    what it is called
-- --defined       string    what it is, in plain words
-- --form          string    what it looks like, in a line
-- --excerpt       string?   the real artifact: a path in the research's material
-- --defined-in    string    where the toolchain defines it: crate, directory or file
-- --performed-by  string    the program, flag or call that makes it and shows it
-- --keeps         string?   what of the program survives into it
-- --loses         string?   what is gone in it
-- --reverse       string    yes | partly | no: whether the layer above can be had back from it
-- --toolchain     string    rustc-llvm | rustc-cranelift | rustc-gcc | linux | clojure | hotspot | racket | chez-scheme
-- --observed      string?   on what it was seen: tool versions and the machine
-- --sources       string?   ids of the sources it was read from, comma-separated
DELETE FROM layers WHERE id = $id;
INSERT INTO layers (id, pos, stage, name, defined, form, excerpt, defined_in, performed_by, keeps, loses, reverse, toolchain, observed, sources, checked_on)
VALUES ($id, $pos, $stage, $name, $defined, $form, $excerpt, $defined_in, $performed_by, $keeps, $loses, $reverse, $toolchain, $observed, $sources, current_date);
