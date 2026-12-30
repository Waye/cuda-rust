# cuda-oxide-codegen · 同一条测试指令为何得到三个不同版本？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs) · 选读 65 / 989 行 · 2 段 · 全文件 20 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

这组测试固定一份 TCGEN_F16 需求，只换 GPU 名称。可把指令目录下限和最终按目标计算的下限分开观察。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L20–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs#L20-L60)

## 选读依据

**[L20–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs#L20-L60)**　通用摘要是 8.6，sm_100a 和 sm_101a 对应 8.6，sm_103a 对应 8.8，sm_110a 对应 9.0。sm_120a 和 sm_121a 不满足这份测试要求。

**[L111–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs#L111-L134)**　把 sm_101 的两种后缀与聚合后的 PTX 9.0 放在一起，测试要求指出架构更名冲突。来自文本检测或生成记录的版本都要经过同一约束。
