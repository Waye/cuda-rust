# tile_export 诊断 · 合法的 Rust 函数有不连续的结果

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.stderr`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.stderr) · 5 行 · 1 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.stderr#L1-L5)**　[split](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.rs#L8-L11) 的函数名被标出，消息按顺序列出 a、b、split_out。调换 a 与 b 的形参位置可令可写区间相邻。这样的改动也要同步调用方。
