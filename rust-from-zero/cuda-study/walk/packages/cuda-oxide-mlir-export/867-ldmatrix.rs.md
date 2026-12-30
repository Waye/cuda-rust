# cuda-oxide-mlir-export · 在何处让右上子矩阵比左下子矩阵先进入寄存器？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs) · 选读 203 / 290 行 · 6 段 · 全文件 3 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

每八个线程给一块 8×8 子矩阵提供行地址。交换选行半区和列半区的计算次序即可，读取底层仍是四矩阵指令。

[地图 20 · 片段顺序](../../../map/decisions.md#step-20)　·　[L30–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L30-L69)　·　[下一处 · 对照底层接口](../cuda-device/285-wmma.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L30–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L30-L69)**　收窄索引需要逐项限制布局大小、非负偏移、步长乘积和重排掩码。只看最终偏移可能漏掉中间溢出。

**[L85–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L85-L141)**　进一步拆成窗口基址与局部偏移前，在静态规模限制内遍历合法窗口和线程。检查位无交叠且与原映射完全相等，任一步失败就放弃分拆。

**[L152–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L152-L174)**　角色决定字数、列宽和转置。A 与 K 主序 B 对都是四字、不转置，区别在后面的地址计算。

**[L204–225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L204-L225)**　对线程 8，普通路径提供局部第 8 行第 0 列，K 主序提供第 0 行第 8 列。线程 16 则刚好反过来。提供地址的线程和收到某个字的线程要分开推导。

**[L226–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L226-L255)**　拆分成功时把窗口高位保留为加法，低位与线程局部重排结果做异或。否则按完整坐标计算，指针加法仍以 64 位字节偏移执行。

**[L257–287](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L257-L287)**　发出 `nvvm.ldmatrix`，把聚合结果按索引拆成顺序的 32 位存储。此处不会再为 K 主序交换一次。

</details>
