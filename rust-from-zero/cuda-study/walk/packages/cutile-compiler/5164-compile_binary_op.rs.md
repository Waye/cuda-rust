# cutile-compiler · 源码里的加号如何变成四元素浮点操作？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs) · 选读 111 / 699 行 · 4 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

二元表达式先根据运算类别决定怎样求值。普通浮点加沿用操作数的 Tile IR 类型，片宽来自输入，与入口的参数个数无关。

[地图 03 · 张量与指针](../../../map/decisions.md#step-03)　·　[L76–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs#L76-L109)　·　[下一处 · 手动重建](../../others/5389-add_ptr.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L76–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs#L76-L109)**　短路逻辑单独编译，比较也不把布尔结果类型反推给左值。一般算术才可传递期望的返回类型。统一按两个参数急切求值会改变控制流语义。

**[L338–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs#L338-L366)**　两边 Rust 侧类型必须一致，且都得生成实际值。缺值和类型冲突在操作构造前分别报告，避免把错误留给外部汇编器。

**[L379–391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs#L379-L391)**　要求存在可用的 Tile IR 表示，再从左值拿结果类型。这是沿用四元素宽度的一步，不能由加号本身猜出 4。

**[L539–573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs#L539-L573)**　浮点比较产生布尔结果，普通加法则构造 `AddF` 并设置最近偶数舍入。实验里两种入口都能在这里对应到 `tile<4xf32>`，没有据此推断最终机器指令数。

</details>
