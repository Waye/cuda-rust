# cuda-oxide-mlir-export · 谁决定输出的 MLIR 方言

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml) · 24 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L1-L10)**　清单将包限定为映射与消费端配置。目标是给具体消费者生成它能接受的程序。

**[L11–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L11-L20)**　依赖通用打印器和 Pliron，另有 MIR、NVVM、CuTe、布局及 LLVM 导出。通用工具负责文本形态，Oxide 仍需处理操作对应关系、目标约束和保留符号。

**[L21–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L21-L24)**　serde、JSON、错误与摘要随包提供。结合 [导出的清单类型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L56-L58) 阅读时应把输出文本、导出配置和可追溯信息分开。
