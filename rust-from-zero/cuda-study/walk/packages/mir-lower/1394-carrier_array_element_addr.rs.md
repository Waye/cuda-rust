# mir-lower · 下标相同就能用原来的元素类型吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs) · 选读 50 / 83 行 · 3 段 · 全文件 1 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

数组索引只给出了第几项，实际跨多少字节由元素的物理表示决定。相邻两个元素比只看第一个更容易暴露问题。

[地图 05 · 共享指针宽度](../../../map/decisions.md#step-05)　·　[L28–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs#L28-L51)

## 选读依据

**[L28–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs#L28-L51)**　未带物理类型信息时返回普通地址路径。若有记录，还要从结果的 MIR 指针取得语义元素类型，不能只剩下一个裸地址。

**[L56–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs#L56-L66)**　两端尺寸都可求且不同才在此报步长不匹配。未知值不会自动成为相等的证明，仍依赖前面对形状和存储的限制。

**[L68–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs#L68-L82)**　对齐记录缺失会停止转换。指令以物理元素类型为步长，使用原下标并写回核验过的对齐信息。
