# cuda-macros · 把宏的报错位置纳入回归

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/tile_export_guard.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/tile_export_guard.rs) · 20 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–7](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/tile_export_guard.rs#L1-L7)**　使用 trybuild。既验证通过的程序也验证失败的原因和位置，避免一个无关的环境错误让负例看似合格。

**[L8–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/tile_export_guard.rs#L8-L20)**　`tile_export_contracts` 用 [真实包装](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L1-L82) 做正例，再指定八个 compile_fail。泛型、类型、结果数、两种 warp 整除、混合窗口、拼错键与不连续输出都有同名 stderr。这里一次 Rust 测试包含九个编译场景。
