# CUDA Rust · 重点与逐段索引

[从源码回到13 个上游问题](../../roadmap/sprint.md) · [按四周 28 天排练习](../map/sprint.html)

[返回学习目录](../README.md) · [架构全景](../map/system.md) · [分层实验](checks.md) · [函数批注](../atlas/README.md)

**按周查笔记**　[切片自测](../../roadmap/README.md#week-03) → [显存回收](../../roadmap/README.md#week-06) → [编译追踪](../../roadmap/README.md#week-08) → [布局与访存](../../roadmap/README.md#week-10) → [注意力](../../roadmap/README.md#week-12)。完整顺序见 [15 周学习计划](../../roadmap/README.md)。

## 跟一次内核调用

| 想知道什么 | 先看这几处 | 读到什么就可以停 |
| --- | --- | --- |
| Rust 代码从哪分流 | [内核宏](packages/cuda-macros/README.md) → [rustc 后端](packages/rustc_codegen_cuda/README.md) → [MIR 导入](packages/mir-importer/README.md) | 能说出主机代码与设备代码分别去了哪里。 |
| 参数怎样穿过编译器 | [切片拆分与还原](packages/mir-lower/1442-lowering.rs.md) → [LLVM 属性](packages/llvm-export/README.md) → [主机打包](packages/cuda-async/42-launch.rs.md) | 能区分 Rust 参数、驱动指针数与主机存储槽数。 |
| 每个输出能否正确写入 | [线程编号](packages/cuda-device/278-thread.rs.md) → [启动检查](packages/cuda-core/88-launch.rs.md) → [漏写反例](../map/H.md#h31) | 能分别解释编号唯一、访问不越界、所有位置被覆盖。 |
| 取消等待会发生什么 | [选流](packages/cuda-async/40-device_operation.rs.md) → [首次轮询](packages/cuda-async/39-device_future.rs.md) → [在途保活](packages/cuda-async/51-submission.rs.md) | 能指出入队前后取消的差别，以及谁持有分配和读写许可。 |

**按需分支**　研究张量时看 [cuTile 的缓存命中反例](packages/cutile/5450-pipeline_preparation.rs.md)。研究协作复制时看 [CuTe 的尾块](packages/cute-rs/README.md)。排查驱动或跨流问题时查[运行时支撑图](../map/runtime-support.md)。

**选读原则**　优先追踪改变编译结果、调用约定、内存寿命或错误处理的代码。同一机制只留有区分力的正反例。生成代码先查生成器，再抽查一处输出。重复测试、基准参数和教学副本留作查阅。

## 编译器重点

[决策实验](../map/decisions.md)　21 个问题，选读 123 个文件、11,866 行、495 段。参看[逐批测试](checks.md#decisions)和[独立实验](decision-lab.md)。

<details>
<summary>模型、示例与配套验证（45 份）</summary>

| [决策实验](../map/decisions.md)中的配套用例 | 选读行 / 总行 | 段 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [gpu/add_basic.rs · 这段调用要发多少个逻辑块？](others/5388-add_basic.rs.md) | 30 / 45 | 2 | 2 |
| [gpu/add_ptr.rs · 只传四项，省掉的信息由谁给出？](others/5389-add_ptr.rs.md) | 45 / 72 | 2 | 3 |
| [vectorization/main.rs · 怎样把静态计划接到真实的复制内核上？](others/2553-main.rs.md) | 65 / 645 | 4 | 11 |
| [aligned_field_loads/main.rs · 相同的两个 f32 字段为什么能产生不同加载形式？](others/1552-main.rs.md) | 75 / 312 | 3 | 7 |
| [aligned_field_stores/main.rs · 为什么热写测试的分配长度和线程数不同？](others/1556-main.rs.md) | 96 / 302 | 4 | 7 |
| [swizzle_smem/main.rs · 要做转置，为什么写入和读取都要做一次重排？](others/2471-main.rs.md) | 49 / 107 | 4 | 2 |
| [gemm_sol/main.rs · 把每个矩阵的八次搬运缩成一次，要同步改什么？](others/2031-main.rs.md) | 126 / 6,881 | 5 | 48 |
| [rope_cache_cute/operator.rs · K 和 V 两块内存已经存在，哪一段能读？](others/3211-operator.rs.md) | 59 / 619 | 4 | 29 |
| [qwen_decoder_cute/model.rs · 层数正确，为什么还要逐层比对长度？](others/3337-model.rs.md) | 103 / 1,271 | 5 | 56 |
| [qwen_decoder_cute/decoder_execution.rs · 为什么第 65 个 token 才要重做局部计算的准备？](others/3330-decoder_execution.rs.md) | 107 / 805 | 4 | 16 |
| [qwen_decoder_cute/talker_decode.rs · 常驻计划从哪一步起不能再安全重试？](others/3348-talker_decode.rs.md) | 97 / 284 | 4 | 7 |
| [qwen_decoder_cute/generation.rs · 输出头失败时，接口之前已经做了哪些工作？](others/3332-generation.rs.md) | 39 / 334 | 3 | 13 |
| [qwen_decoder_cute/talker_decode_validation.rs · 如何验证没有偷偷推进长度或覆盖历史？](others/3349-talker_decode_validation.rs.md) | 89 / 393 | 4 | 15 |
| [common/attention_metadata.rs · 分组查询可以看到哪一个头的哪些 token？](others/3108-attention_metadata.rs.md) | 37 / 351 | 3 | 24 |
| [rope_cache_cute/attention.rs · 切分能增加多少并行块，又需要多少存储？](others/3205-attention.rs.md) | 57 / 247 | 3 | 8 |
| [rope_cache_cute/attention_kernel.rs · 为什么每个头每片要留 130 个 f32？](others/3206-attention_kernel.rs.md) | 126 / 392 | 5 | 7 |
| [rope_cache_cute/attention_reference.rs · 怎样识别实现把未来 token 算进了分母？](others/3207-attention_reference.rs.md) | 69 / 198 | 3 | 10 |
| [tests/gpu.rs · 什么输入能把预留容量和空片处理一起测出来？](others/5302-gpu.rs.md) | 150 / 713 | 6 | 10 |
| [tests/optimization_hints.rs · 如何确认最终送到 IR 的是调用端值？](others/5447-optimization_hints.rs.md) | 79 / 1,759 | 4 | 67 |
| [tests/bytecode_version.rs · 什么时候连一份字节码也写不出来？](others/5279-bytecode_version.rs.md) | 56 / 205 | 3 | 12 |
| [tests/bytecode_13_4.rs · 为什么升级字节码有时会缩小允许值域？](others/5274-bytecode_13_4.rs.md) | 33 / 226 | 3 | 10 |
| [tests/tile_ir_13_5.rs · 工作 warp 数与每个 SM 至少驻留多少块能否共用范围？](others/5468-tile_ir_13_5.rs.md) | 66 / 688 | 4 | 30 |
| [qwen_decoder_cute/predictor_graph.rs · 为什么同一张图能预测下一帧，却不能随便换输入形状？](others/3339-predictor_graph.rs.md) | 186 / 597 | 7 | 13 |
| [qwen_decoder_cute/predictor_graph_kernel.rs · 图中途有一步产生异常值，后续正常步骤会把错误冲掉吗？](others/3340-predictor_graph_kernel.rs.md) | 80 / 197 | 4 | 5 |
| [qwen_decoder_cute/predictor_graph_validation.rs · 第一次重放和逐次提交一致就足够了吗？](others/3341-predictor_graph_validation.rs.md) | 107 / 370 | 4 | 7 |
| [qwen_decoder_cute/initialized_pool.rs · 已经归还的对象为什么还要等待才能放回池中？](others/3334-initialized_pool.rs.md) | 57 / 307 | 3 | 17 |
| [qwen_decoder_cute/prepared_cache.rs · 为什么第 17 个网格还能用？](others/3342-prepared_cache.rs.md) | 66 / 140 | 4 | 6 |
| [gpu/graph_scope_inputs.rs · 怎样用很小的图检验数据依赖？](others/5407-graph_scope_inputs.rs.md) | 29 / 69 | 3 | 2 |
| [qwen3_8b_cute/nvfp4.rs · 权重与激活在什么地方改变缩放单位？](others/3293-nvfp4.rs.md) | 279 / 847 | 11 | 24 |
| [qwen3_8b_cute/checkpoint.rs · 相同的模型权重类型一定有一样的数值单位吗？](others/3289-checkpoint.rs.md) | 87 / 478 | 4 | 16 |
| [qwen3_8b_cute/benchmark.rs · 压缩比和余弦这两个数字能证明什么？](others/3288-benchmark.rs.md) | 76 / 984 | 4 | 12 |
| [tests/cute_gemv.rs · 文件名和测试说明足以判断测了哪种 FP8 吗？](others/921-cute_gemv.rs.md) | 125 / 267 | 4 | 5 |
| [device_global/main.rs · 一个指针字段在第 3 字节，它指向的数据也在第 3 字节吗？](others/1816-main.rs.md) | 64 / 669 | 4 | 21 |
| [export_test/globals.rs · 看到 LLVM 里出现 i64 就说明它写死了地址吗？](others/1160-globals.rs.md) | 106 / 489 | 4 | 11 |
| [examples/nvfp4_moe.rs · 怎样先分配空间，又不把预留行数当成实际工作？](others/5231-nvfp4_moe.rs.md) | 177 / 998 | 7 | 29 |
| [nemotron3_moe/moe_192e.rs · 手写 SIMT 为什么用 256 编码一组，存储只走 128 行？](others/4729-moe_192e.rs.md) | 117 / 3,029 | 5 | 37 |
| [nemotron3_moe_cute/moe_192e.rs · CuTe 版本也传入组宽，是否沿用同一分组算法？](others/3281-moe_192e.rs.md) | 160 / 2,716 | 8 | 19 |
| [tests/smoke.rs · 编译烟测通过，能推出路由结果正确吗？](others/5303-smoke.rs.md) | 85 / 1,079 | 3 | 18 |
| [lowering_test/cp_async.rs · 怎样排除后端悄悄走错路径？](others/1453-cp_async.rs.md) | 152 / 727 | 4 | 12 |
| [cp_async_zfill/main.rs · 怎样区分清零和根本没有写？](others/1717-main.rs.md) | 78 / 190 | 4 | 2 |
| [lowering_test/matrix_memory.rs · 共享地址已经是 32 位时还要转成指针吗？](others/1458-matrix_memory.rs.md) | 132 / 1,296 | 5 | 19 |
| [fmha_prefill_sm120a_cute/runner.rs · 怎样比较同样的形状和遮罩，避免测到不同的任务？](others/3158-runner.rs.md) | 144 / 400 | 6 | 13 |
| [fmha_prefill_sm120a_cute/kernel.rs · 三块共享存储怎样同时容纳 Q、K、V 和最终输出？](others/3156-kernel.rs.md) | 251 / 436 | 11 | 14 |
| [fmha_prefill_sm120a_cute/fixture.rs · 怎样让错误的遮罩和历史缩放都能被发现？](others/3155-fixture.rs.md) | 114 / 338 | 5 | 14 |
| [fmha_prefill_sm120a_cute/comparison.rs · 同一条命令为何在开始计时前就失败？](others/3154-comparison.rs.md) | 137 / 278 | 4 | 9 |

</details>

[优化专题](../map/optimization.md)　CuTe 与编译器核心共 18 个问题，选读 115 个文件、10,175 行、375 段。[分批验证](checks.md#optimization)单列测试结果。

**CuTe 独立示例选读**　[在线 softmax](../map/optimization.md#step-15)从两组线程共用的张量内存追到主机端的结果检查。

| 笔记 | 选读行 / 总行 | 段 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [sm100_fmha_prefill_cute/kernel.rs · 两组线程怎样共用分数和概率的存储？](others/3224-kernel.rs.md) | 207 / 900 | 8 | 12 |
| [sm100_fmha_prefill_cute/main.rs · 同一份输入的结果过了容差就能报告耗时吗？](others/3225-main.rs.md) | 114 / 447 | 4 | 8 |

[编译追踪](../map/compiler.md)　按[分批记录](checks.md#compiler-trace)去重后共 41 个文件、6,183 行、155 段。其中 2 份完整笔记已计入下表。另有 39 份选读，共 5,899 行、143 段，未计入全文覆盖率。

## 覆盖范围

固定快照 `b6464743`。逐段笔记共 **361 份，108,663 行，3,890 段，4,156 个 Rust 函数或声明**。根工作区五个包的实现已读完。全仓 Rust 连续覆盖 **263 / 2,412 份文件，104,590 / 1,263,409 行（8.28%）**。同一文件的摘要和展开内容只算一次，另列 **282 份选读**。其中 277 份专题选读共 27,940 行、1,013 段，另外 5 处共 136 行，见下方折叠表。

| 统计口径 | 涉及文件 | 读过的物理行 |
| --- | ---: | ---: |
| 全仓 Rust，仅读完的文件 | 263 / 2,412（10.90%） | 104,590 / 1,263,409（8.28%） |
| 全仓 Rust，含选读 | 545 / 2,412（22.60%） | 132,666 / 1,263,409（10.50%） |
| 索引归为实现的 Rust，含选读 | 416 / 1,021（40.74%） | 111,245 / 564,033（19.72%） |

含选读时，一个文件只计一次，行数只取有笔记的区间。实现类按快照索引分类，构建脚本、生成代码、测试、示例等单列。函数表统计的是整份文件，选读不会把全文件函数数加进精读总数。

<details>
<summary>此前单列的 5 处选读（主机运行时与 cuTile）</summary>

这五处只核对能影响判断的代码，不计入完整文件数。

| 问题 | 选读位置 | 结论 |
| --- | --- | --- |
| 头文件里有多播接口，就能做硬件归约吗 | [nvlink_multicast.rs L6–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/nvlink_multicast.rs#L6-L23) | 编译开关控制这个集成测试。它检查主机端建组与映射，交换机归约另需设备代码。 |
| 注册的池有没有传进执行上下文 | [pool_allocation.rs L177–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/pool_allocation.rs#L177-L203) | 该用例核对 `into_future` 取得的池句柄。[回调内外对照](checks.md#async-pool)再隔离查池时机。 |
| 哪些条件可以直接当作前提 | [obligation.rs L129–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/obligation.rs#L129-L140) | 只收已经声明且在启动时验证的前提。直接拿块号小于网格尺寸来证明视图不越界会漏掉一步。 |
| 如何补上这一步 | [goals.rs L239–282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282) | 对可识别的单个块号，构造实际块数不超过目标轴分片数的条件。 |
| 由谁拿实参核对 | [kernel_launcher_generator.rs L1034–1068](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1034-L1068) | 生成的启动器先推断网格，再传入根尺寸、视图尺寸和网格执行检查，通过后才创建启动构造器。 |

</details>

<details>
<summary>展开分项计数和统计口径</summary>

这里按固定提交 `b6464743a` 的物理行序做笔记。每个文件从第一行到末行分成连续区间，行号可直接打开 GitHub 原文。注释、用例、构建条件与导出也放回它们所属的区间。区间说明总结关键操作和取舍，不给空行逐条写解释。函数表按源码定义自动抽取，不能替代正文的分析。

| 核对范围 | 读过并写成连续区间的文件 | 对应行数 |
| --- | ---: | ---: |
| 仓库中全部 `lib.rs` | 69 / 69 | 27,111 / 27,111 |
| 51 个主要包的入口，含单独的三个 `main.rs` | 51 / 51 | 24,799 / 24,799 |
| 51 个主要包各自的 Cargo.toml | 51 / 51 | 1,269 / 1,269 |
| 根、Oxide、cuTile 三个工作区清单 | 3 / 3 | 306 / 306 |
| 根工作区 5 个包的 Rust 实现，含 `src/`、构建脚本和 `toolkit_target.rs`，不含 `tests/` | 45 / 45（100.00%） | 18,673 / 18,673（100.00%） |
| 全仓 Rust 文件，含测试、生成文件、示例及教学副本 | 263 / 2,412（10.90%） | 104,590 / 1,263,409（8.28%） |

各行有交集。以上范围内实际收录 **361 份文件、108,663 行、3,890 个连续区间**。这些文件含 4,156 个 Rust 函数或无体声明，占全仓 33,066 个的 12.57%，按静态定义计数，含文件内测试，不展开宏。与此前 903 条批注有交集。行段脚本只核对路径、边界、连续性和链接，不能代替语义判断。动机若非原文明确给出，按可用反例检验的设计解释阅读。

</details>

<details>
<summary>更多问题、反例和实验路线</summary>

## 带着三个问题读

1. **编译期看得见的函数能否在运行时调用？** [头文件生成器](packages/cuda-bindings/64-build.rs.md) 决定 Rust 名字与签名，[动态加载器](packages/cuda-bindings/65-dyn_load.rs.md) 决定库和符号是否可得，[调用适配](packages/cuda-bindings/README.md) 再考虑旧接口是否等价。可用性布尔值只能回答其中一部分。
2. **谁负责给某种表示做担保？** 对照 [DeviceRepr](packages/cuda-repr/README.md)、[派生的隐藏函数](packages/cuda-core-derive/73-device_copy.rs.md) 与 [四个编译正反例](packages/cuda-core/125-device_copy_derive.rs.md)。写出 `bool`、全零不是有效值的枚举和主机引用的区别。
3. **并发测试测到哪一层？** [异步入口](packages/cuda-async/README.md) 在 loom 条件下排除了真实 reactor，决定了模拟并发测试的边界。

[逐轮实测与排除项](checks.md) 单独记录。

## 同一条流能看到同一个内存池吗

先看[谁选流](packages/cuda-async/49-scheduling_policies.rs.md)，再看[谁暂时取走线程表](packages/cuda-async/38-device_context.rs.md)。对照[同一条流的三次查询](checks.md#async-pool)，预测在默认策略回调中直接调度，和取回策略后再调度，分别能看到哪个池。[运行时支撑图](../map/runtime-support.md#host-async)也把[多播构建探测](packages/cuda-core/77-build.rs.md)接回了设备能力查询。

## 一段代码的两个读者

从 [256 个值分成 4 块](packages/cutile/README.md) 开始。第一位读者是 rustc，需要[模块宏](packages/cutile-macro/README.md)给出可类型检查的 Rust。第二位是 JIT，靠[链接时登记的函数指针](packages/cutile-compiler/5198-registry.rs.md)取回原始定义。把一个算子从一个目录移到另一个目录，即使 Rust 侧重新导出同名函数，JIT 仍可能读不到旧路径。用[算子迁移兼容层](packages/cutile-kernels/5300-compat.rs.md)检查自己能否解释为什么还要改 AST。

## 把一条 SIMT 编译链倒着读

1. 假设两个独立 crate 各自生成的 PTX 都正确，拼进一个进程却报重定义。沿 [mir-lower 的模块区分字段](packages/mir-lower/README.md) 反查生成全局变量时已知的身份。再对比[泛型内核名字](packages/cuda-host/362-type_id.rs.md)，解释为什么一个需要区分编译单元，另一个需要区分同一函数的不同实例。
2. 想写一个不用 rustc 的前端，先看 [CodegenModule](packages/cuda-oxide-codegen/README.md) 的输入与目标限制，再看 [mir-importer](packages/mir-importer/README.md) 多承担了什么。只要需要直接拿 rustc 的内部函数实例，工具链版本问题就回来了。
3. 从一条已降低的操作出发，问谁决定它能否被最终消费者接受。[NVVM 合法化](packages/nvvm-transforms/README.md)针对选中的输入方言和目标能力。[MLIR 映射](packages/cuda-oxide-mlir-export/README.md)有另一套消费端检查，CuTe 与 Native SIMT 应分开追。

## CuTe、cuTile、Tile IR 如何分辨

- **CuTe** 先做一道[偏移的手算](packages/cute-layout/README.md)，然后看 [Tensor 视图](packages/cute-rs/README.md) 如何把不满块的信息保留给 [CuTe 方言](packages/dialect-cute/README.md)。这条链里的静态布局与指令的值载体分开。
- **cuTile** 从[模块入口](packages/cutile/README.md)和运行时注册走到 [Tile IR 构造与编码](packages/cutile-ir/README.md)。
- **供 Tile 程序调用的 Rust 设备函数**还有专用的[导出描述](packages/oxide-tile-export/Cargo.md)和[回调接口](packages/oxide-tile-provider/README.md)。同一个仓库容纳这三组代码，不意味着它们的中间表示、工具或设备能力要求相同。

## 从四个格子反查一条复制指令

- 给第 0 个线程格子 0、4、8、12。先用[逻辑格号](packages/cute-layout/2729-layout.rs.md)解码，再问[分工如何构造](packages/cute-layout/2726-thread_value.rs.md)。这四格在 4×4 的行主序里刚好是一整行。现在试试[交换内存布局](../map/types.md#f)，观察同一分工如何失去向量化条件。
- [TiledCopy](packages/cute-rs/2752-tiled.rs.md) 自身占零字节。为什么[编译器操作](packages/dialect-cute/3016-mod.rs.md)反而要九个参数？沿[源与目的载体](packages/cute-rs/2750-cooperative.rs.md)区分“类型里已知”和“启动后才知道”。
- 对照[完整验证器](packages/cute-layout/2738-cooperative.rs.md)、[边缘参考模型](packages/cute-layout/2733-predication.rs.md)、[实际导出](packages/cuda-oxide-mlir-export/856-cooperative.rs.md)与[标量解释器测试](packages/cuda-oxide-mlir-export/883-cooperative.rs.md)，回答“如果一个线程整组都在边界外，它还写共享区吗”。

## 一个写入失败，怎样排除测试工具本身的影响

[字节到词法单元](packages/ptx-parse/1526-lexer.rs.md) → [语句和函数](packages/ptx-parse/README.md) → [控制流](packages/dialect-ptx/1037-cfg.rs.md) → [选点和改写](packages/ptx-schedule/README.md) → [基线和变体](packages/ptx-schedule/1531-campaign.rs.md)。先试着解释为什么一行两条指令可以被完整解析，插入延迟后仍然能完整解析，却只有一条在做原来的事。再看[两版 CUDA 的对照](schedule-lab.md)。

## 从 GPU 哈希表反推并发协议

先读 [v2 的两遍扫描](others/hashmap_v2-2058.md)，再读 [v3 的墓碑回收与分组](others/hashmap_v3-2065.md)。按[逐步回读](hashmap-lab.md)试着回答三个问题。两个成功的原子操作能否都插入了同一个键？对一个表依次执行两次删除，为什么都能成功？重复率相同，为什么换个排列就会改变 match_any 的效果？
## 用一条设备调用连接两套 Rust 编译链

先看 [warp_sum](others/2493-main.rs.md) 为什么只收一个数，再看 [Tile 导出 ABI](packages/oxide-tile-export/README.md) 与 [打包命令](packages/cargo-oxide/190-tilelib.rs.md) 实际检查了什么。对照 [cuTile 自带的 C++ 夹具](packages/cutile/5419-static_tilelib.rs.md) 和 [Rust 调用 Rust 的实机记录](tilelib-lab.md)。如果刻意保留同样的修改时间和长度，[文件快照](packages/cutile-compiler/5202-tile_library.rs.md) 和 [启动点](packages/cutile/5347-tile_kernel.rs.md) 在哪一层能发现库已经换了内容？

## 把一次调用拆到每条 lane

从[宏](packages/cuda-macros/505-tile_export.rs.md)的签名分类，到[声明和片段的转换](packages/oxide-tilebc/1514-describe.rs.md)、[验证器](packages/oxide-tilebc/1519-verify.rs.md)与[字节码](packages/oxide-tilebc/1520-writer.rs.md)。用[四元素窗口](window-lab.md)反算为什么同一位置能依次读到 38、45、46，再看错误步幅为什么有可能通过形状验证。

## 给两个调用分配同一份代码

[从原始绑定看所有权](packages/oxide-tile-provider-sys/1500-bindings.rs.md) → [回调怎样检查版本、分组和排序](packages/oxide-tile-provider/1507-ffi.rs.md) → [符号和调用各一张表](packages/oxide-tile-provider/1509-module.rs.md) → [直接打开 DLL 检查三组输入](provider-lab.md)。如果每个候选的最后得分都被写成 0，500 分的候选还一定能胜出吗？若同一个符号被两个调用点选中，能否去掉其中一条映射？

</details>

## 完整文件索引

<details>
<summary>工作区</summary>

## 工作区

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [Cargo.toml](build/host-workspace.md)<br>根工作区为什么要显式排除两棵子树 | 20 | 2 | 0 |
| [cuda-oxide/Cargo.toml](build/oxide-workspace.md)<br>Oxide 的 Cargo 图 · 先决定哪些类型必须相同 | 175 | 11 | 0 |
| [cutile-rs/Cargo.toml](build/tile-workspace.md)<br>cuTile 工作区 · 宏生成代码也有版本契约 | 111 | 6 | 0 |

</details>

<details>
<summary>主机运行时</summary>

## 主机运行时

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-async/Cargo.toml](packages/cuda-async/Cargo.md)<br>cuda-async · 把并发验证放进开发条件 | 39 | 4 | 0 |
| [cuda-async/src/lib.rs](packages/cuda-async/README.md)<br>cuda-async · 为什么要把完成表和真实 GPU 反应器拆开 | 30 | 4 | 0 |
| [cuda-bindings/Cargo.toml](packages/cuda-bindings/Cargo.md)<br>cuda-bindings · 生成 ABI 与加载驱动属于不同阶段 | 39 | 3 | 0 |
| [cuda-bindings/src/lib.rs](packages/cuda-bindings/README.md)<br>cuda-bindings · 拿不到 v2 时能否退回 v1 | 267 | 15 | 13 |
| [cuda-core-derive/Cargo.toml](packages/cuda-core-derive/Cargo.md)<br>cuda-core-derive · 为什么主机库要多一个包 | 29 | 3 | 0 |
| [cuda-core-derive/src/lib.rs](packages/cuda-core-derive/README.md)<br>cuda-core-derive · 入口只选择派生语法和 trait 路径 | 24 | 3 | 1 |
| [cuda-core/Cargo.toml](packages/cuda-core/Cargo.md)<br>cuda-core · 写在依赖清单里的安全边界 | 46 | 5 | 0 |
| [cuda-core/src/lib.rs](packages/cuda-core/README.md)<br>cuda-core · 从导出面还原资源模型 | 56 | 6 | 0 |
| [cuda-repr/Cargo.toml](packages/cuda-repr/Cargo.md)<br>cuda-repr · 把最低层的约束留在零依赖包 | 9 | 1 | 0 |
| [cuda-repr/src/lib.rs](packages/cuda-repr/README.md)<br>cuda-repr · 位模式相同，为什么还不能互换引用 | 36 | 5 | 0 |

从[可复制地址](packages/cuda-async/37-device_buffer.rs.md)和[持有分配的盒子](packages/cuda-async/36-device_box.rs.md)读到[装填实参](packages/cuda-async/42-launch.rs.md)，看一次启动里谁负责保留存储。再用[三种求值阶段](packages/cuda-async/46-predicate.rs.md)检查主机何时可以代替设备判断边界。

根工作区的 `src/` 共 42 个 Rust 文件，另有两份 `build.rs` 和一份 `toolkit_target.rs`，合计 45 个。文件内的单元测试随源码一起读。还未逐段覆盖的独立材料如下，运行过用例不计作读完测试文件。

| 包 | `tests/` 下的 Rust 文件（含辅助代码和编译样本） | `.stderr` 诊断样本 | 包说明 |
| --- | ---: | ---: | ---: |
| [cuda-async](packages/cuda-async/README.md) | 7 份，2,177 行 | 0 | [README.md](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/README.md#L1-L260)，260 行 |
| [cuda-core](packages/cuda-core/README.md) | 30 份，2,380 行 | 11 份，374 行 | [README.md](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/README.md#L1-L48)，48 行 |

</details>

<details>
<summary>CuTe 预览</summary>

## CuTe 预览

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml](packages/cute-layout/Cargo.md)<br>cute-layout · 让布局只有一份数学定义 | 10 | 2 | 0 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs](packages/cute-layout/README.md)<br>cute-layout · 先数逻辑坐标，再找物理位置 | 212 | 14 | 0 |
| [cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml](packages/cute-rs/Cargo.md)<br>cute-rs · Tensor 视图和描述符编码分开 | 22 | 3 | 0 |
| [cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs](packages/cute-rs/README.md)<br>cute-rs · 把 tile、事务和参与者分成不同类型 | 107 | 10 | 0 |
| [cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml](packages/cutlass-primitives/Cargo.md)<br>cutlass-primitives · 指令包装的依赖边界 | 23 | 3 | 0 |
| [cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs](packages/cutlass-primitives/README.md)<br>cutlass-primitives · 能编译的寄存器预算仍可能等不到 | 168 | 9 | 2 |
| [cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml](packages/dialect-cute/Cargo.md)<br>dialect-cute · 保留语义，不把布局变成字符串 | 20 | 3 | 0 |
| [cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs](packages/dialect-cute/README.md)<br>dialect-cute · 从注册清单恢复一条矩阵乘的数据流 | 179 | 12 | 1 |

</details>

<details>
<summary>cuTile</summary>

## cuTile

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cutile-rs/cuda-tile-rs/Cargo.toml](packages/cuda-tile-rs/Cargo.md)<br>cuda-tile-rs · 空 dependencies 背后的 C++ 构建 | 22 | 2 | 0 |
| [cutile-rs/cuda-tile-rs/src/lib.rs](packages/cuda-tile-rs/README.md)<br>cuda-tile-rs · 一块外借字节如何交给 MLIR | 140 | 8 | 7 |
| [cutile-rs/cutile-benchmarks/Cargo.toml](packages/cutile-benchmarks/Cargo.md)<br>cutile-benchmarks · 测算子和测提交路径要分开 | 63 | 5 | 0 |
| [cutile-rs/cutile-benchmarks/src/main.rs](packages/cutile-benchmarks/README.md)<br>cutile-benchmarks · 跑 main 为什么没有数据 | 8 | 1 | 1 |
| [cutile-rs/cutile-compiler/Cargo.toml](packages/cutile-compiler/Cargo.md)<br>cutile-compiler · 输入 AST 与输出可执行体在一处会合 | 33 | 3 | 0 |
| [cutile-rs/cutile-compiler/src/lib.rs](packages/cutile-compiler/README.md)<br>cutile-compiler · 从模块可见性还原 JIT 的边界 | 38 | 5 | 0 |
| [cutile-rs/cutile-examples/Cargo.toml](packages/cutile-examples/Cargo.md)<br>cutile-examples · GPU 样例为什么也会卡在 CPU 指令 | 43 | 5 | 0 |
| [cutile-rs/cutile-examples/src/lib.rs](packages/cutile-examples/README.md)<br>cuTile 示例 · 看懂参考实现，也要复核参考值的量纲 | 160 | 10 | 8 |
| [cutile-rs/cutile-ir/Cargo.toml](packages/cutile-ir/Cargo.md)<br>cutile-ir · 描述程序的库可以脱离驱动 | 21 | 3 | 0 |
| [cutile-rs/cutile-ir/src/lib.rs](packages/cutile-ir/README.md)<br>cutile-ir · 为什么要单独提供读回器 | 34 | 4 | 0 |
| [cutile-rs/cutile-kernels/Cargo.toml](packages/cutile-kernels/Cargo.md)<br>cutile-kernels · 让可复用算子独立演进 | 22 | 2 | 0 |
| [cutile-rs/cutile-kernels/src/lib.rs](packages/cutile-kernels/README.md)<br>cutile-kernels · 为什么预热表里也有 cuBLAS | 88 | 6 | 1 |
| [cutile-rs/cutile-macro/Cargo.toml](packages/cutile-macro/Cargo.md)<br>cutile-macro · 走进编译器之前的生成层 | 29 | 3 | 0 |
| [cutile-rs/cutile-macro/src/lib.rs](packages/cutile-macro/README.md)<br>cutile-macro · 同一段 DSL 为什么需要两种表示 | 134 | 8 | 1 |
| [cutile-rs/cutile/Cargo.toml](packages/cutile/Cargo.md)<br>cutile · 用户只导入一包，底下需要哪些角色 | 44 | 5 | 0 |
| [cutile-rs/cutile/src/lib.rs](packages/cutile/README.md)<br>cutile · 沿一次向量加法读懂公开 API | 207 | 14 | 0 |

</details>

<details>
<summary>独立示例、工具、负例与教学副本</summary>

## 独立示例、工具、负例与教学副本

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs](others/device-only-kernels-686.md)<br>设备独立编译 · 关闭 host 时宏应少生成什么 | 43 | 3 | 2 |
| [cuda-oxide/crates/fuzzer/rustlantis/abi/src/lib.rs](others/abi-1062.md)<br>Rustlantis ABI · 分开表示大小与对齐 | 2 | 1 | 0 |
| [cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs](others/config-1066.md)<br>Rustlantis 配置 · 限制生成规模并保护既有种子 | 196 | 9 | 18 |
| [cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs](others/difftest-1069.md)<br>差分运行器 · 什么结果才算相同 | 345 | 14 | 20 |
| [cuda-oxide/crates/fuzzer/rustlantis/mir/src/lib.rs](others/mir-1090.md)<br>Rustlantis MIR · 生成器自己的描述语言 | 5 | 2 | 0 |
| [cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs](others/rangemap-1097.md)<br>RangeMap · 为什么可写访问需要切开区间 | 333 | 15 | 12 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs](others/embedded-kernel-lib-1729.md)<br>跨包的泛型内核 · 为什么需要合并 PTX 包 | 30 | 3 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs](others/kernel-lib-1735.md)<br>泛型内核库 · 类型实参和常量实参由谁决定 | 73 | 7 | 5 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs](others/merged-symbols-lib-1740.md)<br>合并 PTX 的库侧 · 设备符号也需要命名空间 | 84 | 6 | 4 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs](others/reprolib-1746.md)<br>跨包递归 · 依赖中的函数体为什么也得保留 | 14 | 2 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs](others/module-kernels-1759.md)<br>跨包的具体内核 · 为什么普通链接还要锚点 | 54 | 5 | 2 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/fake_cuda_intrinsics/src/lib.rs](others/cuda-intrinsics-1896.md)<br>指令负例 · 熟悉的编号出现在未知世代 | 14 | 2 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/fake_cuda_intrinsics/src/lib.rs](others/cuda-intrinsics-1907.md)<br>指令负例 · 已知世代里没有这个编号 | 14 | 2 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs](others/helper-lib-1961.md)<br>跨包闭包 · 设备收集不能假定每个 DefId 有名字 | 48 | 4 | 3 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs](others/hashmap_v2-2058.md)<br>hashmap_v2 · 抢到一个槽，能否保证每个键只出现一次 | 1555 | 33 | 36 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs](others/hashmap_v3-2065.md)<br>hashmap_v3 · 先找完同键，还是先复用墓碑 | 1599 | 30 | 43 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs](others/libmathdx-sys-2195.md)<br>libmathdx-sys · 如何在运行期得到另一份可链接 IR | 73 | 6 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs](others/shared-memory-helper-lib-2371.md)<br>跨包共享内存 · 只改变辅助函数的边界 | 57 | 5 | 1 |
| [cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs](others/qwen3_8b_cute-3291.md)<br>Qwen3 8B 预览 · 一份模型如何复用多个 CuTe 示例 | 116 | 6 | 0 |
| [rust-from-zero/module/src/lib.rs](others/pair-layout-5596.md)<br>教学模块 pair_layout · 用一行奇数个四位码理解布局 | 71 | 7 | 4 |
| [rust-from-zero/upstream/cuda-repr/src/lib.rs](others/cuda-repr-5609.md)<br>教学副本 · DeviceRepr 的表示约束 | 36 | 4 | 0 |

