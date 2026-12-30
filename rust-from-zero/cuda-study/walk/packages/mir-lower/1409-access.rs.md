# mir-lower · 为什么要从结果取元素类型

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs) · 选读 53 / 316 行 · 2 段 · 全文件 5 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

只改变种类的转换可能直接转发原值，使操作数的历史类型断开。此时结果还保留 MIR 指针类型，正好能用来计算步长。

[地图 04 · 指针偏移](../../../map/compiler.md#step-04)　·　[L264–299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L264-L299)　·　[下一处 · 核对 LLVM](../llvm-export/1151-ops.rs.md)

## 选读依据

**[L264–299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L264-L299)**　先要求基址和偏移两个操作数，再从结果拿所指类型并转换。缺少类型就报错。退回 i8 会让 i32 的偏移从每步四字节变成每步一字节。

**[L300–316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L300-L316)**　将标记原样映射为 `INBOUNDS` 或空集合，传入原整数索引。[两项对照测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/access.rs#L405-L475)分别检查 i32 步长与普通标记、允许回绕时的空标记。
