# cuda-macros · 表达式和精确轴长怎样过宏边界？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/launch_attrs.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs) · 选读 66 / 714 行 · 4 段 · 全文件 24 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

线程上限可以依赖泛型参数。宏保留待求值的表达式，精确形状则有独立的三轴标记。下游能同时拿到两种意图。

[地图 01 · 线程块形状](../../../map/decisions.md#step-01)　·　[L88–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs#L88-L100)　·　[下一处 · 隔离入口](492-scope.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L88–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs#L88-L100)**　上限和最少块数分别包进内联 `const`，作为两个普通实参传入。上限还会经过专门的校验函数。依赖类型或常量参数时，应到具体实例才能知道数值。

**[L222–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs#L222-L242)**　域和坐标宽度总有一个标记。仅当 `exact_block` 存在时才紧跟带三个常量参数的调用。缺少这个调用表示这里未指定精确形状，不能靠域的维数补出每一轴。

**[L244–262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs#L244-L262)**　动态共享内存对齐和参数关系沿同一插入位置继续追加。只有实际需要动态空间才编码对齐，关系按步编码，不能把第二个标记的位置当成固定协议。

**[L349–361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs#L349-L361)**　字面值零在展开时就报错。符号表达式先放行，由实例化后的校验兜底。测试这种宏需要同时覆盖展开和实例化。

</details>
