# 模型、精度与计时 · 源码批注

[回到正文](../atlas/models.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs`

- [`validate_2d` · L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L93-L140)　检查基址、元素行距换算出的字节数和共享内存行宽。将列放在描述符第一维，把驱动要求集中在一个边界。

- [`encode_with` · L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L144-L158)　只在驱动报告成功后才把 MaybeUninit 转为描述符，同时用编译期断言检查大小与对齐。

- [`create_tensor_map_tiled` · L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L170-L194)　从元素类型和物理格式取得编码参数。描述符可以复制，底层全局分配的寿命仍由上层保证。

- [`tests::blockscaled_tma_strides_are_validated_in_bytes` · L257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L257-L272)　用字节尺度检验行距。相同的元素间距换成不同物理类型可能失去对齐。

- [`tests::tma_driver_failure_does_not_adopt_uninitialized_output` · L276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L276-L287)　模拟驱动编码失败，确保失败路径不会发布未初始化的描述符。

## `cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs`

- [`acc_coords` · L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs#L16-L18)　把 lane 和寄存器槽位还原为输出坐标，复用设备库定义，避免各写回路径分别维护公式。

- [`AccumulatorTile16x8<ROWS, COLS>::fragment` · L177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs#L177-L185)　片段的行列是常量泛型，越界通过 const 断言在编译阶段暴露。

- [`AccumulatorTile16x8<2, COLS>::mma_mxf4_pair` · L211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs#L211-L225)　在两行和相邻两列展开四次 MMA，复用操作数。该原语只负责发指令，数据装载和同步仍在调用方。

- [`mma_mxf4` · L286](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/mma.rs#L286-L306)　MXF4 路径把 A、B 的缩放包装分开并使用 UE8M0。调用者还须满足 SM120a 和整 warp 一致参与的条件。

## `cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs`

- [`Coordinates2D::new` · L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L26-L28)　按内维、外维的顺序接收元素坐标，匹配主机编码时的维度顺序。

- [`cp_async_bulk_tensor_shared_cta_global` · L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L51-L66)　单播异步搬运没有内建选举或等待。提交线程、屏障预期字节数和消费者可读时刻都要另行安排。

- [`cp_async_bulk_tensor_shared_cluster_global` · L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L80-L97)　组二多播使用专门的 CTA 掩码类型。远端目标是否已初始化、参与者是否匹配仍是执行协议。

- [`cp_async_bulk_tensor_global_shared_cta` · L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L107-L120)　发起共享到全局的异步写出，调用者必须先发布共享写入并维持源和目标存储有效。

- [`cp_async_bulk_commit_group` · L156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L156-L158)　提交本线程待处理的拷贝为一组，供后续按组等待。提交完成不表示数据已写完。

- [`cp_async_bulk_wait_group_read` · L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs#L180-L185)　将允许的未完成组数限制在指令接受的立即数范围。即使等到零，也只能据此判断共享源能否复用。

## `cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs`

- [`kernels::quantize_tile16_nvfp4` · L312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L312-L320)　把一组 16 个数视作同一个量化单元，数据与共享尺度需要一起传给消费者。

- [`kernels::quantize_relu2_tile16_nvfp4` · L325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L325-L336)　先做平方 ReLU 再按组量化，尺度必须描述激活之后的值域。

- [`kernels::quantize_activations_nvfp4` · L342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L342-L452)　CuTe 版调度在选投影路径前就执行此核，小批量也要负担激活打包成本。

- [`kernels::moe_fc1_relu2_cute` · L462](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L462-L575)　直接投影负责小批量的第一层和平方 ReLU，与分组 tcgen05 入口共享数学目标。

- [`kernels::moe_fc2_cute` · L585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L585-L660)　小批量第二层接续前一层的压缩输出。把它和成组投影区分开，才能按真实路径计算启动次数。

- [`kernels::moe_fc1_relu2_tcgen05_cute` · L777](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L777-L1032)　分组第一层把矩阵乘、平方 ReLU 和重整中间结果放在一个设备入口。核级比较需要把这些额外工作算进去。

- [`kernels::moe_finalize_cute` · L1987](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L1987-L2043)　在单独的末阶段根据路由关系聚合结果。只有走分离归并的配置才会执行这一核。

- [`expert_id` · L2060](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2060-L2062)　与普通实现沿用同一循环路由，使两边可以复用逐项的数学预期，也继承了只激活前四名专家的限制。

- [`expected_output` · L2073](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2073-L2085)　期望值从未重排的输入直接计算，独立于两种实现各自的投影阈值。

- [`allocate_buffers` · L2214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2214-L2443)　主机在此将隐藏向量写为 BF16，并构造分组和设备描述符。与普通版对比时需要核对输入位表示。

- [`launch_pipeline` · L2447](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2447-L2632)　先量化后判断 B≤1。B=2 已经走分组实现，不能把普通实现的 B≤2 经验直接套过来。

- [`main` · L2669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/nemotron3_moe_cute/src/main.rs#L2669-L2766)　本次循环测的是 CuTe 一列，普通实现与外部参考数字来自预置值。对照实验应分别采集各自的实测列。

## `cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs`

- [`Qwen3Engine::enqueue_project_bf16` · L225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L225-L277)　BF16 路径以行数 2 为小批量分界。和 NVFP4 对比时，相同行数下可能采用不同调度策略。

- [`Qwen3Engine::enqueue_layer_nvfp4` · L281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L281-L456)　把 QKV、注意力、输出投影和前馈层按数据依赖排入同一条流，让激活量化在相邻投影间复用。

- [`Qwen3Engine::enqueue_layer_bf16` · L461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L461-L666)　保留独立 BF16 层调度，使基线不承担低比特输入转换。比较前仍要核对实际走的是哪套投影核。

- [`Qwen3Engine::forward_bf16` · L669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L669-L741)　两份 hidden 缓冲交替读写，最后一次归一化必须依据层数奇偶选择输入。

- [`Qwen3Engine::forward_nvfp4` · L747](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L747-L819)　低精度权重前向也轮换隐藏状态缓冲，把存储格式的变化限制在层内部。

- [`cosine_similarity_bf16` · L824](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L824-L837)　以较宽的 f64 累积点积和模长，退化向量返回零。余弦度量对整体系数缩放不敏感。

- [`run_benchmark` · L840](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L840-L984)　同一基准可读取检查点或生成权重。输入隐藏向量由程序构造，循环将前向结果继续喂给下一步，覆盖范围止于模型前向。

## `cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs`

- [`canonical_scale_offset` · L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L50-L53)　逻辑缩放组通过统一函数转换为物理偏移。线性读取尺度会错配数据，尤其在跨组边界时。

- [`quantize_matrix_nvfp4` · L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L56-L143)　把权重按 K 轴分组，压缩值和共享缩放值分别写出。这里付出的转换代价可以分摊到多次前向。

- [`dequantize_nvfp4_row` · L147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L147-L176)　单行解量化可以隔离验证值的编码与尺度地址，避免把格式错误混入矩阵乘误差。

- [`kernels::quantize_activations_nvfp4` · L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L196-L241)　激活随输入改变，每次前向都要重新计算尺度。低比特投影的收益取决于量化成本能否被多个消费者分摊。

- [`kernels::nvfp4_project_bf16` · L252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L252-L370)　较大行数的投影以输出块组织并行，矩阵维度不足整块时要额外考虑边缘利用率。

- [`kernels::nvfp4_decode_bf16` · L379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L379-L430)　解码投影为每个输出分配一个 warp，即使输入只剩一行仍能沿收缩维并行。

- [`Nvfp4Projection<Role, IN, OUT>::from_bf16` · L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L445-L460)　从 BF16 权重生成紧凑表示，将一次性的格式转换和逐次发起投影分开。

- [`Nvfp4Projection<Role, IN, OUT>::byte_len` · L481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L481-L483)　以实际数据和缩放缓冲的字节数计账。估算常驻权重时不能只把元素数除以二。

- [`Nvfp4Runner::new` · L507](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L507-L522)　把临时量化区的分配集中到构造阶段，使投影能在同一执行序列中复用工作区。

- [`Nvfp4Runner::launch_project` · L619](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L619-L671)　真正的分流条件是 rows < 16。解释 15 行与 16 行的性能突变时先检查这里。

- [`Nvfp4Runner::enqueue_qkv` · L752](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L752-L777)　Q、K、V 共用一次激活量化，再分别启动投影。三份权重仍需各自访问。

- [`Nvfp4Runner::enqueue_gate_up` · L781](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L781-L801)　门控分支与上投影读取相同激活，复用量化结果。调度期间不能提前覆盖这段工作区。

## `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs`

- [`PredictorPlan::run_into` · L395](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L395-L485)　外部输入可能仍被其他流写入，先同步上下文再复制到私有存储。固定地址有利于重放，跨流同步却可能吞掉节省的启动时间。

## `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs`

- [`PreparedCache<T>::get_or_prepare` · L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L34-L58)　按网格块数查找，在锁外准备，再加锁复查。允许重复准备，换取驱动调用期间其他线程仍可访问缓存。

- [`tests::failed_preparation_can_be_retried` · L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L87-L100)　失败后能再次准备同一网格，说明缓存只保留成功的产物。

- [`tests::bounds_retention_without_rejecting_new_grids` · L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L104-L121)　容量限制的是保留的条目数。即使网格形状超过容量，后续请求依然应能执行。

- [`tests::poisoned_cache_falls_back_to_fresh_preparation` · L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/prepared_cache.rs#L125-L139)　锁中毒时退回现场准备，将缓存异常的影响限制在复用效率上。

## `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs`

- [`PredictorMode::for_request` · L479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L479-L486)　采样与贪心的控制流要求不同，按请求选择预测器执行方式，避免默认将主机抽样塞进固定图。

- [`Engine::synthesize` · L658](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L658-L770)　先由 Talker 预测每帧首码，再补足其余码。完整波形要等所有帧生成并解码后才返回。

- [`waveform_digest` · L776](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L776-L785)　拒绝空波形和非有限数，再对小端浮点字节做摘要。把逐位复现检查放在合成计时之外。

- [`same_output` · L790](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L790-L799)　比较帧、结束原因、样本数和波形摘要，排除时间等每次必变的元数据。

- [`percentile` · L832](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L832-L845)　用最近秩选取观测样本，少量重复下 p95 可能就是最大值。

- [`benchmark` · L850](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L850-L901)　复用已加载引擎，先预热三次，再对每次输出做一致性检查。统计范围从已准备的 token 到完整波形。

## `cuda-oxide/models/nemotron3_moe/src/kernels.rs`

- [`kernels::unpack_4_e2m1_to_i8x4` · L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L101-L105)　将一个打包单元内四个 E2M1 数展开成字节通道，使紧凑存储和后续整数点积可以共用一份权重。

- [`kernels::canonical_scale_byte_offset` · L168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L168-L174)　把逻辑行和缩放组映射到约定的物理偏移。权重预处理与设备读取必须遵循相同规则。

- [`kernels::fc1_relu2_requant_direct` · L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L216-L382)　直接路径在第一层投影后立即应用平方 ReLU 并重新量化，第二层可以直接消费压缩中间值。

- [`kernels::fc2_and_finalize_direct` · L388](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L388-L490)　把第二层投影和路由合并绑在同一入口，小批量由此少一次独立归并。

- [`kernels::fused_route_and_quantize_tcgen05` · L500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L500-L617)　把路由重排和激活量化放在同一遍读写中，省去全精度排列中间张量，代价是依赖主机预先给出的分组约定。

- [`kernels::tcgen05_grouped_fc1_relu2_requant` · L981](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L981-L1207)　第一层分组乘法还负责非线性和重新打包。投影输出必须满足下一层输入的数据与缩放布局。

- [`kernels::moe_finalize_tcgen05` · L1817](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/kernels.rs#L1817-L1882)　从分组输出回到原 token 顺序并组合多个专家结果。将这一步独立出来可以单独选择归约并行度。

## `cuda-oxide/models/nemotron3_moe/src/main.rs`

- [`hidden_value` · L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L152-L159)　用二进制可精确表示的正负分数造输入，让激活截断和低精度舍入的影响更容易分辨。

- [`expert_id` · L163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L163-L165)　对 TOP_K 取模令每个 token 都走同一组专家，槽位轮换只改变路由次序。测不到冷门专家或严重不均衡。

- [`routing_weight` · L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L169-L171)　四个权重相加为一。两个槽位的权重相同，交换它们未必能通过最终数值发现。

- [`expected_output` · L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L176-L188)　按原始 token 和槽位算平方 ReLU 再加权，跳过中间排列，给 GPU 聚合提供独立对照。

- [`encode_tma_2d` · L213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L213-L246)　通过元素类型推导描述符的数据类型与字节宽度。压缩值必须按物理存储单元传入。

- [`allocate_buffers` · L345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L345-L543)　主机把专家分组和逆映射提前算好。hidden 存 f16 位串，路由权重另存 BF16，裸 u16 无法说明数值语义。

- [`launch_pipeline` · L547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L547-L734)　小批次直接串两次投影，大批次按每个 CTA 处理的组数继续分流。一次函数调用对应的核数随形状变化。

- [`check_output` · L738](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L738-L767)　单独拒绝非有限值，再用全局最大参考幅度归一化最大绝对误差。接近零的分量可能有较大相对误差。

- [`main` · L771](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/models/nemotron3_moe/src/main.rs#L771-L868)　先直接执行检查，再捕获同一调度并重放。表中另外两个实现的数字内嵌在源码，无法据此推断当前机器的相对速度。
