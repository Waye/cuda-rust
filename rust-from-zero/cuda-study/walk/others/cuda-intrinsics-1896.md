# 指令负例 · 熟悉的编号出现在未知世代

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/fake_cuda_intrinsics/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/fake_cuda_intrinsics/src/lib.rs) · 14 行 · 2 段 · 1 个 Rust 函数或声明

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/fake_cuda_intrinsics/src/lib.rs#L1-L9)**　`no_std` 减少其他依赖失败的机会。模块特意把 `i0001` 放在 v2 命名空间。和 [已知世代中的未知编号](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/fake_cuda_intrinsics/src/lib.rs#L8-L14)对读，这两个负例检查两种不同诊断。

**[L10–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/fake_cuda_intrinsics/src/lib.rs#L10-L14)**　`inline(never)` 保住可识别的调用点。`unreachable!` 是假占位体，预期在编译时就报告 ABI 不相容。如果只用函数编号匹配，可能把它误认成 v1 的线程寄存器读。
