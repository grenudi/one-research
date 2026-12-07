-- A surface of a program: one way something crosses between a running program and the rest - bytes, pages, a right,
-- an event, its context, code - as Linux has it (a surface of that id is replaced). Read from sources, never guessed.
-- --id            string    a-short-name
-- --name          string    what it is called
-- --group         string    copied | shared | authority | event | ambient | code: what crosses
-- --phase         string    birth | life | death | imposed: when
-- --defined       string    what it is, in one sentence
-- --mediator      string?   who holds it: a kernel object, a daemon
-- --rides-on      string?   for a protocol of userspace, the surface (id) of the kernel transport it rides on
-- --timing        string?   sync | async | both
-- --reach         string    process | tree | machine | vm | network: how far it goes
-- --contract      string    none | convention | abi | schema: how its shape is declared today
-- --contract-how  string?   what declares it, if anything
-- --lifetime      string?   what keeps it alive
-- --fits          string    yes | partly | no: whether a region of memory plus how to read it describes it whole
-- --beyond        string?   what it carries that a region and a schema do not
-- --sources       string?   ids of the sources it was read from, comma-separated
DELETE FROM surfaces WHERE id = $id;
INSERT INTO surfaces (id, name, "group", phase, defined, mediator, rides_on, timing, reach, contract, contract_how, lifetime, fits, beyond, sources, checked_on)
VALUES ($id, $name, $group, $phase, $defined, $mediator, $rides_on, $timing, $reach, $contract, $contract_how, $lifetime, $fits, $beyond, $sources, current_date);
