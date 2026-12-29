# cutile-ir · 描述程序的库可以脱离驱动

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml) · 21 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml#L1-L10)**　只承诺在内存里表达 Tile IR 并写出 bytecode。

**[L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml#L11-L16)**　依赖 half、indexmap、thiserror、uuid。无需 CUDA 主机库、LLVM 或 MLIR 就能构造与验证这层数据。能构造文件和目标卡能执行文件仍是两个问题。

**[L17–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml#L17-L21)**　测试图也列出 half，集中 lint 按 workspace 执行。这个清单适合定位可以在没有 GPU 的机器上先跑的测试。
