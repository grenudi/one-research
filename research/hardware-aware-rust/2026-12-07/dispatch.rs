// One port (sum of f32), three adapters: AVX2+FMA, SSE2 (every x86-64), and a plain fallback.
// The choice is made at run time from what the CPU says, and said: which adapter, and why.
use std::time::Instant;

fn sum_fallback(xs: &[f32]) -> f32 { xs.iter().sum() }

#[cfg(target_arch = "x86_64")]
fn sum_sse2(xs: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    unsafe {
        let mut acc = _mm_setzero_ps();
        let chunks = xs.chunks_exact(4);
        let rest = chunks.remainder();
        for c in chunks { acc = _mm_add_ps(acc, _mm_loadu_ps(c.as_ptr())); }
        let mut lanes = [0f32; 4];
        _mm_storeu_ps(lanes.as_mut_ptr(), acc);
        lanes.iter().sum::<f32>() + rest.iter().sum::<f32>()
    }
}

#[cfg(target_arch = "x86_64")]
#[target_feature(enable = "avx2,fma")]
fn sum_avx2(xs: &[f32]) -> f32 {
    use std::arch::x86_64::*;
    let mut acc = [_mm256_setzero_ps(); 4];
    let chunks = xs.chunks_exact(32);
    let rest = chunks.remainder();
    for c in chunks {
        for k in 0..4 { acc[k] = _mm256_add_ps(acc[k], unsafe { _mm256_loadu_ps(c.as_ptr().add(8 * k)) }); }
    }
    let mut lanes = [0f32; 8];
    let s = _mm256_add_ps(_mm256_add_ps(acc[0], acc[1]), _mm256_add_ps(acc[2], acc[3]));
    unsafe { _mm256_storeu_ps(lanes.as_mut_ptr(), s) };
    lanes.iter().sum::<f32>() + rest.iter().sum::<f32>()
}

fn choose() -> (&'static str, &'static str, fn(&[f32]) -> f32) {
    #[cfg(target_arch = "x86_64")]
    {
        if is_x86_feature_detected!("avx2") && is_x86_feature_detected!("fma") {
            // Safe: avx2 and fma were just detected on this CPU.
            fn a(xs: &[f32]) -> f32 { unsafe { sum_avx2(xs) } }
            return ("avx2", "cpuid says avx2 and fma", a);
        }
        return ("sse2", "x86-64 baseline: every x86-64 CPU has sse2", sum_sse2);
    }
    #[allow(unreachable_code)]
    ("fallback", "no vector adapter for this architecture", sum_fallback)
}

fn time(f: fn(&[f32]) -> f32, xs: &[f32]) -> (f32, f64) {
    let mut best = f64::MAX; let mut r = 0.0;
    for _ in 0..50 { let t = Instant::now(); r = std::hint::black_box(f(std::hint::black_box(xs))); best = best.min(t.elapsed().as_secs_f64()); }
    (r, best * 1e6)
}

fn main() {
    let xs: Vec<f32> = (0..1_000_000).map(|i| (i % 7) as f32).collect();
    let (name, why, f) = choose();
    println!("chosen: {name} ({why})");
    let (r, us) = time(f, &xs); println!("chosen  {name:8} sum={r} best_of_50={us:.1} us");
    let (r, us) = time(sum_sse2, &xs); println!("adapter sse2     sum={r} best_of_50={us:.1} us");
    let (r, us) = time(sum_fallback, &xs); println!("fallback scalar  sum={r} best_of_50={us:.1} us");
}
