import std;
import identity_audit from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ts_vals = [99, 100, 101];
    let actors = ["alice", ""];
    for cap in 1..3 {
        for ti in 3 {
            for ai in 2 {
                for al in 2 {
                    var log = identity_audit::new_log(cap);
                    assert(identity_audit::log_decision(log, 100, "init", "boot", true).ok);
                    let prev_h = log.chain_hash;
                    let r = identity_audit::log_decision(log, ts_vals[ti], actors[ai], "read", al == 1);
                    let exp = ai == 0 && ts_vals[ti] >= 100 && cap >= 2;
                    let post = if exp {
                        r.rc == 0 && log.entries == 2 && log.chain_hash != prev_h
                    } else {
                        r.rc != 0 && log.entries == 1 && log.chain_hash == prev_h
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
