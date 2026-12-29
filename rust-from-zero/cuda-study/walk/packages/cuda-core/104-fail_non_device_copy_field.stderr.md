# 字段负例为何来自 rustc

[逐段目录](../../README.md) · [`cuda-core/tests/derive_device_copy/fail_non_device_copy_field.stderr`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_non_device_copy_field.stderr) · 17 行 · 2 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–6](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_non_device_copy_field.stderr#L1-L6)**　E0277 指向实际字段类型。与拒绝枚举的自定义错误不同，编译器在隐藏的 assert_impl 处尝试求解 trait 失败。

**[L7–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_non_device_copy_field.stderr#L7-L17)**　追踪信息指回 derive 调用。最后的建议把引用换成值，能够改变传输的表示，是否符合程序需要还应单独判断。
