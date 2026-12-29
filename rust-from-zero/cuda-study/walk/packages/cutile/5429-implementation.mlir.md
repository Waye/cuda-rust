# 静态测试库 · 实现目录给每条线程分配哪一片

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir) · 64 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L1-L13)**　此模块把 [声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/interface.mlir#L6-L37) 配到 [设备符号](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu#L10-L45)。add_one 令 32 条线程各持一项，x 是 inout。调用结果来自被写片段，设备符号自身返回 void。

**[L14–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L14-L20)**　add_n 的常量 N 固定为 2，选中 add_two。这个 2 不会再占用实现函数的运行时参数槽，其他 N 也不能借用此实现。

**[L21–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L21-L35)**　offset_ids 的输入输出均随 lane 变化，读和写各用一个单元素片段。add_scalar 让 s 的映射步长全为零，同一标量供所有线程读取。

**[L36–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L36-L47)**　twice 的输入、输出都是零秩。lane_ids 的输出却按 lane 区分。两者都只在每个线程中持有一项，不能从这一项推断整张量的秩。

**[L48–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L48-L64)**　store_to 和 load_from 的指针片段用 `<():()>`，直接按值传指针。不同线程接收同一地址，函数体再按 lane 选元素。另一个普通片段则各有局部地址。
