-- A path to the missing hardware: one way a Lisp or event machine could be had, with its cost as quoted, effort, its link to the CPU, its toolchain, latency and what trying it proves (a path of that id is replaced).
-- --id         string    a-short-name
-- --name       string    what it is, with the part or board that tells it apart
-- --kind       string    cpu-own | fpga-board | datacenter-card | custom-board | software | existing-core | arm-board | soc-fpga | small-fpga | phone-sized
-- --cost       string    as quoted, with its currency, or what is not known yet
-- --price-on   date?     the day the price was quoted
-- --effort     string    how long, and what it needs
-- --latency    string?   what one crossing costs, with its source
-- --link       string?   on-core | on-chip-axi | pcie | spi | gpio | usb | none: how it reaches the CPU
-- --toolchain  string?   open | partly-open | vendor-only | none: whether its fabric builds with open tools
-- --proves     string    what trying it would show
-- --state      string?   how it stands in the world, with the date of what was seen
-- --step       integer?  its place in the decided sequence: 1 first; 0 not taken
-- --sources    string?   ids of the sources it was read from, comma-separated
DELETE FROM coprocessor_paths WHERE id = $id;
INSERT INTO coprocessor_paths (id, name, kind, cost, price_on, effort, latency, link, toolchain, proves, state, step, sources, checked_on)
VALUES ($id, $name, $kind, $cost, $price_on, $effort, $latency, $link, $toolchain, $proves, $state, $step, $sources, current_date);
