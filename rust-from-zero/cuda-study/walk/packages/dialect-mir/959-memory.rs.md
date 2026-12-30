# dialect-mir · 同一地址作目标和作数据有何区别

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/ops/memory.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs) · 选读 75 / 1,669 行 · 2 段 · 全文件 74 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

把值写到某个槽，可以更新这个槽当前代表的值。将槽的地址存到别处，则让其他操作有机会间接访问它。

[地图 03 · 消除局部槽](../../../map/compiler.md#step-03)　·　[L309–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L309-L346)　·　[下一处 · 拆开合流值](../mir-lower/1444-scalarize_block_args.rs.md)

## 选读依据

**[L309–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L309-L346)**　存储只有在目标等于候选地址且没有 `volatile` 时才报告新定义。改写时尝试在原位置记录调试值，再删除存储。指针仅作为被写入的数据时不满足目标检查。

**[L668–704](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L668-L704)**　读取也要求直接访问且非易失。成功后使用当前路径上到达此处的定义替换加载。若该值来自合流块参数，仍在原读取处尝试记录调试位置。
