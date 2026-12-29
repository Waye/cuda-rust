# iket-lower · 用独立包回答怎么记录

[逐段目录](../../README.md) · [`cuda-oxide/crates/iket-lower/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml) · 14 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml#L1-L10)**　目标是方法选择与运行时兼容的编码。改变记录策略有独立修改点，不必改每种语义事件的定义。

**[L11–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml#L11-L14)**　直接依赖 iket 方言、Pliron 和错误库，方向从策略指向语义。没有在这里引入 CUDA buffer 分配依赖。
