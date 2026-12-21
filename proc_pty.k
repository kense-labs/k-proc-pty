namespace proc_pty;
import std;
import .internal.proc_pty_core;

struct PtySession {
    open:      bool = true,
    rows:      i64  = 24,
    cols:      i64  = 80,
    echo:      bool = true,
    canonical: bool = true,
    winch_seq: i64  = 0,
}

inline fn pty_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "pty session closed"; }
    return "pty dimensions out of range 1..512";
}

inline fn is_open(s: PtySession&) -> bool {
    return s.open;
}

inline fn set_raw_mode(s: PtySession&) -> i64 {
    if !s.open { return 1; }
    s.echo = false;
    s.canonical = false;
    return 0;
}

inline fn set_cooked_mode(s: PtySession&) -> i64 {
    if !s.open { return 1; }
    s.echo = true;
    s.canonical = true;
    return 0;
}

inline fn set_echo(s: PtySession&, enabled: bool) -> i64 {
    if !s.open { return 1; }
    s.echo = enabled;
    return 0;
}

inline fn resize_pty(s: PtySession&, rows: i64, cols: i64) -> i64 {
    if !s.open {
        return 1;
    }
    if rows < 1 || rows > 512 || cols < 1 || cols > 512 {
        return 2;
    }
    if s.rows != rows || s.cols != cols {
        s.rows = rows;
        s.cols = cols;
        s.winch_seq += 1;
    }
    return 0;
}

inline fn format_output(s: PtySession&, data: const u8[:], out: u8[>..]&) -> i64 {
    if !s.open { return 1; }
    if s.canonical {
        proc_pty_core::line_encode_crlf(data, out);
    } else {
        out.append(data);
    }
    return 0;
}

inline fn format_input(s: PtySession&, data: const u8[:], out: u8[>..]&) -> i64 {
    if !s.open { return 1; }
    if !s.echo { return 0; }
    if s.canonical {
        proc_pty_core::input_echo_crlf(data, out);
    } else {
        out.append(data);
    }
    return 0;
}

inline fn close_pty(s: PtySession&) {
    s.open = false;
}
