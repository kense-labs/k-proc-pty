import std;
import proc_pty from "..";

fn main() {
    var p = proc_pty::PtySession { .. };
    // 01: valid resize increments winch_seq; idempotent resize keeps winch_seq
    assert(proc_pty::resize_pty(p, 40, 120) == 0 && p.rows == 40 && p.cols == 120 && p.winch_seq == 1);
    assert(proc_pty::resize_pty(p, 40, 120) == 0 && p.winch_seq == 1);
    var cooked: u8[>..] = [];
    assert(proc_pty::format_output(p, "hi\n", cooked) == 0 && cooked[..] == "hi\r\n");

    // 02: zero dimension & closed session diagnostics
    let rc_dim = proc_pty::resize_pty(p, 0, 80);
    assert(rc_dim == 2 && p.rows == 40 && proc_pty::pty_diagnostic(rc_dim) == "pty dimensions out of range 1..512");
    proc_pty::close_pty(p);
    let rc_cl = proc_pty::resize_pty(p, 24, 80);
    assert(rc_cl == 1 && proc_pty::pty_diagnostic(rc_cl) == "pty session closed");

    // 03: isolated session replay
    var p2 = proc_pty::PtySession { .. };
    assert(proc_pty::resize_pty(p2, 1, 1) == 0 && p2.rows == 1 && p2.cols == 1);
    print("E2E OK");
}
