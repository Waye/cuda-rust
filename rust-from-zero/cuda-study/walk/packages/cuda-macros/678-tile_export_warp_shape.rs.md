# tile_export 负例 · 单元素也需要整组参与者

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_shape.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_shape.rs) · 11 行 · 1 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_shape.rs#L1-L11)**　partial_warp 只是恒等函数，未使用 shuffle。声明 warp 后，100 项仍不能分给整数个 32 线程组。宏只看协议，不对函数体做协作需求分析。见 [诊断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_shape.stderr#L1-L5)。
