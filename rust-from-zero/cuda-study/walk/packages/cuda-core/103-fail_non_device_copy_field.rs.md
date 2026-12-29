# 为什么静态引用仍不能随结构体搬上 GPU

[逐段目录](../../README.md) · [`cuda-core/tests/derive_device_copy/fail_non_device_copy_field.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_non_device_copy_field.rs) · 11 行 · 1 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_non_device_copy_field.rs#L1-L11)**　`&'static u32` 有足够长的主机借用期，也可按值复制。它不因此获得设备可用的地址语义。即使 main 为空，隐藏函数实例化字段检查时仍会失败。
