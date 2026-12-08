//! `cargo run --example show FILE`: one file's trip printed whole - the s-expressions, the Rust back, what failed.
fn main() {
    let path = std::env::args().nth(1).expect("usage: show FILE");
    let text = std::fs::read_to_string(&path).expect("readable");
    let t = oxur_round_trip::trip(&text);
    println!("stopped: {:?}\nunspellable: {:?}\n--- shown\n{}\n--- back\n{}", t.stopped_at, t.unspellable, t.shown.unwrap_or_default(), t.back.unwrap_or_default());
}
