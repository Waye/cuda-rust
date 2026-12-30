# cuda-oxide-codegen · 显式架构和本机 GPU 的提示冲突时听谁的

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/export.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs) · 选读 90 / 998 行 · 2 段 · 全文件 44 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

显式目标必须能承载模块。自动选择才会参考本机 GPU，提示不兼容就退到满足功能要求的架构。因此编译成功仍有可能无法在本机运行。

[地图 05 · 后端选择](../../../map/compiler.md#step-05)　·　[L114–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L114-L158)　·　[下一处 · 适配 NVVM](../nvvm-transforms/1489-legalize.rs.md)

## 选读依据

**[L114–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L114-L158)**　显式架构同时接受从代码检测到的要求和生成式内建操作的要求。指定目标太低，返回选择错误，调用方能辨认成输入问题。

**[L160–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L160-L204)**　自动路径优先采用兼容设备提示，否则结合模块要求和统一架构下限。若完全无法得到具体目标则失败。[本快照的分界](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L76-L79)是计算能力编号小于 100 用 LLVM 7 方言。
