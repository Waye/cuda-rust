# 四个模型示例里的布局、精度和计时边界

下次看到两个程序都写着「NVFP4 加速」，先挑同一个输入，跟着主机代码数一遍实际发射的核。这里用两份 Nemotron MoE 做这个实验，再到 Qwen3 8B 看数据复用，最后读 Qwen TTS 的端到端报告。本文按提交 `b6464743` 静态追踪，数字来自代码或手算。关于性能原因的解释都是待测假设。

## 一、把两个 token 交给两份 Nemotron

以下限定在两个 `main.rs` 的八专家基准。程序还有一条 [192 专家入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L771-L782)，不能把下面的均衡假设带过去。先打开[普通版的输入和数学参考](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L135-L188)和 [CuTe 版的参考](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2049-L2085)。

每个 token 选四名专家。编号和权重下标都用 `(token + slot) % 4`，所以 token 0 走 0、1、2、3，token 1 走 1、2、3、0。八个槽位中，前四名专家各分到两行，后四名完全空闲。把 token 0 的隐藏值 `h = 0.375` 代入，可直接得到四名专家的加权贡献之和。

`h² × (0.125×0.5²×1 + 0.25×1²×2 + 0.25×2²×0.5 + 0.375×1²×1) = 0.19775390625`

这是转 BF16 前的结果。token 1 输入为负，四个上投影系数都为正，经过 ReLU 后全为零。这个样本能检验负值截断和合并权重，却很难识别同一行内部的列交换，因为整行参考值相同。[输出检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L738-L766)还把最大绝对误差除以全局参考峰值与 1 的较大者，阈值为 0.01。要验证真实路由，建议另加列值各异的输入、专家负载倾斜和空专家组合，并用逐元素参考验证。

### 把数学顺序翻译为内存顺序

[普通版分组](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L345-L398)先收集同一专家的所有路由，再按 `tile_n` 分块。B=2 时块宽为 16，每名活跃专家只占一组。原序号 `route = 4 × token + slot`，专家 0 得到路由 0、7，专家 1 得到 1、4。因此第 4 号路由在第 1 组的第 1 行，逆映射编码为 `(1 << 8) | 1 = 257`。表中空位置重复最后一条有效路由，真实长度由 `group_limits` 记录。只读表长会把填充误算成业务量。

[CuTe 版分组](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2245-L2285)还分别记下 token 和路由编号。设计推断是让计算按专家复用权重，末端按 token 找回输出。代价落在主机预处理和两端对编码的共同约定上。到 B≥2048，组内位置改用 7 位。若消费者仍右移 8 位，相邻两组就可能被解成同一组。

还有一个容易漏掉的差别。[普通版](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L362-L372)把隐藏值编码为 f16 位串，路由权重编码为 BF16 位串，容器都叫 `u16`。[CuTe 版](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2214-L2236)直接构造 BF16 隐藏值。此处挑选的二进制分数两者均能精确表示，任意检查点输入未必满足这个条件。

### 数据相同，执行路径在哪里分叉

| 条件 | 普通版 | CuTe 版 |
|---|---|---|
| B=1 | 直接做 FC1 和 FC2，后者合并结果 | 单独量化，再走两次直接投影 |
| B=2 | 仍走两次直接投影 | 量化后走分组 tcgen05，两个投影各发 32 个 CTA |
| B=2048 | 分组路径，另发末阶段归并 | 分组路径，同样另发末阶段归并 |

依据是[普通版的早返回与分组调度](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L547-L733)和 [CuTe 版的量化、分支与启动参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2447-L2634)。CTA 即线程块。B=2 时有四组，每个 CTA 处理一组，沿[中间维 1024](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L104-L112)再切成八份，故 `4 × 8 = 32`。B=2048 时块宽 128，共有 `4 × 16 = 64` 组，每个 CTA 处理四组，跨过了两组的分界。

**设计推断**　直接路径能减轻小输入的分组和搬运成本。规模上来后，同一专家的多行有机会摊薄权重读取成本。比较两套抽象的开销时，B=2 恰好是很差的控制组，因为矩阵算法、启动次数和中间格式均可能改变。可以先在两边强制相同调度，再分开测量预处理和投影。

## 二、Qwen3 8B 怎样摊薄量化成本

[格式说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L6-L12)给了核算带宽的起点。沿 K 轴每 16 个元素，BF16 占 32 字节，NVFP4 的 E2M1 数据占 8 字节，另有 1 字节 E4M3 尺度。仅按有效载荷计算，压缩比为 `32 / 9 ≈ 3.56`。尺度按固定原子布局排列，实际分配应读 [byte_len](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L463-L490)，还要另计临时区、缓存和同时存在的基线权重。

