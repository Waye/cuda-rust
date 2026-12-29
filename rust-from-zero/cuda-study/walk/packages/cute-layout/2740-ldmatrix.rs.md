# cute-layout · ldmatrix 为什么按八列一段检查

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs) · 88 行 · 4 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs#L1-L28)**　此处针对 f16。每行从 8 列边界开始，一段八个元素应覆盖 16 B。遍历整个 tile，目的是让后续 warp 选取任一符合窗口规则的起点都满足同一局部约束。

**[L29–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs#L29-L49)**　validate_ldmatrix_source 先检查正尺寸与行列均为 8 的倍数，再受检求乘积，限制主机枚举量。形参按约定要求字节图，函数体未独立核对 unit。

**[L50–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs#L50-L66)**　每行每个八列块先用 row + rows × 起始列求逻辑格子，通过组合布局得首字节，要求其为 16 的倍数。复用 AtomStartMisaligned 时 thread、value 字段分别表示行和块。

**[L67–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs#L67-L88)**　余下七个元素逐个核对 base + 2 × i。这里比较的是元素起点，和 [逐个字节检查复制](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L316-L345) 的粒度不同。错误位置用行号、八列块号和段内字节表示。
