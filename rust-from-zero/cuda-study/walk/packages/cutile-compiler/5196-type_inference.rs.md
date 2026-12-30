# cutile-compiler · 失败的接收者试探会污染下一次推断吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/passes/type_inference.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs) · 选读 128 / 4,714 行 · 4 段 · 全文件 185 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每个接收者候选在独立副本上推断。成功后才提交状态，并把选中的实现和可替换的语法分别记在同一个表达式编号下。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L328–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L328-L350)　·　[下一处 · 替换再递归](5197-typed_dispatch_lowering.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L328–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L328-L350)**　方法选择记录描述用哪个实现，改写记录描述用什么方法调用语法。没有表达式编号时这两张表不会猜测关联。

**[L2399–2436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L2399-L2436)**　按调用所在模块解析路径。核心 coord 可以由实参元组的长度推出精确类型，判断依据是解析出的模块与函数身份，改名导入后仍然适用。

**[L2497–2513](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L2497-L2513)**　包装函数满足语法条件后还要选得出具体方法，才写入两张表。否则继续按普通函数返回值推断。

**[L2967–3016](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L2967-L3016)**　每个自动借用或解引用候选用独立的推断副本试探。可变引用或可变变量才允许相应可变借用。只有成功的副本会更新变量、约束和结果。

</details>
