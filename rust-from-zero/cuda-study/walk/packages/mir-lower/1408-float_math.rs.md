# mir-lower · 快速浮点原语关闭收缩后就恢复全部限制了吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs) · 选读 83 / 1,627 行 · 4 段 · 全文件 38 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

快速运算从更宽松的初始集合出发，只撤回收缩。这一点解释了关掉乘加融合后归约仍可能出现的次序差异。

[地图 08 · 乘加舍入](../../../map/decisions.md#step-08)　·　[L111–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs#L111-L120)　·　[下一处 · 导出显式乘加](../cuda-oxide-mlir-export/901-numeric.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L111–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs#L111-L120)**　快速二元运算有明确的加、减、乘、除、余数列表。三参数融合操作不在这个列表内。

**[L159–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs#L159-L179)**　先校验单一结果及输入个数，再按降低种类分派。标为快速二元的原语必须能映射到具体运算。

**[L1000–1034](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs#L1000-L1034)**　先取 `FAST`，需要时只移除 `CONTRACT`，随后把剩余集合交给各条浮点操作。与普通算术从空集合出发的效果不同。

**[L1178–1194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs#L1178-L1194)**　单测逐项确认允许重排、无 NaN 和无无穷等假设还在。诊断异常值丢失时不能只调整融合选项。

</details>
