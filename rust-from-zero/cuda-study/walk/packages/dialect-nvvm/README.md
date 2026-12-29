# dialect-nvvm · GPU intrinsic 进入 IR 的位置

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-nvvm/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs) · 25 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L1-L12)**　说明把它定位到 LLVM NVPTX 后端可识别的 intrinsic。这里暴露 ops，让用户能表示 GPU 语义。单纯构造操作还未生成 PTX。

**[L13–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L13-L25)**　`register` 将 nvvm 名加入给定上下文，再调用 ops::register。和 [MIR 注册](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L21-L29) 对照，这个入口没再单独登记类型和属性，也没有动态加载编译器 DLL。

## 直接查定义

[`register` L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L18-L25)
