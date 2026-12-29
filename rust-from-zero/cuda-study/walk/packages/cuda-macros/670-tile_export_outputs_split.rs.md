# tile_export 负例 · 原地修改与返回槽被隔开

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.rs) · 13 行 · 1 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.rs#L1-L13)**　`split` 先原地改 a，再返回改过的值。追加尾槽后顺序为 InOut、In、Out。仅从 Rust 返回类型看不出夹在中间的 b 会违反连续性。见 [诊断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.stderr#L1-L5)。
