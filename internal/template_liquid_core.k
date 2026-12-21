namespace template_liquid_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn apply_pipe(src: const u8[:], flt: const u8[:], dst: u8[>..]&) {
    if flt == "upcase" {
        for i in src.len {
            let b = src[i];
            dst.push(if b >= 97 && b <= 122 { (b - 32) } else { b });
        }
    } else if flt == "downcase" {
        for i in src.len {
            let b = src[i];
            dst.push(if b >= 65 && b <= 90 { (b + 32) } else { b });
        }
    } else {
        dst.append(trim(src));
    }
}
