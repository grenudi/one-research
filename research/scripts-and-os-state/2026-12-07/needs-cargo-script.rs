#!/usr/bin/env cargo
---
[package]
edition = "2024"
[package.metadata.system]
commands = ["pg_dump"]
---
fn main() {
    let found = std::process::Command::new("pg_dump").arg("--version").output().is_ok();
    println!("pg_dump present: {found}");
}
