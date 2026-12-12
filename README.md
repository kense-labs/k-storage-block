# k-storage-block

K0663 · 块缓存 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 4096 字节分块处理带原始 SHA-256 尾部的离线快照。流式校验并保存页摘要，LRU 缓存至多 256 页，缺页重读并逐页核验。跨页读取失败不追加部分数据。只处理 1 至 16384 页，单写者、不可变文件，命中返回已验证旧页，替换文件须重开。缺页从头顺序定位。校验和不证明来源，不解析数据库内部结构。

## 使用与验证

在消费项目运行 `k add kense-labs/k-storage-block` 和 `k lock`，然后在源码中使用 `import storage_block;`。

[实现](storage_block.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

三档容量、七种起点与七种长度，按原切片独立对照跨页内容、边界和缓存上限。临时文件另测随机截断重开、损坏与旧快照隔离、淘汰和恢复。不模拟断电、并发改写或磁盘固件故障。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
