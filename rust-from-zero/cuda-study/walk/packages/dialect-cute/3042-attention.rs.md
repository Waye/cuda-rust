# dialect-cute · 验证器能否证明 P 和输出永不重叠？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs) · 选读 94 / 405 行 · 3 段 · 全文件 8 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

它会拒绝复用同一个 IR 值作为源和目标。两个不同表达式仍可能指向相交区间，调用方需要按列数和生存时间安排空间。

[地图 14 · 注意力布局](../../../map/optimization.md#step-14)　·　[L95–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs#L95-L121)　·　[下一处 · 看完成信号](../cuda-oxide-mlir-export/860-sm100_attention.rs.md)

## 选读依据

**[L95–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs#L95-L121)**　先检查 CTA 组与矩阵维度，再按每个 CTA 对应的行数、K 和主序重新生成预期布局。两边元素总数相同仍可能有不同的物理地址。

**[L138–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs#L138-L171)**　TMA 要求零偏移和规定的重排位。随后读取两个逻辑维度，尝试两种规范主序。只核对重排位无法排除不合法的外层步长。

**[L373–405](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs#L373-L405)**　同一内核中的这些乘法要使用相同 CTA 组。张量内存 A 还限单 CTA、K 主序，最后只比较目标与来源的操作数是否相同。这里没有做区间相交分析。
