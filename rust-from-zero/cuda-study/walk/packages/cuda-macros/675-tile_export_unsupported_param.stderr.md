# tile_export 诊断 · 给出五种合法入参

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unsupported_param.stderr`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unsupported_param.stderr) · 5 行 · 1 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unsupported_param.stderr#L1-L5)**　对应 [first](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unsupported_param.rs#L7-L9)。下划线覆盖第 7 行第 17 列起的切片，消息要求定长数组用字面量。若只读一项，`&f32` 与 `&[f32; 1]` 仍有不同的 Rust 访问语法。
