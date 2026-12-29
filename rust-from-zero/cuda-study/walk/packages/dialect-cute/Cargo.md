# dialect-cute · 保留语义，不把布局变成字符串

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml) · 20 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L1-L9)**　目标是把布局运算和类型放进 Pliron。Tensor 运算和普通控制流因而可以同处一个模块。

**[L10–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L10-L17)**　利用 Pliron 的表示、派生和解析，加上与用户侧相同的 cute-layout。操作的结果形状可以在建 IR 时得到，后续还能做结构化检查。

**[L18–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L18-L20)**　用 ordinary MIR 类型做值载体。后端消费语义方言，方言本身不用反向依赖每个最终消费者。
