# qwen_decoder_cute · 图中途有一步产生异常值，后续正常步骤会把错误冲掉吗？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs) · 选读 80 / 197 行 · 4 段 · 全文件 5 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs) · [决策实验](../../map/decisions.md)

设备上只用一个状态字记录多步观察。帧首清零，帧内按位或累积。单个节点的写入者和节点间顺序都是这个设计的前提。

[地图 14 · 图重放](../../map/decisions.md#step-14)　·　[L25–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs#L25-L32)　·　[下一处 · 反查重放错误](3341-predictor_graph_validation.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L25–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs#L25-L32)**　仅全局线程零重置状态。若把重置放到每个选择步骤，后一步成功会隐藏前一步异常。

**[L69–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs#L69-L87)**　32 个线程分摊 2048 个候选值。指数位全一标记非有限值，比较时分数相同选更小的索引，保证归约顺序不改变并列结果。

**[L88–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs#L88-L107)**　蝶形交换同时传分数和索引，整组投票判定所有值是否有限。只有零号线程写结果，失效时写占位码 0 并置位 1，必须连状态一起读取才能区分合法零码。

**[L163–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_kernel.rs#L163-L195)**　局部临时区保护值按活跃行、头数、分片数定位。缓存尾部却按总容量定位。异常合并到位值 2，可以与非有限错误同时存在。

</details>
