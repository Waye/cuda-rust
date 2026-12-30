# tests · 文件名和测试说明足以判断测了哪种 FP8 吗？

[逐段目录](../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs) · 选读 125 / 267 行 · 4 段 · 全文件 5 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs) · [决策实验](../../map/decisions.md)

该集成测试明确构造 UE8M0 张量。改成 E4M3 时，必须同时替换构造器和期待的窄向量类型，才能精确对照模型所用格式。

[地图 16 · 点积导出](../../map/decisions.md#step-16)　·　[L89–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L89-L122)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L89–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L89-L122)**　第一侧用 E2M1 与 UE8M0 构造关联视图，两者共享相同的运行时行数与 K 操作数。输入的地址、长度却各自保留。

**[L160–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L160-L199)**　第二侧也构造 UE8M0，角色换为 Nkl，再选行、选块并从声明过对齐的地址加载。两边需要同时更换尺度格式。

**[L201–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L201-L221)**　两个片段与传入的初始累积值组成一次点积，直接将它返回。这里方便隔离点积本身，外层模型的缩放不会混进来。

**[L238–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L238-L267)**　原测试断言窄类型、六次加载和六次浮点扩展，以及浮点操作数目。相同计数还可能掩盖索引错误。附带脚本另核对每一组的尺度来源与加法依赖。

</details>
