import std;
import identity_audit from "..";

fn main() {
    // 01: log allow & deny decisions with same-second monotonic timestamp
    var log = identity_audit::new_log(4);
    let r1 = identity_audit::log_decision(log, 100, "alice", "read", true);
    assert(r1.ok && r1.seq == 1 && r1.chain_hash != 0);
    let r2 = identity_audit::log_decision(log, 100, "bob", "delete", false);
    assert(r2.ok && r2.seq == 2 && r2.chain_hash != r1.chain_hash && log.denied_count == 1);

    // 02: diagnostics for clock regression, missing actor, full log
    let e1 = identity_audit::log_decision(log, 99, "alice", "read", true);
    assert(!e1.ok && e1.rc == 2 && identity_audit::audit_diagnostic(e1.rc) == "audit_timestamp_regression");
    let e2 = identity_audit::log_decision(log, 101, "", "read", true);
    assert(!e2.ok && e2.rc == 1 && identity_audit::audit_diagnostic(e2.rc) == "missing_actor_or_action");
    assert(identity_audit::log_decision(log, 101, "c", "x", true).ok);
    assert(identity_audit::log_decision(log, 102, "d", "y", true).ok);
    let e3 = identity_audit::log_decision(log, 103, "e", "z", true);
    assert(!e3.ok && e3.rc == 3 && identity_audit::audit_diagnostic(e3.rc) == "audit_log_capacity_full");

    // 03: deterministic hash chain replay
    var a = identity_audit::new_log(4);
    var b = identity_audit::new_log(4);
    let ra = identity_audit::log_decision(a, 50, "u", "op", true);
    let rb = identity_audit::log_decision(b, 50, "u", "op", true);
    assert(ra.chain_hash == rb.chain_hash);
    // diagnostic coverage
    assert(identity_audit::audit_diagnostic(0) == "ok");
    assert(identity_audit::audit_diagnostic(1) == "missing_actor_or_action");
    assert(identity_audit::audit_diagnostic(2) == "audit_timestamp_regression");
    assert(identity_audit::audit_diagnostic(3) == "audit_log_capacity_full");
    assert(identity_audit::audit_diagnostic(99) == "unknown_audit_error");
    assert(identity_audit::audit_diagnostic(-1) == "unknown_audit_error");
    print("E2E OK");
}
