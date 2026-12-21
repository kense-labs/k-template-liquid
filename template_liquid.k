namespace template_liquid;

import std;
import .internal.template_liquid_core;

struct LiquidVar {
    key: u8[..31] = "",
    val: u8[..63] = "",
}

struct LiquidEnv {
    vars:  LiquidVar[16] = [LiquidVar { .. }; 16],
    count: i64           = 0,
}

struct LiquidOut {
    text:            u8[..255] = "",
    filters_applied: i64       = 0,
}

inline fn liquid_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unclosed_tag"; }
    if rc == 2 { return "unknown_filter"; }
    return "budget_exceeded";
}

inline fn clear_env(env: LiquidEnv&) {
    env.count = 0;
}

inline fn set_var(env: LiquidEnv&, k: const u8[:], v: const u8[:]) -> bool {
    if k.len == 0 || k.len > 31 || v.len > 63 {
        return false;
    }
    for i in env.count {
        if env.vars[(i) & 15].key[..] == k {
            env.vars[(i) & 15].val = v;
            return true;
        }
    }
    if env.count >= 16 {
        return false;
    }
    env.vars[(env.count) & 15] = LiquidVar { key: k, val: v };
    env.count += 1;
    return true;
}

inline fn get_var(env: LiquidEnv&, k: const u8[:]) -> const u8[:] {
    for i in env.count {
        if env.vars[(i) & 15].key[..] == k {
            return env.vars[(i) & 15].val[..];
        }
    }
    return "";
}

inline fn has_var(env: LiquidEnv&, k: const u8[:]) -> bool {
    for i in env.count {
        if env.vars[(i) & 15].key[..] == k {
            return true;
        }
    }
    return false;
}

inline fn find_pair(s: const u8[:], from: i64, a: u8, b: u8) -> i64 {
    var i = from;
    let n = s.len - 1;
    while i < n {
        if s[i] == a && s[i + 1] == b { return i - from; }
        i += 1;
    }
    return -1;
}

inline fn is_valid_filter(flt: const u8[:]) -> bool {
    return flt == "upcase" || flt == "downcase" || flt == "trim" || flt == "strip" || flt == "escape" || flt == "size";
}

inline fn append_lim(buf: u8[..255]&, s: const u8[:], lim: i64) -> bool {
    if buf.len + s.len > lim { return false; }
    for i in s.len { buf.push(s[i]); }
    return true;
}

inline fn apply_filter_lim(v: const u8[:], flt: const u8[:], buf: u8[..255]&, lim: i64) -> bool {
    if flt == "trim" || flt == "strip" {
        return append_lim(buf, trim(v), lim);
    }
    if flt == "size" {
        var tmp: u8[..31] = "";
        var n = v.len;
        if n == 0 {
            if buf.len >= lim { return false; }
            buf.push(48);
            return true;
        }
        var digits: u8[20] = [0; 20];
        var dlen: i64 = 0;
        while n > 0 {
            digits[dlen] = (48 + (n % 10)) as u8;
            dlen += 1;
            n = n / 10;
        }
        if buf.len + dlen > lim { return false; }
        while dlen > 0 {
            dlen -= 1;
            buf.push(digits[dlen]);
        }
        return true;
    }
    if flt == "escape" {
        for i in v.len {
            let c = v[i];
            if c == '&' { if !append_lim(buf, "&amp;", lim) { return false; } }
            else if c == '<' { if !append_lim(buf, "&lt;", lim) { return false; } }
            else if c == '>' { if !append_lim(buf, "&gt;", lim) { return false; } }
            else if c == 34  { if !append_lim(buf, "&quot;", lim) { return false; } }
            else {
                if buf.len >= lim { return false; }
                buf.push(c);
            }
        }
        return true;
    }
    let up = flt == "upcase";
    if buf.len + v.len > lim { return false; }
    for i in v.len {
        var c = v[i];
        if up && c >= 97 && c <= 122 { c -= 32; }
        else if !up && c >= 65 && c <= 90 { c += 32; }
        buf.push(c);
    }
    return true;
}

fn validate_liquid(tpl: const u8[:]) -> i64 {
    var p: i64 = 0;
    while p < tpl.len {
        if p + 1 < tpl.len && tpl[p] == '{' {
            let nxt = tpl[p + 1];
            if nxt == '{' {
                let rel = find_pair(tpl, p + 2, 125, 125);
                if rel < 0 { return 1; }
                let expr = trim(tpl[p + 2..p + 2 + rel]);
                p = p + 4 + rel;
                let _, flt_raw, has_pipe = split_once(expr, '|');
                if has_pipe && !is_valid_filter(trim(flt_raw)) { return 2; }
                continue;
            }
            if nxt == '%' {
                let rel = find_pair(tpl, p + 2, 37, 125);
                if rel < 0 { return 1; }
                let stmt = trim(tpl[p + 2..p + 2 + rel]);
                p = p + 4 + rel;
                if starts_with(stmt, "assign ") {
                    let _, _, ok = split_once(stmt[7..], '=');
                    if !ok { return 1; }
                } else {
                    return 1;
                }
                continue;
            }
        }
        p += 1;
    }
    return 0;
}

fn render_liquid(tpl: const u8[:], env: LiquidEnv&, max_out: i64, out: LiquidOut&) -> i64 {
    out.text = "";
    out.filters_applied = 0;
    var local = env;
    var buf:     u8[..255] = "";
    var flt_cnt: i64       = 0;
    var p:       i64       = 0;
    let lim = if max_out < 255 { max_out } else { 255 };

    while p < tpl.len {
        if p + 1 < tpl.len && tpl[p] == '{' {
            let nxt = tpl[p + 1];
            if nxt == '{' {
                let rel = find_pair(tpl, p + 2, 125, 125);
                if rel < 0 { return 1; }
                let expr = trim(tpl[p + 2..p + 2 + rel]);
                p = p + 4 + rel;
                let var_raw, flt_raw, has_pipe = split_once(expr, '|');
                let v = get_var(local, trim(var_raw));
                if has_pipe {
                    let flt = trim(flt_raw);
                    if !is_valid_filter(flt) { return 2; }
                    if !apply_filter_lim(v, flt, buf, lim) { return 3; }
                    flt_cnt += 1;
                } else {
                    if !append_lim(buf, v, lim) { return 3; }
                }
                continue;
            }
            if nxt == '%' {
                let rel = find_pair(tpl, p + 2, 37, 125);
                if rel < 0 { return 1; }
                let stmt = trim(tpl[p + 2..p + 2 + rel]);
                p = p + 4 + rel;
                if starts_with(stmt, "assign ") {
                    let lhs, rhs, ok = split_once(stmt[7..], '=');
                    if !ok { return 1; }
                    let _ = set_var(local, trim(lhs), trim(rhs));
                } else {
                    return 1;
                }
                continue;
            }
        }
        if buf.len >= lim { return 3; }
        buf.push(tpl[p]);
        p += 1;
    }
    out.text = buf[..];
    out.filters_applied = flt_cnt;
    return 0;
}
