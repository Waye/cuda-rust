# qwen_decoder_cute · 已经归还的对象为什么还要等待才能放回池中？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs) · 选读 57 / 307 行 · 3 段 · 全文件 17 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs) · [决策实验](../../map/decisions.md)

Rust 的借用已经结束，其他流可能仍在读取。池只保留精确规格、已确认就绪且符合预算的对象，失败时让对象退出复用。

[地图 14 · 图重放](../../map/decisions.md#step-14)　·　[L37–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs#L37-L43)　·　[下一处 · 缓存启动配置](3342-prepared_cache.rs.md)

## 选读依据

**[L37–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs#L37-L43)**　同时检查零大小、单份上限、剩余字节与同规格份数。剩余量用饱和相减，预算紧张时不让差值下溢成巨额空间。

**[L102–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs#L102-L127)**　用逻辑键和实际字节数组合查找。取出后马上扣除空闲账目，缺失才调用创建函数。租出的对象只持有池的弱引用。

**[L155–178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/initialized_pool.rs#L155-L178)**　先在锁内检查资格，再解锁做完成检查，最后重新加锁复核。等待期间另一线程可能已用完预算。只有两次判断和完成检查都通过才归还。
