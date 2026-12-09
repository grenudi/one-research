-- The layers of composition: every form a program takes from source to running bytes, as each toolchain has it -
-- what it is, where it is defined, what makes it, what survives into it and whether the layer above comes back.
-- --toolchain  string?  one toolchain: rustc-llvm | rustc-cranelift | rustc-gcc | linux | clojure | hotspot
-- --stage      string?  one stage: front | middle | back | object | link | load | run
SELECT toolchain, pos, stage, id, name, defined_in, performed_by, reverse, defined FROM layers
 WHERE ($toolchain IS NULL OR toolchain = $toolchain) AND ($stage IS NULL OR stage = $stage)
 ORDER BY CASE toolchain WHEN 'rustc-llvm' THEN 1 WHEN 'linux' THEN 2 ELSE 3 END, pos, id;
