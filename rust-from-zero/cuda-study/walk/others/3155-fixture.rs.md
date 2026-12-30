# fmha_prefill_sm120a_cute · 怎样让错误的遮罩和历史缩放都能被发现？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs) · 选读 114 / 338 行 · 5 段 · 全文件 14 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs) · [决策实验](../../map/decisions.md)

主机直接按整行求稳定 softmax，避免照抄设备的分块与重排。把长度从 64 扩到 128 才能检验跨块状态。

[地图 21 · 预填充时序](../../map/decisions.md#step-21)　·　[L39–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L39-L60)　·　[下一处 · 核对比较入口](3154-comparison.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L39–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L39-L60)**　查询长度允许 1 或 64 的倍数，KV 必须是 64 的倍数，因果模式另要求两者相同。检查乘积确保总元素数适合 32 位索引。

**[L94–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L94-L109)**　Q、K 可按同一倍率放大，V 保持原值。零查询让可见键均分权重，适合核对掩码和行布局，另需非零查询测试动态重标度。

**[L124–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L124-L150)**　把输入转为双精度，逐头逐行计算。因果模式按全局行号直接截断到当前键，和设备从对角块倒序遍历形成独立对照。

**[L151–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L151-L168)**　整行先减去最大分数再求指数，集中算出分母、分子并相除。这个参考不依赖中间概率的半精度舍入顺序。

**[L182–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L182-L212)**　长度必须匹配且非空。每个值和参考都要有限，误差不能超过绝对容限加相对项。最大误差与最大容限比可能来自不同位置。

</details>
