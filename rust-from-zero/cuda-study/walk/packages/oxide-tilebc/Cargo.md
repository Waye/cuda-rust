# oxide-tilebc · 窄用途的字节码写入器

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml) · 16 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml#L1-L10)**　目标是为 Oxide 导出的库描述写 Tile IR bytecode。对比 [cutile-ir 的完整内存表示](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs#L1-L17)，两包共享格式领域，各自面对的输入不同。

**[L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml#L11-L16)**　只需导出描述和错误库。没有引入外部 provider 的私有头，也没把 Tile JIT 前端加入 CLI。公开项要求文档。
