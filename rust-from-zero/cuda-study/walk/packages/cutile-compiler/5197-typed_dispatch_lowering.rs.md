# cutile-compiler · 从最里层开始改写有什么问题？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs) · 选读 133 / 182 行 · 4 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

外层方法记录保存的是推断时复制的一份参数语法。先改内层再整体覆盖外层，就会把内层恢复到改写前的样子。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L22–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L22-L56)　·　[下一处 · 发射调用](5167-compile_expression.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L22–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L22-L56)**　只接受主体为单个方法调用、接收者与实参可按形参名替换的简单包装器。显式方法泛型可能引用包装层参数时保留普通内联。

**[L58–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L58-L76)**　点号和方法名采用用户调用处的坐标，接收者和参数来自实际调用。混用来自不同源码文件的位置可能导致定位退回文件首行。

**[L91–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L91-L121)**　先把函数调用替换成记录的方法调用，带回原编号和调用位置，再递归新树。这样两次嵌套调用和拆成两条语句能走同样的分派路线。

**[L134–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L134-L181)**　测试用两份不同来源的语法，分别核对方法名、点号、括号和整体位置，再验证挂上编号 7 后仍能找回原调用位置。

</details>
