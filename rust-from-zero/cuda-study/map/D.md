<a id="d"></a>

# D　编译器与优化

[导图总览](README.md) · [对应章节](../atlas/ir.md) · [逐段研读](../walk/README.md)

把 Rust 里的语义尽可能保留到最后一个需要它的检查点。每次降低前先找出下一层将看不见的事实。

[D1 设备函数从哪里来？](#d1) · [D2 内存何时能变成 SSA？](#d2) · [D3 哪些语义必须提前查？](#d3)

<a id="d1"></a>

## D1　设备函数从哪里来？

rustc 后端沿设备入口收集实例化后真正可达的函数。主机部分仍交给原生 LLVM 后端，两路在对象文件阶段汇合。

把整个宿主依赖图直接交给设备编译会引入许多 GPU 无法执行的分支。只收集本地 kernel 又可能漏掉对外导出的设备函数。

<a id="d11"></a>

### D11　让宿主与设备共用前端

[决策实验 07 · 源码没动，为什么还要重编设备代码？](decisions.md#step-07)

插件创建 CUDA 后端并保存宿主 LLVM 后端。共用分析结果可共享类型信息，设备编译只处理筛选后的实例。

**要留意的边界**　前端已按宿主决定指针宽度和字节序。此路径拒绝 32 位和大端宿主，以免同一字段被两套布局解释。

**查源码**　[`__rustc_codegen_backend` lib.rs L1474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1474-L1487) · [`CodegenBackend for CudaCodegenBackend::codegen_crate` lib.rs L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963) · [`CodegenBackend for CudaCodegenBackend::join_codegen` lib.rs L965](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L997) · [`CodegenBackend for CudaCodegenBackend::link` lib.rs L999](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L999-L1009) · [`host_target_supported` lib.rs L1497](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1497-L1515)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/rustc_codegen_cuda/README.md)

**类型关系**　[`CudaCodegenConfig`](types.md#t3134) · [`CudaCodegenBackend`](types.md#t3132) · [`CudaOngoingCodegen`](types.md#t3133) · [`DeviceCodegenConfig`](types.md#t3127) · [`DeviceCodegenResult`](types.md#t3124)

对读 [G22 用普通对象携带设备包](G.md#g22)。两套代码生成结果最终通过宿主链接器汇合。

<a id="d12"></a>

### D12　从符号建立可达根

过程宏为入口制作保留名字，收集器跨代码生成单元找根并补入导出包装器。可从主机启动与可被设备调用是两种身份。

**要留意的边界**　仅循本 crate 的调用边遍历，可能把供外部调用的实现当死代码丢掉。

**查源码**　[`generate_simple_kernel` codegen.rs L323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L323-L363) · [`kernel_symbol` lib.rs L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L249-L251) · [`device_symbol` lib.rs L262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L262-L264) · [`device_export_symbol` lib.rs L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L275-L277) · [`collect_device_functions` collector.rs L1224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1448)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/reserved-oxide-symbols/README.md)

**类型关系**　[`CudaCodegenConfig`](types.md#t3134) · [`CudaCodegenBackend`](types.md#t3132) · [`DeviceCollector`](types.md#t3121) · [`CollectionResult`](types.md#t3116) · [`CollectedFunction`](types.md#t3113)

对读 [C21 从同一签名生成两端](C.md#c21)。过程宏生成的入口身份供后端收集器识别。

<a id="d13"></a>

### D13　按具体实例稳定排序

[编译追踪 06 · 跨包调用一个泛型内核，主机怎样找到正确的入口](compiler.md#step-06)

泛型入口按实例计算名字，排序还要看定义路径、父级实参和闭包的消歧信息。

**要留意的边界**　同一行列显示的多个闭包可能是不同实例。只按显示文本排序会受构建元数据或遍历次序影响。

**查源码**　[`generate_generic_cuda_kernel_impl` codegen.rs L400](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L400-L462) · [`compute_kernel_export_name` collector.rs L436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L436-L452) · [`structural_instance_key` collector.rs L1486](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1486-L1491) · [`tests::closure_generic_kernel_roots_ignore_metadata` collector.rs L3608](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L3608-L3638) · [`specialization_names` main.rs L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/src/main.rs#L42-L49) · [`verify_generated_ptx` main.rs L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/src/main.rs#L51-L90)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [main.rs 逐段笔记](../walk/others/1736-main.rs.md)

**类型关系**　[`DeviceCollector`](types.md#t3121) · [`CollectedFunction`](types.md#t3113)

对读 [G31 让导出声明与实现同源](G.md#g31)。身份唯一和有序输出在泛型实例与跨模型导出中都重要。

<a id="d14"></a>

### D14　只遍历可达的设备分支

收集器取优化 MIR，检查宿主专属操作，按实例化后的可达块继续。crate 过滤还会看定义归属。

**要留意的边界**　显示路径含 std 的重导出可能来自 core。按字符串过滤会误拒合法依赖，遍历死分支也会引入假错误。

**查源码**　[`DeviceCollector<'tcx>::collect` collector.rs L1730](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1838) · [`DeviceCollector<'tcx>::should_collect_from_crate` collector.rs L2640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2640-L2758) · [`DeviceCollector<'tcx>::is_generated_intrinsic_placeholder_or_report_mismatch` collector.rs L2917](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2917-L2942) · [`apply` lib.rs L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs#L28-L30) · [`kernels::gated_double` main.rs L33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/src/main.rs#L33-L44) · [`rec1` lib.rs L9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs#L9-L14)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [lib.rs 逐段笔记](../walk/others/helper-lib-1961.md) · [main.rs 逐段笔记](../walk/others/1962-main.rs.md) · [lib.rs 逐段笔记](../walk/others/reprolib-1746.md)

**类型关系**　[`DeviceCollector`](types.md#t3121) · [`CollectionResult`](types.md#t3116) · [`DeviceMonoReachability`](types.md#t3110)

对读 [E12 注册后沿依赖恢复程序](E.md#e12)。两种前端都要找对依赖集合，依赖单位各有不同。

<a id="d15"></a>

### D15　跨过 rustc 依赖边界

generate_device_code 把具体实例、可达边和可选调试信息转到 rustc_public，再由导入器按模块交给共享后端。

**要留意的边界**　每次转换都要传递足够信息。缺失可达边或特殊类型信息，后端就得猜测前端已经知道的事实。

**查源码**　[`generate_device_code` device_codegen.rs L923](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L923-L1365) · [`run_pipeline` pipeline.rs L552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L552-L750) · [`compile_translated_module` pipeline.rs L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L816) · [`device_mono_reachability` collector.rs L201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L201-L219) · [`lock_pipeline_output` pipeline.rs L855](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L855-L926) · [`tests::lock_pipeline_output_is_reentrant_and_serializes_threads` pipeline.rs L1915](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L1915-L1972) · [`tests::lock_pipeline_output_serializes_child_process` pipeline.rs L1975](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L1975-L2032)

**相关记录**　[device_codegen.rs 逐段笔记](../walk/packages/rustc_codegen_cuda/2577-device_codegen.rs.md)

**类型关系**　[`CudaCodegenBackend`](types.md#t3132) · [`DeviceCodegenConfig`](types.md#t3127) · [`CollectionResult`](types.md#t3116) · [`PipelineConfig`](types.md#t2446) · [`CollectedFunction`](types.md#t3113) · [`DeviceExternDecl`](types.md#t3114) · [`CompilationResult`](types.md#t2445) · [`CollectedFunction`](types.md#t2439) · [`DeviceMonoReachability`](types.md#t3110) · [`DeviceCodegenResult`](types.md#t3124) · [`DeviceCodegenArtifact`](types.md#t3126) · [`DeviceCodegenArtifactKind`](types.md#t3125)

对读 [E15 独立编译出 IR 与启动规则](E.md#e15)。把可独立测试的中间表示与特定的前端上下文分开。

<a id="d2"></a>

## D2　内存何时能变成 SSA？

先证明内存槽的行为可以由值流表达，再把读写改成到达定义。经过合流点时用块参数携带不同路径的值。

未知别名、第二次写或 volatile 访问都会改变推理前提。消除一次真实读取可能改变程序的可观察行为。

<a id="d21"></a>

### D21　先还原可达控制流

[编译追踪 01 · 谁决定设备端走哪条分支](compiler.md#step-01)

translate_body 先检查块和可达边，再扫描配置和类型。translate_block 依次处理语句、终结指令，特定不可返回的 panic 块收束为陷阱。

**要留意的边界**　死分支连地址空间推断都可能干扰。对错误路径的简化也不能套用到仍有可观察工作的块。

**查源码**　[`translate_body` body.rs L2201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2201-L2872) · [`translate_block` block.rs L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L57-L131)

**类型关系**　[`PipelineConfig`](types.md#t2446) · [`CollectedFunction`](types.md#t2439) · [`DeviceMonoReachability`](types.md#t3110)

<a id="d22"></a>

### D22　证明只读再提取字段

[决策实验 04 · 第二个字段一定能从第 1 号槽取吗？](decisions.md#step-04)

准备流水线先规范化可证明只读的聚合参数访问，把字段投影改成值提取，让后续 mem2reg 看见直接槽访问。

**要留意的边界**　多一次写就可能让初值过期。对应负例要求整个候选槽退出这项优化。

**查源码**　[`prepare_mir_module` prep.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298) · [`canonicalize_read_only_aggregate_arguments` scalarize_borrowed_aggregate_reads.rs L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L129-L158) · [`tests::additional_store_rejects_the_entire_slot` scalarize_borrowed_aggregate_reads.rs L1281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L1281-L1289)

**类型关系**　[`CollectedFunction`](types.md#t2439)

对读 [H13 用差分检查优化前后](H.md#h13)。同一项优化既要检查可成功情形，又要检查必须放弃的反例。

<a id="d23"></a>

### D23　逐个认定可提升操作

[决策实验 06 · 局部数组一定会占用设备局部内存吗？](decisions.md#step-06)

[优化专题 06 · 固定八次的循环为什么还留着？](optimization.md#step-06)

[编译追踪 03 · 局部变量何时可以直接传值](compiler.md#step-03)

load 和 store 通过 PromotableOpInterface 报告自己是否直接且非 volatile 地访问候选槽。

**要留意的边界**　间接地址和必须真实发生的读写无法只靠前一个值替代。优化要在不确定时放弃。

**查源码**　[`PromotableOpInterface for MirStoreOp::promotion_kind` memory.rs L311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L311-L321) · [`PromotableOpInterface for MirLoadOp::promotion_kind` memory.rs L669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L669-L679)

<a id="d24"></a>

### D24　用到达定义替换读取

可提升的读取使用当前路径的 SSA 定义，必要时来自块参数。转换还尝试在原位置留下调试值。

**要留意的边界**　局部变量的内存槽消失后，调试者仍关心原始变量。优化和可调试性需要一起考虑。

**查源码**　[`PromotableOpInterface for MirLoadOp::promote` memory.rs L681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L681-L704) · [`prepare_mir_module` prep.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298)

对读 [H34 隔离 Windows 输出路径](H.md#h34)。优化后的调试信息还要经得起实际汇编器校验。

<a id="d25"></a>

### D25　合流后再拆聚合参数

降到 LLVM 后把聚合块参数拆成多个标量，避免合流处只剩一个大结构体 PHI。

**要留意的边界**　这时普通内存槽已消失，依赖栈槽的 SROA 可能找不到对象。代价是更多参数和转换工作。

**查源码**　[`scalarize_aggregate_block_args` scalarize_block_args.rs L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L80-L98) · [`lower_mir_to_llvm_with_options` lib.rs L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/mir-lower/README.md)

对读 [C25 设备序言还原切片](C.md#c25)。ABI 入口重建与控制流合流拆分处在不同阶段，聚合值在两处承担的角色也不同。

<a id="d3"></a>

## D3　哪些语义必须提前查？

MIR 仍区分指针来源、元素类型、可变性和地址空间。降低时部分差异会消失，检查和传播要抢在擦除之前完成。

等看到 LLVM 里的相同指针表示，再追问它原来是否拥有独占借用、指向哪个元素，证据可能已经消失。

<a id="d31"></a>

### D31　分清胖指针与地址空间

[决策实验 05 · 指针占 4 还是 8 字节，谁来保住字段位置？](decisions.md#step-05)

[优化专题 16 · 一个字节怎样表示编号 299 的变体？](optimization.md#step-16)

[编译追踪 02 · 切片拆成两个参数，谁能带上引用保证](compiler.md#step-02)

翻译器区分字符串、切片和共享数组指针，按实例化字段恢复受限视图。线程作用域已由 Rust 校验，进入 IR 可以更紧凑。

**要留意的边界**　把字符串只当地址会丢长度。共享内存地址如果被误作普通指针，后续转换也无法凭空恢复。

**查源码**　[`translate_pointer_like` types.rs L327](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L327-L405) · [`translate_type` types.rs L460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L460-L1466) · [`convert_func` lowering.rs L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L214-L364) · [`kernel_reference_param_validities` lowering.rs L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L419-L453) · [`kernel_parameter_layout` lowering.rs L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L482-L534) · [`kernel_grid_constant_params` lowering.rs L647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L647-L741) · [`build_entry_prologue` lowering.rs L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L1015) · [`classify_argument_type` lowering.rs L1043](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109) · [`reconstruct_slice` lowering.rs L1122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1122-L1159) · [`kernels::mixed_abi` main.rs L69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L69-L83) · [`kernels::grid_constant_read` main.rs L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L91-L100) · [`kernels::generic_grid_constant` main.rs L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L110-L119) · [`kernels::ordinary_calls_generic` main.rs L131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L131-L133) · [`kernels::mixed_grid_constants` main.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L145-L168)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [lowering.rs 逐段笔记](../walk/packages/mir-lower/1442-lowering.rs.md) · [main.rs 逐段笔记](../walk/others/1754-main.rs.md)

**类型关系**　[`DeviceExternDecl`](types.md#t3114) · [`CompilationResult`](types.md#t2445) · [`CollectedFunction`](types.md#t2439)

对读 [C23 动态行宽多占一槽](C.md#c23)。动态行宽从宏生成的槽进入实例化后的视图布局。

对读 [F24 把计划写进类型](F.md#f24)。高层布局角色在部分编译阶段可以有更紧凑的运行时表示。

<a id="d32"></a>

### D32　在类型还在时查读写

MIR 的 load 核对结果与被指向元素类型，store 核对写入值类型。指针偏移不能随意换元素、可变性或地址空间。

**要留意的边界**　到只剩地址空间的阶段才查，就需要额外保存一份元素类型来源。

**查源码**　[`Verify for MirStoreOp::verify` memory.rs L285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L285-L306) · [`Verify for MirLoadOp::verify` memory.rs L643](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L643-L664) · [`Verify for MirPtrOffsetOp::verify` memory.rs L954](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L954-L1018)

**类型关系**　[`DeviceExternDecl`](types.md#t3114)

对读 [A23 重解释要检查位模式](A.md#a23)。字节层的有效值与 MIR 中的元素类型都是指针无法单独说明的条件。

对读 [C25 设备序言还原切片](C.md#c25)。恢复逻辑结构后仍要保证元素与指针含义一致。

<a id="d33"></a>

### D33　禁止凭空造强引用

检查器递归追查指针生产者，阻止通用常量偷偷携带 MIR 指针。通用重解释允许保持种类或弱化为 Erased。

**要留意的边界**　已遗忘的唯一性不能靠一次类型转换恢复。否则后端会基于没有证据的别名保证优化。

**查源码**　[`verify_pointer_kind_producers` verification.rs L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/verification.rs#L25-L45) · [`MirPointerKind::can_retype_generically_to` types.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L261-L263) · [`verify_operation` verify.rs L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/verify.rs#L23-L54)

对读 [F35 跨操作核对来源和顺序](F.md#f35)。相同底层类型未必能证明值来自正确的对象。

<a id="d34"></a>

### D34　不要扩大指针偏移承诺

[决策实验 17 · 两个全零指针槽为什么不能合并？](decisions.md#step-17)

[编译追踪 04 · 同样挪动两个元素，为什么 LLVM 标记会不同](compiler.md#step-04)

lowering 从 MIR 结果类型确定元素步长。允许回绕的偏移要显式关闭 inbounds，测试再检查 LLVM GEP。

**要留意的边界**　标记过强会把一个本来允许的操作变成优化器可假定不会发生的情况。只核对地址数值找不到问题。

**查源码**　[`MirPtrOffsetOp::is_inbounds` memory.rs L941](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L941-L950) · [`convert_ptr_offset` access.rs L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L272-L316) · [`convert_wrapping_ptr_offset_lowers_to_non_inbounds_gep` access.rs L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/access.rs#L445-L475) · [`emit_arith_offset` memory.rs L307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L307-L400)

对读 [H12 所有证明成功后再删断言](H.md#h12)。删除检查或强化假设之前都需要能回查的证明条件。

<a id="d35"></a>

### D35　跨函数传播后再导出

[优化专题 07 · WGMMA 等到只剩一组就能读结果吗？](optimization.md#step-07)

降低前沿调用图传播动态共享内存对齐等条件，导出时建立符号和外部声明索引，写出目标、布局及函数。

**要留意的边界**　只看入口本身会忽略深层辅助函数需要的对齐。阶段验证和导出文本比对有助于缩小首次出错的位置。

**查源码**　[`lower_mir_to_llvm_with_options` lib.rs L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457) · [`propagate_kernel_dynamic_shared_alignments` lowering.rs L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L81-L119) · [`propagate_alignments_through_call_graph` lowering.rs L147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L147-L176) · [`verify_operation` verify.rs L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/verify.rs#L23-L54) · [`export_module_with_externs_impl` module.rs L570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L752) · [`export_llvm_ir` export.rs L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L270-L283) · [`cross_crate_probe` lib.rs L55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L55-L57) · [`kernels::bin_pool_addr` main.rs L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L87-L92) · [`convert_extern_shared_dc` extern_shared.rs L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L52-L123) · [`get_or_create_extern_shared_global` extern_shared.rs L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L135-L213) · [`compute_max_dynamic_smem_alignment` lowering.rs L1282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1282-L1334) · [`module_namespaced_symbol` context.rs L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L70-L75) · [`verify_launch_contract_ptx` main.rs L534](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L671)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [lib.rs 逐段笔记](../walk/packages/mir-lower/README.md) · [lowering.rs 逐段笔记](../walk/packages/mir-lower/1442-lowering.rs.md) · [lib.rs 逐段笔记](../walk/others/shared-memory-helper-lib-2371.md) · [main.rs 逐段笔记](../walk/others/1741-main.rs.md) · [extern_shared.rs 逐段笔记](../walk/packages/mir-lower/1413-extern_shared.rs.md) · [context.rs 逐段笔记](../walk/packages/mir-lower/1326-context.rs.md) · [main.rs 逐段笔记](../walk/others/1754-main.rs.md)

**类型关系**　[`CudaOngoingCodegen`](types.md#t3133) · [`PipelineConfig`](types.md#t2446) · [`CompilationResult`](types.md#t2445) · [`DeviceCodegenResult`](types.md#t3124) · [`DeviceCodegenArtifact`](types.md#t3126) · [`DeviceCodegenArtifactKind`](types.md#t3125)

对读 [G15 在变换前后复核需求](G.md#g15)。转换可能引入指令或消掉表面调用，导出前后都要留意。

对读 [H15 把观测语义落实到指令](H.md#h15)。语义化事件在导出前转化为可发出的指令与元数据。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cargo-oxide`**　在 Cargo 外层协调工具链、后端、目标架构与构建指纹。将影响产物的选项传给编译器，避免构建缓存复用错误版本。它是编排入口，不执行用户算法。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml) · [main.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs) · [依赖依据](dependencies.md#p6) · [清单研读](../walk/packages/cargo-oxide/Cargo.md) · [入口研读](../walk/packages/cargo-oxide/README.md)

**`rustc_codegen_cuda`**　接触 rustc 内部接口，收集单态化后的设备可达实例，再让宿主 LLVM 后端继续编译 CPU 代码并链接设备产物。独立工作区隔离固定 rustc-dev 版本带来的构建约束。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs) · [依赖依据](dependencies.md#p47) · [清单研读](../walk/packages/rustc_codegen_cuda/Cargo.md) · [入口研读](../walk/packages/rustc_codegen_cuda/README.md)

**`mir-importer`**　把 Rust 编译器提供的具体函数和类型翻译成项目可操作的 IR。翻译阶段需要保留布局、类型与设备固有函数语义，过早丢失会使后续验证无据可依。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs) · [依赖依据](dependencies.md#p34) · [清单研读](../walk/packages/mir-importer/Cargo.md) · [入口研读](../walk/packages/mir-importer/README.md)

**`cuda-oxide-codegen`**　组织从已导入 IR 到设备产物的准备、验证、降低和工具调用。接口与 rustc 分开，为其他前端复用后端留出位置，内部 IR 仍要匹配仓库修订。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs) · [依赖依据](dependencies.md#p14) · [清单研读](../walk/packages/cuda-oxide-codegen/Cargo.md) · [入口研读](../walk/packages/cuda-oxide-codegen/README.md)

**`dialect-mir`**　用 Pliron 操作、类型与属性保存 Rust MIR 中的控制流、内存和类型信息。它给多个优化和检查过程提供共同表示，避免每个过程直接依赖 rustc 内部对象。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs) · [依赖依据](dependencies.md#p19) · [清单研读](../walk/packages/dialect-mir/Cargo.md) · [入口研读](../walk/packages/dialect-mir/README.md)

**`mir-transforms`**　在较高层表示仍保留循环和聚合结构时进行分析、展开与标量化。必须先证明变换前提，并限制代码量膨胀。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs) · [依赖依据](dependencies.md#p36) · [清单研读](../walk/packages/mir-transforms/Cargo.md) · [入口研读](../walk/packages/mir-transforms/README.md)

**`mir-lower`**　把 MIR 操作逐步改写成更接近 LLVM 的操作。此处必须决定地址计算、参数布局及控制流表示，后续文本输出很难再恢复原意。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs) · [依赖依据](dependencies.md#p35) · [清单研读](../walk/packages/mir-lower/Cargo.md) · [入口研读](../walk/packages/mir-lower/README.md)

**`dialect-nvvm`**　为 GPU 专属操作提供明确的语义节点，让验证和变换能够识别特殊寄存器、同步及指令约束，避免依赖后期字符串匹配。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs) · [依赖依据](dependencies.md#p20) · [清单研读](../walk/packages/dialect-nvvm/Cargo.md) · [入口研读](../walk/packages/dialect-nvvm/README.md)

**`nvvm-transforms`**　根据目标与 NVVM 能接受的规则调整 LLVM 层操作。同一段中间代码在某个后端合法，不保证下一个工具能接收。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs) · [依赖依据](dependencies.md#p38) · [清单研读](../walk/packages/nvvm-transforms/Cargo.md) · [入口研读](../walk/packages/nvvm-transforms/README.md)

**`llvm-export`**　把结构化 LLVM 方言输出成工具链消费的文本 IR。打印器负责语法和属性表示，语义变换由更早的阶段承担。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs) · [依赖依据](dependencies.md#p33) · [清单研读](../walk/packages/llvm-export/Cargo.md) · [入口研读](../walk/packages/llvm-export/README.md)

**`cuda-oxide-mlir-export`**　按输出配置映射并打印 MLIR。不同消费者只接受各自的操作与属性集合，映射失败要在交付下游前暴露。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs) · [依赖依据](dependencies.md#p15) · [清单研读](../walk/packages/cuda-oxide-mlir-export/Cargo.md) · [入口研读](../walk/packages/cuda-oxide-mlir-export/README.md)
