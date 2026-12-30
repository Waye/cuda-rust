# mir-lower · 普通浮点加法默认允许哪些变换？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs) · 选读 67 / 1,097 行 · 4 段 · 全文件 31 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

允许收缩时只设置 `CONTRACT`。仅凭这条规则不能推导出可任意重排长归约，也不能假设数值永远有限。

[地图 08 · 乘加舍入](../../../map/decisions.md#step-08)　·　[L121–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs#L121-L139)　·　[下一处 · 区分快速运算](1408-float_math.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L121–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs#L121-L139)**　打开时仅取一个标志，关闭时明确写入空标志集合。保持属性结构一致，后续不必猜测属性缺失的含义。

**[L155–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs#L155-L168)**　加法先根据左操作数判断类别。浮点操作获得上面的标志，整数加法另处理溢出语义。整数代数变换不能从浮点选项推出。

**[L207–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs#L207-L221)**　乘法走同样的许可判断。相邻两条操作都携带允许收缩的证据，是否选出单条机器指令还留给后端。

**[L1078–1096](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs#L1078-L1096)**　测试关闭许可后分别查找浮点乘、加、减并断言三者的标志集合全空。它验证的是降低结果，设备写回由本批的独立实验核对。

</details>
