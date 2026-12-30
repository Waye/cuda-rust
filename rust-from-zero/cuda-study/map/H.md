<a id="h"></a>

# H　验证与性能

[导图总览](README.md) · [对应章节](../atlas/verify.md) · [逐段研读](../walk/README.md)

把一个结论拆成可以被反例推翻的命题。区分静态验证、真实执行、计时口径与本机工具链限制。

[H1 怎样证明一个内核正确？](#h1) · [H2 测到的是哪一段时间？](#h2) · [H3 5070 上验证了什么？](#h3)

<a id="h1"></a>

## H1　怎样证明一个内核正确？

把安全目标写清楚，再选择适用的证据。类型、契约、Lean、差分和真实设备检查各自只回答一部分问题。

一个无越界反例、一次输出一致或一个成功退出码，无法单独证明其他输入、调度与目标下都正确。

<a id="h11"></a>

### H11　区分索引、互斥和覆盖

Lean 报告以参数或静态对象列出实际证明的义务。入口属性、线程块形状和 requires 构成证明适用的前提。

**要留意的边界**　写入不冲突不推出全部写过，覆盖全部输出也不推出输入足够长。先看报告里真的列出了哪些结论。

**查源码**　[`proved_obligation_descriptions` codegen.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L79-L133) · [`parse_kernel_verification_spec` spec.rs L613](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L613-L814) · [`parse_contract_requires` spec.rs L534](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L534-L554) · [`DisjointSlice<'a, T, IndexSpace>::get_mut` disjoint.rs L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) · [`generate_requires_checks` contract.rs L714](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792)

**相关记录**　[disjoint.rs 逐段笔记](../walk/packages/cuda-device/223-disjoint.rs.md) · [contract.rs 逐段笔记](../walk/packages/cuda-macros/485-contract.rs.md)

**类型关系**　[`PreparedLaunch`](types.md#t164)

对读 [C13 把独占引用推迟到取值时](C.md#c13)。拿到一次合法写入资格，仍未证明所有输出都有人写。

对读 [C33 每次再验证输入关系](C.md#c33)。主机的大小关系是设备证明可以使用的一部分前提。

对读 [F32 先等空槽再承诺字节](F.md#f32)。屏障和精确传输量还需要检查跨操作关系。

<a id="h12"></a>

### H12　所有证明成功后再删断言

[优化专题 17 · 同样检查小于 256，哪一条可以删？](optimization.md#step-17)

先逐个翻译和检查有验证标记的内核，全部通过后再批量擦除相关断言。缓存把工具声明、库内容和完整生成源码都纳入判断。

**要留意的边界**　若验证到一半就开始修改模块，后续失败会留下部分已删除的检查。只用函数名也容易误用旧结论。

**查源码**　[`translate_function` translate.rs L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate.rs#L70-L81) · [`translate_mir_program` program.rs L483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L483-L4241) · [`verify_module_kernels` runner.rs L541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L541-L674) · [`proof_cache_key` runner.rs L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L111-L145) · [`check_generated_lean_in_cache` runner.rs L313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L313-L420)

对读 [D34 不要扩大指针偏移承诺](D.md#d34)。删除检查或强化假设之前都需要能回查的证明条件。

<a id="h13"></a>

### H13　用差分检查优化前后

[决策实验 08 · 关闭自动融合还能看到乘加指令吗？](decisions.md#step-08)

[优化专题 08 · 没人用返回值，原子加就能合并吗？](optimization.md#step-08)

分区检查用逐次检查版本作对照，比较优化后的结局和输出。另有案例把第二个张量故意缩短，查启动期拒绝是否生效。

**要留意的边界**　越界时从中止变为正常结束就是危险变化。只比较两次都成功的数值会漏掉这类错误。

**查源码**　[`placement_is_outcome_refining` differential_placement.rs L604](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665) · [`launch_checks_are_enforced_at_launch` differential_placement.rs L690](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L690-L701) · [`CUDATileFunctionCompiler<'m>::place_residual_check` placement.rs L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654) · [`kernels::try_insert_kernel` lib.rs L345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L345-L436) · [`insert_into_table_core` lib.rs L847](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L847-L967) · [`try_reclaim_deleted` lib.rs L753](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L753-L807) · [`GpuSwissMap::try_insert_bulk` lib.rs L1194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L1194-L1230)

**相关记录**　[哈希表的键唯一性与线程分组实验](../walk/hashmap-lab.md) · [lib.rs 逐段笔记](../walk/others/hashmap_v2-2058.md) · [lib.rs 逐段笔记](../walk/others/hashmap_v3-2065.md)

对读 [D22 证明只读再提取字段](D.md#d22)。同一项优化既要检查可成功情形，又要检查必须放弃的反例。

对读 [E24 用视图边界约束网格](E.md#e24)。编译器生成的条件要用运行时拒绝测试闭环验证。

对读 [E25 安排剩余检查的位置](E.md#e25)。外提检查的效果应通过逐次检查版本对照。

<a id="h14"></a>

### H14　先跑基线再扰动时序

PTX 工具列出候选位置，先运行基线。基线通过后再按种子插入延迟并保留位置报告。

**要留意的边界**　先核对原始指令还在。单块写回实验中，同行放置屏障和写回的 32 个改写里有 14 个丢了写回，分行对照都正常。即使变体真的只改时序，也要排除带计时输出的比较噪声。

**查源码**　[`Document<'source>::parse` lib.rs L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L220-L281) · [`ControlFlow::analyze` cfg.rs L188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L188-L222) · [`analyze_ptx` lib.rs L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L169) · [`run_campaign` campaign.rs L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L227-L351) · [`RunKind::baseline_verdict` campaign.rs L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L129) · [`perturb_ptx` lib.rs L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L172-L270) · [`classify_output_change` campaign.rs L722](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L722-L729) · [`injection_points` lib.rs L279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L279-L294) · [`EditScript::apply_with_map` edit.rs L148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L148-L198)

**相关记录**　[PTX 调度与同行写回的实机对照](../walk/schedule-lab.md) · [lib.rs 逐段笔记](../walk/packages/ptx-parse/README.md) · [cfg.rs 逐段笔记](../walk/packages/dialect-ptx/1037-cfg.rs.md) · [lib.rs 逐段笔记](../walk/packages/ptx-schedule/README.md) · [campaign.rs 逐段笔记](../walk/packages/ptx-schedule/1531-campaign.rs.md) · [edit.rs 逐段笔记](../walk/packages/ptx-parse/1525-edit.rs.md)

**类型关系**　[`Statement`](types.md#t2831) · [`Document`](types.md#t2813) · [`ControlFlow`](types.md#t2172) · [`Instruction`](types.md#t2824) · [`ScheduleSite`](types.md#t2852) · [`BasicBlock`](types.md#t2170) · [`InjectionOptions`](types.md#t2857) · [`InjectionDecision`](types.md#t2854) · [`EditScript`](types.md#t2807) · [`Rewrite`](types.md#t2856) · [`RewriteReport`](types.md#t2855) · [`SeedResult`](types.md#t2845) · [`RunKind`](types.md#t2842) · [`RunResult`](types.md#t2844) · [`CampaignSummary`](types.md#t2849)

对读 [B12 按负载特性选策略](B.md#b12)。一次时序扰动与一次轮询选流都不构成跨流顺序证明。

<a id="h15"></a>

### H15　把观测语义落实到指令

[决策实验 11 · 解码失败后，能接着用旧 KV 缓存吗？](decisions.md#step-11)

IKET 先按模块去重事件名、选择记录方法，再插入架构相关物理指令、移除编译期令牌并写元数据。

**要留意的边界**　事件编号有容量限制。原生模式超过 30 个名字会报错，架构变化也会影响记录方式。

**查源码**　[`plan_instrumentation` plan.rs L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/plan.rs#L51-L71) · [`select_instrument_method` method.rs L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/method.rs#L65-L97) · [`placeholder_config` physical.rs L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/physical.rs#L59-L83) · [`materialize` iket.rs L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L96-L271) · [`erase_token_plumbing` iket.rs L548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L548-L583)

对读 [D35 跨函数传播后再导出](D.md#d35)。语义化事件在导出前转化为可发出的指令与元数据。

<a id="h2"></a>

## H2　测到的是哪一段时间？

先固定输入和正确性，再说明计时的起点、终点、预热和同步方式。主机等待、驱动提交、设备执行和端到端时延不能混为一谈。

如果一次包含首次编译和读回，另一次只计设备重放，即使数值有巨大差距也不能归因于内核优化。

<a id="h21"></a>

### H21　分开冷启动和热缓存

磁盘缓存样例显式启用持久化，在两次进程启动中运行相同加法。计时从 add 前开始，包含读回与同步。

**要留意的边界**　进程级统计还可能计入填充内核。只看计数，容易误判被计时的那次加法是否命中。

**查源码**　[`main` jit_disk_cache.rs L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L34-L74) · [`TileKernel::jit_compile` tile_kernel.rs L1547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1547-L1576) · [`compile_bytecode_cached_at_controlled` cuda_tile_runtime_utils.rs L1013](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112)

**相关记录**　[tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md)

对读 [E31 用实际条件确定特化](E.md#e31)。特化键决定预热对之后的哪个请求有效。

<a id="h22"></a>

### H22　分离提交与等待开销

launch_overhead 分别测每次同步、每次等待、批量提交后统一同步。同一工作量可以有不同的主机等待次数。

**要留意的边界**　批量更快可能源于减少等待。冒烟配置主要验证基准能运行，可靠的性能对比还需完整采样。

**查源码**　[`launch_overhead` launch_overhead.rs L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L52-L218) · [`bench_config` launch_overhead.rs L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L220-L228) · [`ab_bench::run` slot_table.rs L515](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L515-L625) · [`ab_bench::ab_reactor_variants` slot_table.rs L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L629-L657)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [slot_table.rs 逐段笔记](../walk/packages/cuda-async/50-slot_table.rs.md)

**类型关系**　[`SlotTable`](types.md#t86) · [`RewriteReport`](types.md#t2855) · [`RunResult`](types.md#t2844)

对读 [A24 让主机借用覆盖复制](A.md#a24)。复制是否同步直接改变端到端计时。

对读 [E32 启动点和进程分层查找](E.md#e32)。启动点评估和查缓存也会占用主机提交时间。

对读 [H33 把 kHz 与 MHz 分清](H.md#h33)。性能比较要同时说明计量单位和计时边界。

对读 [B15 同步接口也要收尾](B.md#b15)。同步返回点和批量等待的位置会改变测量边界。

<a id="h23"></a>

### H23　用同流事件包围图重放

[决策实验 14 · 图能反复重放，为什么还要复制输入输出？](decisions.md#step-14)

MoE 样例先比较直接启动和图重放的输出，再在同一流上用事件包围多次重放，排除预热与结果检查。

**要留意的边界**　这个口径不含完整请求准备。若中途有提交失败，还须等待已提交工作结束才能释放资源。

**查源码**　[`main` nvfp4_moe.rs L800](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L800-L873) · [`time_graph` nvfp4_moe.rs L769](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L769-L798) · [`check_output` nvfp4_moe.rs L733](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L733-L765)

对读 [B31 结束捕获也处理失败](B.md#b31)。捕获开销和重放开销属于不同时间区间。

<a id="h24"></a>

### H24　量化前先选误差度量

[决策实验 15 · FP4 方向相同，幅值会差 64 倍吗？](decisions.md#step-15)

[决策实验 12 · 分片注意力为什么不能平均局部答案？](decisions.md#step-12)

[决策实验 02 · 初筛最快，为什么没有换掉原配置？](decisions.md#step-02)

一处推理基准用 f64 累积余弦相似度，另一处 MoE 示例先拒绝非有限值，再检查按参考全局幅度归一的最大误差。

**要留意的边界**　余弦对整体系数不敏感，全局幅度可能掩盖小值的相对误差。要结合下游需求解释两者。

**查源码**　[`cosine_similarity_bf16` benchmark.rs L824](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L824-L837) · [`check_output` nvfp4_moe.rs L733](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L733-L765) · [`Qwen3Engine::forward_nvfp4` benchmark.rs L747](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L747-L819)

**相关记录**　[模型、精度与计时](../atlas/models.md)

对读 [F33 等数据就绪再执行 MMA](F.md#f33)。低精度矩阵运算应配合看缩放片段与误差量纲。

<a id="h25"></a>

### H25　按产品请求界定范围

Qwen3 基准从构造的隐藏向量开始，结果继续喂入下一步。语音基准复用已装载引擎，从准备好的 token 测到完整波形。

**要留意的边界**　两者的边界都比冷启动请求窄。报告时要说明有没有装载模型、预处理、读回和一致性检查。

**查源码**　[`run_benchmark` benchmark.rs L840](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L840-L984) · [`benchmark` tts.rs L850](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L850-L901)

**相关记录**　[模型、精度与计时](../atlas/models.md)

对读 [B31 结束捕获也处理失败](B.md#b31)。测量请求时先决定是否把捕获、初始化等一次性准备算进去。

<a id="h3"></a>

## H3　5070 上验证了什么？

Windows 与 RTX 5070 Laptop GPU 提供这组观测的环境。下列实验包含真实设备运算，也包含只检查工具和路径的主机实验。

指定某个硬件型号不能保证所有后端可用。测试报告把执行、明确跳过、环境受限和原版失败分开记录。

<a id="h31"></a>

### H31　漏一个位置也能零报错

sum_pairs 预填 −1，1025 项只发 1024 个线程时最后一项未变。发 1280 个线程后末项为 3072。输入短一项则在提交前被拒绝。

**要留意的边界**　这是独立实验的实测，未开启 Lean。memcheck 没发现非法访问，哨兵和逐项比对才发现漏写。

**查源码**　[`LaunchConfig::for_num_elems` launch.rs L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52) · [`generate_requires_checks` contract.rs L714](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792)

**相关记录**　[5070 实机结果](../lab/evidence.md) · [复现实验代码](../lab/experiment.md) · [launch.rs 逐段笔记](../walk/packages/cuda-core/88-launch.rs.md) · [contract.rs 逐段笔记](../walk/packages/cuda-macros/485-contract.rs.md)

**类型关系**　[`Document`](types.md#t2813) · [`ScheduleSite`](types.md#t2852) · [`InjectionDecision`](types.md#t2854) · [`CampaignSummary`](types.md#t2849)

对读 [C35 用哨兵检查没有发生的写](C.md#c35)。同一实验从算法覆盖和设备观测两个角度阅读。

对读 [G11 把声明、策略与证据对齐](G.md#g11)。覆盖目录和在硬件上验证输出是两种证据。

<a id="h32"></a>

### H32　反查随机数的端点

CUDA 13.0 这次种子 123 的 f32 试验在零基位置 20,514,413 读到位型 0x3f800000，即 1.0，与本地函数注释所写的右开区间冲突。

**要留意的边界**　一个反例足以推翻不可能出现 1.0 的说法。样本无法说明 0 的全域性质，也不能据此推断 f64 分布。

**查源码**　[`curand::RNG::generate_uniform_f32` api.rs L423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L423-L425)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [api.rs 逐段笔记](../walk/packages/cuda-core/79-api.rs.md)

对读 [A23 重解释要检查位模式](A.md#a23)。类型合法的 f32 仍可能违反更强的数值区间说明。

<a id="h33"></a>

### H33　把 kHz 与 MHz 分清

设备属性读出 1,425,000 kHz。cuTile 示例把它送入按 MHz 计算的 5090 公式。与先除 1000 再传入相比，两条路径结果相差 1000 倍。

**要留意的边界**　这个实验只比较示例换算。它没有测量本机 5070 的实际吞吐，也不能给出 5090 的真实性能。

**查源码**　[`rtx_5090_tensorcore_f16_sol_tflops` lib.rs L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L137-L141) · [`rtx_5090_tensorcore_f16_sol_tflops_at` lib.rs L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L120-L134)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [lib.rs 逐段笔记](../walk/packages/cutile-examples/README.md)

对读 [H22 分离提交与等待开销](H.md#h22)。性能比较要同时说明计量单位和计时边界。

<a id="h34"></a>

### H34　隔离 Windows 输出路径

llvm-export 的集成测试把 llvm-as 输出写到 /dev/null，本机原版失败。仅在仓库外副本改为标准输出参数 - 后，两侧诊断断言均通过。

**要留意的边界**　这支持本机输出路径的解释。仓库原测试未改，这项仍记为失败。另有需要特定 CUTLASS 工具链的用例未执行。

**查源码**　[`run_llvm_as` debug_info.rs L3213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs#L3213-L3227) · [`official_spec_for` cutlass_toolchain.rs L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L98)

**相关记录**　[本轮实测与限制](../walk/checks.md)

**类型关系**　[`RunKind`](types.md#t2842)

对读 [D24 用到达定义替换读取](D.md#d24)。优化后的调试信息还要经得起实际汇编器校验。

对读 [G25 分别查镜像结构和入口](G.md#g25)。构建失败应分开核查文件输出、镜像格式与实际入口。

<a id="h35"></a>

### H35　分别确认库与可执行文件

只把子进程的 CUDA_TOOLKIT_PATH 切到 12.8。一般发现接口先找到了 PATH 上的 13.0 工具。PtxAssembler 却先查根目录，实际选中了 12.8。

**要留意的边界**　候选顺序取决于调用入口。另用两版工具核对两种库、libdevice 和汇编器的文件摘要，并比较设备上执行的乘加指令。

**查源码**　[`root_candidates_from_env` lib.rs L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L106-L146) · [`windows_runtime_library_candidates` lib.rs L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L202-L222) · [`libdevice_candidates_from_roots` lib.rs L380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L380-L385) · [`toolkit_executable_candidates_from_roots_and_path` lib.rs L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L399-L428) · [`PtxAssembler::discover` ptx.rs L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L277-L300) · [`ptxas_candidates` ptx.rs L416](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L416-L445) · [`PtxAssembler::ptxas_digest` ptx.rs L314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L314-L320) · [`NvvmCompiler::libnvvm_digest` nvvm.rs L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L91-L99) · [`LtoLinker::nvjitlink_digest` link.rs L68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L68-L76)

**相关记录**　[归档、链接与加载器五组实测](../walk/link-lab.md) · [本轮实测与限制](../walk/checks.md) · [lib.rs 逐段笔记](../walk/packages/cuda-toolkit-discovery/README.md) · [ptx.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/205-ptx.rs.md) · [nvvm.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/202-nvvm.rs.md) · [link.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/201-link.rs.md)

**类型关系**　[`FinalizationOptions`](types.md#t271) · [`NvvmCompiler`](types.md#t269) · [`LoadedNvvmTool`](types.md#t268) · [`MaterializerHandshakeV1`](types.md#t277) · [`LoadedLinkerTool`](types.md#t265) · [`LibNvvm`](types.md#t2376) · [`PinnedToolProvenance`](types.md#t276)

对读 [A11 分开检查头文件与设备](A.md#a11)。构建时选的声明与运行时找到的库可能来自不同安装。

对读 [G24 明确交给哪一套工具](G.md#g24)。能查到编译工具不代表它们来自同一套安装。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`lean-exporter`**　将受支持的标量 MIR 子集导出给 Lean 验证模型。证明范围受可翻译操作和显式前提限制，不能从单个证明推出整个程序正确。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs) · [依赖依据](dependencies.md#p31) · [清单研读](../walk/packages/lean-exporter/Cargo.md) · [入口研读](../walk/packages/lean-exporter/README.md)

**`fuzzer`**　通过适配器和轨迹接口比较编译结果。内部 rustlantis 是独立生成工具，不作为业务运行时的 Cargo 依赖。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs) · [依赖依据](dependencies.md#p22) · [清单研读](../walk/packages/fuzzer/Cargo.md) · [入口研读](../walk/packages/fuzzer/README.md)

**`dialect-iket`**　记录在内核中希望观察的事件及其语义，暂不绑定采样手段。后端因此可以决定消除观测点或插入具体记录动作。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs) · [依赖依据](dependencies.md#p18) · [清单研读](../walk/packages/dialect-iket/Cargo.md) · [入口研读](../walk/packages/dialect-iket/README.md)

**`iket-lower`**　把语义事件、目标能力与兼容策略合成插桩计划，编码事件名和元数据。将测量策略与被测内核分离，便于比较不同观测开销。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs) · [依赖依据](dependencies.md#p30) · [清单研读](../walk/packages/iket-lower/Cargo.md) · [入口研读](../walk/packages/iket-lower/README.md)

**`dialect-ptx`**　把 PTX 文本投影成结构化操作，在保留源码关系的同时支持指令级分析。与直接面向 Rust 的 MIR 方言处在不同阶段。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs) · [依赖依据](dependencies.md#p21) · [清单研读](../walk/packages/dialect-ptx/Cargo.md) · [入口研读](../walk/packages/dialect-ptx/README.md)

**`ptx-parse`**　保留原始文本位置并解析 PTX 结构。没有变动的内容可原样回写，降低分析工具破坏汇编细节的风险。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs) · [依赖依据](dependencies.md#p44) · [清单研读](../walk/packages/ptx-parse/Cargo.md) · [入口研读](../walk/packages/ptx-parse/README.md)

**`ptx-schedule`**　从 PTX 构建调度分析并实施可复现的指令顺序扰动。得到候选顺序后还需用真实硬件验证性能和行为。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs) · [依赖依据](dependencies.md#p45) · [清单研读](../walk/packages/ptx-schedule/Cargo.md) · [入口研读](../walk/packages/ptx-schedule/README.md)

**`cutile-benchmarks`**　把数据准备、算子调用、同步与计时条件放进基准。需要区分首次编译与稳态、算子与端到端时间。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml) · [main.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs) · [依赖依据](dependencies.md#p359) · [清单研读](../walk/packages/cutile-benchmarks/Cargo.md) · [入口研读](../walk/packages/cutile-benchmarks/README.md)

**`cutile-examples`**　用可执行的小程序展示 API 组合、异步与互操作，阅读时先看输入和独立验收条件，再回溯生成器。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs) · [依赖依据](dependencies.md#p365) · [清单研读](../walk/packages/cutile-examples/Cargo.md) · [入口研读](../walk/packages/cutile-examples/README.md)
