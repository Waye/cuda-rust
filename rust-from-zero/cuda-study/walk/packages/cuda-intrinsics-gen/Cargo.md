# cuda-intrinsics-gen · 一套指令要同时改多少个地方

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml) · 19 行 · 2 段 · 0 个 Rust 函数或声明

同包　[main.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml#L1-L11)**　明确是不可发布的提取和确定性生成工具。输出是供其他包使用的源码，自己的二进制不需要进入设备程序。

**[L12–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml#L12-L19)**　目标规则、PTX 结构、TOML 与 JSON 输入、摘要和上下文错误由不同依赖提供。把能力下限集中到 cuda-target-spec，避免生成器和正式编译路径采用两套目标判断。
