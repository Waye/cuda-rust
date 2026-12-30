# mir-lower · 字段编号属于哪一棵类型树？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs) · 选读 78 / 130 行 · 3 段 · 全文件 1 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

源字段按原始聚合布局解释，真正取地址时使用已确定的存储类型和已证明的对齐。两份信息都不能缺。

[地图 05 · 共享指针宽度](../../../map/decisions.md#step-05)　·　[L43–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs#L43-L70)　·　[下一处 · 核对数组](1394-carrier_array_element_addr.rs.md)

## 选读依据

**[L43–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs#L43-L70)**　查字段下标、原始聚合类型和投影对齐，复用上一题的槽位映射。这里仅支持具有结构或元组布局的聚合。

**[L72–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs#L72-L109)**　物理来源也要确认为结构。先处理没有槽的零大小字段，然后检查普通槽号在物理结构内有效。可以把合法声明下标和物理槽越界分别诊断。

**[L118–129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs#L118-L129)**　GEP 的来源类型采用转换计划指定的物理结构，结果继承已经证明的对齐。若误用语义类型，指针宽度可能令后续成员错位。
