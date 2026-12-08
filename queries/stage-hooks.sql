-- The hooks into the stages of the lowering chain: for each stage from tokens to the binary, the ways a Rust program
-- reads or alters it - channel (stable, crate, nightly), whether it reads and writes, inside rustc or around it, who
-- uses it, and what our own run counted with its day.
-- --stage    string?  one stage: tokens | lossless-tree | ast-expansion | hir | thir | mir | codegen-backend | llvm-ir | machine-code | linker | binary
-- --channel  string?  stable | crate | nightly | none
SELECT pos, stage, id, hook, channel, reads, writes, inside_rustc, users, coalesce(measured, 'not measured yet') AS measured, observed_on
  FROM stage_hooks
 WHERE ($stage IS NULL OR stage = $stage) AND ($channel IS NULL OR channel = $channel)
 ORDER BY pos;
