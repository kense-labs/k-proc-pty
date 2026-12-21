import std;
import proc_pty from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    let vals: i64[5] = [-1, 0, 1, 24, 513];
    for open_i in 0..2 {
        for ri in 5 {
            for ci in 5 {
                let r = vals[ri];
                let c = vals[ci];
                var p = proc_pty::PtySession { open: open_i == 1, rows: 24, cols: 80, echo: true, canonical: true, winch_seq: 0 };
                let want = open_i == 1 && r >= 1 && r <= 512 && c >= 1 && c <= 512;
                let rc = proc_pty::resize_pty(p, r, c);
                var ok = true;
                if want {
                    let changed = r != 24 || c != 80;
                    if rc != 0 || p.rows != r || p.cols != c || p.winch_seq != (if changed { 1 } else { 0 }) { ok = false; }
                } else {
                    if rc == 0 || p.rows != 24 || p.cols != 80 || p.winch_seq != 0 { ok = false; }
                }
                law(k, want, rc == 0, ok);
                k += 1;
            }
        }
    }
    var p = proc_pty::PtySession { .. };
    var buf: u8[>..] = [];
    let rc_out = proc_pty::format_output(p, "a\nb\n", buf);
    law(k, true, rc_out == 0 && proc_pty::is_open(p), buf[..] == "a\r\nb\r\n"); k += 1;
    buf.clear();
    let rc_in = proc_pty::format_input(p, "ok\r", buf);
    law(k, true, rc_in == 0, buf[..] == "ok\r\n"); k += 1;
    let rc_raw = proc_pty::set_raw_mode(p);
    buf.clear();
    let rc_in2 = proc_pty::format_input(p, "x\r", buf);
    law(k, true, rc_raw == 0 && rc_in2 == 0, !p.echo && !p.canonical && buf.len == 0); k += 1;
    let rc_ck = proc_pty::set_cooked_mode(p);
    let rc_ec = proc_pty::set_echo(p, false);
    law(k, true, rc_ck == 0 && rc_ec == 0, !p.echo && p.canonical); k += 1;
}