</details>

<details>
<summary>目标、链接与工具</summary>

## 目标、链接与工具

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml](packages/cuda-artifact-finalizer/Cargo.md)<br>cuda-artifact-finalizer · 让离线和线上使用相同的最终编译策略 | 20 | 3 | 0 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs](packages/cuda-artifact-finalizer/README.md)<br>cuda-artifact-finalizer · 为何把编译和链接从驱动装载中分开 | 633 | 23 | 19 |
| [cuda-oxide/crates/cuda-target-spec/Cargo.toml](packages/cuda-target-spec/Cargo.md)<br>cuda-target-spec · 目标策略不依赖当前机器 | 14 | 2 | 0 |
| [cuda-oxide/crates/cuda-target-spec/src/lib.rs](packages/cuda-target-spec/README.md)<br>cuda-target-spec · 同一张 5070 为什么会对应不同的目标判断 | 1020 | 40 | 52 |
| [cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml](packages/cuda-toolkit-discovery/Cargo.md)<br>cuda-toolkit-discovery · 先发现路径，再加载工具 | 12 | 2 | 0 |
| [cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs](packages/cuda-toolkit-discovery/README.md)<br>cuda-toolkit-discovery · 指定 CUDA 12.8，为什么还可能选到 13.0 的 ptxas | 860 | 33 | 42 |
| [cuda-oxide/crates/dialect-ptx/Cargo.toml](packages/dialect-ptx/Cargo.md)<br>dialect-ptx · 结构化操作从哪里来 | 17 | 2 | 0 |
| [cuda-oxide/crates/dialect-ptx/src/lib.rs](packages/dialect-ptx/README.md)<br>dialect-ptx · 重新打印和原文保真有什么分别 | 43 | 4 | 1 |
| [cuda-oxide/crates/fuzzer/Cargo.toml](packages/fuzzer/Cargo.md)<br>fuzzer · 差分测试的程序生成器在哪里 | 16 | 2 | 0 |
| [cuda-oxide/crates/fuzzer/src/lib.rs](packages/fuzzer/README.md)<br>fuzzer · 用小型 trace 比较两个执行结果 | 26 | 2 | 0 |
| [cuda-oxide/crates/libnvvm-sys/Cargo.toml](packages/libnvvm-sys/Cargo.md)<br>libnvvm-sys · 找到编译库不等于创建 CUDA Context | 15 | 2 | 0 |
| [cuda-oxide/crates/libnvvm-sys/src/lib.rs](packages/libnvvm-sys/README.md)<br>libnvvm-sys · 把动态库寿命和每次编译分开管理 | 1276 | 39 | 55 |
| [cuda-oxide/crates/nvjitlink-sys/Cargo.toml](packages/nvjitlink-sys/Cargo.md)<br>nvjitlink-sys · 把链接器做成按需使用的库 | 14 | 2 | 0 |
| [cuda-oxide/crates/nvjitlink-sys/src/lib.rs](packages/nvjitlink-sys/README.md)<br>nvjitlink-sys · 一轮链接为什么以消费所有权结束 | 1469 | 44 | 62 |
| [cuda-oxide/crates/oxide-artifacts/Cargo.toml](packages/oxide-artifacts/Cargo.md)<br>oxide-artifacts · 谁需要解析对象文件 | 18 | 3 | 0 |
| [cuda-oxide/crates/oxide-artifacts/src/lib.rs](packages/oxide-artifacts/README.md)<br>oxide-artifacts · 让设备代码随主机链接而存活 | 1531 | 50 | 76 |
| [cuda-oxide/crates/ptx-parse/Cargo.toml](packages/ptx-parse/Cargo.md)<br>ptx-parse · 原文与结构并存 | 13 | 2 | 0 |
| [cuda-oxide/crates/ptx-parse/src/lib.rs](packages/ptx-parse/README.md)<br>ptx-parse · 一份原文怎样变成多种查询 | 1796 | 49 | 129 |
| [cuda-oxide/crates/ptx-schedule/Cargo.toml](packages/ptx-schedule/Cargo.md)<br>ptx-schedule · 保留可追踪的指令顺序改动 | 21 | 2 | 0 |
| [cuda-oxide/crates/ptx-schedule/src/lib.rs](packages/ptx-schedule/README.md)<br>ptx-schedule · 从控制流还原可扰动位置 | 1031 | 32 | 30 |

