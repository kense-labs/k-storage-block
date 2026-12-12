# 有限域契约验证

- 实现提交 `7a4d72d3e92e01741a00733aa207a360c2170ef3`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为按 4096 字节分块处理带原始 SHA-256 尾部的离线快照。流式校验并保存页摘要，LRU 缓存至多 256 页，缺页重读并逐页核验。跨页读取失败不追加部分数据。只处理 1 至 16384 页，单写者、不可变文件，命中返回已验证旧页，替换文件须重开。缺页从头顺序定位。校验和不证明来源，不解析数据库内部结构。
- [独立判据及枚举](model.k) 生成 147 个观察值，期望为真的有 54 个，为假的有 93 个。
- 输入边界为三档容量、七种起点与七种长度，按原切片独立对照跨页内容、边界和缓存上限。临时文件另测随机截断重开、损坏与旧快照隔离、淘汰和恢复。不模拟断电、并发改写或磁盘固件故障。
- 契约文件 SHA-256 为 `0ae23e6517c3ae4cc600423e76ad43c24c53877f6b7dd5032d76263a55659da7`。

## 结果

```text
states: 293 generated, 147 distinct, 0 left on queue, depth 2
actions (times enabled): Done=146 Evaluate=146
VERDICT: PASS
states: 295 generated, 148 distinct, 0 left on queue, depth 2
actions (times enabled): Done=147 Evaluate=147
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `len > size - at` 改为 `len >= size - at` 后，第 13 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
