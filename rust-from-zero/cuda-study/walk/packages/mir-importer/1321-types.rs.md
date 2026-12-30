# mir-importer · 声明中的数字一定原样放在内存里吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/types.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs) · 选读 114 / 1,466 行 · 4 段 · 全文件 13 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

有些枚举显式存整数标签，有些借用载荷中不能表示合法值的编码，这种空位称为 niche。导入器要把两者都还原为 MIR 能查询的判别值。

[地图 16 · 枚举判别值](../../../map/optimization.md#step-16)　·　[L939–951](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L939-L951)　·　[下一处 · 读常量](1208-const_enum.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L939–951](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L939-L951)**　从 Rust 类型取得逻辑判别类型，另外从布局读对象大小。没有直接整数标签时，逻辑整数的宽度不计入实际存储。

**[L984–1002](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L984-L1002)**　直接标签按 rustc 给出的字段位置、整数宽度和符号性建模。显式指定的稀疏判别值未必能用变体数推算出宽度。

**[L1018–1062](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L1018-L1062)**　对 niche 另记存储位置、宽度、地址空间、起点和变体范围。这里拒绝以共享内存指针直接承载编码，因为目标模式会改变指针宽度。普通指针也要求 64 位。

**[L1093–1129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L1093-L1129)**　这条导入路径要求 niche 布局的声明值等于变体下标。直接标签等路径另查实际宽度并掩去符号扩展的高位，不能无损保存超过 64 位的声明值时显式报错。

</details>
