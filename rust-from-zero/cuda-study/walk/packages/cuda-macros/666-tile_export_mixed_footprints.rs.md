# tile_export 负例 · 两个指针需要不同调用次数

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_mixed_footprints.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_mixed_footprints.rs) · 13 行 · 1 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_mixed_footprints.rs#L1-L13)**　64 项映射中 acc 需要 16 份四项窗口，bias 按共享标量引用需要 64 份。函数体内重复读同一 bias 不会让描述自动产生广播。main 不调用它。见 [定位](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_mixed_footprints.stderr#L1-L5)。
