//! The MIR stage, read by a Rust program through stable MIR (rustc_public): `mirread FILE.rs` runs rustc on
//! FILE and, after analysis, prints each local function with its basic blocks and statements counted. It is a
//! reader only: rustc_public gives MIR out, and takes none back.
#![feature(rustc_private)]
extern crate rustc_driver;
extern crate rustc_interface;
extern crate rustc_middle;
#[macro_use]
extern crate rustc_public;

use std::ops::ControlFlow;

fn count() -> ControlFlow<()> {
    for item in rustc_public::all_local_items() {
        if let Some(body) = item.body() {
            let stmts: usize = body.blocks.iter().map(|b| b.statements.len()).sum();
            println!("{}\tblocks {}\tstatements {}\tlocals {}", item.name(), body.blocks.len(), stmts, body.locals().len());
        }
    }
    ControlFlow::Break(())
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let _ = run!(&args, count);
}
