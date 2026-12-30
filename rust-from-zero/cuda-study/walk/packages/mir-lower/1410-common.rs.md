# mir-lower · 优化后怎样知道一个栈槽来自哪个 Rust 变量？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs) · 选读 38 / 189 行 · 2 段 · 全文件 8 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先在编译器内部保留来源，再由文本导出器选择可识别的 SSA 名称。来源、对齐和最终占用各有各的证据。

[地图 06 · 局部数组代价](../../../map/decisions.md#step-06)　·　[L151–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs#L151-L165)　·　[下一处 · 读诊断](../cuda-oxide-codegen/816-local_memory_diagnostic.rs.md)

## 选读依据

**[L151–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs#L151-L165)**　只有 MIR 节点已带来源，才把它复制给 LLVM 方言的节点。没有来源的编译器临时量不会凭空获得 Rust 变量名。不能假定任意自定义元数据都会被优化器保留。

**[L167–189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs#L167-L189)**　另一条查询从指针定义操作取得已经证明的地址对齐，缺少定义或记录就返回未知。能认出一个临时量的名字，不能帮助它证明更强对齐。
