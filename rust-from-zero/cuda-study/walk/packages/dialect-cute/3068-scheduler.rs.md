# dialect-cute · 同为 u64 的两个游标能混用吗？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs) · 选读 159 / 398 行 · 4 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

验证器既跟踪整数来自哪个初始化操作，也检查实际控制流。文本中先判断再取块，无法排除把工作体接到了退出分支。

[地图 13 · 常驻调度](../../../map/optimization.md#step-13)　·　[L115–166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs#L115-L166)　·　[下一处 · 核实算术](../cuda-oxide-mlir-export/878-sm120.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L115–166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs#L115-L166)**　先标记 current 和 stride 的来源，让循环回边、局部存储和推进结果反复传播到稳定。之后才把缺少来源的整数标为未知，防止过早误拒循环，也防止任意整数混入有效来源。

**[L172–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs#L172-L207)**　has_work 的结果要沿唯一用途到达条件分支。遇到一次逻辑取反就交换工作边与退出边的解释，因此反写条件仍能识别。

**[L282–305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs#L282-L305)**　推进所用的游标、步长要来自同一次初始化，静态网格也要一致。两次独立构造即使形状完全相同，仍不能拼接状态。

**[L351–397](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs#L351-L397)**　每个来源只允许一组静态判断、取块、解码和推进。检查工作边可到达取块、退出边不可到达，推进后能回到判断。静态操作各一处并不限制运行时的迭代次数。

</details>
