import std;
import template_liquid from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for flt_i in 4 {
        for closed in 2 {
            for bud_ok in 2 {
                var env = template_liquid::LiquidEnv { .. };
                assert(template_liquid::set_var(env, "w", "AbC"));
                let flt = if flt_i == 0 { "upcase" } else if flt_i == 1 { "downcase" } else if flt_i == 2 { "trim" } else { "bogus" };
                var tpl = str("{{ w | ");
                tpl.append(flt);
                if closed == 1 { tpl.append(" }}"); }
                let bud = if bud_ok == 1 { 32 } else { 2 };
                let expected = flt_i < 3 && closed == 1 && bud_ok == 1;
                var out = template_liquid::LiquidOut { .. };
                let rc = template_liquid::render_liquid(tpl[..], env, bud, out);
                let actual = rc == 0;
                let want = if flt_i == 0 { "ABC" } else if flt_i == 1 { "abc" } else { "AbC" };
                let post = if expected { out.text[..] == want && out.filters_applied == 1 } else { out.filters_applied == 0 && rc != 0 };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
    var env2 = template_liquid::LiquidEnv { .. };
    assert(template_liquid::set_var(env2, "h", "<a>"));
    var o2 = template_liquid::LiquidOut { .. };
    let rc2 = template_liquid::render_liquid("{{ h | escape }}:{{ h | size }}", env2, 64, o2);
    let vok = template_liquid::validate_liquid("{{ h | strip }}") == 0 && template_liquid::has_var(env2, "h");
    template_liquid::clear_env(env2);
    law(idx, true, rc2 == 0, o2.text[..] == "&lt;a&gt;:3" && vok && !template_liquid::has_var(env2, "h"));
}