</details>

<details>
<summary>编译与中间表示</summary>

## 编译与中间表示

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cargo-oxide/Cargo.toml](packages/cargo-oxide/Cargo.md)<br>cargo-oxide · 诊断命令能不能在缺少 Toolkit 时启动 | 33 | 3 | 0 |
| [cuda-oxide/crates/cargo-oxide/src/main.rs](packages/cargo-oxide/README.md)<br>cargo-oxide · 先决定构建模式，再决定设备产物 | 2041 | 42 | 39 |
| [cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml](packages/cuda-oxide-codegen/Cargo.md)<br>cuda-oxide-codegen · 适合放在哪一层的编译逻辑 | 36 | 4 | 0 |
| [cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs](packages/cuda-oxide-codegen/README.md)<br>cuda-oxide-codegen · 公共编译入口与内部钩子的区别 | 175 | 11 | 3 |
| [cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml](packages/cuda-oxide-mlir-export/Cargo.md)<br>cuda-oxide-mlir-export · 谁决定输出的 MLIR 方言 | 24 | 3 | 0 |
| [cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs](packages/cuda-oxide-mlir-export/README.md)<br>导出 MLIR · 注册规则之后还有哪些检查 | 58 | 5 | 0 |
| [cuda-oxide/crates/dialect-iket/Cargo.toml](packages/dialect-iket/Cargo.md)<br>dialect-iket · 观察意图的最小依赖 | 17 | 2 | 0 |
| [cuda-oxide/crates/dialect-iket/src/lib.rs](packages/dialect-iket/README.md)<br>dialect-iket · 作者想观察什么 | 30 | 3 | 1 |
| [cuda-oxide/crates/dialect-mir/Cargo.toml](packages/dialect-mir/Cargo.md)<br>dialect-mir · 保留 Rust 语义却不绑定 rustc | 17 | 2 | 0 |
| [cuda-oxide/crates/dialect-mir/src/lib.rs](packages/dialect-mir/README.md)<br>dialect-mir · 运算定义之外还要表达哪些事实 | 29 | 3 | 1 |
| [cuda-oxide/crates/dialect-nvvm/Cargo.toml](packages/dialect-nvvm/Cargo.md)<br>dialect-nvvm · 特定于 GPU 的操作仍可引用上层表示 | 18 | 2 | 0 |
| [cuda-oxide/crates/dialect-nvvm/src/lib.rs](packages/dialect-nvvm/README.md)<br>dialect-nvvm · GPU intrinsic 进入 IR 的位置 | 25 | 2 | 1 |
| [cuda-oxide/crates/iket-lower/Cargo.toml](packages/iket-lower/Cargo.md)<br>iket-lower · 用独立包回答怎么记录 | 14 | 2 | 0 |
| [cuda-oxide/crates/iket-lower/src/lib.rs](packages/iket-lower/README.md)<br>iket-lower · 从事件名走到物理插桩之前 | 30 | 3 | 0 |
| [cuda-oxide/crates/lean-exporter/Cargo.toml](packages/lean-exporter/Cargo.md)<br>lean-exporter · 给形式化模型一个窄入口 | 21 | 2 | 0 |
| [cuda-oxide/crates/lean-exporter/src/lib.rs](packages/lean-exporter/README.md)<br>lean-exporter · 如何避免“证明的是另一个程序” | 210 | 12 | 6 |
| [cuda-oxide/crates/llvm-export/Cargo.toml](packages/llvm-export/Cargo.md)<br>llvm-export · IR 类型和文本打印分层 | 26 | 3 | 0 |
| [cuda-oxide/crates/llvm-export/src/lib.rs](packages/llvm-export/README.md)<br>llvm-export · 谁负责保住 Rust 的证明，谁负责写出 LLVM | 3233 | 60 | 161 |
| [cuda-oxide/crates/mir-importer/Cargo.toml](packages/mir-importer/Cargo.md)<br>mir-importer · rustc 耦合实际到哪里结束 | 33 | 4 | 0 |
| [cuda-oxide/crates/mir-importer/src/lib.rs](packages/mir-importer/README.md)<br>mir-importer · 为什么先制造内存操作再消除 | 118 | 8 | 0 |
| [cuda-oxide/crates/mir-lower/Cargo.toml](packages/mir-lower/Cargo.md)<br>mir-lower · 降低阶段为什么不直接生成 LLVM 文本 | 26 | 3 | 0 |
| [cuda-oxide/crates/mir-lower/src/lib.rs](packages/mir-lower/README.md)<br>mir-lower · 哪些信息必须在降低之前用完 | 465 | 28 | 10 |
| [cuda-oxide/crates/mir-transforms/Cargo.toml](packages/mir-transforms/Cargo.md)<br>mir-transforms · 优化为什么能独立于后端插件 | 16 | 2 | 0 |
| [cuda-oxide/crates/mir-transforms/src/lib.rs](packages/mir-transforms/README.md)<br>mir-transforms · 何时展开循环 | 24 | 3 | 0 |
| [cuda-oxide/crates/nvvm-transforms/Cargo.toml](packages/nvvm-transforms/Cargo.md)<br>nvvm-transforms · 兼容工作落在哪个表示层 | 13 | 2 | 0 |
| [cuda-oxide/crates/nvvm-transforms/src/lib.rs](packages/nvvm-transforms/README.md)<br>nvvm-transforms · 同一输入为何有两套合法化规则 | 49 | 4 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml](packages/rustc_codegen_cuda/Cargo.md)<br>rustc_codegen_cuda · 为什么单独编一个 dylib | 63 | 6 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs](packages/rustc_codegen_cuda/README.md)<br>rustc-codegen-cuda · 一次类型检查，两条生成路径，最后一次链接 | 1747 | 48 | 46 |

