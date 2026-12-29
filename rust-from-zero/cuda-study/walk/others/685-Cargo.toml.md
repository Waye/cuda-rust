# device-only 清单 · 怎样避免特性统一掩盖负例

[逐段目录](../README.md) · [`cuda-oxide/crates/cuda-macros/tests/device-only/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/Cargo.toml) · 21 行 · 2 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/Cargo.toml#L1-L13)**　独立夹具不发布，单独解析依赖。和主工作区共用一个图可能把其他包启用的 host 特性带回来，失去隔离效果。

**[L14–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/Cargo.toml#L14-L21)**　空 workspace 让这个包拥有自己的锁文件。只引入 cuda-device 和显式关闭默认特性的 cuda-macros，若另加 cuda-host 来修编译错，就破坏了这个夹具检验的条件。
