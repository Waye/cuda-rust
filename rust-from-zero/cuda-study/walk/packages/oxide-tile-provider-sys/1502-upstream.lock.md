# oxide-tile-provider-sys · 绑定版本与实际工具版本分开记

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock) · 15 行 · 2 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock#L1-L12)**　schema 属于锁文件自身。header 指向编译器侧的头，abi_version 约束协议版本，指纹约束源字节，header_revision 供追溯。[读取器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L104-L118) 只消费其中两项。

**[L13–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock#L13-L15)**　作者记录用两个构建核过装入与诊断。这个记录不能直接证明 Windows 上任意 13.5 维护版本都能加载同一份动态库。
