# rope_cache_cute · 怎样识别实现把未来 token 算进了分母？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs) · 选读 69 / 198 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs) · [决策实验](../../map/decisions.md)

主机逐行遍历可见前缀，用更高精度直接求值。测试把不可见的值设成 NaN，让错误访问更容易显现。

[地图 12 · 注意力合并](../../map/decisions.md#step-12)　·　[L47–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs#L47-L66)　·　[下一处 · 保存对数权重](../packages/cutile-kernels/5308-attention_scheduled.rs.md)

## 选读依据

**[L47–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs#L47-L66)**　先核对因果区间和非空行有键可用。查询头通过组大小映射到 KV 头。每个查询行独立计算可见长度。

**[L67–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs#L67-L94)**　f64 点积先除以头宽平方根，再减整行最大值后求指数。逐维乘 V 并求和，最后归一化再舍入。这个参照无需复用设备分片结构。

**[L147–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_reference.rs#L147-L167)**　极大有限分数测试稳定化，未来的 NaN 测试参照是否只遍历可见元素。后者的结论限于这个参考函数，不能外推到所有先算后掩码的核。
