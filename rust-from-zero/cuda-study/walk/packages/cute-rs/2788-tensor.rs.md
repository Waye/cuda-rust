# cute-rs · 同样是四个尺度字节，能直接替换存储吗？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/tensor.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/tensor.rs) · 选读 75 / 272 行 · 3 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

规范布局与稠密布局都可以表示每 16 项一个尺度。相同的字节数或尺度类型并不保证逻辑坐标到物理偏移一致。

[地图 15 · 量化尺度](../../../map/decisions.md#step-15)　·　[L172–193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/tensor.rs#L172-L193)　·　[下一处 · 算出两路地址](2783-__compiler.rs.md)

## 选读依据

**[L172–193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/tensor.rs#L172-L193)**　规范的 E2M1、E4M3 组合把两份字节切片与逻辑行、K 一起传给编译器。完整块数按每块四组、每组 16 计算，余数不产生额外块。

**[L195–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/tensor.rs#L195-L224)**　另一张量使用 f16 大小的容器装四个四位值，尺度却按行稠密存放。容器的 Rust 类型不能拿来判断元素做的是哪种浮点运算。

**[L249–271](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/tensor.rs#L249-L271)**　批量复制把四个尺度看成一个 u32，逐个加载时则显式按低字节到高字节拼接。两边需要约定相同的顺序，宽加载另外依赖地址对齐。
