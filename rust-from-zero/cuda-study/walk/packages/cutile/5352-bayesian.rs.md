# cutile · 还没测完的配置怎样影响下一次选择？

[逐段目录](../../README.md) · [`cutile-rs/cutile/src/tune/pipeline/bayesian.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs) · 选读 100 / 373 行 · 4 段 · 全文件 8 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

策略把当前预测均值暂时填入等待中的位置，降低相似位置的探索吸引力。这个临时值不会直接进入已测最优记录。

[地图 02 · 调优复测](../../../map/decisions.md#step-02)　·　[L153–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs#L153-L181)　·　[下一处 · 控制误差](5354-gp.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L153–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs#L153-L181)**　取有限正耗时的对数，先扣除逐配置的先验，再扣除整体偏移。拟合的是剩余差异。零毫秒不能直接取对数，缺少有效值时中心用零。

**[L184–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs#L184-L209)**　用有效观测的后验均值估计当前最好，再给未完成项和部分失败项补入预测均值，重建用于提议的后验。这里没有给编译超时强行赋一个极大运行时间。

**[L210–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs#L210-L219)**　逐候选计算期望改进，耗时越小越好。分数需要有限，截止时间也能提前打断打分。

**[L234–268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs#L234-L268)**　验证 ID 与下标对应，排除已测和在途项。优先尝试用户安排的初始配置。数值失败且仍有时间才退回随机选择，到期就直接停止。

</details>
