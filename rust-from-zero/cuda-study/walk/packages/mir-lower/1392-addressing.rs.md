# mir-lower · 为什么同一个字段有时要按字节寻址？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs) · 选读 125 / 2,066 行 · 5 段 · 全文件 29 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

按值取槽与通过指针找地址是两条路径。后者还要保证指令携带的对齐信息不会强于可证明的地址条件。

[地图 04 · 字段与填充](../../../map/decisions.md#step-04)　·　[L65–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L65-L76)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L65–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L65-L76)**　字段取址要求已核验的聚合类型属性。指针经历转换后只凭当前外观可能误认原布局，缺少属性时在此拒绝继续。

**[L248–273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L248-L273)**　零大小字段用显式零偏移 GEP，保留独立的地址计算节点。不同节点不保证地址数值不同，不能据此推出存储互不相交。

**[L292–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L292-L319)**　当天然槽起点与 rustc 给出的字节偏移不同时，沿基指针做精确字节偏移并记录相应对齐。若位置一致，可以直接用槽索引。

**[L339–360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L339-L360)**　偏移为零沿用基址对齐，否则求基址对齐和偏移的最大公约数。结果还得能表示为有效的二次幂对齐。基址对齐未知时直接返回未知。

**[L521–557](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L521-L557)**　数组下标已知时可对实际位移求最大公约数，未知时只能使用步长。偏移乘法发生溢出时放弃推断，不能把某个样本下标上的巧合写进通用规则。

</details>
