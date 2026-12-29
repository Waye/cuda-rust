# ptx-parse · 原文与结构并存

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-parse/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml) · 13 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml#L1-L12)**　描述限定为 PTX 的无损结构视图。发布标记明确打开，注释将原因归到 cuda-host 的依赖链。

**[L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml#L13)**　不需要额外 Rust 依赖。把源码视图和更重的 [Pliron 方言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml#L14-L17) 分开，使仅需保留注释、位置和文本的消费者无需构造整套 IR。
