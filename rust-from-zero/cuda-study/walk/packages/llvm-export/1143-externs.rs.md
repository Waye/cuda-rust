# llvm-export · 用了不透明指针，还需要记录元素类型吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/llvm-export/src/export/externs.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/externs.rs) · 选读 61 / 335 行 · 3 段 · 全文件 18 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

旧版 LLVM 文本需要写出所指类型。现代方言使用 ptr，地址空间仍是签名的一部分。窄整数还要保留调用边界的扩展方式。

[地图 18 · 跨模块链接](../../../map/optimization.md#step-18)　·　[L10–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/externs.rs#L10-L32)　·　[下一处 · 交付中间码](../cargo-oxide/181-ltoir.rs.md)

## 选读依据

**[L10–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/externs.rs#L10-L32)**　结构化描述另外保存了指针目标和地址空间。区分普通整数、有符号扩展整数和无符号扩展整数，避免只剩位宽时丢失边界信息。

**[L138–159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/externs.rs#L138-L159)**　指向 void 的形式会被拒绝。旧路径递归写目标类型和星号，现代路径写 ptr。若地址空间非零，两条路径都要显式写出该空间。

**[L183–198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/externs.rs#L183-L198)**　signext 和 zeroext 作为参数属性附在原来的窄类型后面。传入 i8 时类型仍是 i8，不能提前把公开签名统一改成 i32。
