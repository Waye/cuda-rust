# 验证与反例 · 源码批注

[回到正文](../atlas/verify.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/dialect-ptx/src/cfg.rs`

- [`ControlFlow::analyze` · L188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L188-L222)　先校验 PTX 版本，再逐函数恢复控制流。没有函数体的声明可跳过，打开后未闭合的定义会被拒绝。

- [`analyze_callable` · L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L372-L668)　在单个函数体内收集指令并绑定标签，分支边有明确归属。空函数体会被拒绝，避免分析出虚假的空图。

- [`add_fallthrough` · L700](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L700-L718)　只有下一个基本块真实存在时才添加顺序边，末块仍可能直接穿出函数时报告开放的控制流。

- [`terminator_kind` · L729](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L729-L739)　区分直接跳转、索引跳转、返回、退出和陷阱。仅凭行末分号无法判断一个基本块是否还有后继。

- [`tests::resolves_indexed_branch_target_tables` · L799](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L799-L842)　用带目标表的间接分支保护 CFG 恢复逻辑，漏掉一个可能目标就可能漏掉一条会反复执行的边。

## `cuda-oxide/crates/dialect-ptx/src/emitter.rs`

- [`write_canonical_module` · L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/emitter.rs#L62-L73)　规范化输出前先验证整个 IR 模块，非法结构不能直接写为 PTX。要求保留原格式时另有原文编辑路径。

## `cuda-oxide/crates/dialect-ptx/src/projection.rs`

- [`Projection<'source>::from_document` · L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/projection.rs#L125-L171)　词法结构投影成 Pliron 操作时在旁表保留源节点与操作的双向索引，不必把所有字节位置塞入 IR 属性。

- [`Projection<'source>::projected_control_flow` · L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/projection.rs#L236-L262)　用语句和标签身份把已有操作对应到控制流块，保留词法块边界，避免把花括号嵌套错认为分支结构。

## `cuda-oxide/crates/fuzzer/src/trace.rs`

- [`trace_reset` · L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L29-L33)　每一阶段用固定偏移基准重置共享的可变静态量。该设计要求不同执行者互不并发，测试内核仅发射一个线程。

- [`trace_finish` · L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L37-L39)　直接读出一个 u64 作为观测结果，读回代价固定。需要排查首个分歧时仍需另找中间值。

- [`trace_write_byte` · L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L42-L46)　每个字节先异或再按固定宽度回绕乘法，双方可复现相同的 FNV-1a 递推。相同摘要仍可能来自不同输入。

- [`trace_write_u32` · L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L70-L75)　显式按低字节到高字节拆解 u32，观测编码无需解引用任意地址或依赖宿主字节序。

- [`trace_write_u64` · L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L83-L86)　低高两个半字依次沿用 u32 编码，保证复合整数与标量采用一致的字节遍历方向。

- [`trace_write_f32` · L136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L136-L143)　仅将 NaN 归一化，其他浮点值按位比较。正零和负零仍有不同编码，舍入差异也不会被容差吞掉。

- [`trace_write_f64` · L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L146-L153)　双精度沿用 NaN 归一化策略，保留非 NaN 的 64 位表示，避免不同后端选择的载荷差异制造误报。

- [`TraceValue for [T; N]::trace_write` · L213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L213-L219)　数组通过下标循环按序观察每一项，避开设备迭代器对局部数组驻留方式的影响，减少测试框架自身的干扰。

- [`impl_trace_value_tuple!` · L222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L222-L233)　该宏从 L227 的方法模板生成多个元组实现。元组按声明的字段顺序递归处理。该观察方式忽略内存填充，也不保留元组嵌套结构本身。

- [`TraceValue for ()::trace_write` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L249)　单元类型没有可观察叶子，因此嵌套在复合类型中时不改变状态，补足外层适配器无法剔除的情况。

- [`dump_var` · L322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L322-L324)　以 TraceDump 统一接收各类参数包，生成器只需构造元组，设备代码也无需格式化或打印。

- [`tests::an_aggregate_folds_as_its_leaves` · L342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L342-L384)　把聚合值与依次写入叶子的结果放在一个测试中验证。共享静态状态令测试框架默认的并行执行本身可能产生竞争。

## `cuda-oxide/crates/lean-exporter/src/codegen.rs`

- [`render_lean_verification_shards` · L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L61-L76)　超过 64 块且涉及屏障或 TMEM 时，分拆控制流与程序证明。小函数沿用单文件，免去重复装载模型的成本。

- [`proved_obligation_descriptions` · L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L79-L133)　按参数或静态对象列出实际证明的定理。索引安全、覆盖性与写入互斥分开报告，便于识别缺失的义务。

- [`format_cfg_note` · L136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L136-L175)　把屏障初始化、代理栅栏和异步等待写成显式事件。只跟踪读写地址会丢掉判断跨阶段顺序所需的信息。

- [`format_mir_rhs` · L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L178-L223)　将整数位宽、转换目标宽度、等待作用域一并写入模型。忽略这些信息会让截断和不同同步语义混为一谈。

- [`render_mir_program_module` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L249-L691)　先生成 MirFunc 和符号执行证书，再按请求附加性质与公理报告。将计算出的事件清单和模型执行建立等式关系。

## `cuda-oxide/crates/lean-exporter/src/runner.rs`

- [`proof_cache_key` · L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L111-L145)　缓存键包含工具链声明、按相对路径排序的库内容和完整生成源码。库文件集合为空时放弃复用，避免凭内核名沿用结论。

- [`lean_library_needs_build` · L213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L213-L231)　以根 .olean 的时间戳判断库是否过期，检查工具链、构建文件和 Lean 源码。库的新鲜度判断与证明缓存的内容键承担不同职责。

- [`ensure_lean_library_built` · L241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L241-L287)　启动针对某个内核的证明前先确保库完成构建。设置 Lean 搜索路径本身并不会编译缺失的库。

- [`check_generated_lean_in_cache` · L313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L313-L420)　先查成功标记，未命中才运行检查器并扫描公理输出。仅在全部检查通过后以临时文件改名发布标记。

- [`summarize_lean_proof_failure` · L424](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L424-L517)　把 Lean 报错位置关联到生成的定理，让使用者追查触发失败的验证义务，同时保留原检查器诊断。

- [`has_verified_kernels` · L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L521-L534)　仅在模块首块寻找带已知验证属性的 mir.func。调试模式用这一探测提前拒绝不能完成变量提升的组合。

- [`verify_module_kernels` · L541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L541-L674)　收齐本模块待证内核后先逐一翻译和检查，最后才批量擦除通过证明的断言。后续分片失败时不会留下部分已删检查。

- [`append_inspection_bundle` · L679](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L679-L704)　将 MIR 快照和对应的 Lean 文本写进同一份材料，排查时可逐行比对导出过程是否保留了关键操作。

## `cuda-oxide/crates/lean-exporter/src/spec.rs`

- [`has_verification_attributes` · L215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L215-L230)　按精确的 verify_* 属性名单识别证明义务。若新增验证类别，宏能输出属性还不够，发现阶段也必须识别。

- [`ReqExprParser<'a>::parse_mul` · L441](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L441-L454)　先把连续乘积结合成树，后续加减只消费这些子树。这样长度表达式中的步幅乘法保留原本的优先级。

- [`ReqExprParser<'a>::parse_add_sub` · L457](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L457-L476)　对乘积递推构造左结合的加减式。像 a−b−c 这样的前置条件若误写成右结合，就会改变允许的启动输入。

- [`split_req_cmp` · L504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L504-L531)　先匹配双字节比较符，再尝试单字符。避免把 >= 拆成大于和一个无法解析的右操作数。

- [`parse_contract_requires` · L534](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L534-L554)　将逗号分隔的宿主约束解析为左右表达式和比较关系，对结构相同的条件去重，保留可供 Lean 重述的前提。

- [`parse_kernel_verification_spec` · L613](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L613-L814)　检查入口身份、启动维度和线程块形状，集群还要求 X 轴 1 到 16。证明适用范围由此显式收窄。

## `cuda-oxide/crates/lean-exporter/src/translate.rs`

- [`translate_function` · L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate.rs#L70-L81)　有验证属性时先检查 IR 自洽，再解析合约并转录完整程序。无属性的标量翻译入口与批量验证的筛选路径不同。

## `cuda-oxide/crates/lean-exporter/src/translate/program.rs`

- [`merge_local_tag` · L434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L434-L444)　当两个前驱报告不同指针来源时保留冲突标记，避免在控制流汇合处任选一个内存对象来证明界限。

- [`compute_rpo_blocks` · L464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L464-L480)　从入口反后序遍历，跳过纯 unreachable 块。后续按此顺序重编号，模型块号与原始块号需要映射。

- [`translate_mir_program` · L483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L483-L4241)　在转录指令前登记共享数组、屏障和 TMEM 读取位置，追踪部分指针变换，才能把不同使用点归到同一资源。

- [`check_no_tier2_cross_block_escape` · L4322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L4322-L4380)　按块扫描临时寄存器的先读后写，连终结指令的实参也检查。保证复用局部编号时不会把跨块活值误当本地暂存。

## `cuda-oxide/crates/ptx-parse/src/edit.rs`

- [`EditScript::replace` · L117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L117-L140)　在登记阶段拒绝反向范围与冲突编辑，保证各处改写能共同使用原文坐标。

- [`EditScript::apply_with_map` · L148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L148-L198)　按源位置排序并校验 UTF-8 边界，生成新文本时保留双向坐标映射，便于将改写后的诊断还原到原文件。

- [`map_offset` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L249-L280)　插入点或已替换区域内部没有唯一映射，用左右偏好显式选择目标端点，未编辑部分则按累计长度差平移。

## `cuda-oxide/crates/ptx-parse/src/lexer.rs`

- [`lex` · L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L73-L180)　先把输入拆成保留原始字节范围的词元，后面可以在原文中精确定位并保留未编辑片段。

## `cuda-oxide/crates/ptx-parse/src/lib.rs`

- [`Document<'source>::parse` · L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L220-L281)　在同一份词法与语句结构上分别投影标签、指令、声明和可调用体，同时收集可恢复诊断。解析成功仍应检查覆盖面。

- [`instruction_from_statement` · L1211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1211-L1293)　先消费行首标签，再拆出可选谓词和取反标识。调度器可同时得到操作码和指令实际执行的条件。

- [`split_top_level_spans` · L1295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1295-L1333)　用期望闭合符的栈区分顶层逗号与嵌套操作数，向量寄存器组内部的逗号不会被误数为新参数。

- [`mask_non_code` · L1345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1345-L1363)　用等长空格遮蔽字符串、注释与预处理行，保留换行和字节坐标。这样注释里的伪指令不会成为编辑目标。

- [`tests::arbitrary_ascii_never_panics_or_loses_successfully_lexed_input` · L1762](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1762-L1795)　用任意 ASCII 样本检查解析鲁棒性和成功词法分析后的原文保真度，覆盖有意构造的语法测试很少碰到的组合。

## `cuda-oxide/crates/ptx-schedule/src/campaign.rs`

- [`RunKind::finding_label` · L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L92-L101)　为超时、崩溃和结果变化提供不同标签，跳过与框架自身错误无标签，避免计入调度敏感候选。

- [`RunKind::baseline_verdict` · L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L129)　区分干净通过、主动跳过和基线损坏。原程序都不能完成时就缺少归因于扰动的对照。

- [`run_campaign` · L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L227-L351)　先生成静态位置清单，再执行基线，只有基线通过才按种子运行变体。个别构造错误单独计入结果。

- [`run_seed` · L353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L353-L444)　保存每个种子的改写、日志与重放材料，首次发现异常才追加确认。确认统计看每次是否有异常，不要求类型完全一致。

- [`harness_error_result` · L449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L449-L477)　将构造失败包装为该种子的 HarnessError，保留原因并继续其他样本，防止将测试基础设施的问题记成内核异常。

- [`run_variant` · L707](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L707-L720)　变体超时后重跑原程序探测设备状态，若也失败则单列为 GpuWedged。标签是健康检查推测，尚需独立诊断。

- [`classify_output_change` · L722](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L722-L729)　仅在显式开启比较且进程正常通过时检查去除首尾空白后的标准输出，含耗时数据的输出会引入额外噪声。

- [`run_binary` · L731](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L731-L787)　进程运行时并发读取两条管道，监控线程单独轮询截止时间，避免大日志填满缓冲区而被计作内核超时。

- [`classify_process_result` · L795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L795-L807)　超时优先于非零退出，随后才检查错误或跳过文本。打印了 MISMATCH 并退出 1 的程序在这里会归入 Crash。

- [`patch_executable` · L819](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L847)　复制示例可执行文件并更新副本中的 .oxart 节，确保通过内嵌产物装载的程序有机会运行改写后的 PTX。

- [`rebuild_artifact_section` · L849](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L849-L908)　优先用原 PTX 的完整字节匹配载荷，若仅有一份 PTX 则允许回退。重建时保留符号元数据、编译选项和其他载荷。

- [`tests::run_binary_drains_output_larger_than_a_pipe_buffer` · L1116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1116-L1147)　用超出单管道缓冲区的输出构造宿主侧回归测试，先排除监控实现给调度试验制造的假超时。

## `cuda-oxide/crates/ptx-schedule/src/lib.rs`

- [`analyze_ptx` · L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L169)　将按指令类别发现的位置与 CFG 向前文跳转的分支合并排序。按源码序号近似回边容易实现，但无法单凭它断言存在循环。

- [`perturb_ptx` · L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L172-L270)　固定种子和有序候选集合后抽样位置与延迟，逐点记录前后纳秒值。可复现改写文本，实际硬件调度仍有变动。

- [`injection_points` · L279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L279-L294)　用后端发出的内联汇编起止注释把插入点移出整个片段，避免切断汇编语句。该约定依赖生成端保留标记。

- [`classify_instruction` · L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L296-L406)　按完整指令头前缀和内存限定词识别同步相关操作。新增指令族若没有归类，报告和扰动两端都会漏掉。

- [`add_site` · L408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L408-L438)　按原文字节起点去重，同时记录谓词和函数名。若 CFG 再次发现回边，就提升该处的类别并补上块号。

- [`draw_delay` · L465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L475)　抽中的位置仍有四分之一机会返回零延迟，随后才在短、长区间内抽样。因此候选数与真实插入数有差别。

- [`scaled_max` · L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L482-L484)　用强度缩放延迟上界并截断到配置最大值，保证抽样区间至少含一个正值。完全关闭扰动由上层选择逻辑负责。

- [`tests::rewrite_is_deterministic_and_preserves_site_report` · L564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L564-L585)　断言相同配置生成一致的改写与报告，给定源码和种子可以重建当时选中的延迟点。

- [`tests::redux_is_a_warp_collective_and_red_is_still_a_reduction` · L648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L648-L673)　将 redux.sync 归入 warp 集体操作并保留 red 的内存归约身份，防止接近的拼写让覆盖统计串类。

- [`tests::zero_intensity_is_a_valid_noop` · L701](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L701-L712)　零强度用于对照实验，仍可检查候选点分析。这里的无操作指没有插入休眠指令，报告头可能仍在。

- [`tests::a_tensormap_mutation_can_be_delayed_before_its_publish_fence` · L997](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L997-L1030)　将描述符修改与发布栅栏分开测试，针对两者之间的等待窗口施加扰动比笼统地给整段加延迟更有针对性。

## `cuda-oxide/crates/rustc-codegen-cuda/examples/rustlantis-smoke/src/main.rs`

- [`compute_stage1_trace` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/rustlantis-smoke/src/main.rs#L82-L87)　固定手写 MIR 的计算与轨迹折叠顺序，为生成样例提供独立的基础对照。

- [`kernels::rl_smoke` · L105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/rustlantis-smoke/src/main.rs#L105-L113)　单个内核把手写例和生成例的结果写入独立槽位。两路值同时异常时，首先检查共用执行链与轨迹实现。

- [`main` · L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/rustlantis-smoke/src/main.rs#L120-L157)　宿主计算参考值后按一块一线程启动，经模块加载取回两个摘要。任一路不同都产生显式 MISMATCH 并以非零码退出。
