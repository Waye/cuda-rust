# mir-transforms · 为什么任何一次额外写入都会影响整个候选槽

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs) · 选读 231 / 1,837 行 · 4 段 · 全文件 40 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

想直接读取入口参数，必须保证这次读取仍应看见初值。证明要覆盖派生地址的全部用途。声明一个不可变指针无法代替这项检查。

[地图 03 · 消除局部槽](../../../map/compiler.md#step-03)　·　[L129–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L129-L169)　·　[下一处 · 替换直接读写](../dialect-mir/959-memory.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L129–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L129-L169)**　先尝试同块、唯一初始化后的嵌套访问。已完成重写就跳过后备分析。这解释了为什么后面的分析可以拒绝与分配同块的字段投影。

**[L338–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L338-L387)**　后备路径要求结构体槽在分配块内由块参数唯一初始化。再写一次、把地址当数据存出去、出现无法识别的用途都会使计划失效。

**[L389–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L389-L478)**　字段必须是非空数组，元素地址的用途必须全是普通加载。投影保留可变、通用地址空间和已擦除的指针种类。判断只读靠用途，不改类型标签。

**[L480–529](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L480-L529)**　把加载改成先取字段再按原索引取元素。先替换所有结果，再从叶到根清理死地址。[三个反例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L1281-L1312)都要求留下原有加载。

</details>
