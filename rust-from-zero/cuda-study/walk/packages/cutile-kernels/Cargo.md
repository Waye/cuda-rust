# cutile-kernels · 让可复用算子独立演进

[逐段目录](../../README.md) · [`cutile-rs/cutile-kernels/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml) · 22 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L1-L13)**　清单明确是内部算子集，不发布，注释还说明 semver 检查会跳过它。使用仓库里的例子要和对应版本一起看。

**[L14–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L14-L22)**　运行代码依赖 cutile 及其编译器。cutile-ir 单列在测试依赖。把算子留在外部包，减少基础 API 必须稳定维护的模型专用入口。
