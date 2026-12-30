# fmha_prefill_sm120a_cute · 怎样比较同样的形状和遮罩，避免测到不同的任务？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs) · 选读 144 / 400 行 · 6 段 · 全文件 13 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs) · [决策实验](../../map/decisions.md)

先选单独运行或双实现比较，再区分因果特化与形状特化。要同时检查输出、重复性和耗时。

[地图 21 · 预填充时序](../../map/decisions.md#step-21)　·　[L137–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L137-L150)　·　[下一处 · 还原交错时序](3156-kernel.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L137–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L137-L150)**　静态形状和全组合模式要求两条序列都长 1024，头数为 8。放大输入只接受 1、4、16，方便跨实现复现数值压力。

**[L156–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L156-L191)**　默认交给比较进程，单独运行才直接调用 Rust 路径。因果开关进常量泛型，运行时形状则用三项零作为标记。

**[L197–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L197-L221)**　在主机先算参考值，再检查设备、装载内核和分配张量。输出以 NaN 填充。每头按查询长度向上取整分配线程块，准备阶段还记录寄存器数。

**[L239–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L239-L254)**　首次执行逐项检验，重新填入 NaN 后再运行一次，还要逐位一致。这样可以发现只在第一次写满、第二次复用旧值的情况。

**[L259–288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L259-L288)**　每对同流事件只包围一次执行。读取样本前等待结束事件，计时后再比对结果。该口径与把多次发射包在同一对事件里的均摊耗时不同。

**[L296–318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/runner.rs#L296-L318)**　报告保存原始时长、输入输出摘要、误差和发射信息。没有样本时中位数为空，不能把仅验证模式解释成耗时为零。

</details>
