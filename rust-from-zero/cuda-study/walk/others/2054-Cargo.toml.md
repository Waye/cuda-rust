# hashmap_v2 · 同一张表，两套驱动

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/Cargo.toml) · 33 行 · 3 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/Cargo.toml#L1-L10)**　包自己开一个 workspace，default-run 指向正确性程序。单独执行上级工作区的库测试不会覆盖这里。

**[L11–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/Cargo.toml#L11-L27)**　`lib.rs` 容纳设备函数、主机驱动和公共工具，两个 binary 共享。main 对比结果，bench 把输入预先传入显存后才计时。

**[L28–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/Cargo.toml#L28-L33)**　内核、模块加载、缓冲分别来自 cuda-device、cuda-host、cuda-core。hashbrown 与 rayon 提供 CPU 参照路径。依赖列表没有按 binary 隔离。
