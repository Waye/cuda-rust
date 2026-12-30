# cute-rs · 两个 CTA 怎样约定最后一次使用？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs) · 选读 52 / 193 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

分配时每个 CTA 的分配 warp 都要参加。释放时还要保证异步运算结束，并和另一个 CTA 会合。

[地图 03 · 张量内存寿命](../../../map/optimization.md#step-03)　·　[L121–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs#L121-L145)　·　[下一处 · 分清单位](../dialect-cute/3045-plans.rs.md)

## 选读依据

**[L121–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs#L121-L145)**　`Sm100Tmem` 接受 32 到 512 的二次幂列数。分配入口合并了申请和交还许可，释放入口另收 TMEM 地址。Rust 里的列数常量无法证明两组线程已经用完数据。

**[L166–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs#L166-L176)**　每个 CTA 选一个 lane 把本地屏障的目标计数初始化为 32。在集群发布屏障之前只做一次。

**[L177–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs#L177-L192)**　各自的 warp 0 先在本地同步，再通过 `rank ^ 1` 定位对端，让每个 lane 都报到一次。本地等待对方的 32 次到达。调用前应已完成 TMEM 加载。
