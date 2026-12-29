# oxide-tile-export · 为什么三方只共用描述

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-export/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/README.md) · 21 行 · 3 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/README.md#L1-L5)**　调用者是 cuTile，实际函数用 Rust 的 SIMT 模型编写。这中间必须能区分声明名字与被链接的实现。

**[L6–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/README.md#L6-L17)**　宏产出主机元数据，后端从 MIR 取回并验证，写成按 crate 聚合的文件。命令行将其转成接口和实现模块。三端有各自的输入输出形态。

**[L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/README.md#L18-L21)**　协议 crate 只负责值域、验证和 ABI 规则。没有文件读写或 rustc 依赖，宏和命令行都可以直接使用同一套判断。
