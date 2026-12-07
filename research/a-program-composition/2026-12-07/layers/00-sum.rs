// The one program followed through every layer.
#[inline(never)]
fn sum_of_squares(xs: &[u32]) -> u32 {
    xs.iter().map(|x| x * x).sum()
}

fn main() {
    let v = vec![1, 2, 3, 4];
    let v = std::hint::black_box(v); // keep the optimiser from folding it all to 30
    std::process::exit(sum_of_squares(&v) as i32); // 30
}
