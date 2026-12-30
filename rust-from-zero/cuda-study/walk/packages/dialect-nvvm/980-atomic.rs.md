# dialect-nvvm · 方言如何表示一次读改写？

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs) · 选读 51 / 829 行 · 2 段 · 全文件 51 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

地址和增量是两个输入，旧值是一个结果。操作种类、顺序和作用域各有显式属性，供后面的改写逐项判断。

[地图 08 · 合并原子加](../../../map/optimization.md#step-08)　·　[L529–544](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L529-L544)　·　[下一处 · 看开关](../cuda-oxide-codegen/818-mir_pass_registry.rs.md)

## 选读依据

**[L529–544](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L529-L544)**　一个 `nvvm.atomic_rmw` 能表达不同的读改写。通用接口只确定输入输出个数，具体行为还要读三个属性。

**[L595–629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L595-L629)**　验证地址、值与结果的类型以及操作是否支持该值类型，并要求顺序和作用域存在。类型合法的原子操作还要单独判断能否合并。
