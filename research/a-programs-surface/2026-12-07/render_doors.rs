// The failing test for argenv (crates/argenv/tests/render_doors.rs, not yet there): the command line is a
// rendering of the declaration, never the declaration. One input, declared once in Rust, renders as an argument
// and a variable (as argenv does today), as a varlink method of the same key (the typed door systemd's own tools
// moved to), and as one door an agent can read alone - lazily, without loading the program's whole surface. A
// hand-written verb on top (the AWS lesson: generated is complete but not humane) passes check() only when it
// uses declared doors.
//
// Fails today: argenv renders usage, man pages and completions from arg and env; it has no method door, no varlink
// rendering, no per-door reading and no verbs.

use argenv::{document, Input, Type};
use argenv::door::{Direction, Door, Kind, Method, Semantics};
use argenv::render::{varlink_idl, Verb};

const LOG_LEVEL: Input<&str> = Input {
    key: "log_level",
    ty: Type::Enum,
    allowed: &["error", "warn", "info"],
    arg: Some(argenv::Arg::long("log-level")),
    env: Some(argenv::Env::new("APP_LOG_LEVEL")),
    door: Some(Door {
        direction: Direction::Given,
        kind: Kind::Capability,                               // settable while the program runs
        method: Some(Method { iface: "org.example.App", name: "SetLogLevel" }),
        semantics: Semantics::LOCAL,
        ..Door::EMPTY
    }),
    summary: "Log verbosity",
    ..Input::EMPTY
};

#[test]
fn one_declaration_renders_the_command_line_and_the_typed_door_alike() {
    let record = LOG_LEVEL.to_record();
    assert_eq!(record.usage(), "--log-level <LOG_LEVEL>");          // the command line: a rendering
    let idl = varlink_idl("org.example.App", &[record.clone()]);
    assert!(idl.contains("method SetLogLevel(log_level: (error, warn, info)) -> ()"), "the same key, the same domain");
    let doc = document("probe@0", &[record]);
    let one = argenv::door::read(&doc, "log_level").expect("one door read alone");
    assert_eq!(one["method"]["name"], "SetLogLevel");
}

#[test]
fn a_hand_written_verb_passes_check_only_over_declared_doors() {
    let quiet = Verb::new("quiet").sets("log_level", "error");
    assert!(quiet.check(&[LOG_LEVEL.to_record()]).is_empty());
    let bad = Verb::new("loud").sets("log_levle", "info");
    assert!(!bad.check(&[LOG_LEVEL.to_record()]).is_empty(), "a verb over an undeclared door is refused");
}
