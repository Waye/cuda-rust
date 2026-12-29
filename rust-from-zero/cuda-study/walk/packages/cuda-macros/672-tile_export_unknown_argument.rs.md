# tile_export 负例 · 已有正确属性还带一个拼错的键

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unknown_argument.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unknown_argument.rs) · 11 行 · 1 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unknown_argument.rs#L1-L11)**　已经写好 128，又给未知的 shap 赋 64。保留此例能防止宏默默忽略拼错的属性并生成与作者预期不同的声明。见 [诊断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unknown_argument.stderr#L1-L5)。
