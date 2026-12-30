# mir-importer · 为什么不能统一把输入都当共享指针？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs) · 选读 84 / 246 行 · 4 段 · 全文件 7 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

同一输入位置在 QK 中是共享指针，在 PV 中却是张量内存的整数地址。操作类别决定哪些值应转换地址空间。

[地图 14 · 注意力布局](../../../map/optimization.md#step-14)　·　[L83–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs#L83-L99)　·　[下一处 · 核对合法性](../dialect-cute/3042-attention.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L83–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs#L83-L99)**　两共享输入的乘法要处理位置 1 和 2，张量内存输入的只处理位置 2。两种调用分别有六个和五个操作数，差的是 A 的共享块偏移。

**[L131–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs#L131-L154)**　目标位置必须是指针且来自通用或共享地址空间。构造共享指针类型时保留原有的可变性，避免把只读目标转换成可写目标。

**[L174–198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs#L174-L198)**　两个版本拥有不同数目的布局泛型，尺寸参数的起始位置随之移动。张量内存版本为 P 补一份 K 主序的形状说明，同时固定使用 FP16。

**[L199–216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs#L199-L216)**　把形状、主序、CTA 组和布局收进同一个计划。根据 A 的存放位置和元素格式选择具体操作，后续仍能区分两共享输入的 BF16 和 FP16。

</details>
