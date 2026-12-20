import std;
import event_wake from "..";

fn main() {
    var w = event_wake::Waker { .. };
    let r1 = event_wake::signal_wake(w);
    let r2 = event_wake::signal_wake(w);
    assert(r1.ok && !r1.coalesced && r2.ok && r2.coalesced);
    assert(w.signals_sent == 1 && w.coalesced_count == 1);
    assert(event_wake::consume_wake(w) && !event_wake::consume_wake(w));

    w.closed = true;
    let bad = event_wake::signal_wake(w);
    assert(!bad.ok && bad.rc == 1);
    assert(event_wake::wake_diagnostic(bad.rc) == "waker handle closed");
    print("E2E OK");
}
