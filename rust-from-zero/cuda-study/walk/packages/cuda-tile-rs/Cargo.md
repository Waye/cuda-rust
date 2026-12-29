# cuda-tile-rs · 空 dependencies 背后的 C++ 构建

[逐段目录](../../README.md) · [`cutile-rs/cuda-tile-rs/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/Cargo.toml) · 22 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/Cargo.toml#L1-L14)**　包目标同时有翻译工具和 bytecode 到 MLIR 解码。打包时排除 media，继承工作区的版本与最低编译器要求。对照 [默认成员](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L27-L40)，日常写 Tile IR 时可以跳过这笔开销。

**[L15–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/Cargo.toml#L15-L22)**　没有普通 Cargo 依赖。cmake 与 bindgen 都在 build-dependencies。只看依赖树中的运行时 Rust 包会低估这个组件所需的 LLVM、MLIR、C++ 构建成本。
