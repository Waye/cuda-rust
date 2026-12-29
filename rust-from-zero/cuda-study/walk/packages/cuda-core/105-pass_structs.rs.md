# 结构体派生的三个正例

[逐段目录](../../README.md) · [`cuda-core/tests/derive_device_copy/pass_structs.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/pass_structs.rs) · 26 行 · 2 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/pass_structs.rs#L1-L19)**　`Named` 含标量和定长数组。`Tuple` 再嵌入 Named。`Generic<T>` 让派生宏面对没有显式约束的类型参数。

**[L20–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/pass_structs.rs#L20-L26)**　空函数只用来触发 trait 求解。分别代入三种类型，检验数组、递归字段和泛型实例的组合，没读写显存。
