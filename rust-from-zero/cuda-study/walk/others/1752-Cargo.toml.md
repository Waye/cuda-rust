# cuda_module_contract · 为什么是独立工作区

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/Cargo.toml) · 14 行 · 2 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/Cargo.toml#L1-L9)**　这个包定义独立的 ABI 验证程序。空工作区声明使其可以作为示例单独构建，不需要把它登记成上层工作区的普通成员。

**[L10–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/Cargo.toml#L10-L14)**　cuda-device 提供入口声明和视图，cuda-host 与 cuda-core 分别承接装载和资源操作。ptx-parse 是第二个观察口，让程序可以只检查设备产物。
