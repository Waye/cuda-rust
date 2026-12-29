# 两个头文件共用一份类型空间

[逐段目录](../../README.md) · [`cuda-bindings/wrapper.h`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/wrapper.h) · 5 行 · 1 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/wrapper.h#L1-L5)**　基础入口一起包含 cuda.h 和 curand.h。配合 [屏蔽函数的第一次生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L326)，驱动和随机库都引用同一批底层类型。各自的函数 API 则在下一轮按库区分生成。
