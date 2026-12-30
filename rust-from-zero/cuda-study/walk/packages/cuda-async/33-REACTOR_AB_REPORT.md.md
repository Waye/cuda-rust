# cuda-async · 如何解释唤醒策略的 A/B 报告

[逐段目录](../../README.md) · [`cuda-async/REACTOR_AB_REPORT.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md) · 91 行 · 8 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

比较唤醒策略时先固定负载和空闲策略。这里的数字测的是槽表开销，不能直接推算内核提速。　[L30–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L30-L47)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L1-L10)**　报告把讨论落实到 [真实槽位表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L1-L22) 的忽略测试。命令显式启用 release 和 ignored。发布路径、扫描路径参与测量，设备完成由测试模拟。标题里的验证工具是上游的描述，本地复测范围见实验笔记。

**[L11–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L11-L24)**　两个因子必须交叉。提交方可以每次 unpark 或只在空表转活跃时唤醒。扫描方可以空闲时 park 或一直扫。作者说明了历史变化，最初的计数器在测试中，采纳后表内部也有计数器。重新测量时需考虑两者共存的开销。

**[L25–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L25-L29)**　每种调度跑连续提交和周期性 yield 两类负载，每次 8×150,000 次注册。L28 写明三轮取最快。对照 [选择循环](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L641-L650)，判断结果的依据是最大吞吐的整个样本，含它自己的唤醒数与扫描数。

**[L30–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L30-L47)**　只在相同负载和同一空闲策略内比较唤醒。原报告饱和 park 组从 5.43 到 7.52 Mops/s，间歇 park 组从 6.84 到 9.52。换成热扫描，饱和从 6.72 到 7.08，收益随另一维的选择改变。

**[L48–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L48-L57)**　作者提出共享 Parker 的缓存行争用能解释大量 unpark 的代价。表里能直接看到的是请求次数下降和吞吐差异，无法从这三个计数器单独确定缓存一致性流量。想验证因果，需要单独观测竞争或换成分片唤醒。

**[L58–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L58-L71)**　报告中只在空转活跃时唤醒的两组都更适合 park。扫描轮数反映额外工作，无法直接折算为能耗。GPU 真实完成率、工作线程数和平台调度都会改变盈亏点。报告关于延迟的判断还需要等待时间分布来验证。

**[L72–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L72-L82)**　最终策略把计数递增排在发布位之前，避免扫描方先看见可收割的槽再从零递减。此处区分安全性和收益，前者能用受控交错找反例，后者要靠测量。单次注册依然会唤醒。

**[L83–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/REACTOR_AB_REPORT.md#L83-L91)**　流级完成计数与前缀收割要重做数据结构。自适应自旋调整扫描和 poll 的等待预算。两者均未进入该矩阵，不从四组结果外推。

</details>
