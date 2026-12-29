# lean-exporter · 给形式化模型一个窄入口

[逐段目录](../../README.md) · [`cuda-oxide/crates/lean-exporter/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml) · 21 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml#L1-L14)**　非发布包，针对受限的 MIR 子集。清单概括为标量，实际 [入口图](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L8-L20) 还区分标量表达式和函数级路径。

**[L15–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml#L15-L21)**　解析与建模依赖 Pliron、MIR、NVVM、combine 等。Lean 工具的运行是另一项系统依赖，单看 Cargo 装好了哪些包无法确认能否执行证明。
