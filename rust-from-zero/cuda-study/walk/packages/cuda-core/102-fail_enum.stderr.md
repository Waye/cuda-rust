# 枚举负例诊断落在什么地方

[逐段目录](../../README.md) · [`cuda-core/tests/derive_device_copy/fail_enum.stderr`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_enum.stderr) · 5 行 · 1 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_enum.stderr#L1-L5)**　预期错误指向第 12 行的 Tag。错误由派生宏主动创建，说明不能证明全零合法。它还明确区分了零值条件与所有位串都有效。
