namespace proc_pty_core;
import std;

inline fn line_encode_crlf(src: const u8[:], out: u8[>..]&) {
    var start: i64 = 0;
    let n = src.len;
    for i in 0..n {
        if src[i] == 10 {
            if i > start { out.append(src[start..i]); }
            out.push(13);
            out.push(10);
            start = i + 1;
        }
    }
    if start < n { out.append(src[start..n]); }
}

inline fn input_echo_crlf(src: const u8[:], out: u8[>..]&) {
    var start: i64 = 0;
    let n = src.len;
    for i in 0..n {
        if src[i] == 13 {
            if i > start { out.append(src[start..i]); }
            out.push(13);
            out.push(10);
            start = i + 1;
        }
    }
    if start < n { out.append(src[start..n]); }
}
