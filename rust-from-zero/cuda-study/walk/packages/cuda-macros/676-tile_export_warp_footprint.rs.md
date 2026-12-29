# tile_export 负例 · 64 个元素只填半个 warp

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.rs) · 13 行 · 1 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.rs#L1-L13)**　scale4 让一条 lane 处理 4 项。形状 64 虽是 32 的倍数，分配后只有 16 条 lane 有完整窗口，不能满足声明的 warp 分工。见 [诊断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.stderr#L1-L5)。
