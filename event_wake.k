namespace event_wake;

import std;
import .internal.event_wake_core;

struct Waker {
    closed:          bool = false,
    pending:         bool = false,
    signals_sent:    i64  = 0,
    coalesced_count: i64  = 0,
}

struct WakeStatus {
    ok:        bool = false,
    rc:        i64  = 0,
    coalesced: bool = false,
}

inline fn wake_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "waker handle closed";
}

inline fn signal_wake(w: Waker&) -> WakeStatus {
    if !event_wake_core::can_wake(w.closed) {
        return WakeStatus { ok: false, rc: 1, coalesced: false };
    }
    let coalesced = w.pending;
    if coalesced {
        w.coalesced_count += 1;
    } else {
        w.pending = true;
        w.signals_sent += 1;
    }
    return WakeStatus { ok: true, rc: 0, coalesced: coalesced };
}

inline fn consume_wake(w: Waker&) -> bool {
    if !w.pending { return false; }
    w.pending = false;
    return true;
}
