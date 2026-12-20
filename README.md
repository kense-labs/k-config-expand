# k-config-expand

K0211 · 变量展开 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

在显式提供的配置快照内递归展开美元符号加花括号引用，双美元符号转义。记忆化已完成键，拒绝循环、缺失、无效引用、超过 64 层活动调用和超过 1023 字节的结果。保留原始层与行号，不读取进程环境或执行命令。

## 架构与安装

公开接口与实现位于 [`config_expand.k`](config_expand.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_expand;`：

```sh
k add kense-labs/k-config-expand --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_expand.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：十种模板、两个变量各三种值及两个来源层，按独立预列结果核对文本、来源和失败保留。端到端另测多层引用、环路、缺失键、展开超限和独立重放。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
