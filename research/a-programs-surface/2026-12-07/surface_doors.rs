// The failing test for argenv (crates/argenv/tests/surface_doors.rs, not yet there): a program declares, once in
// Rust, a value it OFFERS to other programs - beside what it is given (arg, env) - as a door of the same input.
// The door says its kind (value, stream or capability), how it is reached locally (a sealed memfd handed over a
// unix socket by a typed varlink call), and its semantics: what order it keeps, what a reader sees when the
// provider is gone, who releases it, who may read it. The contract document carries all of it, so a reader in any
// language - and the OS description in tad - can check it. A remote binding must declare its failure, or the
// declaration does not pass check(): the network is never made to look like memory.
//
// Fails today: argenv's Input has arg, env (and a planned cfg) - no offered door, no kind, no semantics.

use argenv::{document, Input, Type};
use argenv::door::{Authority, Direction, Door, Kind, Local, OnFailure, Order, Release, Remote, Semantics};

#[derive(Debug)]
struct FrameStats; // #[repr(C)], its shape emitted as const data (facet-like), its layout hashed

const FRAME_STATS: Input<FrameStats> = Input {
    key: "frame_stats",
    ty: Type::Struct,
    summary: "Per-frame timing, offered to any bound reader",
    door: Some(Door {
        direction: Direction::Offered,
        kind: Kind::Value,                                   // bounded, sealed, readable in place
        local: Some(Local::SealedMemfd { via: "org.example.App.FrameStats" }), // handed over by a varlink call
        remote: None,
        semantics: Semantics {
            order: Order::LatestOnly,                        // a reader sees the last sealed value, no history
            on_failure: OnFailure::Absent,                   // provider gone: the call fails, nothing stale is read
            release: Release::LastDescriptor,                // freed when the last reader closes it
            authority: Authority::BoundReadersOnly,          // only actors bound to this need (the actors decision)
        },
    }),
    ..Input::EMPTY
};

#[test]
fn an_offered_value_door_is_declared_with_its_kind_and_semantics_in_the_contract() {
    assert!(FRAME_STATS.check().is_empty(), "the declaration is whole");
    let doc = document("probe@0", &[FRAME_STATS.to_record()]);
    let door = &doc["inputs"][0]["door"];
    assert_eq!(door["direction"], "offered");
    assert_eq!(door["kind"], "value");
    assert_eq!(door["local"]["sealed_memfd"]["via"], "org.example.App.FrameStats");
    assert_eq!(door["semantics"]["on_failure"], "absent");
    assert_eq!(door["semantics"]["authority"], "bound-readers-only");
}

#[test]
fn a_remote_binding_without_declared_failure_does_not_pass_check() {
    const OVER_THE_NETWORK: Input<FrameStats> = Input {
        key: "frame_stats_remote",
        ty: Type::Struct,
        door: Some(Door {
            direction: Direction::Offered,
            kind: Kind::Value,
            local: None,
            remote: Some(Remote { via: "host/*/app/frame_stats" }),
            semantics: Semantics { on_failure: OnFailure::Unsaid, ..Semantics::LOCAL },
        }),
        ..Input::EMPTY
    };
    assert!(!OVER_THE_NETWORK.check().is_empty(), "a remote door must say what a reader sees when the far end fails");
}
