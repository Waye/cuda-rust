# oxide-tile-provider-sys · 外部头文件怎样进入 Rust 构建

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml) · 16 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml#L1-L11)**　提供编译期从编译器头生成的 C ABI。links 声明了原生接口身份，和普通 package 名属于两个层次。

**[L12–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml#L12-L16)**　运行依赖为空，构建才需要 bindgen 与 sha2。[原始入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L6-L25) 从 OUT_DIR 引用结果。[构建脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L47-L74) 还有复制仓库现成绑定的默认分支，只有重新生成才需要外部头。