</details>

<details>
<summary>补充文件</summary>

## 补充文件

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-macros/tests/device-only/Cargo.toml](others/685-Cargo.toml.md)<br>device-only 清单 · 怎样避免特性统一掩盖负例 | 21 | 2 | 0 |
| [cuda-oxide/crates/fuzzer/rustlantis/abi/Cargo.toml](others/1060-Cargo.toml.md)<br>Rustlantis ABI 清单 · 无外部依赖的布局量 | 8 | 1 | 0 |
| [cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs](others/1061-align.rs.md)<br>Rustlantis Align · 偏移后还剩多少对齐 | 114 | 7 | 9 |
| [cuda-oxide/crates/fuzzer/rustlantis/abi/src/size.rs](others/1063-size.rs.md)<br>Rustlantis Size · 为什么单独包装字节数 | 211 | 9 | 21 |
| [cuda-oxide/crates/fuzzer/rustlantis/config/Cargo.toml](others/1065-Cargo.toml.md)<br>Rustlantis 配置清单 · 配置读取与执行器分离 | 8 | 1 | 0 |
| [cuda-oxide/crates/fuzzer/rustlantis/difftest/Cargo.toml](others/1067-Cargo.toml.md)<br>Rustlantis 差分清单 · 把多后端执行放在外围 | 17 | 2 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/src/main.rs](others/1730-main.rs.md)<br>泛型包由谁装载 · 同一库声明的两份特化 | 96 | 6 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/src/main.rs](others/1736-main.rs.md)<br>泛型跨库的应用 · 把查名、查 PTX 与实机验算分开 | 306 | 13 | 3 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs](others/1741-main.rs.md)<br>合并 PTX 的应用侧 · 双向合并、六个内核、两种证据 | 282 | 15 | 7 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/src/main.rs](others/1747-main.rs.md)<br>跨包递归的应用 · 一个输出不等于一个线程 | 51 | 5 | 2 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/Cargo.toml](others/1752-Cargo.toml.md)<br>cuda_module_contract · 为什么是独立工作区 | 14 | 2 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md](others/1753-README.md.md)<br>cuda_module_contract · 将说明中的承诺与产物对照 | 93 | 6 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs](others/1754-main.rs.md)<br>cuda_module_contract · 同一个模块，数值通过却未通过产物测试 | 729 | 24 | 19 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/src/main.rs](others/1760-main.rs.md)<br>具体内核库的应用 · 链接保留、按名加载、计算结果分别验 | 190 | 8 | 2 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/src/main.rs](others/1897-main.rs.md)<br>负例调用者 · v2 不能被当作 v1 | 23 | 3 | 2 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_callable/src/main.rs](others/1900-main.rs.md)<br>指令负例 · 普通 Fn 组合器改变了调用形式 | 28 | 3 | 3 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_fn_pointer/src/main.rs](others/1903-main.rs.md)<br>指令负例 · 生成的内建函数不能任意转成函数指针 | 24 | 3 | 2 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/src/main.rs](others/1908-main.rs.md)<br>负例调用者 · v1 里没有 i9999 | 23 | 3 | 2 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/src/main.rs](others/1962-main.rs.md)<br>跨包闭包的调用者 · 让两种闭包都在设备路径可达 | 83 | 5 | 3 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/Cargo.toml](others/2054-Cargo.toml.md)<br>hashmap_v2 · 同一张表，两套驱动 | 33 | 3 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/run-bench.sh](others/2056-run-bench.sh.md)<br>hashmap_v2 · 为何额外指定 bench | 13 | 2 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs](others/2057-bench.rs.md)<br>hashmap_v2 · 吞吐率数字究竟包括哪些操作 | 556 | 12 | 13 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/main.rs](others/2059-main.rs.md)<br>hashmap_v2 · 12 个硬件场景能证明到哪一步 | 493 | 8 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/Cargo.toml](others/2061-Cargo.toml.md)<br>hashmap_v3 · 核心算法归库，驱动分开 | 32 | 2 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/run-bench.sh](others/2063-run-bench.sh.md)<br>hashmap_v3 · 单独跑对比 | 13 | 1 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs](others/2064-bench.rs.md)<br>hashmap_v3 · 重复率相同，局部排列为什么会改写结论 | 672 | 13 | 13 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/main.rs](others/2066-main.rs.md)<br>hashmap_v3 · 15 个场景里还缺哪一种删除 | 613 | 9 | 1 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/Cargo.toml](others/2488-Cargo.toml.md)<br>tilelib_relu · 一个工程如何同时生产和验证设备函数 | 33 | 3 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md](others/2489-README.md.md)<br>tilelib_relu · 如何读一份与实现进展不同步的说明 | 210 | 10 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu](others/2490-tile_caller.cu.md)<br>Tile C++ · 同一 CTA 分别验证三个固定导出 | 123 | 7 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu](others/2491-tile_caller_parametric.cu.md)<br>Tile C++ · 同一个名字为什么得到两个符号 | 141 | 6 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py](others/2492-call_from_cutile.py.md)<br>cuTile Python · 怎样避免只搜字符串产生的假阳性 | 242 | 11 | 0 |
| [cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs](others/2493-main.rs.md)<br>tilelib_relu · 从五个小函数逆推一套跨语言 ABI | 646 | 24 | 20 |
| [cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md](others/2613-tile-libraries.md.md)<br>Oxide 手册 · 从导出者角度审视 Tile 库 | 150 | 8 | 0 |
| [cuda-oxide/scripts/check-device-only-build.sh](others/4925-check-device-only-build.sh.md)<br>设备独立构建守卫 · 为什么清单和实际依赖图都要查 | 136 | 8 | 0 |
| [cutile-rs/cutile-book/guide/tile-libraries.md](others/5125-tile-libraries.md.md)<br>cuTile 手册 · 对照宿主配置、调用声明与内存义务 | 403 | 17 | 0 |
| [rust-from-zero/module/Cargo.toml](others/5594-Cargo.toml.md)<br>pair-layout 的清单 · 隔离教学包 | 9 | 2 | 0 |
| [rust-from-zero/module/src/main.rs](others/5597-main.rs.md)<br>四位布局示范 · 固定数据，改变每行宽度 | 12 | 2 | 1 |
| [rust-from-zero/module/tests/layout.rs](others/5598-layout.rs.md)<br>四位布局测试 · 为什么只测往返不够 | 43 | 5 | 5 |

