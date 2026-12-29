# Rustlantis 差分清单 · 把多后端执行放在外围

[逐段目录](../README.md) · [`cuda-oxide/crates/fuzzer/rustlantis/difftest/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/Cargo.toml) · 17 行 · 2 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–7](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/Cargo.toml#L1-L7)**　2024 edition 单独的差分运行包。这个清单位于嵌套的 Rustlantis 工作区，测试它要选相应清单。

**[L8–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/Cargo.toml#L8-L17)**　本地配置包加命令行、诊断、并行迭代、序列化和临时目录工具。配置读取不必反向依赖这些运行时设施，差分库可从已有配置构造多个执行后端。
