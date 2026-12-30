# dialect-mir · 下标的类型合法，为什么还需要额外的界？

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs) · 选读 54 / 1,670 行 · 2 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

验证器能检查将要取值的数组、下标类型和结果类型。优化还需要证明下标的范围，并限制展开成本。

[地图 06 · 局部数组代价](../../../map/decisions.md#step-06)　·　[L1174–1184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs#L1174-L1184)　·　[下一处 · 证明可替换](../mir-transforms/1471-forward_compiler_result_bundles.rs.md)

## 选读依据

**[L1174–1184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs#L1174-L1184)**　预处理和 LLVM 降低共用 16 这个候选上限，避免前一遍认定适合展开，后一遍却改回存储。它约束选择链的规模，数组本身可以更长。

**[L1186–1228](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs#L1186-L1228)**　数组必须有元素类型，下标必须是整数，结果类型应与元素一致。这三项都不证明下标小于长度。是否合法、是否有界、是否划算必须分别回答。
