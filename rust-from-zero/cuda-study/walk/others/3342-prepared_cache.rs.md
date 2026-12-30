# qwen_decoder_cute · 为什么第 17 个网格还能用？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs) · 选读 66 / 140 行 · 4 段 · 全文件 6 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs) · [决策实验](../../map/decisions.md)

每个持有者已固定其他启动条件，只用块数作键。表中的 16 份是保留上限，超限请求仍可即时准备。

[地图 14 · 图重放](../../map/decisions.md#step-14)　·　[L9–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L9-L16)　·　[下一处 · 重放两节点](5407-graph_scope_inputs.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L9–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L9-L16)**　上限属于当前缓存。不同内核若没有分别持有缓存，单凭块数不能识别不同函数、动态共享内存或上下文。

**[L34–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L34-L58)**　命中返回克隆，未命中在锁外做准备。并发准备可能重复，回到锁内后优先使用已经存在的结果。满表或锁不可用只影响保留。

**[L104–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L104-L121)**　请求 48 个规格，逐个确认结果正确，再用弱引用统计还活着的对象，最后确认释放持有者后它们都能释放。

**[L125–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L125-L139)**　让元数据锁经历一次展开，后续使用新准备的值。元数据不可复用与设备工作出错有各自的恢复策略，这里仍可安全重新准备。

</details>
