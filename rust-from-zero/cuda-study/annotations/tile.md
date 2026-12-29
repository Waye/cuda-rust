# cuTile 与即时编译 · 源码批注

[回到正文](../atlas/tile.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cutile-rs/cuda-tile-rs/src/lib.rs`

- [`register_all_dialects` · L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L41-L43)　把 cuda-tile 方言注册进调用者提供的 MLIR 注册表。原始句柄的有效性仍由调用者负责，这条路径用于与原生工具交互。

- [`string_ref` · L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L59-L64)　用地址和长度创建不持有内存的 MlirStringRef。Rust 切片要活到 C 接口用完为止，返回的结构没有通过 Rust 生命周期表达这一点。

- [`module_parse` · L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L78-L86)　把底层解析器的空句柄转换成 None。调用者仍要准备有效上下文和已加载方言，不能把解析失败一律归为语法错误。

## `cutile-rs/cutile-benchmarks/benches/launch_overhead.rs`

- [`kernels::gemm` · L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L31-L47)　固定形状的 GEMM 使用 k / BK 轮循环并声明 unchecked_accesses。迁移到不能整除的 k 之前需要重新处理尾段以及访问边界。

- [`launch_overhead` · L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L52-L218)　比较逐次同步、逐次等待与批量提交后统一同步。三个计时区间含有不同的等待成本，观察到的差异不能直接解释为内核指令变快。

- [`bench_config` · L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L220-L228)　冒烟配置缩短统计流程并单独保存基线。它用于验证基准能运行，性能判断应看完整采样配置。

## `cutile-rs/cutile-compiler/src/compile_api.rs`

- [`KernelCompiler<F>::l2_cache_key` · L234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L234-L258)　计算持久缓存键时需要先生成实际字节码并考虑链接库，虽不必加载 CUDA 模块，依旧要处理编译工具链的格式选择。

- [`KernelCompiler<F>::compile` · L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L263-L265)　提供不要求 GPU 或驱动的前端编译入口，可单独检查生成的 IR、启动规则与检查分布。执行结果仍需设备测试。

- [`KernelCompiler<F>::compile_resolved` · L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L332)　将特化信息还原成编译器输入，可选地附上目标版本，编译后分别导出模块、检查统计和启动规则，便于做结构化回归测试。

## `cutile-rs/cutile-compiler/src/compiler/_function.rs`

- [`CUDATileFunctionCompiler<'m>::deny_residual_check` · L480](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L480-L497)　在确实需要发射设备检查的位置执行 deny_in_kernel_checks 策略。严格模式下给出编译诊断，调用者可以改变分区或补充可验证的前提。

- [`CUDATileFunctionCompiler<'m>::compile` · L1009](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1009-L1041)　把全局量和入口装配为 Tile IR Module，若已提供目标能力则在返回前检查完整模块。这使带目标的无驱动编译测试也能及早报告不支持的操作。

- [`CUDATileFunctionCompiler<'m>::compile_entry_function` · L1168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1168-L1318)　将形参绑定到入口块参数，并在值上记录可变性和来源。内联后局部变量可能改名，后续越界证明仍需追溯原始张量。

- [`CUDATileFunctionCompiler<'m>::get_validator` · L1320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1320-L1326)　把编译期间累积的启动条件附加到校验器副本。提前取快照会导致主机错过已从设备侧移除的检查。

## `cutile-rs/cutile-compiler/src/compiler/_module.rs`

- [`CUDATileModules::from_kernel` · L356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L356-L456)　从内核模块沿 use 依赖扩展工作集。分别对注册键和实际模块路径去重，同一实现通过多个重导出被发现时只需收集一次。

## `cutile-rs/cutile-compiler/src/compiler/checks/goals.rs`

- [`fold_static` · L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L102-L115)　用已知坐标范围和向上取整的块数判断访问是否合法。返回值区分缺少静态信息与已经确定越界，后者有明确的诊断依据。

- [`CUDATileFunctionCompiler<'m>::form_axis_goals` · L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L129-L150)　先按维度映射找出真正被索引的轴，再组合块长、静态范围及索引。所有消除或保留检查的决策都以这套轴信息为起点。

- [`CUDATileFunctionCompiler<'m>::discharge_by_block_id_axiom` · L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282)　利用块号必定小于实际网格大小的事实，将块号合法性转换为启动网格与可用块数之间的约束。运行时须校验即将提交的那个网格。

## `cutile-rs/cutile-compiler/src/compiler/checks/mod.rs`

- [`CUDATileFunctionCompiler<'m>::compile_check_partition_access` · L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L78-L250)　按坐标轴建立分区访问的上下界目标，依次寻找静态依据和启动期条件。仍无法证明的普通分区访问进入设备检查放置阶段。

- [`CUDATileFunctionCompiler<'m>::compile_check_bounded_partition_access` · L258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L258-L401)　有界分区要求边界约束来自可识别的来源或可验证的启动条件。仍不确定时直接给出编译错误，兑现这类接口对检查代价的约束。

## `cutile-rs/cutile-compiler/src/compiler/checks/placement.rs`

- [`CUDATileFunctionCompiler<'m>::classify_hoist` · L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L97-L254)　判断检查能否移出循环，需要考虑迭代变量范围及控制流。一次 continue 就可能让某个极端下标在实际循环中永远不被访问。

- [`CUDATileFunctionCompiler<'m>::place_residual_check` · L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654)　把剩余检查放到可证明有效的循环前置位置或原访问点。在设备端生成检查前统一执行严格模式策略，避免某条放置路径绕开限制。

## `cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs`

- [`serialize_tile_ir_bytecode_for_version` · L595](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633)　在指定版本下依次检查定义是否可见和字节码索引是否一致，再调用写入器。把目标版本与字节一起返回，便于后续缓存使用同一份选择。

- [`compile_bytecode_cached_at_controlled` · L1013](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112)　没有安装持久存储时直接交给 tileiras，命中候选则先核验条目。库文件在链接中发生变化时跳过写缓存，避免发布键与内容不符的版本。

## `cutile-rs/cutile-compiler/src/jit_cache.rs`

- [`l2_key` · L738](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L738-L765)　跨进程复用以序列化后的字节码、目标、编译选项、汇编器指纹和实际链接库信息为准，避免只看入口模块而漏掉依赖变化。

- [`decode_entry` · L856](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L856-L894)　根据格式、长度、请求参数及内容校验值判定条目能否使用。信息不一致就按未命中处理，不会把截断的设备代码交给驱动。

## `cutile-rs/cutile-compiler/src/passes/node_ids.rs`

- [`assign_expr_ids` · L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L28-L31)　给函数体表达式建立编号，使类型推断记录和之后改写的调用点能对应起来。源码位置本身不足以替代这样的内部身份。

## `cutile-rs/cutile-compiler/src/passes/type_inference.rs`

- [`infer_function` · L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L402-L433)　结合已实例化的泛型和起始类型推断 DSL 函数体。下游调用改写需要使用此次推断选出的实现，才能保持同名方法的含义一致。

## `cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs`

- [`lower_function` · L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L79-L84)　依据类型检查的结果将适用的分派包装调用改写成方法调用。这里需要先知道接收者及所选实现，不能靠函数同名就替换。

## `cutile-rs/cutile-compiler/src/specialization.rs`

- [`compute_spec` · L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187)　从实际地址、形状和步长提取对齐、整除、单位步长及元素是否分离的提示。不同指针可共享同一组提示，切片改变起点时仍须重新计算。

## `cutile-rs/cutile-examples/examples/async_add.rs`

- [`main` · L9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L9-L35)　第二次加法直接消费前一次返回的 sum 和 y，最后才把结果复制给主机。这个例子可以同时检验参数归还顺序、流内依赖和设备中间值复用。

## `cutile-rs/cutile-examples/examples/jit_disk_cache.rs`

- [`main` · L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L34-L74)　用相同的 1024 元素加法观察两次进程启动。先显式开启持久缓存，再填充输入和输出，计时从 add 前开始，覆盖读回与同步。进程计数还包含填充内核，两种口径须分开。

## `cutile-rs/cutile-examples/examples/nvfp4_moe.rs`

- [`launch` · L507](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L507-L520)　对同一 GraphNode 选择流上同步执行或录入图。阶段构造逻辑只写一份，两条执行路径可以接受相同的数值检查。

- [`run_routing` · L522](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L522-L573)　按令牌数乘每个令牌的路由数选择两两比较或直方图。大规模路径额外使用计数和偏移缓冲，算法切换会改变资源需求。

- [`run_pipeline` · L722](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L722-L731)　用共享的张量集合串起路由、量化、两次全连接和最终合并。这里是检查各阶段中间布局是否相容的最短入口。

- [`check_output` · L733](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L733-L765)　先拒绝非有限结果，再以参考值全局最大绝对值和 1 的较大者为尺度比较最大绝对误差。这里判断的是整个样本的归一化误差。

- [`time_graph` · L769](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L769-L798)　在同一 CUDA 流用两个事件包围多次图重放，排除预热和检查时间。即便中途提交失败也会同步流，避免过早释放资源。

- [`main` · L800](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L800-L873)　对每个批量先检查直接启动，再捕获并核对图重放，两者通过后才进入可选计时。人工构造的常数权重容许解析参考值，但不覆盖所有模型输入。

## `cutile-rs/cutile-examples/src/requirements.rs`

- [`Requirements::check` · L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L51-L56)　先向编译器查询该设备实际选定的工具链与目标，把发现失败作为错误传出。这样缺失工具链不会悄悄变成测试跳过。

- [`Requirements::report` · L58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L58-L71)　只有成功获取目标且发现能力不满足才打印 SKIP 并返回 Ok(false)。自动化统计应区分退出成功与内核实际执行。

- [`Requirements::validate` · L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L73-L78)　先检查示例依赖的具体特性，再借空模块复用编译器的架构和格式版本门槛，避免两份硬件支持表逐渐分歧。

## `cutile-rs/cutile-ir/src/builder/mod.rs`

- [`OpBuilder::build` · L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/builder/mod.rs#L121-L149)　先为操作分配编号，再为每个结果记录产生它的操作及结果序号。构建完成后仍要把操作放到相应块中，才能决定程序顺序。

- [`build_single_block_region` · L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/builder/mod.rs#L191-L200)　把单块区域、块编号和参数值一起交给上层。入口函数可以先绑定参数，再生成真正的计算指令。

## `cutile-rs/cutile-ir/src/bytecode/writer.rs`

- [`write_bytecode_version` · L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L44-L136)　根据实际使用的预览操作选择头标志，预扫描类型、常量和字符串，然后分段写入。请求的格式必须同时支持模块用到的特性。

## `cutile-rs/cutile-ir/src/capabilities.rs`

- [`TargetCapabilities::validate_module` · L143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L143-L187)　同时核对 GPU 架构、格式版本和具体操作所需能力。仅发现一个可运行的汇编器不足以保证目标能接受这个模块。

## `cutile-rs/cutile-ir/src/ir/module.rs`

- [`Module::uses_preview_ops` · L190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L190-L194)　只遍历入口可达的嵌套操作决定是否需要预览标记，孤立分配的操作不应改变输出文件的兼容性。

- [`Module::foreign_callees` · L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L198-L211)　从实际可达的外部调用中提取排序去重后的符号集合，给按需链接提供稳定输入。

- [`Module::verify_dominance` · L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L226-L248)　检查每个值是否在使用位置可见，例如子区域能读取父区域中此前已定义的值，反向引用则需要特殊处理。

- [`Module::verify_bytecode_indices` · L341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L341-L384)　模拟写入器在块内分配编号和离开块时回退的过程。一个结构正确的 IR 仍可能因序列化时编号不一致而无法被读取。

## `cutile-rs/cutile-ir/src/toolchain.rs`

- [`negotiate_bytecode_version` · L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108)　优先查询目标可执行文件支持的字节码版本，必要时用代表性模块试编译。显式指定版本不受支持就报错，避免静默降级改变行为。

## `cutile-rs/cutile-kernels/cutile/attention_f32.rs`

- [`kernels::fmha` · L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/attention_f32.rs#L23-L43)　从输出分区推得当前块独占的查询行，块号的第三轴决定查询位置，第一轴定位 KV 头。把布局解释留在入口，主体只接收标准化行块。

- [`kernels::fmha_query_grid` · L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/attention_f32.rs#L56-L75)　交换网格轴承担的角色，改用第一轴处理查询行、第二轴表示头，仍然调用 attention_rows。可变布局和重复使用的数值核心由此分离。

- [`kernels::attention_rows` · L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/attention_f32.rs#L77-L176)　循环读取键值块，更新每行的最大值、归一化总量与加权和。遇到更大分数要同步缩放旧分母和旧分子，才能避免保存完整分数矩阵。

## `cutile-rs/cutile-kernels/cutile/pointwise.rs`

- [`add_2d_f16_module::add_2d_f16` · L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L20-L35)　把输出限定在一行的 BLOCK_SIZE 列，再用块坐标读取两个输入的相同区域。可写块定义独占区域，只读块显式选择行和列。

- [`silu_mul_2d_f16_module::silu_mul_2d_f16` · L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L50-L75)　同一块中读取门控和上投影的半精度值，转成 f32 做 SiLU 与乘法，最后转回 f16 写一次。减少中间张量往返的代价是块内要保留更多临时值。

- [`vector_ops::add` · L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L172-L180)　可写 z 的静态块形状 S 同时约束两次 load_like，两个只读输入仍保留动态长度。启用 deny_in_kernel_checks 会拒绝无法消除设备端检查的特化版本。

- [`vector_ops::saxpy` · L183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L183-L192)　先把标量系数广播为 y 的块形状，再用同一块完成读取和回写。这个接口既描述算术，也限定了对原有 y 的独占更新范围。

## `cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs`

- [`kernels::finalize_kernel` · L1286](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L1286-L1326)　根据 token 与路由槽找到专家输出，以 f32 累加加权结果后写回 bf16。移位和掩码拆组依赖 tile_n 为二的幂，直接写入的范围由外部调度保证。

## `cutile-rs/cutile-macro/src/_module.rs`

- [`module` · L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L198-L223)　解析模块及其属性，区分框架内部的 crate 路径与外部的 cutile 路径。同时保留 token 文本，为无法取到原始源码的情形提供回退。

- [`process_items` · L242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L242-L350)　递归处理模块项，保留命名空间，把可由 rustc 处理的项目与 GPU 入口启动器分别收集。JIT 仍可从展开前文本看到嵌套模块。

- [`module_inner` · L353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L353-L444)　一份模块同时产生主机侧代码、可重建的模块 AST 与本模块源码摘要。摘要无法反映其他依赖模块的变化，因此仅靠它不足以跨进程复用二进制。

- [`function` · L661](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L661-L734)　先规范化入口参数中的同模块类型别名，再验证签名。对带秩多态标记的函数另行生成分派结构，避免让每个调用点自己解释形状泛型。

- [`kernel_launcher` · L863](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L863-L1111)　为公开入口、设备符号和启动器生成对应名称，再从同一签名推导存储及归还参数的类型。设备写入完成后主机能重新取得输入对象。

- [`emit_module_ast_self_and_registry_entry` · L1173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1173-L1217)　捕捉原始文件、起始行列和模块正文，使之后重新解析的 DSL 仍能回指用户源文件。退回 token 字符串时，注释等信息可能丢失。

- [`emit_ast_self_and_registry` · L1227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1227-L1279)　生成按需重建本模块 AST 的函数，并把绝对模块路径和构造函数放入链接期注册表。运行期据此找到跨模块调用的实现。

## `cutile-rs/cutile-macro/src/kernel_launcher_generator.rs`

- [`generate_kernel_launcher` · L502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344)　从核函数签名生成执行、解析特化与参数封送代码。应特别对照缓存分支汇合后仍执行的网格及启动条件校验。

- [`get_tensor_code` · L1745](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1745-L1936)　区分普通张量与映射分区，从元素类型、形状泛型及可变性推导启动参数。映射形状有独立的泛型来源，不能混入张量形状。

## `cutile-rs/cutile-macro/src/lib.rs`

- [`module` · L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L132-L134)　属性宏的公共入口直接移交 _module。追踪设备代码生成应继续读宏展开后保留的模块构造器和运行时编译器。

## `cutile-rs/cutile-macro/src/shadow_dispatch.rs`

- [`emit_shadow_dispatch` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/shadow_dispatch.rs#L82-L104)　生成辅助 trait、各秩的实现和公开包装函数，让 rustc 进行方法分派。独立的输入输出秩会带来实现组合数量的增长。

## `cutile-rs/cutile-macro/src/validate_dsl_syntax.rs`

- [`validate_entry_point_parameters` · L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L106-L155)　按值传入普通 Tensor 会被拒绝，可变和只读引用需要不同的主机绑定。MappedPartitionMut 自身封装了访问协议，反而按值传入。

## `cutile-rs/cutile/src/_core.rs`

- [`core::store_tile_1d` · L2522](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L2522-L2547)　一维存储取当前块号作为目标坐标，并把新完成令牌放回张量。这里描述块内访存的依赖，主机端仍有独立的流完成机制。

- [`core::StoreTileAtCurrentBlock<Tile<E, S>> for Tensor<E, S>::store` · L2784](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L2784-L2786)　一维 Tensor 和写入 Tile 共享形状参数 S，再转交 store_tile_1d。调用点省去索引，但类型仍要求整块形状匹配。

- [`core::LoadTileLike<Tensor<E2, S>> for Tensor<E1, X>::load_tile_like` · L2836](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L2836-L2860)　使用目标块形状构造零填充的只读视图，按当前块号加载源张量。该实现解释了 load_like 如何继承输出的切分方式。

- [`core::LoadTileLike<Tensor<E2, S>> for Tensor<E1, X>::load_like` · L2862](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L2862-L2864)　一维简写直接委托给 load_tile_like。要查补零策略和当前块号，需进入上方对应秩的实现。

## `cutile-rs/cutile/src/api.rs`

- [`zeros` · L507](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L507-L511)　零初始化转交 full，返回可组合的 DeviceOp。跟踪一次首次启动的 JIT 开销时也要算入填充内核。

- [`ones` · L526](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L526-L530)　与 zeros 共用 full，只改变填充值。初始化输入由设备填充操作完成，示例无需构建并上传一份全 1 的主机数组。

- [`full` · L552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L552-L570)　先按扁平长度分配，再用 128 元素分区填充，最后还原形状。无效长度以失败操作返回，调用者在执行阶段收到错误。

- [`checked_full_len` · L575](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L575-L590)　逐维 checked_mul 后要求元素总量能放进 i32，因为下游先创建一维张量。空形状代表一个标量，包含零维度的形状会被拒绝。

## `cutile-rs/cutile/src/tensor.rs`

- [`StorageHandle::is_unique` · L578](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L578-L584)　分别检查用户可见的所有者计数和设备缓冲的唯一性。为等待 GPU 完成而保留的内部引用与用户能够访问的别名承担不同职责。

- [`Storage::retain` · L595](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L595-L629)　先验证设备及 CUDA 上下文，再登记读写。图录制保留可重放的资源，普通提交保存完成时解除的访问凭证。

- [`Storage::completion_lease` · L631](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L631-L636)　完成凭证持有跟踪器和访问编号，分配本身由登记项保活。这样退役中的操作不会平白多出一个用户可见的 buffer 所有者。

- [`Storage::register_access` · L657](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L657-L698)　普通提交在另一条流仍有未结束访问且至少一方写入时被拒绝。同流顺序、跨流只读和仅录制图的情况应分开判断。

- [`partition_launch_grid` · L916](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L916-L954)　逐轴检查正数与秩，再用向上取整保留最后一个不完整块。1025 个元素按 128 分区会得到 9 块，这里只决定块数。

- [`validate_view_shape_for` · L963](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L963-L981)　零拷贝换形状要求原布局连续、变换前后字节总数一致。否则目标的连续步长会把旧布局中的间隙当作有效数据。

- [`addressable_bytes` · L989](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L989-L1016)　用最大可达偏移加一计算外部存储必须覆盖的字节跨度。例如形状 [2,3]、步长 [5,1] 只有 6 个逻辑元素，却需要可访问 8 个元素的跨度。

- [`Tensor<T>::assert_unique_storage` · L1360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1360-L1365)　把底层存储唯一性作为可写分区的前提。另一个 Tensor 可能通过换形状等方式仍指向这块存储，即使最外层的对象已经按值移交。

- [`TensorView<'a, T>::view` · L1656](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1656-L1673)　对切片重新设形时，用分配基址加 offset_bytes 重新计算对齐。曾经漏掉这个偏移，导致 JIT 误把偏移 4 字节的视图当作 16 字节对齐。

- [`TensorView<'a, T>::slice` · L1679](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1679-L1708)　切片保留步长并把新偏移累加到已有偏移，再用实际起点求特化信息。连续两次切片的热点是元素单位到字节单位的换算。

- [`IntoPartition for Tensor<T>::partition` · L1789](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1789-L1799)　消费 Tensor，检查存储独占，再把原对象、分区形状与步长封装进 Partition。分块只建立访问规则，没有分配一组子缓冲。

- [`TryPartition<T> for Arc<Tensor<T>>::try_partition` · L1878](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1878-L1893)　对 Arc<Tensor> 先尝试拆出唯一对象，再检查底层是否仍有视图。两种冲突都返回可处理的错误，适合调用者需要保留失败路径的场景。

- [`KernelOutputStored<T> for Partition<Tensor<T>>::retain` · L2108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2108-L2110)　把可写分区的存储以写访问登记到执行上下文。即便调用者已经拿回包装对象，未完成的跨流写冲突仍受跟踪。

- [`KernelOutputStored<T> for Partition<Tensor<T>>::grid_bound` · L2111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2111-L2118)　完整分区生成 Exact，明确允许前缀覆盖的分区生成 AtMost。两个绑定的形状可以一致，却赋予启动器不同的调度权限。

- [`KernelOutputStored<T> for Partition<Tensor<T>>::push_kernel_args` · L2120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2120-L2136)　按设备指针、整张量形状与步长、分区形状与步长的顺序压入实参。改动这里的顺序必须同步检查设备入口的参数约定。

- [`tests::storage_leases_allow_reads_and_ordered_same_stream_writes` · L2650](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2650-L2660)　用同一存储模拟跨流读、同流有序访问及冲突写。检查异步安全时，要分清多份只读访问和仍未结束的异流写入。

- [`tests::launch_grid_is_the_ceiling_division` · L2814](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2814-L2826)　用边缘块回归用例固定网格的向上取整语义，避免换成整除后最后一段输出被静默遗漏。

## `cutile-rs/cutile/src/tile_kernel.rs`

- [`_specialization_from_context` · L383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433)　把具体设备、泛型、步长、特化提示、编译选项及工具链信息组成进程内的匹配条件。链接库使用同一份解析快照，避免编译和键计算看到不同文件。

- [`LaunchSite::get` · L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546)　先比较上一条特化的设备、参数提示、世代和外部库等信息。命中一次取回函数与校验器，跳过更重的进程级查找。

- [`LaunchSite::store` · L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L549-L553)　每个启动位置只保存最近一次解析。两种特化交替出现时该位置可能频繁未命中，进程级缓存仍然有价值。

- [`bump_kernel_cache_epoch` · L618](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L618-L620)　移除进程级条目后推进缓存世代。启动位置单独保有函数引用，需要通过世代变化识别已经过期的结果。

- [`clear_kernel_cache` · L647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L647-L649)　清空前由调用者保证有关 CUDA 流已经空闲。主机引用计数无法单独证明 GPU 已经不再执行模块内的指令。

- [`compile_kernel_binary` · L803](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L803-L925)　编译为 Tile IR 后再收集校验器，继而序列化、链接并取得 cubin。主机持有这些中间产物与实际把模块加载到 CUDA 上下文是两个阶段。

- [`load_kernel_binary` · L928](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L1034)　若驱动拒绝从磁盘命中的 cubin，按该次命中的存储与键清除条目并绕过读缓存重新编译。这里专门处理通过文件校验却无法加载的情况。

- [`compile_for_launch_site` · L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252)　按完整特化键获取初始化槽，同键并发首次请求共享一次成功编译。失败时清理空槽，给后续重试留出空间。

- [`validate_grid_bounds` · L1278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1278-L1304)　完整分区逐个要求精确网格，前缀分区逐轴限制最大块数。仅比较块总数会漏掉轴方向上的越界。

- [`validate_launch_checks` · L1346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356)　启动器已经推断并核对网格后，再对这批参数执行编译器转交的所有约束。校验器可以复用，每次输入的校验结论不能直接复用。

- [`evaluate_launch_check` · L1363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1363-L1418)　分别解释原张量维数值、内核可见视图和实际网格三个坐标系。缺失参数或无法解释的坐标会中止提交，以免误把未知当真。

- [`infer_launch_grid` · L1430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1430-L1459)　手填网格也要验证。自动推断时先找完整覆盖的 Exact 绑定，只有上界时拒绝猜测，保留用户有意只写一部分的语义。

- [`TileKernel::jit_compile` · L1547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1547-L1576)　普通启动和仅编译预热共用同一条编译及缓存路径。预热的特化参数必须能匹配未来的实际请求，才能省掉首次编译成本。

- [`DeviceOp for TensorToHostVec<T, DI>::execute` · L2209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L2209-L2236)　执行上游张量操作后为主机 Vec 预留容量，非零长度时拷回，最后才设置有效长度。安全性依赖这里选用的主机内存与复制完成语义。

## `cutile-rs/cutile/tests/differential_placement.rs`

- [`placement_is_outcome_refining` · L604](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665)　把每次访问都检查的版本作为参照，与正常优化逐例比较。越界从停止变成正常完成属于错误，两者都完成时还要核对输出。

- [`launch_checks_are_enforced_at_launch` · L690](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L690-L701)　固定一个第二个张量过短的跨张量约束，要求在提交前拒绝。这条测试把生成启动条件和实际执行条件两个环节连在一起。

## `cutile-rs/cutile/tests/tensor_views.rs`

- [`view_of_offset_slice_keeps_measured_alignment` · L280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L280-L296)　创建测试张量仍会执行 arange().sync()，断言集中在切片再换形状后的 base_ptr_div。先查对齐元数据，能在宽块复制之前发现错误假设。

- [`view_of_offset_slice_launches_with_wide_tiles` · L299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L299-L318)　用 32×32 块复制带偏移的视图，覆盖可能产生宽访存的真实设备路径。它补足了只核对对齐提示值的主机测试。