[权重量化](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L50-L107)可以在多次前向之间复用。[激活量化](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L196-L238)却会随每次输入变化。顺着 [enqueue_qkv 和 enqueue_gate_up](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L752-L800)数操作，前者量化一次再投影三次，后者一次量化供两个分支使用。这里节约的是重复转换，矩阵乘仍各自发射。若把分支放到多条流，还需确保最后一个读者完成后才覆盖临时区。

[实际分流条件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L619-L672)是 `rows < 16`。15 行时，[一个 warp 负责一个输出](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L379-L429)，32 个线程沿 K 合作并归约。16 行时已切到 32×64 输出块，[同一份 A 片段与四份 B 片段相乘](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L319-L358)。后者能复用 A，但首个块也只用到一半输出行。若要验证门槛合理性，可固定 K 和输出列数，在 15、16、17、31、32 行分别测两种核，再把量化时间加回去。[BF16 分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L225-L255)还有自己的行数阈值。

## 三、cutlass-primitives 解决哪层问题

从 [Qwen 的导入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L41-L45)可以看到，设备模块、线程和内存容器来自 primitives。上面四次乘加走的是 CuTe 的 `mma.gemm`。[解码器的依赖边界测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/cute_boundary.rs#L98-L127)甚至专门区分允许的容器导入和直接调用底层指令。下面两个例子用来解释库的职责，不能据此画出 Qwen 直接调用它们的调用链。

* [主机编码器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L93-L157)把元素行距乘以元素宽度，再验 16 字节对齐。假设每行 24 个元素，BF16 的 48 字节通过这项检查，u8 的 24 字节就失败。维度顺序是列在前、行在后。驱动成功才发布描述符。[设备侧 TMA](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L39-L67)仍要求调用者选发射线程并安排屏障。[等待读取结束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L154-L185)只说明共享源的复用条件，不能推导其他线程已经看到全局写入。
* [成对 MMA](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs#L200-L225)用静态下标展开两行两列的四次指令。[单次 MXF4](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs#L271-L304)要求 SM120a、整 warp 一致参与和 UE8M0 尺度。即便数据都写作 FP4，也不能把 Qwen 的 E4M3 尺度直接传进来。类型能表达片段角色，参与线程和同步顺序还需结合调用点审查。

## 四、三个计时器回答三个问题

**Nemotron 的图重放一次要多久？** [普通版计时循环](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L785-L853)先直接运行验证，再捕获、实例化并上传图。按[常量](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L119-L131)，每份样本先预热 50 次，两个 GPU 事件之间重放 1000 次并求单次平均，再对 20 份样本求均值。主机分组和图准备在区间外。对照 [CuTe 的输出表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2669-L2755)尤其要小心，两份程序各自实测本实现，另外的对照列是源码常量。

**Qwen 前向一段耗时多久？** [基准入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L840-L954)可用真实检查点或合成权重。两条路径分别预热并重置缓存长度，以主机 `Instant` 起表，流同步后停表。解码将上一轮隐藏向量直接送进下一轮。这里没有逐 token 采样，余弦相似度比较的是预填充结果，不能据此判断整段生成质量。

**Qwen TTS 什么时候能播放？** [合成循环](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L697-L769)先得到一帧首码，再补余下十五个码。首个完整编码帧可以很早出现，音频却要等全部帧送过解码器才交付。[预测图的输入适配](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L395-L440)还要考虑其他流上的生产者，复制到私有区前先同步上下文。[报告生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L832-L900)预热三次，核对输出一致性并取最近秩分位数，计时包含提示处理、缓存分配、生成和波形解码，排除模型加载、分词与写文件。若只跑十次，p95 就是最大观测值。

主机还有另一种复用。[按网格准备启动参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L34-L58)先查缓存，未命中时释放锁再调用驱动，回来后复查。两条线程可能重复准备同一个网格，收益是慢速驱动调用期间其他线程仍能取得已有参数。达到容量后新形状仍可执行，只有下次复用机会丢失。测长尾请求时，要记录网格分布和命中情况。

读任何加速数字前，可以在纸上写下「输入何时就绪、哪次同步结束计时、哪些准备工作已复用、输出验证了什么」。这四个答案决定了一个微基准能支持多大范围的应用结论。

---

[对照本章的 73 条源码批注](../annotations/models.md) · [全部章节](README.md)
