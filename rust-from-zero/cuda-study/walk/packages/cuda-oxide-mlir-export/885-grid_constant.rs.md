# cuda-oxide-mlir-export · 如何让 LLVM 指针表达按值参数？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs) · 选读 131 / 155 行 · 3 段 · 全文件 2 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

导出器为指针附上 byval 字节数组、显式对齐和 grid_constant 标记。仅保留字节数组会把它的自然对齐误当成描述符的对齐。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L22–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs#L22-L54)　·　[下一处 · 封装模块](908-profile.rs.md)

## 选读依据

**[L22–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs#L22-L54)**　`llvm.byval` 决定传入多少字节，`llvm.align` 保留 Rust 布局的对齐，`nvvm.grid_constant` 标明网格内共用的只读参数。

**[L57–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs#L57-L96)**　属性下标引用切片展平前的 Rust 参数。先检查索引格式及边界，再要求函数是内核入口。

**[L97–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs#L97-L154)**　类型与对齐元数据必须成对。检查只读通用指针、目标类型一致、非零二次幂对齐和实际可确定的非零大小，避免把不完整标记当普通指针。
