# dialect-iket · 观察意图的最小依赖

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-iket/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml) · 17 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml#L1-L10)**　IKET 为内核内部的事件跟踪保留语义。给它独立的方言，让观测从哪个位置开始、到哪里结束可以先进入 IR。

**[L11–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml#L11-L17)**　Pliron、derive、属性解析、注册与错误等提供建模能力。清单没有设备缓冲区或宿主 CUDA 运行时，物理记录方案留到 [降低层](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml#L1-L14)。
