# tile_export 诊断 · 整个函数都无法给出结果

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_no_outputs.stderr`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_no_outputs.stderr) · 5 行 · 1 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_no_outputs.stderr#L1-L5)**　对应 [sink](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_no_outputs.rs#L7-L9)。报错落在第 7 行第 5 列开始的函数签名，建议返回标量或加入可变引用。显式写 `-> ()` 无法增加一个结果。
