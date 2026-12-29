# cuda-repr · 把最低层的约束留在零依赖包

[逐段目录](../../README.md) · [`cuda-repr/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml) · 9 行 · 1 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml#L1-L9)**　清单把包固定为 0.5.0、edition 2021，最低 Rust 1.89。到第 9 行就结束了，没有依赖或构建脚本。结合 [no_std 声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L4-L8)，设备类型可以依赖这层约定，主机绑定无需进入设备侧依赖图。最低编译器版本和仓库选定的工具链是两个概念。
