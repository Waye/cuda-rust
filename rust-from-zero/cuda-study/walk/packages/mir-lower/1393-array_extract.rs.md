# mir-lower · 四个候选要展开几次比较？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs) · 选读 90 / 358 行 · 3 段 · 全文件 11 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

候选来自常量下标提取。最后一个可以直接作默认值，前面只需三次相等比较和选择。这个省略依赖无符号余数已经在界内。

[地图 06 · 局部数组代价](../../../map/decisions.md#step-06)　·　[L57–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs#L57-L67)　·　[下一处 · 保留来源](1410-common.rs.md)

## 选读依据

**[L57–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs#L57-L67)**　降低层重新确认操作是 LLVM 无符号取余，且除数常量落在共享限制内。没有匹配时不根据变量名字或上游意图推断范围。

**[L102–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs#L102-L134)**　先为每个候选生成常量 `extractvalue`。以最后一项为初值逆序构造选择链。候选数为 1 时不需要比较，不能把零候选放进这条路径。

**[L137–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs#L137-L182)**　退回内存方案时分配整个数组，存一次，按动态下标寻址再加载。已知 ABI 对齐会传给相关操作。之后的 LLVM 优化仍可能删掉这段存取。
