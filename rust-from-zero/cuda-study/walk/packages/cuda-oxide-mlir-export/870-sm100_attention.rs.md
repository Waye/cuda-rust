# cuda-oxide-mlir-export · 一次 K128 乘法怎样生成八条指令？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs) · 选读 72 / 203 行 · 4 段 · 全文件 3 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每条指令沿 K 推进 16 个元素。前一条留下的部分和要保留，因此只有第一条读取外部的累加开关。

[地图 14 · 注意力布局](../../../map/optimization.md#step-14)　·　[L57–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs#L57-L83)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L57–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs#L57-L83)**　共享 A 需要描述符，张量内存 A 则略过这一步。B 总有共享描述符，只是其字节偏移所在的操作数位置发生变化。结果指向地址空间 6。

**[L94–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs#L94-L115)**　循环按 16 步进。张量内存中的两个 FP16 值共用一列，偏移取 k 除以 2。共享 B 走布局决定的描述符偏移。第一条之后一律累加。

**[L133–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs#L133-L141)**　对共享输入，用外层布局映射坐标 (0,k)，再除以 8 个半精度元素。这里不再应用内层重排，描述符已表达那部分规则。

**[L190–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs#L190-L203)**　从分配基址生成的描述符可以复用。把完整块的字节位移零扩展并右移 4 位再相加，前提是位移不改变重排相位，且地址字段不会向元数据进位。

</details>
