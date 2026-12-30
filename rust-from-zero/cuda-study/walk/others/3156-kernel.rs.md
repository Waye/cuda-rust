# fmha_prefill_sm120a_cute · 三块共享存储怎样同时容纳 Q、K、V 和最终输出？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs) · 选读 251 / 436 行 · 11 段 · 全文件 14 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs) · [决策实验](../../map/decisions.md)

先使 Q 常驻，交错使用 K 与 V。每轮最后一次读取 K 后才能覆盖 K，下一轮开始前保证上轮的 V 已用完。收尾复用 Q 存输出。

[地图 21 · 预填充时序](../../map/decisions.md#step-21)　·　[L24–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L24-L50)　·　[下一处 · 区分等待范围](../packages/cute-rs/2749-arch.rs.md)

<details>
<summary>展开关键代码与边界（11 段）</summary>

## 选读依据

**[L24–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L24-L50)**　每个 64×64 的 FP16 矩阵占 8192 字节。线程布局和每线程八元素的值布局合成 16 字节复制，Q、K、V 共 24576 字节。

**[L76–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L76-L99)**　每一步在归约维上取 16 项，一对 B 片段分给两次矩阵乘。分数算完后把相邻的两个累积片段转换成一个 A 片段，概率留在寄存器里。

**[L135–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L135-L170)**　只有因果计算的首块检查局部列是否大于局部行。最大值先跨四线程归约，再与历史值合并。用两次最大值的差同时调整旧分母与输出，不能只修其中一个。

**[L179–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L179-L192)**　同一行的四份局部分母到最后才合并，归一化后把累加片段写回共享区。分母为零或 NaN 时这里用 1 作比例，不能当成对所有非法输入的保证。

**[L208–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L208-L235)**　Q 按原矩阵的实际行界复制。K 和 V 切出完整 64 行视图，依赖主机保证 KV 长度是 64 的倍数。参数校验与这里的指针计算必须一起看。

**[L243–262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L243-L262)**　K 按归约维连续的 B 对读取，V 按普通 B 对读取。两者的窗口坐标顺序不同，下一步却都能按相邻寄存器喂给矩阵乘。

**[L298–315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L298-L315)**　等本线程已提交的组完成，再让 128 个线程会合。开始搬 V 后用 Q 与 K 计算分数。第二次会合既确保 V 就绪，也让所有线程结束对当前 K 的读取。

**[L316–328](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L316-L328)**　还有更早的键块时先把它搬进 K，再做当前分数的 softmax 和概率乘 V。下一轮开头的屏障要同时保护新 K 的读取和旧 V 的回收。

**[L339–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L339-L365)**　启动契约固定线程块、共享区大小和对齐。块号拆成查询块与头号，序列方向的行距为头数乘 64。每个头单独计算。

**[L391–419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L391-L419)**　因果模式从查询所属块开始，非因果模式从最后一个 KV 块开始。初始 Q 和 K 一起提交，第一步单独特化，后续循环逐块倒数到 0。

**[L420–434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L420-L434)**　这时所有 Q 的矩阵读取已经完成。先用 Q 的空间落下输出片段，再让全块会合，最后按连续复制布局写回，输出端再次给出实际行界。

</details>
