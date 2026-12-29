# union 的字段检查能证明什么

[逐段目录](../../README.md) · [`cuda-core/tests/derive_device_copy/pass_union.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/pass_union.rs) · 18 行 · 2 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/pass_union.rs#L1-L13)**　Word 无需枚举判别值。bits 和 scalar 共用存储，均支持按值传输。这里可以让生成器检查联合体每个字段。

**[L14–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/pass_union.rs#L14-L18)**　编译 helper 只要求 Word 实现 DeviceCopy。它没有读取某个具体字段，没有证明任意用户的字段读取方式都安全。
