# cuda-device · 从 PTX 一侧如何单独验证四个寄存器？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/wmma.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wmma.rs) · 选读 53 / 491 行 · 3 段 · 全文件 17 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

底层接口显式区分普通与转置读取。这里拿它作为指令语义的对照，CuTe 导出路径直接构造 MLIR 操作。

[地图 20 · 片段顺序](../../../map/decisions.md#step-20)　·　[L104–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wmma.rs#L104-L121)　·　[下一处 · 分辨降低路径](../../others/1458-matrix_memory.rs.md)

## 选读依据

**[L104–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wmma.rs#L104-L121)**　普通四矩阵加载要求整个 warp 参与，32 条线程各提供有效、按 16 字节对齐的行地址。同步和有效存储由调用方保证。

**[L123–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wmma.rs#L123-L136)**　转置版本改变指令修饰符，结果类型仍是四个字。仅凭数组类型无法判断原来用的是哪一种加载。

**[L187–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wmma.rs#L187-L207)**　也可以传已经得到的 32 位共享地址。其作用域和单位要正确，不能拿全局地址的低 32 位代替。
