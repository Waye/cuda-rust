# cuda-macros · 设备端收引用，主机侧究竟传什么？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs) · 选读 30 / 1,721 行 · 2 段 · 全文件 68 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

用宏展开测试追踪一份 TensorMap。启动器的形参是描述符值，旁边的输出参数仍是设备指针。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L45–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs#L45-L63)　·　[下一处 · 保留布局](../cuda-oxide-mlir-export/885-grid_constant.rs.md)

## 选读依据

**[L45–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs#L45-L63)**　样例在设备签名写 `&TensorMap`，生成的主机函数接收 `TensorMap`，并交给单值参数打包路径。描述符只占一个逻辑参数位。

**[L64–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs#L64-L74)**　生成的签名记录目标类型自己的大小和对齐。此处只核对宏是否使用这两个查询，64 字节对齐来自后面的专门布局样例。
