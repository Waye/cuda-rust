# 跨包的泛型内核 · 为什么需要合并 PTX 包

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs) · 30 行 · 3 段 · 1 个 Rust 函数或声明

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs#L1-L14)**　回归 #222 在库里声明泛型入口、在另一包实例化。具体的 `scale::<f32>` 可能只出现在二进制 crate 的包里。只查库包会出现“模块存在，名字找不到”的问题。文件注释说明这里应使用合并加载路径。

**[L15–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs#L15-L23)**　模块导入 `Mul`、`DisjointSlice` 和线程索引。`Copy + Mul<Output = T>` 约束从只读切片取值和按相同元素类型写回的操作，实例化身份要同时影响内核名与查找。

**[L24–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs#L24-L30)**　`scale` 先取带身份的索引，再在输出可写时才读输入。索引越过输出的线程会跳过，输入更短仍可能出错。与 [库内具体入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs#L27-L54)对比，缺少具体符号与整个包未被提取是两种故障。
