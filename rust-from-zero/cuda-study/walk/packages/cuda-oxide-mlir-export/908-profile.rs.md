# cuda-oxide-mlir-export · 设备代码为什么统一装进 kernels？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs) · 选读 69 / 473 行 · 3 段 · 全文件 25 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

导出配置先检查目标和 CuTe 语义，再把设备操作移入固定名称的 GPU 模块。后面的对象提取也依赖这个命名约定。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L135–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L135-L144)　·　[下一处 · 编译对象](../cuda-oxide-codegen/726-cutlass_compiler.rs.md)

## 选读依据

**[L135–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L135-L144)**　这份配置明确列出五种带 a 的目标拼写。架构数字相近也不会自动获得相同的支持。

**[L185–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L185-L204)**　源模块先经 CuTe 语义和 NVVM 架构检查，翻译之后再加可执行模块结构。静态验证和编译产物检查分处这条链的两端。

**[L260–298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L260-L298)**　根模块必须只有一个顶层块。提升共享全局量后，把设备操作转移到名为 `kernels` 的 GPU 模块，并将根标成容器。
