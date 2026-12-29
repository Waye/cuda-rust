# trybuild 如何验证应当失败的程序

[逐段目录](../../README.md) · [`cuda-core/tests/device_copy_derive.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/device_copy_derive.rs) · 11 行 · 1 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/device_copy_derive.rs#L1-L11)**　两个 pass 文件分别检查结构体和 union，两个 compile_fail 文件检查字段与枚举。它们共同算一个 Rust 测试入口。仅仅把拒绝策略改成“一律报错”也会在前两例暴露。
