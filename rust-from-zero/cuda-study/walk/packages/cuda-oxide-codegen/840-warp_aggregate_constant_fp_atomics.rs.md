# cuda-oxide-codegen · 同一 warp 有三个目标地址，谁执行原子加？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs) · 选读 231 / 583 行 · 7 段 · 全文件 18 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

按活跃线程的目标地址分组。每组编号最小的 lane 执行一次原子加，其余 lane 直接进入后继。三个不同地址可以产生三个代表。

[地图 08 · 合并原子加](../../../map/optimization.md#step-08)　·　[L6–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L6-L16)　·　[下一处 · 保留顺序](../mir-lower/1367-atomic.rs.md)

<details>
<summary>展开关键代码与边界（7 段）</summary>

## 选读依据

**[L6–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L6-L16)**　显式开启之前，要排除中间值参与控制流、同步或逐次记账的情形。竞争很低时，分组本身还可能比节省的原子操作更贵。

**[L91–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L91-L104)**　改写后剩余操作移入新的继续块，工作列表只把这个块放回去。这样既能处理下一个候选，也不会重复改写已经放入代表分支的操作。

**[L109–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L109-L142)**　限定 FAdd、Device、Relaxed、旧值无用途和直接非零 f16 或 f32 常量。按最多 32 个 lane 检查增量幅值，保证聚合增量有限。它不保证与原值相加后有限或舍入一致。

**[L206–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L206-L255)**　把指针变成 64 位地址键，结合活跃掩码执行 match_any。若同地址掩码和更低编号掩码的交集为空，当前 lane 就是这一组的代表。

**[L256–293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L256-L293)**　统计同地址掩码中的置位数并转回目标浮点类型。增量恰为正一时直接使用人数，其他增量乘以人数，再替换原操作的第二个输入。

**[L295–336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L295-L336)**　把原子操作移动到代表块，原本跟在它后面的操作都留给双方汇合后执行。若有线程依赖各自的旧值，这个新控制流就无法提供它。

**[L491–532](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L491-L532)**　正一和正二两处更新生成两次匹配、一次乘法。还检查新引入的 match_any 对 PTX 6.0、SM 70 的要求，防止后端沿用变换前的能力清单。

</details>
