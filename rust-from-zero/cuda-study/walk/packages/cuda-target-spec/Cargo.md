# cuda-target-spec · 目标策略不依赖当前机器

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-target-spec/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml) · 14 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml#L1-L13)**　描述同时包含目标名解析与记录在案的 LLVM/PTX 下限。编译目标、工具能生成的 PTX 版本与本机装的显卡要分开考虑。

**[L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml#L14)**　空依赖表使前端、生成器、系统包装都能引用这套规则。这个包自身无需通过驱动探测硬件。
