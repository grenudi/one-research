# The author's six themes, and what answers each (2026-12-07)

Each theme from his message and the talk he pasted, what a Lisp gives, and what else in the world gives it -
measured against one's notions (one typed system of related data, the join among owners of facts, crius,
argenv, tad/ikb) and our practices (Rust for logic, upstream first, one owner per fact).

| Theme | What a Lisp gives | What answers it in one, and why |
|---|---|---|
| Code as data; asking code without grep or sed | the text parses to the language's own lists, so its shape is data | shape is not enough: which definition a name means, its type, who refers to it, what owns what - only the compiler knows. Even MetaCarp answers these through its compiler (`--annotate`, `--ownership` as JSON). For Rust that model is rust-analyzer, asked through rust-ide-one: ask the model (practice: ask the thing that knows) |
| A REPL to talk to the code | a live loop over the running program's own values | the one theme a Lisp answers best and Rust does not. In one it belongs to crius' shell: a REPL over live typed values. Embedded inside the Rust program (Steel) it adds no second runtime; a typed shell language in Rust (Nushell's model) is the other way |
| A store of facts instead of an ORM | EDN as notation; Datomic, DataScript, XTDB live in Clojure | the model is facts and Datalog, not the language: datoms, pull, queries over relations. tad already keeps our knowledge as typed tables and named queries; in Rust, ascent and differential-dataflow are alive (Cozo dormant, Mentat archived) |
| References between records | `{:db/id ...}` refs in a store | an entity id as a value, checked by the store: tad's keys and rules; one owner per fact |
| Versioning by structure, not by lines | nothing specific: no maintained s-expression VCS found | Unison stores code by hash of its syntax tree; difftastic diffs syntax trees for many languages; for our data, rows in canonical JSON already diff per fact |
| Ids and hashing; sequence or content address | nothing specific | two kinds of id for two kinds of thing: a content hash for an immutable value (Nix's store path: SHA-256 compressed to 160 bits; Unison's SHA3-512), a sequence or a chosen key for an entity that stays itself while it changes (Datomic's entity ids, tad's keys) |

Five of the six are answered by a model or a store that can be asked, in whatever language. Only the REPL asks
for a Lisp's own strength - and it is crius' question, not a language for one's logic.
