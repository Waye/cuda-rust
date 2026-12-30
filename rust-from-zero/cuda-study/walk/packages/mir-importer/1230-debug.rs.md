# mir-importer · 显式设备断言能携带哪些信息？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs) · 选读 91 / 230 行 · 3 段 · 全文件 2 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

设备的断言失败调用有单独的五参数接口。普通的条件陷阱只需一个布尔值，两者的调试信息不能混为一谈。

[地图 17 · 保留断言](../../../map/optimization.md#step-17)　·　[L37–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs#L37-L65)　·　[下一处 · 截断后继](../mir-lower/1373-debug.rs.md)

## 选读依据

**[L37–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs#L37-L65)**　按顺序传消息、文件名、行号、函数或模块上下文和字符大小。三处字符串参数要求以零结尾。参数数量有误会在翻译前被拒绝。

**[L68–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs#L68-L101)**　按源顺序翻译实参，准备目标写入位置，再插入带源码位置的失败操作。实参求值的先后关系仍会保留。

**[L103–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs#L103-L130)**　Rust 占位函数的返回类型是单元。导入器暂时构造空元组和后继边，以便维持合法的调用形状。这里的边不能用来推断设备运行时会返回。
