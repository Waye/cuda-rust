# mir-lower · 元组最后声明的指针为什么可能在偏移零？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs) · 选读 102 / 2,698 行 · 5 段 · 全文件 50 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

字段在源代码中的顺序与 rustc 记录的物理顺序可以不同。LLVM 槽位要保留真实地址、对齐以及指针的类型信息。

[地图 16 · 枚举判别值](../../../map/optimization.md#step-16)　·　[L328–361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L328-L361)　·　[下一处 · 编码变体](1398-enum_layout.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L328–361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L328-L361)**　物理布局未知、共享指针直接用作编码字段、整数载体不足整字节，都会阻止这条转换。直接标签还需与判别类型一致。

**[L389–421](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L389-L421)**　优先给编码字段保留位置。核对类型大小、对齐和受检计算的末尾位置，再登记占用范围。否则普通字段可能用另一类型先占据这些字节。

**[L1885–1901](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L1885-L1901)**　测试中的元组按 u32、f32、引用的顺序声明，但引用实际放在偏移 0。它能与指针编码精确重合，整个对象占 16 字节。

**[L1929–1940](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L1929-L1940)**　正例检查载体槽号、总大小与对齐。反例保持字段类型集合不变，改为让 u32 压到该指针位置。

**[L1975–1980](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L1975-L1980)**　反例即使总大小没有变化也会被拒绝。诊断明确指向指针来源，避免把普通整数存储冒充可保留指针语义的槽。

</details>
