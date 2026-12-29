# cuda-async · 把并发验证放进开发条件

[逐段目录](../../README.md) · [`cuda-async/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · 39 行 · 4 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L1-L11)**　异步库单独发布，采用与根工作区同一组兼容版本，作用是把 CUDA 操作交给 Rust Future 使用者。

**[L12–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L12-L23)**　同时直接依赖 cuda-core 和 cuda-bindings。前者承载所有权和句柄，后者留出驱动级接入。futures、错误处理、并发映射和延迟初始化分别列出，不要求调用者统一采用某个具体的异步执行器。

**[L24–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L24-L28)**　`loom` 位于目标配置下的开发依赖。只有加了相应 cfg 的测试构建才引入它。普通压力测试和协议模型检查的证据范围不同。

**[L29–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L29-L39)**　登记 cfg 名避免检查器把 loom 当成拼写错误。这与打开测试条件是两步操作。
