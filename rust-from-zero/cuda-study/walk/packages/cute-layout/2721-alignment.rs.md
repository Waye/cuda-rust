# cute-layout · 只改一根步长的影响

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/alignment.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/alignment.rs) · 30 行 · 2 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/alignment.rs#L1-L25)**　`max_alignment_matches_cutegen_static_examples` 用六个参考结果核对相邻、嵌套和零步长等情形。同为 8×16，第二步长取 4、6、8 时得到 4、2、128。最后一种能合成整个连续段。

**[L26–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/alignment.rs#L26-L30)**　`max_alignment_is_conservative_for_negative_strides` 对 8:-1 期望 1。表示这一层不许诺更大宽度，并未枚举所有反向读取的可能实现。
