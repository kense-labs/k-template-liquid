# 受限模板引擎接口草案

建议导入名为 `template_liquid`。以下为讨论用伪签名，未承诺 K ABI。

```text
set_var(env: LiquidEnv&, k: const u8[:], v: const u8[:]) -> bool
get_var(env: LiquidEnv&, k: const u8[:]) -> const u8[:]
has_var(env: LiquidEnv&, k: const u8[:]) -> bool
clear_env(env: LiquidEnv&)
validate_liquid(tpl: const u8[:]) -> i64
render_liquid(tpl: const u8[:], env: LiquidEnv&, max_out: i64, out: LiquidOut&) -> i64
liquid_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 模板源与变量表，首个夹具使用「为受限模板引擎构造最小有效模板源与变量表，调用 render_liquid。对照组覆盖空变量、嵌套列表和带引号数据」 |
| 成功 | 返回渲染结果及诊断，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。递归超过预算时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
