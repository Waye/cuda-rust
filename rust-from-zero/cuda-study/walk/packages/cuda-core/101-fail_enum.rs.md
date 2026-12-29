# 枚举判别值的最小反例

[逐段目录](../../README.md) · [`cuda-core/tests/derive_device_copy/fail_enum.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_enum.rs) · 19 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_enum.rs#L1-L16)**　`repr(u8)` 固定宽度，合法判别值却只有 1 和 2。全零落在集合外。Copy 和 Clone 都不能补足这个约束。注释提到任意设备写入，精确门槛还应以 [生成器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L23-L40) 为准，DeviceCopy 没要求所有位模式都合法。

**[L17–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_enum.rs#L17-L19)**　`main` 只使用合法的 A，仍然在派生阶段报错。这排除了运行时构造非法值才导致失败的解释。
