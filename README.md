# k-proc-pty

K0132 · 伪终端控制 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

纯 K 伪终端窗口与行规程状态机（无 FFI），校验打开状态与行列尺寸(1..512)，尺寸变更时递增 WINCH 代号，非法尺寸保持原几何不变。

## 架构与安装

根门面 [`proc_pty.k`](proc_pty.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import proc_pty;`：

```sh
k add kense-labs/k-proc-pty --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](proc_pty.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：会话开/关状态与目标行列 0..513 的边界组合，验证关闭拒改、合法尺寸更新与相同尺寸不重复触发代号。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
