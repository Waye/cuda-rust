# 静态测试库 · 调用方看到的八个 Tile 声明

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/gpu/tilelib/interface.mlir`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/interface.mlir) · 38 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/interface.mlir#L1-L12)**　add_one 和 add_n 都是 [32] 的读写操作，后者还多一个编译期 index。声明可表达多个 N，[实现表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L14-L20) 只覆盖一个。

**[L13–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/interface.mlir#L13-L20)**　offset_ids 的 ids 只有 out，故在调用侧表现为结果。add_scalar 的第二个输入是零秩，跟第一个 [32] 参数的职责不同。

**[L21–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/interface.mlir#L21-L27)**　twice 的输入输出都是单标量，lane_ids 仅有一个 out。后者在 [Rust 声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L76-L78) 没有运行时实参。

**[L28–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/interface.mlir#L28-L38)**　指针作为零秩值是 in。store_to 可经由指针写内存但没有返回值，load_from 另有一个 out，不能仅从结果列表判断调用是否有副作用。
