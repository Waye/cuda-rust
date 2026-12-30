# mir-lower · 源参数编号为什么会漂移

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs) · 选读 99 / 1,055 行 · 2 段 · 全文件 24 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

零大小值可以不占槽，普通切片占两个槽。传递引用属性时必须重用实际布局，把标记移到对应区间的第一个指针上。

[地图 02 · 切片与别名](../../../map/compiler.md#step-02)　·　[L471–524](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L471-L524)　·　[下一处 · 写出属性](../llvm-export/1144-function.rs.md)

## 选读依据

**[L471–524](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L471-L524)**　切片在两套 ABI 都拆开。普通结构在内核边界保持一个整体，以匹配主机的一次传参，内部函数才按内存序展开。透明标量另走专门路径。

**[L525–569](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L525-L569)**　先发出指针和 64 位长度，再放非空索引字段。后续[映射函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L413-L452)要求区间非空且首项为指针。[混排用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1700-L1728)中源编号 0、2、5、6 最终落到 0、1、4、6，无法靠固定偏移量换算。
