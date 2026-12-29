# cute-layout · 让布局只有一份数学定义

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml) · 10 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml#L1-L9)**　从张量坐标到存储位置的映射与检查，版本和工作区对齐。前端与编译器都能取得同一个定义。

**[L10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml#L10)**　dependencies 为空。这个小边界让解析和验证可以独立于 GPU 与编译器进行。`no_std` 并不排除代码使用 alloc，见 [入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L171-L185)。
