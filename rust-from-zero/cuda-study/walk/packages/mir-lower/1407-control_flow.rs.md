# mir-lower · 相同源码展开四次，要生成四个陷阱块吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs) · 选读 91 / 1,315 行 · 4 段 · 全文件 28 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每次动态条件都需要保留。若源位置相同，多个条件可以共享同一个终止块，仍能把错误定位到原行。

[地图 17 · 保留断言](../../../map/optimization.md#step-17)　·　[L232–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs#L232-L263)　·　[下一处 · 核对导出](../cuda-oxide-mlir-export/894-memory.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L232–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs#L232-L263)**　在检查后切开基本块，原来排在后面的操作进入成功块。失败块使用无参陷阱调用和 unreachable，两者都保留来源位置。

**[L265–270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs#L265-L270)**　以原条件发出双向跳转，真分支到成功块，假分支到终止块。这一步完成后才擦除原来的检查操作。

**[L273–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs#L273-L309)**　复用只接受明确的源码位置。候选块不能有参数，且恰好有直接陷阱调用和 unreachable 两条操作，两者位置都要匹配。未知位置不能靠相等碰巧合并。

**[L1299–1314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs#L1299-L1314)**　三个判断、两个源位置的测试保留三条分支，却只要两个终止块。合并终止块不会把前三次成功、第四次失败的循环变成永远成功。

</details>
