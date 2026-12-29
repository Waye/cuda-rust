# cutile-benchmarks · 测算子和测提交路径要分开

[逐段目录](../../README.md) · [`cutile-rs/cutile-benchmarks/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml) · 63 行 · 5 段 · 0 个 Rust 函数或声明

同包　[main.rs](README.md)

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L1-L17)**　本地用且不发布。`smoke-test` 设计为单次跑通，即使返回成功也不提供可比较的耗时分布。

**[L18–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L18-L23)**　dev 图包含 Criterion、Tokio、futures 和 cutile。每个 bench 关闭标准 harness，各自提供执行入口。普通 `cargo run` 只会到 [空 main](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs#L6-L8)。

**[L24–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L24-L43)**　GEMM、FMHA、causal FMHA、softmax、RMSNorm 分列。比较时先看算子形状与数值路径，注意力的因果掩码改变实际工作量。

**[L44–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L44-L55)**　execution_lock、launch_overhead 和 host_overhead 单列。它们给“短 kernel 看起来很慢”这个问题提供分解入口，测量边界仍要看各自计时器放在哪里。

**[L56–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L56-L63)**　普通依赖也能碰到编译器、主机与异步层，便于基准绕过高层算子直接测底层成本。
