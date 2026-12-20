import std;
import template_liquid from "..";

fn main() {
    var env = template_liquid::LiquidEnv { .. };
    assert(template_liquid::set_var(env, "name", "kense"));

    var out = template_liquid::LiquidOut { .. };
    assert(template_liquid::render_liquid("{% assign tag = v1 %}{{ name | upcase }}-{{ tag }}", env, 128, out) == 0);
    assert(out.text[..] == "KENSE-v1" && out.filters_applied == 1);

    let rc_f = template_liquid::render_liquid("{{ name | eval }}", env, 128, out);
    assert(rc_f == 2 && template_liquid::liquid_diagnostic(rc_f) == "unknown_filter");
    print("E2E OK");
}
