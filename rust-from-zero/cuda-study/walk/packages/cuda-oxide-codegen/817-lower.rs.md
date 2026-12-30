# cuda-oxide-codegen · 外部实现还没来，为什么已经要登记签名？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs) · 选读 67 / 198 行 · 3 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

降低调用时需要知道每个形参属于哪个地址空间。先插入没有函数体的 LLVM 声明，就能在设备链接之前核对实参。

[地图 18 · 跨模块链接](../../../map/optimization.md#step-18)　·　[L57–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L57-L67)　·　[下一处 · 解析调用](../mir-lower/1404-call.rs.md)

## 选读依据

**[L57–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L57-L67)**　这里区分方言模块里的声明和最后输出的 LLVM 文本。前者供类型验证与调用降级使用，后者还要写出具体的 ABI 属性。

**[L87–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L87-L124)**　先收集模块里已有的函数。碰到同名声明时，核对结果、实参类型序列以及是否可变参数。完全匹配才复用，避免让链接器面对自相矛盾的调用。

**[L126–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L126-L143)**　使用实际导出名创建只有签名的函数，放在模块前端。MIR 里专门供收集器识别的保留前缀必须和最终声明分开。
