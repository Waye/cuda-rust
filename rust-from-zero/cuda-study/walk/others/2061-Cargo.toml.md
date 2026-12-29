# hashmap_v3 · 核心算法归库，驱动分开

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/Cargo.toml) · 32 行 · 2 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/Cargo.toml#L1-L14)**　2024 edition 的独立 workspace，默认启动正确性场景。共享库定义 GPU 操作和主机表对象。

**[L15–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/Cargo.toml#L15-L32)**　main 与 bench 显式登记成两个目标。CUDA 三层路径依赖复用同一份源码，CPU 竞争基线来自 hashbrown、rayon。
