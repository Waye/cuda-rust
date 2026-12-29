# cuTile · 为何两个测试需要独立的进程

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/launch_site_suite.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/launch_site_suite.rs) · 19 行 · 2 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/launch_site_suite.rs#L1-L15)**　测试锁只能约束也会拿这把锁的人。清全局缓存要求所有可能还在使用模块的流已经空闲。其他并行 GPU 测试未必持锁，所以把需要清理缓存的用例放到独立测试程序。

**[L16–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/launch_site_suite.rs#L16-L19)**　通过 path 重用 [启动点测试源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L1-L91) 和公共工具，Cargo 执行目标负责进程隔离。
