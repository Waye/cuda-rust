# dialect-mir · 同一地址作目标和作数据有何区别

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/ops/memory.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs) · 选读 175 / 1,669 行 · 4 段 · 全文件 74 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

把值写到某个槽，可以更新这个槽当前代表的值。将槽的地址存到别处，则让其他操作有机会间接访问它。

**没有 inbounds 属性意味着什么**　`MirPtrOffsetOp` 对缺省标记返回真。合法的类型组合与允许的地址运算是两道独立检查。

[地图 03 · 消除局部槽](../../../map/compiler.md#step-03)　·　[L309–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L309-L346)　·　[下一处 · 拆开合流值](../mir-lower/1444-scalarize_block_args.rs.md)

[地图 04 · 指针偏移](../../../map/compiler.md#step-04)　·　[L918–951](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L918-L951)　·　[下一处 · 确定步长](../mir-lower/1409-access.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L309–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L309-L346)**　存储只有在目标等于候选地址且没有 `volatile` 时才报告新定义。改写时尝试在原位置记录调试值，再删除存储。指针仅作为被写入的数据时不满足目标检查。

**[L668–704](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L668-L704)**　读取也要求直接访问且非易失。成功后使用当前路径上到达此处的定义替换加载。若该值来自合流块参数，仍在原读取处尝试记录调试位置。

**[L918–951](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L918-L951)**　通过独立布尔属性记录界内前提。[同一个操作的测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/tests/ops_test/memory.rs#L118-L175)先验证缺省为真，再写入假并重读，说明删除属性会改变含义。

**[L953–1018](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L953-L1018)**　基址和结果都得是指针，偏移量得是整数。结果不得变成函数指针载体，也不能换元素、增强来源种类、改变可变性或地址空间。这些检查都不证明具体索引在分配范围内。

</details>
