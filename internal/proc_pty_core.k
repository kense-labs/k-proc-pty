namespace proc_pty_core;
import std;

inline fn line_encode_crlf(src: const u8[:], out: u8[>..]&) {
    for i in src.len {
        if src[i] == 10 {
            out.push(13);
            out.push(10);
        } else {
            out.push(src[i]);
        }
    }
}
