# 根工作区为什么要显式排除两棵子树

[逐段目录](../README.md) · [`Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml) · 20 行 · 2 段 · 0 个 Rust 函数或声明

在项目根执行 `cargo test --workspace`，哪些测试会被发现？这里已经给出边界。再装更多 GPU 工具也不会让 Cargo 自动把被排除的工作区加进本次选择。

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml#L1-L13)**　选择 resolver 3。没有 `[workspace.package]`，五个包各自指定版本和 edition。`cuda-bindings` 贴近驱动，`cuda-core` 封装资源，`cuda-core-derive` 提供编译期派生，`cuda-async` 管理异步提交，`cuda-repr` 只带表示契约。最后一项容易被文档中旧的四包列表漏掉。

**[L14–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml#L14-L20)**　`exclude` 同时限定继承的起点。假设把两个子树强行纳入本工作区，却继续用子包的 `edition.workspace = true`，Cargo 来这里查找共享 edition 会落空。工作区边界解决的是构建策略归属，两侧仍能用 path 共享对象实现。
