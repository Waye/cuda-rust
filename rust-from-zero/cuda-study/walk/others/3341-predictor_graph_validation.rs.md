# qwen_decoder_cute · 第一次重放和逐次提交一致就足够了吗？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs) · 选读 107 / 370 行 · 4 段 · 全文件 7 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs) · [决策实验](../../map/decisions.md)

还得让输入变化、保留旧输出、换一条流生产数据，最后刻意触发失败。每种扰动对应不同的生命周期错误。

[地图 14 · 图重放](../../map/decisions.md#step-14)　·　[L174–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs#L174-L201)　·　[下一处 · 限制空闲内存](3334-initialized_pool.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L174–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs#L174-L201)**　夹具模拟返回错误和主机展开，主动清除当前上下文。退出后核对流已离开捕获状态且可以同步，检验清理过程是否真正恢复了上下文。

**[L254–278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs#L254-L278)**　原实现、有图和无图计划按种子 0、7、0 的顺序比较。跨次保留旧输出重查，能发现把内部暂存直接当外部结果的错误。

**[L299–338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs#L299-L338)**　释放额外的权重持有者。用另一条流延迟覆盖 NaN 输入，刻意让提交时刻早于数据就绪。正确结果依赖上下文等待，不能指望两个独立流默认串行。

**[L342–355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph_validation.rs#L342-L355)**　主动修改暂存末端保护值，要求读到状态 2 并拒绝再次运行。这样才能验证失败会阻止复用，而非只在日志中出现一次。

</details>
