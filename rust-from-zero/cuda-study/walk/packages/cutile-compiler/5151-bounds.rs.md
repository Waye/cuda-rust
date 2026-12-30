# cutile-compiler · 只计算操作数区间的四个角够用吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/bounds.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/bounds.rs) · 选读 60 / 728 行 · 3 段 · 全文件 36 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

除法和判等有各自的例外。给出未知结果可以保留后续检查，给出错误的确定结果则可能让编译器删除有效分支。

[地图 10 · 移动边界检查](../../../map/optimization.md#step-10)　·　[L99–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/bounds.rs#L99-L112)　·　[下一处 · 跟踪下标](5207-value_facts.rs.md)

## 选读依据

**[L99–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/bounds.rs#L99-L112)**　向上取整先求商与余数。同号且余数非零才补一。最小有符号整数除以负一在分析时按饱和处理。

**[L372–395](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/bounds.rs#L372-L395)**　除数区间为 [−1,2] 时两个端点都非零，内部却含零。除、余及向上取整都拒绝从这个区间推断结果。

**[L400–421](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/bounds.rs#L400-L421)**　对 [0,2] 和 [1,3]，端点组合没有相等项，内部仍可能相等。重叠区间留下 [0,1]，两边精确或区间分离时才作确定判断。
