# cutile · 需要什么证据才能替换正在使用的配置？

[逐段目录](../../README.md) · [`cutile-rs/cutile/src/tune/pipeline/confirmation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs) · 选读 182 / 978 行 · 5 段 · 全文件 28 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

每个入围者都与当前配置重新配对。所有轮次都要给出足够稳定的改善，最后用表现最差一轮的中位数选出胜者。

[地图 02 · 调优复测](../../../map/decisions.md#step-02)　·　[L126–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L126-L163)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L126–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L126-L163)**　两列样本必须等长、数量足够且全为正有限值。先逐对算 `1 − 候选 / 基线`，再排序和线性插值。分别取两列中位数再相除会丢掉配对关系。

**[L197–232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L197-L232)**　先从总体剩余时间切出初筛份额。输出默认保留现用项，初筛不完整时附上故障直接返回。调用方可以区分没有证据与确实没有改善。

**[L249–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L249-L259)**　排除基线自身，对带分数的配置按耗时和下标排序并截取前几名。先前观察只买到复测资格，不能替代后面的实测。

**[L262–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L262-L319)**　奇偶轮改变遍历方向。每一对比较结束还要复查控制信号。合格标志持续取逻辑与，最差轮次的中位数只会降低。一个早期失败不能由后来的一次快测抵消。

**[L327–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L327-L365)**　只排除个别候选的错误与终止整个比较的错误分开处理。最终筛掉不完整或未逐轮过线者，再在剩余者中取最差轮次表现最高的一项。

</details>
