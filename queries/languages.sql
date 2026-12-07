-- The languages laid beside Rust: their own forms, the first layer they share with other languages, and why.
-- --joins-at  string?  one layer: llvm-ir | mlir | gcc | bytecode | wasm | none
SELECT joins_at, id, name, front_irs, backends, why FROM languages
 WHERE ($joins_at IS NULL OR joins_at = $joins_at)
 ORDER BY CASE joins_at WHEN 'llvm-ir' THEN 1 WHEN 'mlir' THEN 2 WHEN 'gcc' THEN 3 WHEN 'bytecode' THEN 4 WHEN 'wasm' THEN 5 ELSE 6 END, id;
