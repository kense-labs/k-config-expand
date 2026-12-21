import std;
import config_expand from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let templates = ["", "fixed", "${a}", "${b}", "$$${a}", "${x}", "${lost}", "${a", "$", "${}"]; let vals = ["", "abc", "中"];
    var k = 0; for mode in 10 { for i in 3 { for j in 3 { for layer in 2 {
        let rows = [config_expand::Entry { key: "x", value: templates[mode], layer: layer, line: 9 }, config_expand::Entry { key: "a", value: vals[i], .. }, config_expand::Entry { key: "b", value: vals[j], .. }];
        var out: config_expand::Entry[>..] = []; var err = config_expand::Problem { .. }; let rc = config_expand::expand_env(rows[..], out, err);
        let want = mode < 5; var ok = out.len == 0 && err.line == 9 && err.layer == layer && rc == (if mode == 5 { 5 } else { if mode == 6 { 4 } else { 3 } });
        if want { let dollar = str("$", vals[i]); let answers = ["", "fixed", vals[i], vals[j], dollar[..]]; ok = out.len == 3 && out[0].value[..] == answers[mode] && out[0].line == 9 && out[0].layer == layer; }
        law(k, want, rc == 0, ok && rows[0].value[..] == templates[mode]); k += 1;
    } } } }
    let env = [config_expand::Entry { key: "a", value: "abc", .. }, config_expand::Entry { key: "b", value: "xyz", .. }];
    var tout: u8[>..] = ""; var terr = config_expand::Problem { .. };
    let trc = config_expand::expand_template("${a}-${b}-$$", env[..], tout, terr);
    var esc: u8[>..] = ""; config_expand::escape_literal("x$y", esc);
    law(k, true, trc == 0, tout[..] == "abc-xyz-$" && config_expand::has_references("${a}") && !config_expand::has_references("$$") && esc[..] == "x$$y");
}
