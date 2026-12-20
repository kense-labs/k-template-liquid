namespace template_liquid_core;

import std;

fn apply_pipe(src: const u8[:], flt: const u8[:], dst: u8[>..]&) {
    if flt == "upcase" {
        for i in src.len {
            let b = src[i];
            dst.push(if b >= 97 && b <= 122 { (b - 32) as! u8 } else { b });
        }
    } else if flt == "downcase" {
        for i in src.len {
            let b = src[i];
            dst.push(if b >= 65 && b <= 90 { (b + 32) as! u8 } else { b });
        }
    } else {
        dst.append(trim(src));
    }
}
