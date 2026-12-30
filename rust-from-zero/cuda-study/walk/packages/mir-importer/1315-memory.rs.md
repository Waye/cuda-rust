# mir-importer · 允许回绕的条件在哪里写入

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs) · 选读 100 / 1,702 行 · 2 段 · 全文件 25 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

`arith_offset` 和普通偏移最终使用同一种 MIR 操作。两者的分界在创建操作时显式写入的布尔属性。

[地图 04 · 指针偏移](../../../map/compiler.md#step-04)　·　[L300–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L300-L350)　·　[下一处 · 限制类型变化](../dialect-mir/964-types.rs.md)

## 选读依据

**[L300–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L300-L350)**　内建函数要求恰好两个参数，先翻译基址并要求 MIR 指针类型。结果要沿用它的元素和地址空间信息。

**[L352–400](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L352-L400)**　依次准备偏移量和写回目标。构造操作后立即执行 `set_inbounds(ctx, false)`，再插入原控制流并跳向后继。省去这一句就会继承普通偏移的更强前提。
