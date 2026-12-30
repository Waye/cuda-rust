# mir-transforms · 为什么要查看循环之外的使用点？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/auto_unroll.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs) · 选读 169 / 654 行 · 5 段 · 全文件 17 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

候选收益来自消除这块数组上的动态下标。只看到循环里有可折叠下标，还不足以证明整个分配能被拆开。

[地图 06 · 循环展开](../../../map/optimization.md#step-06)　·　[L86–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L86-L105)　·　[下一处 · 克隆循环](1475-unroll.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L86–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L86-L105)**　自动路径把局部数组、复制次数和预计复制的操作条数分别限于 512 字节、64 份、4,096 条。它们是这版编译器的策略阈值。

**[L323–347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L323-L347)**　跳过禁止或部分展开标记，要求单一循环外入口、可知次数和主计数器。估计代码量时做饱和乘法，超预算就退出候选集。

**[L387–419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L387-L419)**　从数组寻址回溯到小型栈分配。按根分配缓存本轮检查结果，同一块数组有很多访问时不用每次都重走所有用途。

**[L443–502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L443-L502)**　沿指针用途追踪。遇到 volatile、无法解释的用途或不能折叠的下标就放弃。还得确实有一次下标依赖目标循环计数器，常量访问本身无法触发展开。

**[L504–534](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L504-L534)**　多维访问把相关嵌套循环的次数相乘。8×8 恰好用满 64 份额度，8×9 超限。前者还要继续检查操作条数预算。

</details>
