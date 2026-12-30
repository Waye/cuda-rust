# lowering_test · 共享地址已经是 32 位时还要转成指针吗？

[逐段目录](../README.md) · [`cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs) · 选读 132 / 1,296 行 · 5 段 · 全文件 19 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs) · [决策实验](../../map/decisions.md)

这里单独对照经典 NVVM 方言的两种降低方式。与 CuTe 导出共用设备指令语义，进入后端的中间表示不同。

[地图 20 · 片段顺序](../../map/decisions.md#step-20)　·　[L755–783](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs#L755-L783)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L755–783](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs#L755-L783)**　libNVVM 的指针路径只在共享空间取整数地址。输入为通用指针时先转到共享空间，同时排除混入类型化调用。

**[L803–827](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs#L803-L827)**　核对六种指令的确切模板、约束和汇聚属性。导出的汇编保留内存副作用，参与条件比逐线程异步复制更强。

**[L832–853](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs#L832-L853)**　单独构造原生 u32 共享地址的四矩阵加载，使测试能看出前面是否多做了指针往返。

**[L886–909](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs#L886-L909)**　类型化 LLVM 调用在边界需要一次整数转共享指针，内联 PTX 直接用整数地址。两条都无须先转成指针再取回整数。

**[L1265–1296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/matrix_memory.rs#L1265-L1296)**　构造只加载一个矩阵却返回两个结果的操作，降级必须拒绝。验证结果个数与验证片段内部次序需要不同的测试。

</details>
