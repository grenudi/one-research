#![feature(prelude_import)]
#![no_std]
extern crate std;
#[prelude_import]
use ::std::prelude::rust_2015::*;
// The one program followed through every layer.
#[inline(never)]
fn sum_of_squares(xs: &[u32]) -> u32 { xs.iter().map(|x| x * x).sum() }

fn main() {
    let v =  // keep the optimiser from folding it all to 30
        // 30
        ::alloc::boxed::box_assume_init_into_vec_unsafe(::alloc::intrinsics::write_box_via_move(::alloc::boxed::Box::new_uninit(),
                [1, 2, 3, 4]));
    let v = std::hint::black_box(v);
    std::process::exit(sum_of_squares(&v) as i32);
}
