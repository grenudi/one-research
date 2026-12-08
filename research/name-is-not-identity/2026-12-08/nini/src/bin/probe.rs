//! The probe: a vocabulary of N ids held as a hash map keyed by the number against keyed by the written id, the cost
//! of reading a written id back first, and the size of one vocabulary of 1000 entries written as EDN and as JSON.
//! `cargo run --release --bin probe -- 1000000`; its output on 2026-12-08 is in ../../runs.txt.
use nini::{DEFAULT_WIDTH, Id};
use std::collections::HashMap;
use std::hint::black_box;
use std::time::Instant;

fn main() {
    let n: u64 = std::env::args().nth(1).and_then(|a| a.parse().ok()).unwrap_or(1_000_000);
    let written: Vec<String> = (0..n).map(|i| Id(i).write(DEFAULT_WIDTH)).collect();

    let t = Instant::now();
    let by_number: HashMap<Id, u32> = (0..n).map(|i| (Id(i), i as u32)).collect();
    let build_number = t.elapsed();
    let t = Instant::now();
    let by_text: HashMap<String, u32> = written.iter().cloned().zip(0..n as u32).collect();
    let build_text = t.elapsed();

    let mut sum = 0u64;
    let t = Instant::now();
    for i in 0..n {
        sum += by_number[&black_box(Id(i))] as u64;
    }
    let look_number = t.elapsed();
    let t = Instant::now();
    for w in &written {
        sum += by_text[black_box(w.as_str())] as u64;
    }
    let look_text = t.elapsed();
    let t = Instant::now();
    for w in &written {
        sum += by_number[&Id::read(black_box(w), DEFAULT_WIDTH).unwrap()] as u64;
    }
    let look_read = t.elapsed();
    black_box(sum);

    let per = |d: std::time::Duration| d.as_nanos() as f64 / n as f64;
    println!("ids {n}, widths {} to {}", written[0].len(), written[n as usize - 1].len());
    println!("build: by number {build_number:?}, by written id {build_text:?}");
    println!(
        "lookup per id: by number {:.1} ns, by written id {:.1} ns, written id read to its number then looked up {:.1} ns",
        per(look_number),
        per(look_text),
        per(look_read)
    );
    println!(
        "key size: number 8 bytes; written id {} bytes (a String's 24 and {} on the heap)",
        24 + written[0].len(),
        written[0].len()
    );

    let entries = 1000u64;
    let mut edn = String::from("{:nini/style :safe\n :nini/width 4\n :nini/next 1000\n :nini/entries\n {");
    let mut json = String::from("{\"style\": \"safe\",\n \"width\": 4,\n \"next\": 1000,\n \"entries\": {\n");
    for i in 0..entries {
        let id = Id(i).write(DEFAULT_WIDTH);
        edn.push_str(&format!(
            "{}:{id} {{:name \"research_notes_{i}\" :description \"notes kept while reading\" :also #{{\"notes {i}\"}}}}\n",
            if i == 0 { "" } else { "  " }
        ));
        json.push_str(&format!(
            "  \"{id}\": {{\"name\": \"research_notes_{i}\", \"description\": \"notes kept while reading\", \"also\": [\"notes {i}\"]}}{}\n",
            if i + 1 == entries { "" } else { "," }
        ));
    }
    edn.push_str(" }}\n");
    json.push_str(" }\n}\n");
    println!(
        "a vocabulary of {entries} entries: EDN {} bytes, JSON {} bytes ({:.1}% more)",
        edn.len(),
        json.len(),
        (json.len() as f64 / edn.len() as f64 - 1.0) * 100.0
    );
}
