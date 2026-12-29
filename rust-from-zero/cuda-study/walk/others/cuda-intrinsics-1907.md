# 指令负例 · 已知世代里没有这个编号

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/fake_cuda_intrinsics/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/fake_cuda_intrinsics/src/lib.rs) · 14 行 · 2 段 · 1 个 Rust 函数或声明

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/fake_cuda_intrinsics/src/lib.rs#L1-L9)**　同样使用 `no_std` 的假指令库。v1 命名空间与正常路径相同，把条目号单独改为 `i9999`，隔离“支持这个世代”和“认识这条操作”两项判断。

**[L10–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/fake_cuda_intrinsics/src/lib.rs#L10-L14)**　`i9999` 固定零参数与 u32 返回，禁止内联，执行就触发不可达分支。未知编号若落回普通函数编译，会把协议错配推迟到设备执行阶段。对照 [v2 负例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/fake_cuda_intrinsics/src/lib.rs#L8-L14)。
