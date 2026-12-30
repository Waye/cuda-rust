# mir-lower · 给枚举选择变体为什么有时不用写？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs) · 选读 92 / 220 行 · 3 段 · 全文件 5 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

选择直接保存载荷的变体时，载荷本身已经决定类别。向其编码位置再写一个数字可能直接毁掉有效数据。

[地图 16 · 枚举判别值](../../../map/optimization.md#step-16)　·　[L26–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs#L26-L52)　·　[下一处 · 还原编号](1399-enums.rs.md)

## 选读依据

**[L26–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs#L26-L52)**　显式标签从声明表取位模式。niche 优先判断目标是否为无需另写标签的变体，即使它的序号落在编码区间内部也先返回无需写入。

**[L53–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs#L53-L81)**　对确实要写的变体，先减起始下标，再和物理起点做回绕加法，按载体位宽截取。单一可构造变体无需标签，空枚举则拒绝选择。

**[L184–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs#L184-L219)**　测试中起点为 42 时，选择变体 0 写 42，选择变体 1 不写。另一例以 u128 最大值作起点，偏移 1 正确绕回零。
