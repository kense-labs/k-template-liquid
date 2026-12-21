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

inline fn set_var(env: LiquidEnv&, k: const u8[:], v: const u8[:]) -> bool {
    if env.count >= 16 || k.len == 0 || k.len > 31 || v.len > 63 {
        return false;
    }
    for i in env.count {
        if env.vars[(i) & 15].key[..] == k {
            env.vars[i].val = v;
            return true;
        }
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

fn render_liquid(tpl: const u8[:], env: LiquidEnv&, max_out: i64, out: LiquidOut&) -> i64 {
    out = LiquidOut { .. };
    var local = env;
    var buf:     u8[>..] = [];
    var flt_cnt: i64     = 0;
    var p:       i64     = 0;

    while p < tpl.len {
        if starts_with(template_liquid_core::_k_sub(tpl[..], p, tpl.len), "{{") {
            let rel = find(template_liquid_core::_k_sub(tpl[..], p + 2, tpl.len), "}}");
            if rel < 0 { return 1; }
            let expr = trim(template_liquid_core::_k_sub(tpl[..], p + 2, p + 2 + rel));
            p = p + 4 + rel;
            let var_raw, flt_raw, has_pipe = split_once(expr, '|');
            let v = get_var(local, trim(var_raw));
            if has_pipe {
                let flt = trim(flt_raw);
                if flt != "upcase" && flt != "downcase" && flt != "trim" {
                    return 2;
                }
                template_liquid_core::apply_pipe(v, flt, buf);
                flt_cnt += 1;
            } else {
                buf.append(v);
            }
            if buf.len > max_out || buf.len > 255 { return 3; }
        } else if starts_with(tpl[p..], "{%") {
            let rel = find(template_liquid_core::_k_sub(tpl[..], p + 2, tpl.len), "%}");
            if rel < 0 { return 1; }
            let stmt = trim(template_liquid_core::_k_sub(tpl[..], p + 2, p + 2 + rel));
            p = p + 4 + rel;
            if starts_with(stmt, "assign ") {
                let lhs, rhs, ok = split_once(stmt[7..], '=');
                if !ok { return 1; }
                let _ = set_var(local, trim(lhs), trim(rhs));
            } else {
                return 1;
            }
        } else {
            buf.push(tpl[p]);
            if buf.len > max_out || buf.len > 255 { return 3; }
            p += 1;
        }
    }
    out = LiquidOut { text: buf[..], filters_applied: flt_cnt };
    return 0;
}
