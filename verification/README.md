# 有限域契约验证

- 实现提交 `0c774189e7acb057eba3b0d4d1117f23d03c2989`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为在显式提供的配置快照内递归展开美元符号加花括号引用，双美元符号转义。记忆化已完成键，拒绝循环、缺失、无效引用、超过 64 层活动调用和超过 1023 字节的结果。保留原始层与行号，不读取进程环境或执行命令。
- [独立判据及枚举](model.k) 生成 180 个观察值，期望为真的有 90 个，为假的有 90 个。
- 输入边界为十种模板、两个变量各三种值及两个来源层，按独立预列结果核对文本、来源和失败保留。端到端另测多层引用、环路、缺失键、展开超限和独立重放。
- 契约文件 SHA-256 为 `d5fc0b41e25aa88f0a723249aed9217e75bd321ad5c02f5ff19b1fd48103a94f`。

## 结果

```text
states: 359 generated, 180 distinct, 0 left on queue, depth 2
actions (times enabled): Done=179 Evaluate=179
VERDICT: PASS
states: 361 generated, 181 distinct, 0 left on queue, depth 2
actions (times enabled): Done=180 Evaluate=180
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `item.line, item.layer, 5` 改为 `item.line, item.layer, 4` 后，第 90 号观察值出现反例。预期 0，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
