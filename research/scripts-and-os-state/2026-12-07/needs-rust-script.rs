//! ```cargo
//! [package.metadata.system]
//! commands = ["definitely-not-installed-xyz"]
//! ```
fn main() {
    let found = std::process::Command::new("definitely-not-installed-xyz").output().is_ok();
    println!("declared command present: {found}");
}
