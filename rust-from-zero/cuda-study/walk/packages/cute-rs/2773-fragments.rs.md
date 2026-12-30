# cute-rs · 为什么调用 GEMM 时还得保留共享内存？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs) · 选读 74 / 311 行 · 2 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

B 参数只保留地址、容量和两个分区坐标。真实加载延后至使用各对片段时，这让同时存活的临时值更少，也延长了共享数据的必要寿命。

[地图 02 · 缩放值配对](../../../map/optimization.md#step-02)　·　[L180–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L180-L220)　·　[下一处 · 查形状](../dialect-cute/3028-gemm.rs.md)

## 选读依据

**[L180–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L180-L220)**　容量按 f16 载体计数。`PhantomData` 保留借用和布局角色，运行时借四个字段重建视图。常量断言把 PAIR 限定为 0 到 3。

**[L231–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L231-L263)**　32 个 lane 必须协同执行。A、B 与缩放值要对应同一已完成的阶段和 K 半段。只等 A 装入寄存器就释放槽位，可能让后几对 B 读到下一批数据。
