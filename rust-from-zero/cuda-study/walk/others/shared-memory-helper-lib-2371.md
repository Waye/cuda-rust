# 跨包共享内存 · 只改变辅助函数的边界

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs) · 57 行 · 5 段 · 1 个 Rust 函数或声明

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L1-L12)**　导出宏 `shared_probe_body!`，使直接调用、本地辅助和依赖辅助三种探针使用同一组操作。控制变量是函数体位置与内联政策。

**[L13–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L13-L17)**　固定参数类型。调用者提供 2048 字节、1024 对齐的共享内存与每个 CTA 的单个参与线程。屏障固定在 1024 字节偏移，数据位于前半段一个已初始化的八字节位置。

**[L18–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L18-L25)**　`mbarrier_init` 配置一次到达，块同步后先试等相位 0。仅在未完成时贡献到达。若初始检查已成功，后续以不同返回码区分这项异常。

**[L26–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L26-L43)**　最多尝试 1024 次。预期等待后成功为 1，先前已完成为 2，仍未完成为 0。有限轮询避免错误测试无限等待。屏障失效后再经 volatile 做回绕乘三和异或，让调用方同时观察控制与数据通路。

**[L44–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L44-L57)**　`cross_crate_probe` 的 unsafe 条件明示有效期、无重叠、偏移对齐与参与约束。强制内联、启发式内联、默认禁止内联三种构建能检查共享地址空间与对齐跨函数后是否保真。
