# sm100_fmha_prefill_cute · 两组线程怎样共用分数和概率的存储？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs) · 选读 207 / 900 行 · 8 段 · 全文件 12 个 Rust 函数或声明

[所属示例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/README.md) · [优化专题](../../map/optimization.md)

这里的 P 存放尚未除以行和的指数权重。分子由乘加与校正线程维护，分母由 softmax 线程维护。两边必须采用同一轮最大值，最后才能相除。

[地图 15 · 在线 softmax](../../map/optimization.md#step-15)　·　[L127–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L127-L144)　·　[下一处 · 区分信号](../packages/cute-rs/2780-sm100.rs.md)

<details>
<summary>展开关键代码与边界（8 段）</summary>

## 选读依据

**[L127–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L127-L144)**　分数槽 S 由一次乘加完成信号填满，128 个线程读完归还。概率槽 P 的方向相反。统计槽要等 32 个乘加线程和 128 个 softmax 线程共 160 次到达，另外两道屏障专管重叠列的交接。

**[L565–588](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L565-L588)**　每四个 warp 处理 128 行。按相对列号算，S0 用 0 至 127，S1 用 128 至 255。P0 用 160 至 223，P1 用 32 至 95，恰好分别落在另一组的分数区内。第二组先单独等一次初始读取。

**[L590–630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L590-L630)**　尾块或因果边界用带等待的整块读取，再把越界键或未来键改成负无穷，避免它们进入分母。常规块分四次读取，交接信号放在最后一组寄存器求最大值之前。这里要区分结束存储访问与结束算术。

**[L643–674](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L643-L674)**　保存新旧最大值。令 a 为按新最大值重新缩放旧权重的倍数。两路各以旧分母乘 a 再乘 0.5 起步。两个系数作用不同，即使最大值不变、a 等于 1，也要平分。

**[L679–714](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L679-L714)**　指数值按两列一组参与 FP32 求和，同时转换为打包的 FP16 权重。最后补齐两个延迟转换的字，合并两路分母。写 P 前既等对方的读取信号，又等本组旧 P 槽可用。

**[L718–729](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L718-L729)**　第一组在循环后多发一次交接，配对第二组开头多等的一次。最后统计槽传递的两个数改为行和与最大值。工作项按物理网格宽度推进，交接计数保留到下一项。

**[L751–784](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L751-L784)**　校正线程等到统计和上一轮 PV 输出都可读。若整个 warp 的最大值都未改变，可以跳过缩放。否则把旧输出乘以 a，分段写回后等待存储完成，再将累加槽交还乘加线程。

**[L798–807](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L798-L807)**　最后一轮取行和的倒数，作为输出归一化因子。分子和分母分别存放，到这时才汇合。归一化路径与循环中的历史校正使用不同的系数。

</details>
