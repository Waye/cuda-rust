# libnvvm-sys · 找到编译库不等于创建 CUDA Context

[逐段目录](../../README.md) · [`cuda-oxide/crates/libnvvm-sys/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml) · 15 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml#L1-L10)**　绑定 Toolkit 随附的 NVVM 编译库，运行时才加载。调用者可在实际编译时报告缺库。

**[L11–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml#L11-L15)**　工具包查找处理安装目录，目标规格包解释目标名，libloading 处理符号。与 [nvJitLink](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml#L11-L14) 对比，这里独有目标规格的直接依赖。
