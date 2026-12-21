namespace event_wake_core;

import std;

inline fn can_wake(closed: bool) -> bool {
    return !closed;
}
