# cuda-oxide-codegen · 哪种模块需要第二轮 mem2reg

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs) · 选读 99 / 1,039 行 · 3 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

把内存槽提升为单赋值形式（SSA）后，读操作可以直接使用沿当前路径传来的值。高层 CuTe 模块多做一轮，处理第一轮才显露出来的内层槽。

[地图 03 · 消除局部槽](../../../map/compiler.md#step-03)　·　[L79–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L122)　·　[下一处 · 证明只读](../mir-transforms/1474-scalarize_borrowed_aggregate_reads.rs.md)

## 选读依据

**[L79–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L122)**　先记住模块是否有高层 CuTe 操作。完整变量调试下拒绝可选优化、依赖提升的高层 CuTe 和验证内核。仍有一个例外，含 WGMMA 矩阵乘加的模块可以单独跑一轮提升。

**[L154–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L154-L175)**　先把已证明只读的字段访问改为从值取元素，让取地址的中间步骤不再妨碍提升。改写后和提升后分别验证模块，便于定位哪一步破坏了约束。

**[L229–261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L229-L261)**　在高层 CuTe 路径上，先删去只改变指针种类且用途受限的转换，再跑一次提升。[双层槽测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L726-L821)用外层存内层地址，最后断言两个槽都消失。普通模块不承担这次额外遍历。
