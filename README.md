# k-storage-block

K0663 · 块缓存 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

按 4096 字节分块处理带原始 SHA-256 尾部的离线快照。流式校验并保存页摘要，LRU 缓存至多 256 页，缺页重读并逐页核验。跨页读取失败不追加部分数据。只处理 1 至 16384 页，单写者、不可变文件，命中返回已验证旧页，替换文件须重开。缺页从头顺序定位。校验和不证明来源，不解析数据库内部结构。

## 架构与安装

根门面 [`storage_block.k`](storage_block.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import storage_block;`：

```sh
k add kense-labs/k-storage-block --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](storage_block.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：三档容量、七种起点与七种长度，按原切片独立对照跨页内容、边界和缓存上限。临时文件另测随机截断重开、损坏与旧快照隔离、淘汰和恢复。不模拟断电、并发改写或磁盘固件故障。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
