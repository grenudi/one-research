# clojure-lowering-chain, 2026-12-09

The material behind the research on Clojure and the JVM seen through our lowering chain (`tad q about --subject
clojure-lowering-chain`, page docs/composed/clojure-lowering-chain.md): the counts of Clojure 1.12.8 and OpenJDK
jdk-27-ga, one function printed through every layer, how a Clojure program reaches each layer, and the failing test.

- [counts.md](counts.md) - lines of code per part, with the commands and tags.
- [layers/](layers/) - `run.sh` prints `probe.sumsq/sum-sq` at each layer into `layers.txt` (Clojure's chain by
  `layers.clj`, the JVM's by javap and HotSpot's logs).
- [layer-reach.jsonl](layer-reach.jsonl) - how a Clojure program reaches each layer; recorded with
  `ikb layer-reach-surveyed`.
- [edn-query/](edn-query/) - the failing test of edn-query-over-rust-graph: an EDN Datalog query read by Rust
  (passes) and answered over a uses graph (fails until an engine is chosen).
