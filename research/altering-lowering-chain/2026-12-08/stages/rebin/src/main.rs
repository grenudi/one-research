//! The binary stage, written by a Rust program on stable: `rebin IN OUT` reads an ELF executable with the object
//! crate's builder, adds a non-loaded section `.one` holding a short note, and writes it back. It says how many
//! sections and symbols it read; the executable it writes must still run and exit as before.
use object::build::elf::{Builder, SectionData};

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let [input, output] = a.as_slice() else {
        eprintln!("usage: rebin IN OUT");
        std::process::exit(2)
    };
    let data = std::fs::read(input).expect("IN is readable");
    let mut b = Builder::read(&*data).expect("IN is an ELF file the builder reads");
    let (sections, symbols) = (b.sections.count(), b.symbols.count());
    let s = b.sections.add();
    s.name = b".one"[..].into();
    s.sh_type = object::elf::SHT_PROGBITS;
    s.sh_addralign = 1;
    s.data = SectionData::Data(b"altered at the binary stage by rebin\0".to_vec().into());
    let mut out = Vec::new();
    b.write(&mut out).expect("the builder writes the ELF back");
    std::fs::write(output, &out).expect("OUT is writable");
    std::fs::set_permissions(output, std::os::unix::fs::PermissionsExt::from_mode(0o755)).expect("OUT is executable");
    eprintln!("rebin: read {sections} sections and {symbols} symbols, wrote {} sections, {} -> {} bytes", sections + 1, data.len(), out.len());
}
