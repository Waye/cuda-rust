# qwen_decoder_cute · 输出头失败时，接口之前已经做了哪些工作？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs) · 选读 39 / 334 行 · 3 段 · 全文件 13 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs) · [决策实验](../../map/decisions.md)

同步调用把完整前向和最后一行的投影拆成两步。若后一段失败，前一段已经可能改变所有层的缓存。

[地图 11 · 缓存发布](../../map/decisions.md#step-11)　·　[L155–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs#L155-L173)　·　[下一处 · 检查失败路径](3349-talker_decode_validation.rs.md)

## 选读依据

**[L155–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs#L155-L173)**　调用前检查层数、非空输入和输出头上下文。选最后一行前先排除零行，旋转位置表也在前向前构造。

**[L174–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs#L174-L188)**　完整前向接收可变缓存，成功返回后才选最后一行并投影为 logits。此时后续错误不能靠丢弃输出对象撤销已发布的元数据。

**[L189–193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/generation.rs#L189-L193)**　后半段失败会主动让缓存失效。要结合该标记解释长度，调用者不能仅凭长度递增就认定一个可继续的预测已产生。
