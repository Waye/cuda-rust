# cute-rs · 为什么保存基址和字节偏移两个量？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs) · 选读 52 / 250 行 · 3 段 · 全文件 12 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

TMA 需要当前块的指针，MMA 可以复用一份分配的描述符。将整块偏移另存，两条路径就能共享同一份地址信息。

[地图 14 · 注意力布局](../../../map/optimization.md#step-14)　·　[L155–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs#L155-L182)　·　[下一处 · 分清输入](2766-mma.rs.md)

## 选读依据

**[L155–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs#L155-L182)**　基址在内部按两字节元素保存。一次访问的指针是基址加字节偏移的一半。构造者要保证存储在异步使用结束前一直有效，还要按整个重排周期对齐。

**[L214–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs#L214-L226)**　检查完整块的字节数正好是重排周期的倍数。再要求块数非零，整组位移能放入 u32。这样切到下一块时仍从同一重排相位开始。

**[L239–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs#L239-L249)**　取第 i 块只改字节偏移，基址原封不动。接口不检查索引，越界责任仍在调用端。
