# cuda-oxide-codegen · 只有操作名，能推断用的是哪个变体吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs) · 选读 125 / 2,378 行 · 3 段 · 全文件 53 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

从 Rust 来源进入严格模式时，操作必须携带精确标记。允许直接输入方言时才尝试按属性恢复，并且要求候选唯一。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L181–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs#L181-L222)　·　[下一处 · 求交集](828-select.rs.md)

## 选读依据

**[L181–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs#L181-L222)**　先按操作名收候选，再用标记定位记录。标记存在却属于其他操作，或同一操作的变体属性不符，都会在当前操作处报错。

**[L223–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs#L223-L259)**　非字符串标记直接失败。标记缺失时按策略分支，直接方言模式还要过滤不可直接构造的候选。零个和多个匹配都不能继续。

**[L298–343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs#L298-L343)**　对有选择字段的指令按后端确定具体条件。记录集合按标记去重，已解析集合还要区分选择值，避免同一指令的两种用法相互覆盖。
