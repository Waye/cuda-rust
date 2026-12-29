# mir-transforms · 优化为什么能独立于后端插件

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml) · 16 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml#L1-L10)**　作用范围限定在 MIR 方言。循环展开等变换可以直接构造输入 IR，绕开完整 Rust 程序的编译流程。

**[L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml#L11-L16)**　依赖 Pliron、MIR、保留符号、哈希表支持与错误。没有接入 rustc 的内部类型，适合在前端导入后、低层细节出现前共享优化。
