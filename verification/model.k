import std;
import event_wake from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for closed in 0..2 {
        for pend in 0..2 {
            for s0 in 0..4 {
                var w = event_wake::Waker { closed: closed == 1, pending: pend == 1, signals_sent: s0, coalesced_count: 0 };
                let exp = closed == 0;
                let r = event_wake::signal_wake(w);
                let post = if exp {
                    r.rc == 0 && r.coalesced == (pend == 1) && w.pending && w.signals_sent == s0 + (if pend == 0 { 1 } else { 0 })
                } else {
                    r.rc == 1 && w.signals_sent == s0
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
