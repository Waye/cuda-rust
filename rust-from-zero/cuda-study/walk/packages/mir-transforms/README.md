# mir-transforms · 何时展开循环

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs) · 24 行 · 3 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

显式展开提示和自动判断由不同步骤负责。要解释循环为何展开，先查前端有没有留下指示。　[L10–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs#L10-L17)

## 优化专题

[06 · 循环展开](../../../map/optimization.md#step-06)　[认回边](1467-loop_info.rs.md) → [合并回边](1470-canonicalize.rs.md) → [算迭代数](1466-induction.rs.md) → [检查全数组](1469-auto_unroll.rs.md) → [克隆循环](1475-unroll.rs.md) → [传递禁令](1473-nounroll.rs.md)

<details>
<summary>文件与研读范围（6 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [analyses/loop_info.rs](1467-loop_info.rs.md) | 选读 83 / 316 行 | 3 | 9 |
| [canonicalize.rs](1470-canonicalize.rs.md) | 选读 107 / 1,146 行 | 3 | 22 |
| [analyses/induction.rs](1466-induction.rs.md) | 选读 69 / 779 行 | 3 | 18 |
| [auto_unroll.rs](1469-auto_unroll.rs.md) | 选读 169 / 654 行 | 5 | 17 |
| [unroll.rs](1475-unroll.rs.md) | 选读 170 / 2,145 行 | 5 | 42 |
| [nounroll.rs](1473-nounroll.rs.md) | 选读 76 / 174 行 | 3 | 5 |

</details>

## 决策实验

[06 · 局部数组代价](../../../map/decisions.md#step-06)　[证明可替换](1471-forward_compiler_result_bundles.rs.md)

<details>
<summary>文件与研读范围（1 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [forward_compiler_result_bundles.rs](1471-forward_compiler_result_bundles.rs.md) | 选读 191 / 2,261 行 | 6 | 47 |

</details>

## 编译追踪

[03 · 消除局部槽](../../../map/compiler.md#step-03)　[证明只读](1474-scalarize_borrowed_aggregate_reads.rs.md)

<details>
<summary>文件与研读范围（1 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [scalarize_borrowed_aggregate_reads.rs](1474-scalarize_borrowed_aggregate_reads.rs.md) | 选读 231 / 1,837 行 | 4 | 40 |

</details>

<details>
<summary>逐段核对原文（3 段）</summary>

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs#L1-L9)**　注释把主要位置放在 mem2reg 之后、LLVM 降低之前。此时许多内存槽已变为 SSA 值，循环条件和索引之间的关系更容易追踪。

**[L10–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs#L10-L17)**　显式 unroll 产生 mir.unroll_hint，auto_unroll 为特定小数组循环放入同种提示。提示来源和执行展开分开，避免两套复制控制流实现。nounroll 另在降低前标记回边，防止后段擅自展开。

**[L18–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs#L18-L24)**　analyses、auto_unroll、结果包转发、禁止展开、借用聚合读取标量化和 unroll 是不同模块。canonicalize 留在内部。这里的排列是 Rust 模块表，不能当成实际执行顺序。

</details>
