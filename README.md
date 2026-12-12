# k-config-expand

K0211 · 变量展开 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在显式提供的配置快照内递归展开美元符号加花括号引用，双美元符号转义。记忆化已完成键，拒绝循环、缺失、无效引用、超过 64 层活动调用和超过 1023 字节的结果。保留原始层与行号，不读取进程环境或执行命令。

## 使用与验证

在消费项目运行 `k add kense-labs/k-config-expand` 和 `k lock`，然后在源码中使用 `import config_expand;`。

[实现](config_expand.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

十种模板、两个变量各三种值及两个来源层，按独立预列结果核对文本、来源和失败保留。端到端另测多层引用、环路、缺失键、展开超限和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
