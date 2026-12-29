# cutlass-primitives · 指令包装的依赖边界

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml) · 23 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L1-L11)**　目标是给指令操作数加静态约束，普通路径依赖 cuda-device。这里没有引入整套 CuTe 张量和布局表示。

**[L12–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L12-L19)**　主机 TMA 编码需要 cuda-core 与 thiserror，两者打包进 host，默认不启用。

**[L20–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L20-L23)**　dev 用 cuda-host 和 trybuild。宏在混合图可能生成宿主元数据，因此单独编译库和编译测试的依赖闭包不同。
