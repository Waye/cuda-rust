# lowering_test · 怎样排除后端悄悄走错路径？

[逐段目录](../README.md) · [`cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs) · 选读 152 / 727 行 · 4 段 · 全文件 12 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs) · [决策实验](../../map/decisions.md)

核对完整的操作集合、指针空间、整数宽度和副作用，补上仅看汇编关键词漏掉的约束。

[地图 19 · 异步补零](../../map/decisions.md#step-19)　·　[L259–301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs#L259-L301)　·　[下一处 · 识别旧值残留](1717-main.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L259–301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs#L259-L301)**　类型化路径拒绝出现内联汇编，复制调用的第一个参数必须在地址空间 3，第二个在地址空间 1。

**[L303–320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs#L303-L320)**　期望集合包含八种复制和三种控制操作。排序再逐项比较，多一种、少一种或重复替代都不能通过。

**[L347–397](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs#L347-L397)**　内联路径对照指令文本和操作数约束，要求每个组合恰好出现一次。不会把动态补零和完整复制混在一起计数。

**[L683–722](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/cp_async.rs#L683-L722)**　补零模板还必须接收两个通用指针和一个 32 位整数，并带有副作用。这是编译期断言，设备数值另测。

</details>
