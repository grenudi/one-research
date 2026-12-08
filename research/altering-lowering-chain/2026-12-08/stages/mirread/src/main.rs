//! The MIR stage, read by a Rust program through stable MIR (rustc_public): `mirread FILE.rs` runs rustc on
//! FILE and, after analysis, prints each local function with its basic blocks, statements and locals counted,
//! then what the text of `-Z unpretty=mir` does not carry as values: each call's resolved callee (a definition
//! in a crate, by name), each local's type as a value, and the function's span. It is a reader only:
//! rustc_public gives MIR out, and takes none back.
#![feature(rustc_private)]
extern crate rustc_driver;
extern crate rustc_interface;
extern crate rustc_middle;
#[macro_use]
extern crate rustc_public;

use rustc_public::CrateDef;
use rustc_public::mir::{Operand, TerminatorKind};
use rustc_public::ty::{RigidTy, TyKind};
use std::ops::ControlFlow;

fn count() -> ControlFlow<()> {
    for item in rustc_public::all_local_items() {
        if let Some(body) = item.body() {
            let stmts: usize = body.blocks.iter().map(|b| b.statements.len()).sum();
            println!("{}\tblocks {}\tstatements {}\tlocals {}", item.name(), body.blocks.len(), stmts, body.locals().len());
            for block in &body.blocks {
                if let TerminatorKind::Call { func: Operand::Constant(c), .. } = &block.terminator.kind
                    && let TyKind::RigidTy(RigidTy::FnDef(def, _)) = c.ty().kind()
                {
                    println!("\tcalls\t{}\tin crate {}", def.name(), def.krate().name);
                }
            }
            let tys: Vec<String> = body.locals().iter().map(|l| format!("{}", l.ty)).collect();
            println!("\tlocal types\t{}", tys.join(" | "));
            println!("\tspan\t{:?}", item.span().get_lines());
        }
    }
    ControlFlow::Break(())
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let _ = run!(&args, count);
}
