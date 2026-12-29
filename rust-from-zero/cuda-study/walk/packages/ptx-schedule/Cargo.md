# ptx-schedule · 保留可追踪的指令顺序改动

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-schedule/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml) · 21 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L1-L13)**　目标是结构化分析和可复现的扰动。这里不能从“可复现”推导出重排一定更快或一定语义等价。

**[L14–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L14-L21)**　引用 PTX 方言与原文解析器，借 object-read 读取嵌入产物。clap、序列化和错误支持 CLI 与报告。没有依赖执行 GPU benchmark 的运行时。
