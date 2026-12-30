# cutile · 并行编译会不会让两次计时挤在一起？

[逐段目录](../../README.md) · [`cutile-rs/cutile/src/tune/pipeline.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs) · 选读 142 / 1,463 行 · 4 段 · 全文件 54 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

准备任务交给有上限的工作线程，评估闭包仍在协调方按就绪结果逐个调用。若评估只提交异步工作，如何界定完成仍要由计时实现负责。

[地图 02 · 调优复测](../../../map/decisions.md#step-02)　·　[L390–415](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs#L390-L415)　·　[下一处 · 决定下一项](5352-bayesian.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L390–415](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs#L390-L415)**　检查工作线程数、配置 ID 的唯一性和策略，取全局截止时间。线程数不超过配置数。时间预算涵盖整个搜索，不能给每个候选各分一份同样长的预算。

**[L416–434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs#L416-L434)**　线程拿到任务后才记录开始准备的时刻，避免把排队时间都算入本次准备阶段。队列锁只保护取任务，编译在锁外执行。

**[L561–602](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs#L561-L602)**　打开重叠后，评估前先补派任务，未完成集合暂时可以比线程数多一项。评估阶段重新建立局部时间限制，同时仍受全局控制。等待下一个结果有超时检查。

**[L627–681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs#L627-L681)**　停止派发后仍收集未完成任务的结果并标记中断。基础设施使运行不完整时不选最优。另列从未访问的下标，避免把未测误判为很慢。

</details>
