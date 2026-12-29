# nvvm-transforms · 兼容工作落在哪个表示层

[逐段目录](../../README.md) · [`cuda-oxide/crates/nvvm-transforms/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml) · 13 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml#L1-L10)**　包目标是按目标架构把 LLVM 方言改写成 NVVM 可接受的形式。与定义 GPU 原语的 dialect-nvvm 处于不同位置。

**[L11–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml#L11-L13)**　仅依赖 Pliron 与 llvm-export，直接共享导出端选择的输入方言。若放到文本替换阶段，就要重新找回类型与操作关系。
