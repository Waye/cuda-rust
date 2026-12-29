# cuda-intrinsics · 只发布生成声明

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/Cargo.toml) · 12 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/Cargo.toml#L1-L10)**　描述限定为生成的底层 intrinsic 声明。没有依赖 cuda-core，设备声明不需要能创建驱动上下文。

**[L11–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/Cargo.toml#L11-L12)**　doctest 关闭。检查这种声明需要核对生成路径、识别规则及实际降低结果，单独跑文档示例覆盖不到这条链。
