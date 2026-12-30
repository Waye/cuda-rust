# cutile-compiler · 为什么调用本身有编号，函数名却没有？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/passes/node_ids.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs) · 选读 67 / 428 行 · 3 段 · 全文件 23 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

表达式编号是本次函数体内关联推断结果的键。把编号属性塞进名称、类型或常量泛型，反而会改动后面依赖的语法。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L26–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L26-L45)　·　[下一处 · 记录选择](5196-type_inference.rs.md)

## 选读依据

**[L26–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L26-L45)**　函数体和独立块都从零开始编号，通过表达式属性读回。编号只在相应的一套推断结果中有效。

**[L47–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L47-L62)**　改写后保留编号时先移除旧标记，再用调用位置生成新属性。这个属性位于表达式开头，位置错误会连带影响调试行号。

**[L76–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L76-L106)**　跳过属性和类型内部。赋值只访问右侧，函数调用只递归实参。这样名称解析使用的路径和泛型实例化使用的类型串都保持原状。
