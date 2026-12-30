# mir-transforms · 什么条件下可以跳过整组存入再读取？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs) · 选读 191 / 2,261 行 · 6 段 · 全文件 47 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

把一次临时存取替换为原始 SSA 值，需要证明读到的确实是刚构造的结果。动态下标只有少数可识别形式会被接受。

[地图 06 · 局部数组代价](../../../map/decisions.md#step-06)　·　[L19–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L19-L31)　·　[下一处 · 在 SSA 中选](../mir-lower/1393-array_extract.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L19–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L19-L31)**　带标记的多结果构造允许有限的动态终端投影，普通聚合只走常量投影等受限路径。单次写入、地址不逃逸和写入支配读取是共同前提。

**[L548–585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L548-L585)**　从构造节点反查唯一消费者，要求是普通存储的值操作数，目标是局部 `alloca`。多处消费或易失写入都会中断这次分析。

**[L587–615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L587-L615)**　对带标记的路径，逐叶验证来自同一个多结果操作，顺序完整、用途唯一且位置在写入前。若调换两项后仍只按原下标代换，结果会错。

**[L845–875](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L845-L875)**　要求无符号下标。若它来自对常量的取余，证明除数为正、不大于数组长度且不超过 16。取余 4 在 32 元素数组中只需要四个候选。

**[L884–920](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L884-L920)**　另一条路径识别唯一前驱中紧邻跳转的界限断言，比较左边须是同一个下标，右边要能还原为受限常量。控制流多一个绕过检查的前驱就不满足这里的模式。

**[L1015–1057](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L1015-L1057)**　对断言已证明的访问再生成取余。在断言通过的路径上结果不变，却给降低阶段留下统一形式。随后替换载入的用途并逆序删除旧投影。

</details>