</details>

<details>
<summary>设备接口与启动</summary>

## 设备接口与启动

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-device/Cargo.toml](packages/cuda-device/Cargo.md)<br>cuda-device · 纯内核依赖图怎么瘦下来 | 30 | 4 | 0 |
| [cuda-oxide/crates/cuda-device/src/lib.rs](packages/cuda-device/README.md)<br>cuda-device · 线程能用的语言和主机看见的契约 | 103 | 8 | 0 |
| [cuda-oxide/crates/cuda-host/Cargo.toml](packages/cuda-host/Cargo.md)<br>cuda-host · 哪些能力要在主机侧显式打开 | 38 | 5 | 0 |
| [cuda-oxide/crates/cuda-host/src/lib.rs](packages/cuda-host/README.md)<br>cuda-host · 带类型的调用还缺什么证明 | 187 | 13 | 0 |
| [cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml](packages/cuda-intrinsics-gen/Cargo.md)<br>cuda-intrinsics-gen · 一套指令要同时改多少个地方 | 19 | 2 | 0 |
| [cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs](packages/cuda-intrinsics-gen/README.md)<br>cuda-intrinsics-gen · 什么证据才足以加入一条指令 | 401 | 17 | 16 |
| [cuda-oxide/crates/cuda-intrinsics/Cargo.toml](packages/cuda-intrinsics/Cargo.md)<br>cuda-intrinsics · 只发布生成声明 | 12 | 2 | 0 |
| [cuda-oxide/crates/cuda-intrinsics/src/lib.rs](packages/cuda-intrinsics/README.md)<br>cuda-intrinsics · 函数体为何不负责运算 | 15 | 2 | 0 |
| [cuda-oxide/crates/cuda-macros/Cargo.toml](packages/cuda-macros/Cargo.md)<br>cuda-macros · 特性合并为什么会影响另一个包 | 57 | 5 | 0 |
| [cuda-oxide/crates/cuda-macros/src/lib.rs](packages/cuda-macros/README.md)<br>cuda-macros · 内核、模块与三类检查的入口 | 1386 | 38 | 18 |
| [cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml](packages/reserved-oxide-symbols/Cargo.md)<br>reserved-oxide-symbols · 把跨阶段的隐含名字写成规则 | 13 | 2 | 0 |
| [cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs](packages/reserved-oxide-symbols/README.md)<br>reserved-oxide-symbols · 把字符串约定做成编译器接口 | 1137 | 29 | 47 |

