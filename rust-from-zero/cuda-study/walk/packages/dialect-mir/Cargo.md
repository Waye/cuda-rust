# dialect-mir · 保留 Rust 语义却不绑定 rustc

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · 17 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml#L1-L10)**　这里说的 MIR 指 Pliron 中对 Rust MIR 的表示。要和编译器内部、每个版本可能演进的 Rust 数据结构区分开。

**[L11–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml#L11-L17)**　依赖基于 Pliron 的建模与解析组件，未引入 rustc_private。把导入时的兼容问题挡在这层之外，可以用普通 IR 用例测试分析和优化。
