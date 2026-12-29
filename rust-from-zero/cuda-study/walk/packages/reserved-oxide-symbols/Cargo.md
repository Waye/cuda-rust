# reserved-oxide-symbols · 把跨阶段的隐含名字写成规则

[逐段目录](../../README.md) · [`cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml) · 13 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml#L1-L11)**　明确只做内部命名约定且禁止发布。宏生成、MIR 降低和 LLVM 导出可以共享一份规则，不必分别猜哪些用户标识符会撞到编译器内部名。

**[L12–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml#L12-L13)**　公开项文档为强制要求。一个供多个内部包调用的 public Rust 函数不必同时成为面向最终用户的稳定 API。
