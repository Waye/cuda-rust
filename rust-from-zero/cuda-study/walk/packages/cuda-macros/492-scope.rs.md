# cuda-macros · 泛型辅助函数被内联，会带进另一个入口的限制吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/kernel/scope.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs) · 选读 72 / 764 行 · 3 段 · 全文件 31 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

一个函数体可以同时服务于可启动的包装入口和设备内部调用。线程上限跟着前者，不能随着内联扩散到调用方。

[地图 01 · 线程块形状](../../../map/decisions.md#step-01)　·　[L554–571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L554-L571)　·　[下一处 · 选择表示](../llvm-export/1152-state.rs.md)

## 选读依据

**[L554–571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L554-L571)**　只遍历最外层语句，把已展开的配置调用克隆给入口。这样配置属性先于内核宏执行时，包装层仍能找到它们。嵌套在用户分支中的调用不会被提到顶部。

**[L575–616](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L575-L616)**　首先要求从根开始的三段路径。线程上限还要求两个内联常量实参，契约块形状使用另一条无值实参的泛型路径。这里做的是语法筛选，符号最终指向谁仍由后续解析确认。

**[L697–708](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L697-L708)**　去掉可调用辅助体里的线程上限标记。若另一个内核内联了它，辅助体中的上限可能与该内核冲突。这个函数的处理范围限于上限，不能由此概括所有标记。
