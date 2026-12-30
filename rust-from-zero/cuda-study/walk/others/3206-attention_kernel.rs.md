# rope_cache_cute · 为什么每个头每片要留 130 个 f32？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs) · 选读 126 / 392 行 · 5 段 · 全文件 7 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs) · [决策实验](../../map/decisions.md)

每片留下原始最大分数、平移指数的总和与 128 个加权分量。合并时用同一个系数调整该片分母和所有分量，最后统一除一次。

[地图 12 · 注意力合并](../../map/decisions.md#step-12)　·　[L159–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs#L159-L179)　·　[下一处 · 构建独立参照](3207-attention_reference.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L159–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs#L159-L179)**　把线性工作号按片、头、查询行逐层还原。片数取决于键总数，因果可见范围却随行变化，某些早期行会拿到完全不可见的片。

**[L185–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs#L185-L202)**　空片明确写零向量、负无穷最大值和零分母再退出。这样复用临时区时不会误读上一行或上一轮的结果。

**[L271–296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs#L271-L296)**　只有落在可见前缀内的线程产生非零概率。先按 warp 算和，屏障后用同一组权重累加值向量。这里的概率还没有除以总和。

**[L300–318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs#L300-L318)**　四份 warp 分子归并后写入状态的第三个位置起，开头的两个数由单个线程写入。合并端要按相同顺序解读。

**[L349–390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/rope_cache_cute/src/attention_kernel.rs#L349-L390)**　第一遍忽略零分母片，找到共同最大值。第二遍把局部最大值差乘指数尺度，按同一比例缩放分母与分子。零分母有保护路径，正常结果转回 BF16。

</details>
