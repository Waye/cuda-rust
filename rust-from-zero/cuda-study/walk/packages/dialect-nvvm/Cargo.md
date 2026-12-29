# dialect-nvvm · 特定于 GPU 的操作仍可引用上层表示

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-nvvm/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · 18 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml#L1-L10)**　面向 NVIDIA GPU 原语的 Pliron 方言。这一层与动态加载 libNVVM 的系统库分开。

**[L11–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml#L11-L18)**　显式依赖 dialect-mir，MIR 的清单没有反向依赖这个 GPU 方言。两种操作可以在同一条降低链中共存，直接链接驱动并非表示一条 GPU 指令的前提。
