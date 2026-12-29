# nvjitlink-sys · 把链接器做成按需使用的库

[逐段目录](../../README.md) · [`cuda-oxide/crates/nvjitlink-sys/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml) · 14 行 · 2 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml#L1-L10)**　目标为运行时加载 nvJitLink。包内提供加载和调用协议，上层决定何时链接、哪些输入组合成一份产物。

**[L11–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml#L11-L14)**　与 libnvvm-sys 共用安装发现、动态装载与错误依赖。这里没有链接 CUDA 运行时资源管理包，不能从包名 sys 推断构建一定要求本机有设备。
