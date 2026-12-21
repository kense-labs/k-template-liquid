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

    // set_var validation/overwrite, downcase/trim/missing var, unknown tag & diagnostic
    assert(!template_liquid::set_var(env, "", "x"));
    assert(template_liquid::set_var(env, "name", "  KeNsE  "));
    assert(template_liquid::render_liquid("{{ missing }}[{{ name | downcase }}][{{ name | trim }}]", env, 128, out) == 0);
    assert(out.text[..] == "[  kense  ][KeNsE]" && out.filters_applied == 2);
    assert(template_liquid::render_liquid("{% unknown %}", env, 128, out) == 1);
    assert(template_liquid::liquid_diagnostic(3) == "budget_exceeded");

    // New filters (strip, escape, size), has_var, validate_liquid, clear_env
    assert(template_liquid::has_var(env, "name") && !template_liquid::has_var(env, "nope"));
    assert(template_liquid::set_var(env, "html", "<a>"));
    assert(template_liquid::render_liquid("{{ html | escape }}:{{ html | size }}:{{ name | strip }}", env, 128, out) == 0);
    assert(out.text[..] == "&lt;a&gt;:3:KeNsE" && out.filters_applied == 3);
    assert(template_liquid::validate_liquid("{% assign a = 1 %}{{ a | upcase }}") == 0);
    assert(template_liquid::validate_liquid("{{ a | nope }}") == 2);
    template_liquid::clear_env(env);
    assert(!template_liquid::has_var(env, "name"));
    print("E2E OK");
}
