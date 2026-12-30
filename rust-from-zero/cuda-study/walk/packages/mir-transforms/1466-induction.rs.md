# mir-transforms · 最后一次命中边界算不算一次？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/analyses/induction.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/induction.rs) · 选读 69 / 779 行 · 3 段 · 全文件 18 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

结合计数器初值、步长、界限和比较方向。无法证明次数时保留未知状态，与已证明执行零次分开处理。

[地图 06 · 循环展开](../../../map/optimization.md#step-06)　·　[L288–326](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/induction.rs#L288-L326)　·　[下一处 · 检查全数组](1469-auto_unroll.rs.md)

## 选读依据

**[L288–326](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/induction.rs#L288-L326)**　先看入口和回边分别给每个循环头参数传入什么，再从退出条件选主计数器。只有基本归纳变量、已知界限和比较谓词齐全时才尝试算次数。

**[L749–768](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/induction.rs#L749-L768)**　从 0 起每次加 4，`i < 16` 是四次，`i <= 16` 是五次。递减方向对称。若方向与比较不配合，就不推断有限次数。

**[L770–779](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/induction.rs#L770-L779)**　非正距离返回零次。向上取整用受检运算，分析器本身溢出时返回空值，避免用错误次数复制代码。
