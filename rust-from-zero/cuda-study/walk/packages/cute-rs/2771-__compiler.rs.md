# cute-rs · 哪些 lane 为哪些行提供缩放值？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs) · 选读 68 / 233 行 · 3 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每四个 lane 共用一个 q。A 用 lane 奇偶选择上下八行，B 依据 q 和 warp 的 N 位置取八个字。各字的 K 半段要一起选。

[地图 02 · 缩放值配对](../../../map/optimization.md#step-02)　·　[L103–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs#L103-L116)　·　[下一处 · 延后取 B](2773-fragments.rs.md)

## 选读依据

**[L103–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs#L103-L116)**　十个字段共用 `half`。每字的四个 K32 缩放值按同一半段切成一对，A 与 B 才能对应同一 K64 步。

**[L123–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs#L123-L153)**　对 lane 31 和 warp (3,1)，q 为 7，A 取第 63、127 行，B 从第 23 行开始，最后取第 127 行。每个逻辑行都先过 `word_offset` 再做指针加法。

**[L196–218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs#L196-L218)**　第一对 B 覆盖两列，各自和两个 A 片段相乘，更新四个累加器。下一对换列，A 仍可复用。
