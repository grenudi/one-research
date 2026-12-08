//! Counts Oxur's round trip over the directories given: every `.rs` file outside `target/` and `.git/`.
//! `oxur-round-trip count DIR...` prints one line per file (tab-separated) and the totals; the directories are
//! arguments, never a list kept here.

use oxur_round_trip::{tokens, trip};
use std::collections::BTreeMap;

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let Some((verb, dirs)) = args.split_first() else { usage() };
    if verb != "count" || dirs.is_empty() {
        usage();
    }
    std::panic::set_hook(Box::new(|_| {}));
    let (mut files, mut rust, mut whole, mut back, mut bytes, mut toks) = (0, 0, 0, 0, 0, 0);
    let (mut comments_in, mut comments_out, mut bytes_in, mut bytes_shown) = (0, 0, 0, 0);
    let mut why: BTreeMap<String, usize> = BTreeMap::new();
    println!("file\tsyn\tunspellable\tstopped\tback\tsame_bytes\tsame_tokens\tcomments_in\tcomments_out");
    for dir in dirs {
        for e in walkdir::WalkDir::new(dir).into_iter().filter_entry(|e| {
            let n = e.file_name().to_string_lossy();
            n != "target" && n != ".git"
        }) {
            let Ok(e) = e else { continue };
            if e.path().extension().is_none_or(|x| x != "rs") {
                continue;
            }
            let Ok(text) = std::fs::read_to_string(e.path()) else { continue };
            files += 1;
            let is_rust = tokens(&text).is_some();
            if !is_rust {
                println!("{}\tno\t-\t-\t-\t-\t-\t-\t-", e.path().display());
                continue;
            }
            rust += 1;
            let t = trip(&text);
            for u in &t.unspellable {
                *why.entry(format!("unspellable: {}", short(u))).or_default() += 1;
            }
            if let Some((step, err)) = &t.stopped_at {
                *why.entry(format!("stopped at {step}: {}", short(err))).or_default() += 1;
            }
            whole += t.unspellable.is_empty() as usize;
            back += t.back.is_some() as usize;
            bytes += t.same_bytes as usize;
            toks += t.same_tokens as usize;
            comments_in += t.comments.0;
            comments_out += t.comments.1;
            bytes_in += text.len();
            bytes_shown += t.shown.as_ref().map_or(0, |s| s.len());
            println!(
                "{}\tyes\t{}\t{}\t{}\t{}\t{}\t{}\t{}",
                e.path().display(),
                t.unspellable.len(),
                t.stopped_at.map(|s| s.0).unwrap_or("-"),
                t.back.is_some(),
                t.same_bytes,
                t.same_tokens,
                t.comments.0,
                t.comments.1
            );
        }
    }
    println!("# files {files}, parsed by syn {rust}, every item spellable {whole}, Rust came back {back}, same bytes {bytes}, same tokens {toks}, plain comments {comments_in} in, {comments_out} back, bytes {bytes_in} of Rust shown as {bytes_shown} of s-expressions");
    for (w, n) in why {
        println!("# {n}\t{w}");
    }
}

/// An error said without its position, so that alike errors are counted together.
fn short(e: &str) -> String {
    let e = e.split(" at line").next().unwrap_or(e);
    e.chars().take(140).collect()
}

fn usage() -> ! {
    eprintln!("usage: oxur-round-trip count DIR...");
    std::process::exit(2)
}
