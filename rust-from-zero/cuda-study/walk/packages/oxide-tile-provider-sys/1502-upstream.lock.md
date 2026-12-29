# upstream.lock · 版本、内容和验证环境是三种证据

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock) · 15 行 · 2 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock#L1-L12)**　锁表同时记录头文件名、0.0.1 版本、内容摘要和修订。结合 [读取器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L104-L118) 可知其中只有版本和摘要被读进 Lock。

**[L13–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock#L13-L15)**　checked_against 记的是项目已有的两套汇编器核对环境。这里不能把它们当成本机 CUDA 13.0 已通过动态加载验证的证据。
