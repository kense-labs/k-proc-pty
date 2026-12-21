import std;
import proc_pty from "..";

fn main() {
    var p = proc_pty::PtySession { .. };
    assert(proc_pty::is_open(p));
    // 01: valid resize increments winch_seq; idempotent resize keeps winch_seq
    assert(proc_pty::resize_pty(p, 40, 120) == 0 && p.rows == 40 && p.cols == 120 && p.winch_seq == 1);
    assert(proc_pty::resize_pty(p, 40, 120) == 0 && p.winch_seq == 1);
    var cooked: u8[>..] = [];
    assert(proc_pty::format_output(p, "hi\n", cooked) == 0 && cooked[..] == "hi\r\n");

    // 02: mode toggles and input echo
    var echoed: u8[>..] = [];
    assert(proc_pty::format_input(p, "ls\r", echoed) == 0 && echoed[..] == "ls\r\n");
    assert(proc_pty::set_echo(p, false) == 0 && !p.echo);
    echoed.clear();
    assert(proc_pty::format_input(p, "secret\r", echoed) == 0 && echoed.len == 0);
    assert(proc_pty::set_raw_mode(p) == 0 && !p.echo && !p.canonical);
    assert(proc_pty::set_cooked_mode(p) == 0 && p.echo && p.canonical);

    // 03: zero dimension & closed session diagnostics
    let rc_dim = proc_pty::resize_pty(p, 0, 80);
    assert(rc_dim == 2 && p.rows == 40 && proc_pty::pty_diagnostic(rc_dim) == "pty dimensions out of range 1..512");
    proc_pty::close_pty(p);
    assert(!proc_pty::is_open(p));
    let rc_cl = proc_pty::resize_pty(p, 24, 80);
    assert(rc_cl == 1 && proc_pty::pty_diagnostic(rc_cl) == "pty session closed");
    assert(proc_pty::set_raw_mode(p) == 1 && proc_pty::set_cooked_mode(p) == 1 && proc_pty::set_echo(p, true) == 1);

    // 04: isolated session replay
    var p2 = proc_pty::PtySession { .. };
    assert(proc_pty::resize_pty(p2, 1, 1) == 0 && p2.rows == 1 && p2.cols == 1);

    // 05: raw non-canonical output passes bytes unmodified & ok diagnostic
    var raw_p = proc_pty::PtySession { canonical: false, .. };
    var raw_out: u8[>..] = [];
    assert(proc_pty::format_output(raw_p, "hi\n", raw_out) == 0 && raw_out[..] == "hi\n");
    assert(proc_pty::pty_diagnostic(0) == "ok");
    print("E2E OK");
}
