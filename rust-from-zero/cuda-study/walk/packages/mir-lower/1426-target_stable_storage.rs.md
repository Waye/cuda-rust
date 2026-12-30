# mir-lower · 如何改变指针槽而不改变计算语义？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs) · 选读 134 / 335 行 · 5 段 · 全文件 3 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

保留计算所需的类型树，另生成一棵用于存储的类型树。结构本身仍按原先的紧凑或自然方式排列。

[地图 05 · 共享指针宽度](../../../map/decisions.md#step-05)　·　[L6–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L6-L14)　·　[下一处 · 追踪局部地址](1443-packed_shared_local_storage.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L6–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L6-L14)**　源码列出目标模式对地址空间 3 的不同宽度约定。若整幅字节布局需要在目标选择前固定，就不能把宽度未定的指针原样塞进紧凑对象。

**[L98–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L98-L134)**　共享指针改为通用指针，其他指针保持不动。数组按元素数乘以每个元素的共享指针数，并检查乘法溢出。另有可选布尔规范化，这条局部路径关闭了它。

**[L135–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L135-L181)**　需要改写元素的向量会报错。结构可递归重建，分别累加全部共享指针和位于数组中的共享指针，原布局标记继续保留。

**[L230–246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L230-L246)**　在两棵类型树之间搬值时，只接受这里列明的两个指针转换方向。按字节保存得下，并不能证明其他地址空间可以直接互换。

**[L283–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L283-L306)**　使用 `AddrSpaceCastOp` 转换指针。数组必须逐项提取和转换，这就是为什么前面要限制数组展开量。重写成本受元素数影响，不能只算一个结构节点。

</details>
