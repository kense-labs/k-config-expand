import std;
import config_expand from "..";
fn main() {
    var rows = [config_expand::Entry { key: "db", value: "${host}:${port} $$", layer: 2, line: 8 }, config_expand::Entry { key: "host", value: "${name}.local", layer: 1, line: 4 }, config_expand::Entry { key: "name", value: "svc", .. }, config_expand::Entry { key: "port", value: "80", .. }];
    var out: config_expand::Entry[>..] = []; var e = config_expand::Problem { .. };
    assert(config_expand::expand_env(rows[..], out, e) == 0 && out[0].value[..] == "svc.local:80 $" && out[0].layer == 2 && out[0].line == 8);
    rows[2].value = "${db}"; assert(config_expand::expand_diagnostic(config_expand::expand_env(rows[..], out, e)) == "cycle" && e.key[..] == "db" && e.line == 8 && out.len == 4);
    rows[2].value = "svc"; assert(config_expand::expand_env(rows[0..3], out, e) == 4 && e.key[..] == "port" && e.line == 8 && out.len == 4);
    var b: config_expand::Entry[>..] = []; assert(config_expand::expand_env(rows[..], b, e) == 0 && b[0].value[..] == out[0].value[..]);
    var s = str(""); for j in 512 { s.push(97); } rows[2].value = s; rows[0].value = "${name}${name}";
    assert(config_expand::expand_env(rows[..], out, e) == 6 && out.len == 4);
    assert(config_expand::has_references("a${b}c") && !config_expand::has_references("$$a") && !config_expand::has_references("plain"));
    var esc: u8[>..] = ""; config_expand::escape_literal("a$b$$", esc); assert(esc[..] == "a$$b$$$$");
    var tmpl_out: u8[>..] = "";
    assert(config_expand::expand_template("http://${host}:${port}/$$", out[..], tmpl_out, e) == 0 && tmpl_out[..] == "http://svc.local:80/$");
    var bad_out: u8[>..] = "";
    assert(config_expand::expand_template("${missing}", out[..], bad_out, e) == 4 && e.key[..] == "missing");
    print("E2E OK");
}
