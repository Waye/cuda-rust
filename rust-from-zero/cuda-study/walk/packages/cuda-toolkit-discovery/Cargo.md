# cuda-toolkit-discovery · 先发现路径，再加载工具

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml) · 12 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml#L1-L10)**　workspace 私有的 Toolkit 路径辅助包。没有对动态库 ABI 或 CUDA 资源包的依赖，路径候选与加载动作能分别测试。

**[L11–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml#L11-L12)**　关闭 doctest。Windows 目录排序和 DLL 名解析等行为应检查实现内部的受控路径用例。
