// The tests of decision 2026-12-08-rust-alters-the-chain-at-its-ends (question altering-lowering-chain): a Rust
// program alters the lowering chain at its open stages - tokens, the lossless tree, the linker, the binary - and
// reads MIR through rustc_public, never writing it. Run on 2026-12-08 on grig (Arch rust 1.100.1): the four open
// stages pass; `mir_is_read_through_rustc_public` failed until Arch's rustc-dev 1.100.1 was installed the same day,
// and passes since (backlog mir-read-measured). rustc-dev must match the installed rust: a rust upgrade without
// rustc-dev's breaks the reader's build.
use std::path::{Path, PathBuf};
use std::process::Command;

fn here() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn built(bin: &str) -> PathBuf {
    let ok = Command::new(env!("CARGO")).args(["build", "--release", "-q", "-p", bin]).current_dir(here()).status().expect("cargo runs");
    assert!(ok.success(), "{bin} builds");
    here().join("target/release").join(bin)
}

fn scratch(name: &str) -> PathBuf {
    let d = Path::new(env!("CARGO_TARGET_TMPDIR")).join(name);
    std::fs::create_dir_all(&d).expect("a scratch folder");
    d
}

fn exit_of(exe: &Path) -> i32 {
    Command::new(exe).status().expect("it runs").code().expect("it exits")
}

fn rustc(args: &[&str]) {
    let ok = Command::new("rustc").args(args).status().expect("rustc runs");
    assert!(ok.success(), "rustc {args:?}");
}

#[test]
fn tokens_are_altered_by_a_proc_macro() {
    assert_eq!(exit_of(&built("sum")), 100, "x * x became x * x * x: 1 + 8 + 27 + 64");
}

#[test]
fn the_lossless_tree_is_altered_and_keeps_every_comment() {
    let src = here().join("inputs/sum.rs");
    let out = Command::new(built("retree")).arg(&src).args(["sum_of_squares", "sum_of_cubes"]).output().expect("retree runs");
    assert!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
    let (before, after) = (std::fs::read_to_string(&src).unwrap(), String::from_utf8(out.stdout).unwrap());
    assert_eq!(after.matches("sum_of_cubes").count(), 2, "the name and its one use");
    assert_eq!(after.replace("sum_of_cubes", "sum_of_squares"), before, "every other byte, comments included");
}

#[test]
fn the_linker_is_altered_by_a_rust_program() {
    let (dir, relink) = (scratch("linker"), built("relink"));
    let exe = dir.join("linked");
    rustc(&["-O", &format!("-Clinker={}", relink.display()), "-o", exe.to_str().unwrap(), here().join("inputs/sum.rs").to_str().unwrap()]);
    assert_eq!(exit_of(&exe), 30);
    let data = std::fs::read(&exe).unwrap();
    let file = object::File::parse(&*data).unwrap();
    use object::{Object, ObjectSection, ObjectSymbol};
    assert!(file.symbols().any(|s| s.name() == Ok("one_relinked")), "the symbol relink added");
    assert!(file.section_by_name(".note.gnu.build-id").is_none(), "the build id relink took away");
}

#[test]
fn the_binary_is_altered_and_still_runs() {
    let dir = scratch("binary");
    let (plain, changed) = (dir.join("plain"), dir.join("changed"));
    rustc(&["-O", "-o", plain.to_str().unwrap(), here().join("inputs/sum.rs").to_str().unwrap()]);
    let ok = Command::new(built("rebin")).args([&plain, &changed]).status().unwrap();
    assert!(ok.success());
    assert_eq!(exit_of(&changed), 30);
    let data = std::fs::read(&changed).unwrap();
    use object::{Object, ObjectSection};
    let file = object::File::parse(&*data).unwrap();
    assert!(file.section_by_name(".one").is_some_and(|s| s.data().unwrap().starts_with(b"altered")));
}

#[test]
fn mir_is_read_through_rustc_public() {
    let dir = here().join("mirread");
    let ok = Command::new(env!("CARGO")).args(["build", "--release", "-q"]).env("RUSTC_BOOTSTRAP", "1").current_dir(&dir).status().unwrap();
    assert!(ok.success(), "mirread links against rustc_public, rustc_driver and rustc_middle - it needs rustc-dev");
    let out = Command::new(dir.join("target/release/mirread")).arg(here().join("inputs/sum.rs")).output().unwrap();
    let said = String::from_utf8_lossy(&out.stdout);
    // the same counts as `-Z unpretty=mir` prints as text (4, 2 and 10 blocks, cleanup blocks counted)
    for line in ["sum::sum_of_squares\tblocks 4\t", "sum::sum_of_squares::{closure#0}\tblocks 2\t", "sum::main\tblocks 10\t"] {
        assert!(said.lines().any(|l| l.starts_with(line)), "each local function with its MIR counted ({line}): {said}");
    }
    // what the text does not give as values: a call's callee as a definition in its crate, each local's type
    assert!(said.contains("calls\tsum::sum_of_squares\tin crate sum"), "the callee as a definition: {said}");
    assert!(said.contains("calls\tstd::ops::Mul::mul\tin crate core"), "the closure's multiply, the trait's method: {said}");
    assert!(said.contains("local types\tu32 | &[u32] |"), "each local's type: {said}");
}
