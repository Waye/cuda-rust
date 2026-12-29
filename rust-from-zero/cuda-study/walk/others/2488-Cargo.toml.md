# tilelib_relu · 一个工程如何同时生产和验证设备函数

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/Cargo.toml) · 33 行 · 3 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/Cargo.toml#L1-L15)**　独立工作区避免默认构建把示例拉进所有包。注释给出生成 NVVM IR 的运行方式；只跑普通 cargo 命令不能凭空得到描述。

**[L16–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/Cargo.toml#L16-L23)**　cuda-device 提供导出属性和 warp 原语。oxide-tile-export 给宿主一份复用 ABI 的模型，生成调用者与生产者可共享参数顺序。

**[L24–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/Cargo.toml#L24-L33)**　cuda-artifact-finalizer 单独负责 libNVVM 和 nvJitLink。cuda-toolkit-discovery 找工具，cuda-core 最后才负责上下文、显存和真实启动。先问能否生成二进制，再问这台设备能否执行。
