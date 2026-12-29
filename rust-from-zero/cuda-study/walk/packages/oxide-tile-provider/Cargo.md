# oxide-tile-provider · 实际回答汇编器回调的层

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml) · 20 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L1-L10)**　该包被装入 provider 共享库，按 Tile 汇编器的要求提供实现，而非日常张量运算的 Rust 前端。

**[L11–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L11-L18)**　一侧依赖 sys 及其外部 ABI，另一侧有描述、字节码与 finalizer，JSON 和错误负责跨界数据处理。静态打包若无需回调，就可以不走这层依赖。

**[L19–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L19-L20)**　公开项缺文档会编译报错。跨语言的调用者还需要核对 ABI 约定，Rust 文档规则本身不验证回调是否安全。
