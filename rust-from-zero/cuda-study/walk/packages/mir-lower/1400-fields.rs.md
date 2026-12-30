# mir-lower · 转换历史缺失时，能直接沿用原下标吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs) · 选读 103 / 675 行 · 4 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

字段提取和字段插入必须与构造使用同一张表。能证明下标映射恒等的少数类型才允许省略。

[地图 04 · 字段与填充](../../../map/decisions.md#step-04)　·　[L49–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs#L49-L83)　·　[下一处 · 计算地址](1392-addressing.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L49–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs#L49-L83)**　从最近匹配的结构体或元组历史恢复映射。数组和切片有独立的表示约定，已知是这些类型时才沿用原编号。

**[L97–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs#L97-L124)**　缺少历史时还可识别 LLVM 数组和已知的切片结构形状，包括带运行时行宽的一种。其他聚合拒绝猜测。字段数相同无法证明次序相同。

**[L174–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs#L174-L199)**　存在实体槽时发出提取指令。合法但没有实体槽时，以该字段的类型构造 `undef`。若映射表根本没有这个声明下标，直接报告越界。

**[L243–256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs#L243-L256)**　插入零大小字段时沿用原始聚合值。这个字段不占存储，任何真的插入动作都可能覆盖旁边字段。

</details>
