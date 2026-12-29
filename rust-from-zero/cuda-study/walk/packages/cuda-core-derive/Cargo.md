# cuda-core-derive · 为什么主机库要多一个包

[逐段目录](../../README.md) · [`cuda-core-derive/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml) · 29 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml#L1-L13)**　`[lib] proc-macro = true` 把这个包设为在编译器侧运行的宏。包版本和主机库一致，调用者从 cuda-core 就能导入派生宏。

**[L14–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml#L14-L18)**　proc-macro2 表示令牌和位置，syn 解析输入，quote 构造输出。清单没有反向依赖 cuda-core。生成的代码才会在调用方解析 `::cuda_core::DeviceCopy`，由此避开主机库与宏库的包依赖环。

**[L19–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml#L19-L29)**　lints 接纳 `cfg(loom)` 这个自定义条件名。它不负责启用该配置，也没有因此引入 loom 运行时。其余为 Clippy 总闸与逐项例外。
