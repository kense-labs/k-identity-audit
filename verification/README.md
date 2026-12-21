# 有限域契约验证

- 实现提交 `ad4080740cbf9140e32cf2797910ce2413138d8a`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为防篡改哈希链权限审计日志：强制时间戳单调递增、非空主体与动作、维护 FNV-1a 滚动链哈希与容量上限。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 4 个，为假的有 20 个。
- 输入边界为有效审计写入、时间倒流拒绝、空主体/空动作及满日志容量保护。
- 契约文件 SHA-256 为 `cf6c6ed67224a577394094423e605b4a3d70a889af9a90c87b09f6b57ef7fb32`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `now_sec < log.last_sec` 改为 `now_sec <= log.last_sec` 后，第 16 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
