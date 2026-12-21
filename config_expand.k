namespace config_expand;
import std;
struct Entry { key: u8[..127] = "", value: u8[..1023] = "", layer: i64 = 0, line: i64 = 0 }
struct Problem { key: u8[..127] = "", line: i64 = 0, layer: i64 = 0 }
inline fn problem(err: Problem&, key: const u8[:], line: i64, layer: i64, code: i64) -> i64 {
    err.key = key[0..(if key.len > 127 { 127 } else { key.len })]; err.line = line; err.layer = layer; return code;
}
inline fn valid_key(key: const u8[:]) -> bool {
    if key.len == 0 || key.len > 127 { return false; }
    var first = true; for c in key {
        if c == 46 { if first { return false; } first = true; continue; }
        if c != 95 && !ascii::is_alpha(c) && (first || (c != 45 && !ascii::is_digit(c))) { return false; } first = false;
    }
    return !first;
}
inline fn lookup(rows: const Entry[:], key: const u8[:]) -> i64 {
    for i in rows.len { if rows[i].key[..] == key { return i; } } return -1;
}
fn check_rows(rows: const Entry[:], err: Problem&) -> i64 {
    for i in rows.len { let r = rows[i];
        if r.layer < 0 || r.line < 0 || !valid_key(r.key[..]) || contains(r.value[..], 0) { return problem(err, r.key[..], r.line, r.layer, 1); }
        if lookup(rows[0..i], r.key[..]) >= 0 { return problem(err, r.key[..], r.line, r.layer, 2); }
    } return 0;
}
inline fn expand_diagnostic(rc: i64) -> const u8[:] { if rc == 0 { return "ok"; } if rc == 1 { return "invalid field"; } if rc == 2 { return "duplicate key"; } if rc == 3 { return "invalid reference"; } if rc == 4 { return "missing key"; } if rc == 5 { return "cycle"; } return "expansion limit"; }
// Resolve an explicit environment snapshot. The caller controls which keys are visible.
recursive fn resolve(rows: const Entry[:], index: i64, depth: i64, cache: Entry[>..]&, state: u8[>..]&, err: Problem&) -> i64 {
    let item = rows[index];
    if state[index] == 2 { return 0; }
    if state[index] == 1 { return problem(err, item.key[..], item.line, item.layer, 5); }
    if depth >= 64 { return problem(err, item.key[..], item.line, item.layer, 6); }
    state[index] = 1; let src = item.value[..]; var pos = 0; var text: u8[..2046] = "";
    while pos < src.len {
        let c = src[pos]; pos += 1;
        if c != 36 { text.push(c); }
        else if pos < src.len && src[pos] == 36 { text.push(36); pos += 1; }
        else {
            if pos == src.len || src[pos] != 123 { return problem(err, item.key[..], item.line, item.layer, 3); }
            pos += 1; let start = pos; while pos < src.len && src[pos] != 125 { pos += 1; }
            let name = src[start..pos]; if pos == src.len || !valid_key(name) { return problem(err, item.key[..], item.line, item.layer, 3); }
            pos += 1; let next = lookup(rows, name); if next < 0 { return problem(err, name, item.line, item.layer, 4); }
            let rc = resolve(rows, next, depth + 1, cache, state, err); if rc != 0 { return rc; }
            text.append(cache[next].value[..]);
        }
        if text.len > 1023 { return problem(err, item.key[..], item.line, item.layer, 6); }
    }
    cache[index].value = text[..]; state[index] = 2; return 0;
}
fn expand_env(rows: const Entry[:], out: Entry[>..]&, err: Problem&) -> i64 {
    let rc = check_rows(rows, err); if rc != 0 { return rc; }
    var cache: Entry[>..] = []; var state: u8[>..] = []; for item in rows { cache.push(item); state.push(0); }
    for i in rows.len { let status = resolve(rows, i, 0, cache, state, err); if status != 0 { return status; } }
    out.append(cache); return 0;
}
