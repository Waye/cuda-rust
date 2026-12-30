# cuda-oxide-mlir-export · 两个 CTA 合作是否意味着广播？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs) · 选读 36 / 105 行 · 2 段 · 全文件 1 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

普通双 CTA 加载让每个 CTA 填自己的共享块，完成信号送到组内编号 0 的屏障。目的数据和通知对象要分开追踪。

[地图 14 · 注意力布局](../../../map/optimization.md#step-14)　·　[L65–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs#L65-L81)　·　[下一处 · 换地址单位](870-sm100_attention.rs.md)

## 选读依据

**[L65–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs#L65-L81)**　先构造张量图指针和共享数据指针。写出操作直接接受这两个指针和三个坐标，没有加载时的接收屏障。

**[L83–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs#L83-L101)**　单 CTA 使用本地屏障。双 CTA 用 mapa 定位到编号 0，再将屏障送给加载操作。三个坐标保留，组大小写入属性，最后几个可选操作数组为空，未给出广播掩码。
