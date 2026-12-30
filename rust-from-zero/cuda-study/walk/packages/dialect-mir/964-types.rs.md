# dialect-mir · 可写的裸指针能自动变成独占引用吗

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/types.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs) · 选读 65 / 2,477 行 · 2 段 · 全文件 120 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

`*mut T` 与 `&mut T` 都能表示可变地址。保留来源种类可以区分它们，给 LLVM 增加别名保证仍需要独立证据。

[地图 04 · 指针偏移](../../../map/compiler.md#step-04)　·　[L190–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L190-L219)　·　[下一处 · 核对偏移](959-memory.rs.md)

## 选读依据

**[L190–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L190-L219)**　分别表示共享引用、独占引用、两类裸指针和 `Erased`。编译器生成的临时存储可以可写，却并无源级独占借用。

**[L240–274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L240-L274)**　一般性改写只能保留原种类或退到 `Erased`。已擦除的类别无法靠相同可变性恢复。[内核参数的另一道检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L546-L591)还要单独查询 rustc 的 ABI 属性。
