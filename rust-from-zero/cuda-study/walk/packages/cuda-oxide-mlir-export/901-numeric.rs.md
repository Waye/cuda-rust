# cuda-oxide-mlir-export · MLIR 导出时怎样保住显式 FMA 的次正规数语义？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs) · 选读 30 / 705 行 · 2 段 · 全文件 16 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

这一小组导出规则只承诺特定的乘加组合。未覆盖的舍入和饱和模式要在这里暴露，静默改成最近舍入会改变数值结果。

[地图 08 · 乘加舍入](../../../map/decisions.md#step-08)　·　[L398–419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs#L398-L419)

## 选读依据

**[L398–419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs#L398-L419)**　先校验源操作，再逐一要求 FP32、FMA、最近舍入和无饱和。合法的源操作也可能超出当前导出器的实现范围。

**[L420–427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs#L420-L427)**　保留次正规数与清零分别对应不同标记和目标固有函数。缺少策略时报错，最后还要匹配三输入一结果。这里只追踪这条显式操作的导出规则。
