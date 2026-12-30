# mir-lower · 什么时候能改用紧凑结构？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs) · 选读 140 / 619 行 · 5 段 · 全文件 13 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先按内存次序安排字段和显式空隙，再比较自然布局与前端记录。只有逐字段和总大小都能对上，才使用紧凑的 LLVM 结构来修正差异。

[地图 04 · 字段与填充](../../../map/decisions.md#step-04)　·　[L153–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L153-L181)　·　[下一处 · 按槽构造](1397-construct.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L153–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L153-L181)**　核对内存次序是所有声明下标的一个排列。少一项、重复或越界都会让映射失去唯一性。提供显式布局时还要检查偏移数组长度。

**[L188–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L188-L215)**　映射从全空开始。跳过没有实体存储的字段，插入必要填充后，才记录当前 LLVM 字段数作为本字段的槽号。填充自己占槽，不占源码声明编号。

**[L223–243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L223-L243)**　推进游标优先用 MIR 记下的存储尺寸，缺失时才尝试精确的 LLVM 尺寸。仍不确定就停下。末尾空隙同样要补，否则一个值看似可用，连续排列就会偏移。

**[L252–266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L252-L266)**　检查自然布局时，除了每个实体字段的起点，还要比较按整体对齐向上取整后的大小。仅比字段偏移会漏掉数组末尾的间隔。

**[L274–320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L274-L320)**　重按紧凑排布累积每个槽，检查尺寸可知、加法不溢出、每个有效字段偏移和总长一致。若自然布局已偏离且紧凑方案也不匹配，就留下按值表示不可靠的标记。

</details>
