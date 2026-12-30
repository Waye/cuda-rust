# cuda-oxide-mlir-export · 导出的 K64 点积会插入隐含的倍率吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs) · 选读 178 / 1,316 行 · 6 段 · 全文件 39 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

两侧各取两份数据和一份尺度。按每组 16 个数显式发出三次乘法与一次加法，累积值按固定次序串联。这里能看见数值单位如何穿过导出端。

[地图 16 · 点积导出](../../../map/decisions.md#step-16)　·　[L314–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L314-L337)　·　[下一处 · 复查测试格式](../../others/921-cute_gemv.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L314–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L314-L337)**　从原始视图追到尺度格式。E4M3 选择专门的窄加载，其余走 UE8M0 分支。上游必须先排除未知格式，不能依赖这次分支兜底。

**[L739–753](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L739-L753)**　FP4 数据与 E4M3 尺度先扩到 f16，UE8M0 尺度先扩到 bf16。指针的具体元素类型决定如何解释原始存储。

**[L780–823](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L780-L823)**　在声明的对齐和长度下构造视图，先加载窄向量，再发出设备端浮点扩展，最后得到 f32 向量。加载次数不能直接对应标量乘法次数。

**[L834–851](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L834-L851)**　从每个片段中抽取位置 0、1 的两个值向量和位置 2 的尺度向量。尺度向量独立存在，选取第二个值向量不应重置尺度分组。

**[L853–886](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L853-L886)**　外层四组，内层每组 16 项。按整块编号除 32 选半段，余数选段内位置。每组只需提取一份矩阵尺度和一份向量尺度。

**[L887–929](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/gemv.rs#L887-L929)**　依次乘矩阵尺度、向量值和向量尺度，再加到上一次累积值。末项直接把结果交给调用方，当前展开没有增加模型特定的常量补偿。

</details>
