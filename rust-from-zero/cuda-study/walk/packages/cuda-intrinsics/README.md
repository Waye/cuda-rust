# cuda-intrinsics · 函数体为何不负责运算

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs) · 15 行 · 2 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

编译器识别生成的 intrinsic 入口并转换为设备操作。要追计算语义，沿标识去找后端映射。　[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs#L1-L14)

**接着读**　[生成器](../cuda-intrinsics-gen/README.md) → [设备操作](../dialect-nvvm/README.md)

<details>
<summary>逐段核对原文（2 段）</summary>

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs#L1-L14)**　no_std 且禁止 unsafe 函数里隐式的 unsafe 操作。注释指出编译器识别生成路径并替换调用。把占位函数当普通 CPU 实现去跑，观察不到设备语义。

**[L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs#L15)**　`include!` 把 [生成目录入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L1-L14) 放在当前作用域。重命名生成函数即使在 Rust 侧能编译，也需要确认 importer 与 marker 映射同步更新。

</details>
