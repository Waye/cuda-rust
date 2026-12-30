# cutile-ir · 写入器从哪里知道要不要写结果数？

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/bytecode/opcode.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/opcode.rs) · 选读 54 / 388 行 · 2 段 · 全文件 5 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

操作码表一边定义预览操作和版本要求，一边区分固定结果数量与需要在字节流中说明数量的操作。

[地图 12 · 字节码验证](../../../map/optimization.md#step-12)　·　[L248–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/opcode.rs#L248-L263)　·　[下一处 · 查实际字节](5254-op_writer.rs.md)

## 选读依据

**[L248–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/opcode.rs#L248-L263)**　这份表把 PreviewCall 标作预览操作，最低版本从公共特性表取得。操作数类型和非默认属性仍可能提高要求。

**[L265–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/opcode.rs#L265-L302)**　Print、Return 和 PreviewCall 等返回空的固定数量标记，表示读端需要从字节流读数量。Assert 等返回确定的零。两种表示不能互换。
