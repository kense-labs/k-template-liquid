# k-template-liquid

K0365 · 受限模板引擎 · **v0.1.1** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

受限 Liquid 模板渲染器，支持 {{ var }}、管道过滤器 (upcase/downcase/size) 与 {% assign k = v %}，严格拒绝未知过滤器与超限输出。

## 架构与安装

根门面 [`template_liquid.k`](template_liquid.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import template_liquid;`：

```sh
k add kense-labs/k-template-liquid --version "^0.1.1"
k lock
k audit
```

## 本地验证与版本演进

[实现](template_liquid.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖合法/未知过滤器、assign 局部变量、未闭合标签与预算限制共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
