# qwen3_8b_cute · 压缩比和余弦这两个数字能证明什么？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs) · 选读 76 / 984 行 · 4 段 · 全文件 12 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs) · [决策实验](../../map/decisions.md)

先对齐具体创建方式和测量区间。基准从 GPU 量化生成权重，记录权重字节和预填充输出方向。仅靠这两个指标无法验证所有构造器的数值等价性。

[地图 15 · 量化尺度](../../map/decisions.md#step-15)　·　[L824–837](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L824-L837)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L824–837](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L824-L837)**　分子为点积，分母为两向量范数乘积。任一范数为零直接返回零。正的统一倍率会被约掉，且 `zip` 只处理重叠长度，需要在别处确认形状相同。

**[L846–863](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L846-L863)**　真实加载或合成 BF16 栈后都走 GPU 权重构造。两种精度分别分配缓存，同时存在于基准进程内。报告的理论存储比不等同于此时进程占用比。

**[L939–953](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L939-L953)**　解码时间包住多步前向和最终流同步。余弦比较取的是两份预填充输出，无法据此判断逐步解码误差如何累积。

**[L955–983](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L955-L983)**　报告用两份栈的大小计算压缩比，再分别换算每步耗时和吞吐量。需要非零步数和非零时间才可把这些商解释为性能指标。

</details>
