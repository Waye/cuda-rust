# mir-lower · 哪些使用会让表示信息丢失？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs) · 选读 155 / 1,466 行 · 5 段 · 全文件 37 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先在 MIR 中收集编译器拥有的局部分配，沿字段和数组地址传播已知布局。确认全部用途以后再写回转换所需的信息。

[地图 05 · 共享指针宽度](../../../map/decisions.md#step-05)　·　[L195–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L195-L234)　·　[下一处 · 定位字段](1395-carrier_field_addr.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L195–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L195-L234)**　借用内部调用约定已有的存储类型，但根对齐还要单独求出并通过二次幂与范围检查。局部存储不启用枚举负载的布尔改写。

**[L237–261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L237-L261)**　以 `MirAllocaOp` 的指针结果为起点，只为符合约定的所指类型建记录。普通调用者传来的任意指针不因外观相同就自动采用新表示。

**[L528–566](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L528-L566)**　加载和存储要把地址放在指定操作数位置。把这份局部地址当作数据写到别处会被拒绝。投影得到的新地址也必须已经进入核验过的集合。

**[L569–601](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L569-L601)**　调试用途可放过，函数调用、转换、块参数边、返回和任意偏移则超出当前分析。此处拒绝的是受跟踪的局部地址跨边界，不能概括成所有共享指针都不能传参。

**[L613–630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L613-L630)**　拒绝已有的内部标记，先找根，再推导投影，最后检查所有使用。全部通过后才应用计划。一条用途无法解释就不会只改写前半条链。

</details>
