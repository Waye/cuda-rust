# cuda-oxide-codegen · CUTLASS 编译成功能直接交给驱动吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs) · 选读 50 / 895 行 · 2 段 · 全文件 35 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

编译接口返回带设备镜像的主机对象。只有提取并检查内嵌设备代码之后才能发布 cubin。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L343–368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs#L343-L368)　·　[下一处 · 核对镜像](725-cutlass_backend.rs.md)

## 选读依据

**[L343–368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs#L343-L368)**　检查输入和流水线字符串，设置目标、外部模块参数传递方式和预编译 MLIR 流水线。空流水线或内嵌 NUL 会在调用前失败。

**[L395–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs#L395-L418)**　检查产物确为 Object、函数元数据数为零以及 ELF 文件头。这里的零指外层产物接口，设备入口仍需从内层镜像查找。