</details>

<details>
<summary>跨模型互操作</summary>

## 跨模型互操作

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/oxide-tile-export/Cargo.toml](packages/oxide-tile-export/Cargo.md)<br>oxide-tile-export · 为设备函数建立中间契约 | 17 | 3 | 0 |
| [cuda-oxide/crates/oxide-tile-export/src/lib.rs](packages/oxide-tile-export/README.md)<br>oxide-tile-export · cuTile 要调用 Rust 设备函数，双方怎样对齐 | 1086 | 33 | 40 |
| [cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml](packages/oxide-tile-provider-sys/Cargo.md)<br>oxide-tile-provider-sys · 外部头文件怎样进入 Rust 构建 | 16 | 2 | 0 |
| [cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs](packages/oxide-tile-provider-sys/README.md)<br>oxide-tile-provider-sys · 未知枚举值为什么不能直接塞进 Rust enum | 62 | 6 | 3 |
| [cuda-oxide/crates/oxide-tile-provider/Cargo.toml](packages/oxide-tile-provider/Cargo.md)<br>oxide-tile-provider · 实际回答汇编器回调的层 | 20 | 3 | 0 |
| [cuda-oxide/crates/oxide-tile-provider/src/lib.rs](packages/oxide-tile-provider/README.md)<br>oxide-tile-provider · 什么时候才决定提供哪份设备代码 | 128 | 7 | 0 |
| [cuda-oxide/crates/oxide-tilebc/Cargo.toml](packages/oxide-tilebc/Cargo.md)<br>oxide-tilebc · 窄用途的字节码写入器 | 16 | 2 | 0 |
| [cuda-oxide/crates/oxide-tilebc/src/lib.rs](packages/oxide-tilebc/README.md)<br>oxide-tilebc · 同一段计算为何有两份函数签名 | 487 | 18 | 17 |

</details>
