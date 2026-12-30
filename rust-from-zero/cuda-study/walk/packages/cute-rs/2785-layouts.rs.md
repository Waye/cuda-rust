# cute-rs · 为什么只按行号找缩放值会错？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs) · 选读 41 / 229 行 · 2 段 · 全文件 11 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

128 个逻辑行各打包四个缩放字节。TMA 搬运这 512 字节时保留其原有顺序，取数时要按物理布局查找。

[地图 02 · 缩放值配对](../../../map/optimization.md#step-02)　·　[L119–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs#L119-L141)　·　[下一处 · 取十个字](2771-__compiler.rs.md)

## 选读依据

**[L119–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs#L119-L141)**　每个字对应一个逻辑行，物理顺序先排列第 0、32、64、96 行。把它当成紧密的行序仍能读满 512 字节，语义却错了。

**[L143–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs#L143-L160)**　`word_offset` 委托给 [cute-layout 的行坐标映射](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L250-L257)。只用低七位，所以上层要先选对块。行 128 在同一基址上会重新指向字 0。
