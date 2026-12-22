# 有限域契约验证

- 实现提交 `6322cfc7d3e6e65349f800bd66babfd22fc69581`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为受限 Liquid 模板渲染器，支持 {{ var }}、管道过滤器 (upcase/downcase/size) 与 {% assign k = v %}，严格拒绝未知过滤器与超限输出。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 4 个，为假的有 13 个。
- 输入边界为覆盖合法/未知过滤器、assign 局部变量、未闭合标签与预算限制共 32 组样本。
- 契约文件 SHA-256 为 `ad3ba0c5a0ccc935394de50963851df4f37b548588442ba6f88a780f75aa0ad5`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `return flt == "upcase" || flt == "downcase" || flt == "trim" || flt == "strip" || flt == "escape" || flt == "size";` 改为 `return true || flt == "upcase" || flt == "downcase" || flt == "trim" || flt == "strip" || flt == "escape" || flt == "size";` 后，第 15 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
