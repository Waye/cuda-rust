# cute-rs · Tensor 视图和描述符编码分开

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml) · 22 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L1-L12)**　设备端提供 Tensor、布局、分区与原子，依赖共享布局库以及 cuda-device。没有通过 cutlass-primitives 额外套一遍同名 Tensor 抽象。

**[L13–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L13-L18)**　cuda-core 可选。host 把 TMA 描述符构造移到宿主需要的构建中，让普通内核不必承担该依赖。

**[L19–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L19-L22)**　dev 声明 cuda-host 和 trybuild，为混合图宏展开及编译期约束用例服务。开发图比设备库普通依赖多一层是有意的。
