//! The linker stage, written by a Rust program on stable: rustc runs whatever `-C linker=PATH` names with the
//! link line as arguments. relink adds two arguments - no build id, and a symbol `one_relinked` = 1 - logs the line
//! it ran to $RELINK_LOG when set, and runs cc. Any linker in Rust (wild, a rewriter) enters the same way.
use std::process::Command;

fn main() {
    let mut args: Vec<String> = std::env::args().skip(1).collect();
    args.push("-Wl,--build-id=none".into());
    args.push("-Wl,--defsym=one_relinked=1".into());
    if let Ok(log) = std::env::var("RELINK_LOG") {
        std::fs::write(log, args.join("\n")).expect("RELINK_LOG is writable");
    }
    let status = Command::new("cc").args(&args).status().expect("cc runs");
    std::process::exit(status.code().unwrap_or(1));
}
