# dialect-ptx · 结构化操作从哪里来

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-ptx/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml) · 17 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml#L1-L13)**　目标同时包括原始 PTX 到结构树的投影，以及树到文本的输出。

**[L14–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml#L14-L17)**　只直接依赖 Pliron、derive 和 ptx-parse。无损源码和结构化构造分属两层，因此修改某条原始指令时可保留其余文本，手工生成指令时又不需要虚构源文件。
