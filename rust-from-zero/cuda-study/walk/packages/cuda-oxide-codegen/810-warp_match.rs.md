# cuda-oxide-codegen · 在生成代码里如何认出第 8 题的指令？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs) · 选读 62 / 311 行 · 2 段 · 全文件 0 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

查 `v1:i0046`。该记录把 match_any_i64_sync 与 nvvm.match_any_sync_i64 连接起来，也保存了指令选择条件。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L92–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs#L92-L104)　·　[下一处 · 收集约束](729-generated.rs.md)

## 选读依据

**[L92–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs#L92-L104)**　标量变体的最低 PTX 编码是 60，硬件下限是 SM 70，没有额外的后端专用条目。可与[变换后的要求收集测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L511-L532)交叉核对。

**[L105–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs#L105-L153)**　四种选择都指向相同的 64 位匹配指令，并保存同一对硬件与 PTX 谓词。只看第一种编码无法确认其余组合是否一致。
