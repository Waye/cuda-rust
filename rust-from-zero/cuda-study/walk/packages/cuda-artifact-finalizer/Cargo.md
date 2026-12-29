# cuda-artifact-finalizer · 让离线和线上使用相同的最终编译策略

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · 20 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L1-L10)**　输入 NVVM IR 或 LTOIR。让最终编译可以脱离当前 CUDA 设备上下文，在构建机和主机装载时复用。

**[L11–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L11-L18)**　libnvvm 和 nvJitLink 提供两套底层 ABI，PTX 解析、序列化、摘要、错误处理放到同一策略层。看不到 cuda-core 上下文或 Stream 依赖。

**[L19–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L19-L20)**　serde_json 只用于开发测试。公开结构可以依赖序列化 trait 而不让所有消费者固定使用某种文本格式。
