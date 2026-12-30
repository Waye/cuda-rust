# cute-rs · 如何发现行数与字节数都正确的错位？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs) · 选读 85 / 133 行 · 3 段 · 全文件 3 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

测试把 A、B 的标记和物理字下标写进内容。读回的值既能指明来自哪个输入，又能指明落在哪个字。

[地图 02 · 缩放值配对](../../../map/optimization.md#step-02)　·　[L14–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs#L14-L24)

## 选读依据

**[L14–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs#L14-L24)**　验证累加器恰好占十六个 C 片段，B 视图只占四个机器字。这里只验证类型大小，实际寄存器数由后端决定。

**[L59–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs#L59-L104)**　对 warp (0,0) 的 lane 0，A 的物理字是 0、2，B 则为 0、32、1、33、2、34、3、35。这能排除按逻辑行直接寻址。

**[L106–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs#L106-L133)**　再走到 warp (3,1) 的 lane 31。A 的两个字为 125、127，B 的末项也到 127。首尾覆盖能抓住漏掉最后一个分区的错误。
