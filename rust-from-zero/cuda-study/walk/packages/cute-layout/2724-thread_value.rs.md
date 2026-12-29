# cute-layout · 确认六个线程各拿四项

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/thread_value.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/thread_value.rs) · 27 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/thread_value.rs#L1-L12)**　用布局文本和可枚举的小规模数据复现 DSL 文档例子。输入的大小、顺序和层次都有意义。

**[L13–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/thread_value.rs#L13-L27)**　`make_layout_tv_matches_dsl_docstring` 先查输出块为 4×6，再查嵌套布局字符串。枚举全部偏移，排序后要求恰等于 0 到 23。只比元素个数无法排除一处重叠与一处遗漏。
