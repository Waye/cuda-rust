# cuInit 为什么要写成 C 调用约定

[逐段目录](../../README.md) · [`cuda-bindings/tests/fn_ptr_coercion.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/fn_ptr_coercion.rs) · 15 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/fn_ptr_coercion.rs#L1-L11)**　本测试只需要检查类型。C 和 C-unwind 两种函数指针即使参数相同也不能直接替换。注释点明了下游要把函数存入表。

**[L12–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/fn_ptr_coercion.rs#L12-L15)**　`let _: unsafe extern "C" fn(u32) -> CUresult = …` 强制做类型适配而不调用驱动。能编过的保证很窄，却刚好覆盖生成器改动最容易碰坏的 ABI。
