# cutile-compiler · 编译器如何算出 10−i 的最大值？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/value_facts.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs) · 选读 90 / 274 行 · 4 段 · 全文件 12 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每个值可以同时携带闭区间和符号表达式。能把表达式还原成单变量仿射形式时，可以结合循环变量范围计算极值。

[地图 10 · 移动边界检查](../../../map/optimization.md#step-10)　·　[L101–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs#L101-L115)　·　[下一处 · 选择检查时机](5161-mod.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L101–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs#L101-L115)**　传播的区间还要落在实际结果类型的值域内。分析使用 i64，但设备里的 i32 可能已经回绕，不能直接继承越界区间。

**[L152–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs#L152-L191)**　加减保持线性，乘法要有一端是常量。没有显式表达式时，精确区间也能合成常量项。其余操作可保留区间而放弃符号式。

**[L207–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs#L207-L221)**　逐项计算系数乘两个端点，按大小重新排序再累加。缺少任一变量范围或受检运算溢出，立即返回未知。

**[L239–258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs#L239-L258)**　对 i 属于 [0,4]，正系数例子 `2*i+3` 得到 [3,11]，负系数例子 `10-i` 得到 [6,10]。最大值分别来自循环末端和开头。

</details>
