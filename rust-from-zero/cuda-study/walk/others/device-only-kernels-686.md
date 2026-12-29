# 设备独立编译 · 关闭 host 时宏应少生成什么

[逐段目录](../README.md) · [`cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs) · 43 行 · 3 段 · 2 个 Rust 函数或声明

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L1-L18)**　回归测试只编译设备入口并检查依赖图。`no_std` 且关闭 host 时，期望不解析 cuda-host、cuda-core、cuda-bindings。检验的是编译边界，不能从这个测试推断设备计算正确。

**[L19–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L19-L28)**　`scale_bare` 直接挂 `#[kernel]`，把合法输出槽写成输入两倍。重点是不能顺带生成需要 cuda_host 的 CudaKernel 实现。只测模块宏会漏掉这条裸属性宏路径。

**[L29–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L29-L43)**　`scale_in_module` 在 `#[cuda_module]` 内写三倍，覆盖原本会生成加载器和启动方法的另一入口。两个例子都先拿输出槽，调用端仍要保证输入够长。
