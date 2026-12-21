namespace identity_audit_core;
import std;

inline fn chain_step(
    prev:    u64,
    seq:     i64,
    ts:      i64,
    actor:   const u8[:],
    action:  const u8[:],
    allowed: bool,
) -> u64 {
    var h = (prev ^ (seq as u64)) * 1099511628211;
    h = (h ^ (ts as u64)) * 1099511628211;
    for i in actor.len { h = (h ^ (actor[i] as u64)) * 1099511628211; }
    h = (h ^ 58) * 1099511628211;
    for i in action.len { h = (h ^ (action[i] as u64)) * 1099511628211; }
    h = (h ^ (if allowed { 1 } else { 0 })) * 1099511628211;
    return h;
}
