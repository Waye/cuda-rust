# fuzzer · 差分测试的程序生成器在哪里

[逐段目录](../../README.md) · [`cuda-oxide/crates/fuzzer/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/Cargo.toml) · 16 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/Cargo.toml#L1-L10)**　这是编译结果差分检查的共享支持包。

**[L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/Cargo.toml#L11-L16)**　vendored rustlantis 是另一个 workspace，由工具脚本单独构建调用，打包时排除。Rust dependencies 为空仍可存在外部生成步骤。
