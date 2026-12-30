# common · 分组查询可以看到哪一个头的哪些 token？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs) · 选读 37 / 351 行 · 3 段 · 全文件 24 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs) · [决策实验](../../map/decisions.md)

先确认查询头能均分给 KV 头，再用查询起始位置确定可见键数。窗口使用有效前缀，不能按缓存容量构造因果范围。

[地图 12 · 注意力合并](../../map/decisions.md#step-12)　·　[L117–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs#L117-L128)　·　[下一处 · 估算临时区](3205-attention.rs.md)

## 选读依据

**[L117–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs#L117-L128)**　头数与头宽必须非零，查询头数必须能被 KV 头数整除。两种行宽分别做乘法检查，再用于后续长度计算。

**[L215–229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs#L215-L229)**　先建通用窗口，再对因果起点加查询行数做溢出检查，要求查询末端不超过键前缀。带上历史前缀时，首行可见的键数会超过一。

**[L266–275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/common/attention_metadata.rs#L266-L275)**　对每个合法查询行，因果分支返回起点加行号再加一，包含当前键。非因果分支返回全部键。行号越界直接报错。
