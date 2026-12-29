# cuda-oxide-mlir-export · 为什么布局属性可以被丢弃

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs) · 30 行 · 3 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs#L1-L21)**　全文件把复制与矩阵读取的注册集中到 register_cute_attention_pack。先区分通用翻译框架能直接传递的属性与此处要主动消费的布局信息。

**[L22–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs#L22-L26)**　对组合布局、atom、整除性、普通布局和矩阵角色注册 DropAttribute。原始操作仍可供 [CopyTranslation 读取](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L63)。去掉的是目标 IR 中的原属性表示，含义已经进入验证与求址。

**[L27–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs#L27-L30)**　分别登记 CuteCopyG2SOp 和 CuteLdmatrixOp 的翻译器。每次注册使用问号立刻传播错误，避免上层把缺项的配置当成成功。
