namespace identity_audit;
import std;
import .internal.identity_audit_core;

struct AuditLog {
    capacity:     i64 = 32,
    entries:      i64 = 0,
    last_sec:     i64 = 0,
    chain_hash:   u64 = 1469598103934665603,
    denied_count: i64 = 0,
}

struct AuditResult {
    ok:         bool = false,
    rc:         i64  = 0,
    seq:        i64  = 0,
    chain_hash: u64  = 0,
}

inline fn new_log(capacity: i64) -> AuditLog {
    var cap = if capacity < 1 { 1 } else { capacity };
    return AuditLog { capacity: cap, .. };
}

inline fn audit_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "missing_actor_or_action"; }
    if rc == 2 { return "audit_timestamp_regression"; }
    if rc == 3 { return "audit_log_capacity_full"; }
    return "unknown_audit_error";
}

inline fn log_decision(
    log:     AuditLog&,
    now_sec: i64,
    actor:   const u8[:],
    action:  const u8[:],
    allowed: bool,
) -> AuditResult {
    if actor.len == 0 || action.len == 0 {
        return AuditResult { ok: false, rc: 1, seq: log.entries, chain_hash: log.chain_hash };
    }
    if now_sec < 0 || (log.entries > 0 && now_sec < log.last_sec) {
        return AuditResult { ok: false, rc: 2, seq: log.entries, chain_hash: log.chain_hash };
    }
    if log.entries >= log.capacity {
        return AuditResult { ok: false, rc: 3, seq: log.entries, chain_hash: log.chain_hash };
    }
    let next_seq = log.entries + 1;
    let next_hash = identity_audit_core::chain_step(log.chain_hash, next_seq, now_sec, actor, action, allowed);
    log.entries = next_seq;
    log.last_sec = now_sec;
    log.chain_hash = next_hash;
    if !allowed { log.denied_count += 1; }
    return AuditResult { ok: true, rc: 0, seq: next_seq, chain_hash: next_hash };
}
