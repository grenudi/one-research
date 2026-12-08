-- The graphs that live along Rust's lowering chain, from cargo's plan to the linker: for each, the step of the
-- pipeline it lives at, what holds it, its nodes and edges, how a Rust program reaches it (entry, live), its cost to
-- take in, and what our own run counted with its day.
-- --entry    string?  stable | crate | nightly | rustc-dev | file | none
SELECT g.pos, coalesce(p.parent, p.id) AS stage, g.step, g.id, g.name, g.graph, g.entry, g.live,
       coalesce(CAST(g.nodes AS VARCHAR), 'not measured yet') AS nodes, coalesce(CAST(g.edges AS VARCHAR), 'not measured yet') AS edges,
       g.observed_on, g.cost
  FROM chain_graphs g JOIN pipeline_stages p ON p.id = g.step
 WHERE ($entry IS NULL OR g.entry = $entry)
 ORDER BY g.pos;
