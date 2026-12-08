# Ids, the vocabulary's format, and command-line contracts, read 2026-12-08

Three questions a researcher subagent read on 2026-12-08: how to write a counter as text, which format a small
vocabulary file takes, and what command-line contracts exist beyond input. Crate figures come from the crates.io
API on that day. The notes are condensed and ours.

## A. A counter written as text

| Alphabet | Bits per char | 4 / 5 / 6 / 8 / 13 chars | Equal width sorts as numbers | Look-alikes, words | Rust | Who uses it |
|---|---|---|---|---|---|---|
| base36 `0-9a-z` | 5.17 | 1.68M / 60.5M / 2.18G / 2.82e12 / 1.7e20 | yes | 0/o, 1/l/i; all vowels, so words | `u64::from_str_radix(s, 36)` reads; `radix_fmt` writes | Reddit (`t3_` + base36) |
| base32hex `0-9a-v` ([RFC 4648](https://www.rfc-editor.org/rfc/rfc4648)) | 5 | 1.05M / 33.5M / 1.07G / 1.1e12 / 2^65 | yes, by design | as base36 | `from_str_radix(s, 32)`; `data-encoding` BASE32HEX | DNSSEC NSEC3 (RFC 5155) |
| Crockford base32 ([crockford.com](https://www.crockford.com/base32.html)) | 5 | as base32hex | yes: `0-9 a-h j k m n p-t v-z` is in ASCII order | no i, l, o, u; u left out against accidental words | `crockford` 1.2.1, `base32` Alphabet::Crockford; or ten lines | ULID, TypeID |

- Crockford's decoding is forgiving (any case; i and l as 1; o as 0; hyphens ignored); that gives one number several spellings, so nini reads strictly and keeps the forgiving reading for a search box.
- **Widths that grow.** Strings of different widths do not sort as numbers (`nini_10000` < `nini_zzzz`). A width that grows and still sorts needs the length first: the [FoundationDB tuple layer](https://github.com/apple/foundationdb/blob/main/design/tuple.md) puts a type byte for 1-8 bytes before an integer; [lexicographic number encodings](https://arxiv.org/pdf/1505.00458) (ELEN, lexnum) nest length prefixes. Bitcoin's varint does not sort.
- **Reuse of freed ids.** Linux PIDs cycle to `pid_max` and wrap, which led to races and to pidfd; file descriptors take the lowest free (close-and-reuse bugs); ext4 reuses inodes and bumps `i_generation` so NFS can tell; `useradd` takes highest+1, then a gap; PostgreSQL sequences never give a number back. Wherever an id is held outside its allocator, reuse ends with a generation beside it.

## B. The vocabulary file's format

| Format | Rust crate (version, released, downloads) | Comments | Sets, keywords | Tools beyond Rust | Notes |
|---|---|---|---|---|---|
| JSON | `serde_json` 1.0.157, 2026-12-07, 1.79G | no | no | jq, every editor | the widest reach; argenv's contract is JSON |
| TOML | `toml` 1.2.3, 2026-11, 1.26G; `toml_edit` keeps comments | yes | no | taplo, tomlq | Cargo's; verbose for arrays of tables |
| RON | `ron` 0.12.3, 2026-10, 138M | yes, lost on rewrite | no | few (Bevy) | Rust's own shapes |
| KDL | `kdl` 6.7.1, 2026-05, 3.3M | yes, kept | no | few (zellij, jdx/usage) | v2 in 2024 |
| EDN ([spec](https://github.com/edn-format/edn)) | `edn-rs` 0.19.0, 2025-12, 237K; `edn-format` 3.3.0, 2023, 66K; serde not confirmed | yes (`;`, `#_`) | sets `#{}`, keywords, tagged literals | jet (a jq for EDN), Clojure editors | Datomic, Logseq `config.edn`, babashka `bb.edn`, `deps.edn`; all in the Clojure world |
| S-expressions | `lexpr`, `serde-lexpr`, 2023 | yes | no standard | few | unmaintained crates |

The researcher's recommendation was TOML, for its crates; the decision weighs that against the author's lean and the model's fit (decision `2026-12-08-nini-vocabulary-is-nini-edn`).

## C. Command-line contracts beyond input

- **One declaration renders completion, man page and contract.** `clap_complete` 4.6.12 and `clap_mangen` 0.3.4 (completions, man pages; no contract export); [jdx/usage](https://usage.jdx.dev/) (`usage-lib` 7.6.0, released 2026-12-08: one KDL spec renders completions for five shells, Markdown, man pages, clients and a breaking-change lint; imports clap and Cobra); carapace-spec (YAML, one completer for many shells); Fig's specs (the app shut down in 2024; specs live in Amazon Q / Kiro CLI); docopt (stalled); nushell `def` with typed parameters and an input-to-output type - the only one typing both sides.
- **Declared structured output.** FreeBSD [libxo](https://github.com/Juniper/libxo): one emitter, `--libxo json|xml|html` on ps, wc, df, netstat since FreeBSD 11 - lasted, never spread past FreeBSD and Juniper. PowerShell: objects in the pipe, text last. `kubectl -o json|yaml`: the output is the API object, its schema OpenAPI. util-linux and iproute2: `lsblk -J`, `ip -j`, one tool at a time, no general standard. jc: Python parsers of 100+ commands' text, breaking when the text changes. clig.dev: advice for `--json`, no schema. No adopted "OpenAPI for command lines" was found; usage's spec is the nearest and covers input only.
- **A program called with a structured request.** [Varlink](https://varlink.org/): typed methods, replies and errors over a Unix socket; systemd has adopted it widely and `varlinkctl` (v255, 2023) calls and introspects; Rust `zlink` 0.9.1 rising, `varlink` 13.0.0 fading. JSON-RPC over stdio (LSP, DAP). [MCP tools](https://modelcontextprotocol.io/specification/2025-06-18/server/tools): `inputSchema` and `outputSchema` (JSON Schema); with an output schema the reply must carry conforming `structuredContent` - the first widely used declared output for invoked programs. gRPC reflection; Cap'n Proto.
- **argenv today** (its repository at v0.4.0, read 2026-12-08): the `argenv` command renders usage, a man page and completions for bash, zsh, fish and nushell from a contract document; the contract is JSON with a published schema (`schema/argenv-contract.v1.schema.json`); completions can ask the program for a positional's values. Not there: an output contract, a contract in EDN, a call made with a contract document instead of argv.
