<a id="g"></a>

# G　指令与链接

[导图总览](README.md) · [对应章节](../atlas/link.md) · [逐段研读](../walk/README.md)

一路追踪指令身份，一路追踪机器码载荷。两路都要回答名字是否正确、硬件是否支持、链接后还能否找到实现。

[G1 这条指令在目标上可用吗？](#g1) · [G2 代码怎样进入驱动？](#g2) · [G3 两套编程模型怎样互调？](#g3)

<a id="g1"></a>

## G1　这条指令在目标上可用吗？

从面向人的函数名追到稳定 ABI 身份和后端操作，再检查指令集版本与硬件要求。三份信息不能互相替代。

能 import 一个函数只说明声明存在。错误的后端版本、缺少的能力或选错目标都会让后面的路径失败。

<a id="g11"></a>

### G11　把声明、策略与证据对齐

[决策实验 19 · 只剩两个字节，还能发四字节复制吗？](decisions.md#step-19)

生成器联结上游声明、策略和对应后端的证据，校验孤立项与缺失项。一次生成把同一份目录交给多个渲染器。

**要留意的边界**　目录收录率衡量的是名字集合，不能当成在某一块显卡上执行过多少条指令。

**查源码**　[`resolve` driver.rs L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L72-L140) · [`run` generate.rs L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L140-L194) · [`stale_generated_outputs` generate.rs L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L196-L207) · [`compute` coverage.rs L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/coverage.rs#L178-L235)

**相关记录**　[底层指令与 ABI 身份](../atlas/intrinsics.md) · [generate.rs 逐段笔记](../walk/packages/cuda-intrinsics-gen/371-generate.rs.md)

**类型关系**　[`CudaOngoingCodegen`](types.md#t3133)

对读 [H31 漏一个位置也能零报错](H.md#h31)。覆盖目录和在硬件上验证输出是两种证据。

<a id="g12"></a>

### G12　把 ABI 编号当成长久承诺

账本把目录 ID、操作身份与原始 Rust 安全性及签名绑在一起。旧项退役保留墓碑，新项在末尾追加。

**要留意的边界**　重用旧编号可能把旧程序静默解释成全新操作。改变 unsafe 标记也会改变调用者义务。

**查源码**　[`bind_generated_abi_ids` abi_ledger.rs L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L48-L77) · [`raw_rust_signature` abi_ledger.rs L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L197-L203) · [`validate_history` abi_history.rs L215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L215-L275) · [`ensure_identity_unchanged` abi_history.rs L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L277-L305) · [`tests::identity_changes_and_tombstone_resurrection_are_rejected` abi_history.rs L349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L349-L368) · [`tests::raw_rust_safety_arguments_and_result_are_immutable` abi_history.rs L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L371-L406) · [`unsupported_intrinsic_abi` main.rs L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/src/main.rs#L13-L19) · [`unknown_intrinsic_id` main.rs L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/src/main.rs#L13-L19)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [main.rs 逐段笔记](../walk/others/1897-main.rs.md) · [main.rs 逐段笔记](../walk/others/1908-main.rs.md)

<a id="g13"></a>

### G13　沿定义识别 thread_idx_x

公开名指向 v1 的 i0001，导入器用实际定义路径识别，检查零实参并生成读 %tid.x 的结构化操作。

**要留意的边界**　%tid.x 是块内编号。只验重导出地址相同，没有真的读取 GPU 寄存器，也还没得到全局下标。

**查源码**　[`tests::public_thread_idx_x_reexports_abi_i0001` mod.rs L9011](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L9011-L9015) · [`i0001` abi_v1.rs L18765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L18765-L18769) · [`classify_raw_intrinsic` mod.rs L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L77-L98) · [`classify_raw_intrinsic_path` mod.rs L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L100-L115) · [`require_supported_raw_intrinsic` mod.rs L117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L117-L137) · [`try_dispatch` sreg.rs L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L38-L808) · [`intrinsic_callable_trait` main.rs L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_callable/src/main.rs#L18-L24) · [`intrinsic_function_pointer` main.rs L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_fn_pointer/src/main.rs#L13-L20)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [main.rs 逐段笔记](../walk/others/1900-main.rs.md) · [main.rs 逐段笔记](../walk/others/1903-main.rs.md)

对读 [C11 让宏注入线程作用域](C.md#c11)。高层线程编号最终依赖对硬件寄存器的读取。

对读 [C12 先证明一维编号唯一](C.md#c12)。块内寄存器还需要块号与块宽才能推出全局位置。

对读 [E14 让推断和改写认同一处调用](E.md#e14)。同名调用必须结合具体实现身份才能决定如何降低。

<a id="g14"></a>

### G14　联合检查架构和 PTX

目标表按 SM 数字和后缀查默认下限。再比较指令所需 PTX 版本和硬件集合，只有超出默认下限时才补特性。

**要留意的边界**　提高 PTX 版本不能凭空增加硬件单元。构建机能生成目标代码也不保证当前设备能执行。

**查源码**　[`validate_candidate_target` driver.rs L681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L681-L724) · [`recorded_ptx_floor` lib.rs L475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L475-L483) · [`is_known_nvvm_target` lib.rs L490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L490-L493) · [`PtxSpelling::feature_beyond_floor` lib.rs L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L549-L555) · [`resolve_ptx_target_with_generated` select.rs L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L197-L254) · [`required_ptx_feature` select.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L261-L269)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/cuda-target-spec/README.md)

**类型关系**　[`ExecutionRoute`](types.md#t498)

对读 [E33 序列化前协商能力](E.md#e33)。字节码格式版本和目标硬件能力需要分别检查。

<a id="g15"></a>

### G15　在变换前后复核需求

[优化专题 09 · 优化新增的指令会改变目标架构吗？](optimization.md#step-09)

[编译追踪 05 · 同一个 sin 调用为什么有时交付 PTX，有时交付 NVVM IR](compiler.md#step-05)

生成 PTX 的路径在链接与优化前后扫描需求并合并。显式目标若不符合条件就拒绝。

**要留意的边界**　只扫描早期模块会漏掉后引入的内建操作。只看优化结果，又可能丢掉源程序声明的要求。

**查源码**　[`generate_ptx_impl` ptx.rs L625](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L625-L861) · [`resolve_ptx_target_with_generated` select.rs L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L197-L254) · [`required_ptx_feature` select.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L261-L269)

对读 [D35 跨函数传播后再导出](D.md#d35)。转换可能引入指令或消掉表面调用，导出前后都要留意。

<a id="g2"></a>

## G2　代码怎样进入驱动？

设备代码可以在构建时或装载时完成。主机对象带着产物、类型与目录信息，加载端先辨认手里的载荷，再决定是否还需编译或链接。

PTX、cubin、NVVM IR 和 LTOIR 处于不同阶段。把它们当成同一种可直接执行的字节串，会在错误的地方寻找问题。

<a id="g21"></a>

### G21　留下尚待解析的引用

[优化专题 18 · 能导出 PTX，外部函数就都找到了吗？](optimization.md#step-18)

明确请求提前固化时，只处理合适的 NVVM IR 和 LTOIR。存在外部设备引用或仍须合并 PTX 包时拒绝抢先生成 cubin。

**要留意的边界**　提早完成可以减少装载时的工作，也会关闭后续跨模块解析的机会。此处先检查能否安全结束链接。

**查源码**　[`materialize_artifact_for_embedding` lib.rs L1213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264) · [`validate_collection` materialize.rs L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L176-L191) · [`merge_ptx_bundles` embedded.rs L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L160-L255)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/rustc_codegen_cuda/README.md) · [embedded.rs 逐段笔记](../walk/packages/cuda-host/353-embedded.rs.md)

**类型关系**　[`ArtifactBundleSpec`](types.md#t2698) · [`Finalizer`](types.md#t264)

对读 [E34 持久化按实际输入复用](E.md#e34)。外部符号未解析完之前就持久化，需要清楚缓存了哪个阶段。

<a id="g22"></a>

### G22　用普通对象携带设备包

将载荷、入口目录、目标和选项打进 .oxart，建立可被链接器引用的锚符号。join_codegen 把设备对象追加到宿主编译结果。

**要留意的边界**　静态库中无人引用的数据可能不会被提取。程序能链接成功，也要核对目标包确实留在最终映像。

**查源码**　[`build_artifact_blob` lib.rs L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L531) · [`build_host_object_with_section` lib.rs L816](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L816-L880) · [`write_device_artifact_object` lib.rs L1032](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1032-L1149) · [`CodegenBackend for CudaCodegenBackend::join_codegen` lib.rs L965](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L997) · [`artifact_anchor_symbol_v2` lib.rs L373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L373-L394) · [`main` main.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/src/main.rs#L79-L190) · [`read_expected_kernels` ltoir.rs L1187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1187-L1219) · [`write_artifact_target_sidecar` ltoir.rs L1284](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1284-L1300)

**相关记录**　[归档、链接与加载器五组实测](../walk/link-lab.md) · [lib.rs 逐段笔记](../walk/packages/oxide-artifacts/README.md) · [lib.rs 逐段笔记](../walk/packages/rustc_codegen_cuda/README.md) · [lib.rs 逐段笔记](../walk/packages/reserved-oxide-symbols/README.md) · [main.rs 逐段笔记](../walk/others/1760-main.rs.md) · [ltoir.rs 逐段笔记](../walk/packages/cuda-host/359-ltoir.rs.md)

**类型关系**　[`ArtifactBundleSpec`](types.md#t2698) · [`ArtifactBundle`](types.md#t2701) · [`ArtifactCompileOptions`](types.md#t2693)

对读 [D11 让宿主与设备共用前端](D.md#d11)。两套代码生成结果最终通过宿主链接器汇合。

<a id="g23"></a>

### G23　先定位包再分派格式

同一内嵌包先看 cubin 和 PTX。独立文件却先看 .target，有记录只认两种 IR。Windows 的非泛型宏生成器从当前程序读包，Linux 和 Android 还能按锚地址定位。

**要留意的边界**　共享库可能与主程序分开。特定旧目标有 PTX 桥接路线，但不能把这种兼容性推广到所有架构后缀。

**查源码**　[`load_embedded_module` embedded.rs L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L64-L75) · [`load_embedded_module_from_anchor` embedded.rs L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L89-L101) · [`read_artifact_bundles_from_object_bytes` lib.rs L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L667-L687) · [`parse_artifact_blob` lib.rs L547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L547-L647) · [`load_bundle` embedded.rs L600](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666) · [`load_kernel_module` ltoir.rs L936](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L936-L1034) · [`select_file_artifact` ltoir.rs L1046](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1046-L1077) · [`execution_route` ltoir.rs L1319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372) · [`kernels::scale` lib.rs L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs#L23-L29) · [`assert_merged_namespace` main.rs L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L121-L183) · [`check_merged_module` main.rs L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L214-L250)

**相关记录**　[归档、链接与加载器五组实测](../walk/link-lab.md) · [embedded.rs 逐段笔记](../walk/packages/cuda-host/353-embedded.rs.md) · [lib.rs 逐段笔记](../walk/packages/oxide-artifacts/README.md) · [ltoir.rs 逐段笔记](../walk/packages/cuda-host/359-ltoir.rs.md) · [lib.rs 逐段笔记](../walk/others/embedded-kernel-lib-1729.md) · [main.rs 逐段笔记](../walk/others/1741-main.rs.md)

**类型关系**　[`ArtifactBundle`](types.md#t2701) · [`OwnedArtifactBundle`](types.md#t2704) · [`ExecutionRoute`](types.md#t498)

对读 [A13 把可用性分层检查](A.md#a13)。有了上下文才能讨论向该设备装载哪些镜像。

对读 [E35 装载成功仍要校验实参](E.md#e35)。缓存取回的是候选产物，实际装载仍可能失败。

<a id="g24"></a>

### G24　明确交给哪一套工具

一条路线用 libNVVM 将 NVVM IR 编到 LTOIR，再按顺序交给 nvJitLink。PTX 也有独立的 ptxas 汇编或链接路径。

**要留意的边界**　输入顺序、选项、工具与库的实际来源都能改变产物。工具握手内部一致仍需核对调用时使用的文件。

**查源码**　[`Finalizer::materialize_nvvm_ir` lib.rs L221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238) · [`NvvmCompiler::compile_nvvm_ir_to_ltoir` nvvm.rs L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L146) · [`LtoLinker::run_link` link.rs L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L259) · [`LtoLinker::link_ptx_to_cubin` link.rs L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L146-L168) · [`PtxAssembler::assemble_ptx_impl` ptx.rs L358](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L358-L413) · [`with_revalidated_tool_identity` provenance.rs L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L187-L205) · [`FinalizationOptions::nvjitlink_ptx_options` options.rs L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L125-L129) · [`FinalizationOptions::ptxas_options` options.rs L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L132-L143) · [`FinalizationOptions::append_nvjitlink_codegen_options` options.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L145-L152) · [`ptxas_candidates` ptx.rs L416](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L416-L445) · [`Program<'a>::verify` lib.rs L423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L423-L434) · [`Program<'a>::compile` lib.rs L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L450-L473) · [`Linker<'a>::add` lib.rs L467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L467-L480) · [`Linker<'a>::finish_with_info_log` lib.rs L500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L500-L521)

**相关记录**　[归档、链接与加载器五组实测](../walk/link-lab.md) · [lib.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/README.md) · [nvvm.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/202-nvvm.rs.md) · [link.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/201-link.rs.md) · [ptx.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/205-ptx.rs.md) · [provenance.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/204-provenance.rs.md) · [options.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/203-options.rs.md) · [lib.rs 逐段笔记](../walk/packages/libnvvm-sys/README.md) · [lib.rs 逐段笔记](../walk/packages/nvjitlink-sys/README.md)

**类型关系**　[`ArtifactCompileOptions`](types.md#t2693) · [`FinalizationOptions`](types.md#t271) · [`NvvmCompiler`](types.md#t269) · [`Finalizer`](types.md#t264) · [`LtoLinker`](types.md#t267) · [`LoadedNvvmTool`](types.md#t268) · [`MaterializerHandshakeV1`](types.md#t277) · [`LoadedLinkerTool`](types.md#t265) · [`LibNvvm`](types.md#t2376) · [`PinnedToolProvenance`](types.md#t276) · [`LibNvJitLink`](types.md#t2677)

对读 [E34 持久化按实际输入复用](E.md#e34)。磁盘产物的身份必须包含外部编译和链接输入。

对读 [H35 分别确认库与可执行文件](H.md#h35)。能查到编译工具不代表它们来自同一套安装。

<a id="g25"></a>

### G25　分别查镜像结构和入口

[优化专题 05 · 一个指针参数为什么占 128 字节？](optimization.md#step-05)

链接路径先查 cubin 格式，再按期望集合核对入口。ELF 中要求函数带入口标记，PTX 中按语法区分 .entry 与 .func。

**要留意的边界**　合法镜像也可能丢了一个 kernel。期望集合为空时不会清点，独立 ptxas 路径也没有接收这份清单。

**查源码**　[`is_valid_cubin` validation.rs L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L17-L151) · [`require_expected_kernels` entries.rs L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L29-L56) · [`cubin_entry_names` entries.rs L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L92-L126) · [`ptx_entry_names` entries.rs L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L130-L141) · [`tests::a_dropped_kernel_fails_the_link_even_in_a_well_formed_image` entries.rs L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L229-L247) · [`PtxAssembler::assemble_ptx_impl` ptx.rs L358](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L358-L413) · [`live_tests::live_link_fails_when_nvjitlink_drops_an_expected_kernel` lib.rs L485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L485-L511) · [`live_tests::live_pipeline_accepts_toolkit_cubins_and_emits_ptx_for_both_fma_policies` lib.rs L429](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L429-L478)

**相关记录**　[归档、链接与加载器五组实测](../walk/link-lab.md) · [validation.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/206-validation.rs.md) · [entries.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/199-entries.rs.md) · [ptx.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/205-ptx.rs.md) · [lib.rs 逐段笔记](../walk/packages/cuda-artifact-finalizer/README.md)

**类型关系**　[`OwnedArtifactBundle`](types.md#t2704) · [`Finalizer`](types.md#t264) · [`LtoLinker`](types.md#t267) · [`LibNvJitLink`](types.md#t2677)

对读 [H34 隔离 Windows 输出路径](H.md#h34)。构建失败应分开核查文件输出、镜像格式与实际入口。

<a id="g3"></a>

## G3　两套编程模型怎样互调？

Oxide 导出设备实现与一份可核查声明。cuTile 在调用点恢复输出与副作用顺序，编译阶段再用指定库解析外部调用。

只约定同名符号不足以使两端相容。片段形状、参数方向、写回位置和参与线程都影响最终行为。

<a id="g31"></a>

### G31　让导出声明与实现同源

tile_export 从签名生成包装和描述，把标量返回改为末尾输出指针。收集器查重并把清单另存为 .tileexports.json。

**要留意的边界**　动态切片的长度没有落在这套固定调用约定里。独立清单与实际 IR 也必须交叉核对。

**查源码**　[`classify_param_type` tile_export.rs L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L320) · [`expand_tile_export` tile_export.rs L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688) · [`collect_tile_exports` collector.rs L1080](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1080-L1169) · [`write_tile_export_descriptions` lib.rs L1016](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1016-L1029) · [`check_implementation_symbols` tilelib.rs L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753) · [`relu` main.rs L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L46-L48) · [`scale` main.rs L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L56-L58) · [`warp_sum` main.rs L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70) · [`relu_any` main.rs L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78) · [`warp_sum_any` main.rs L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84) · [`caller_source` main.rs L335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L335-L416) · [`scalar_elem` tile_export.rs L238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L238-L261) · [`TileElem::from_rust_name` lib.rs L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L128-L130) · [`build` describe.rs L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173)

**相关记录**　[跨编程模型调用](../atlas/interop.md) · [Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [线程窗口、步幅与 BF16 回读](../walk/window-lab.md) · [tile_export.rs 逐段笔记](../walk/packages/cuda-macros/505-tile_export.rs.md) · [lib.rs 逐段笔记](../walk/packages/rustc_codegen_cuda/README.md) · [tilelib.rs 逐段笔记](../walk/packages/cargo-oxide/190-tilelib.rs.md) · [main.rs 逐段笔记](../walk/others/2493-main.rs.md) · [lib.rs 逐段笔记](../walk/packages/oxide-tile-export/README.md) · [describe.rs 逐段笔记](../walk/packages/oxide-tilebc/1514-describe.rs.md)

对读 [D13 按具体实例稳定排序](D.md#d13)。身份唯一和有序输出在泛型实例与跨模型导出中都重要。

对读 [E11 宏从一份模块分出两路](E.md#e11)。宏同时保存可调用代码与另一端能读懂的描述。

<a id="g32"></a>

### G32　对照声明和写回参数

[决策实验 16 · 编译器能替权重补回缺失的倍率吗？](decisions.md#step-16)

检查版本、覆盖范围和可写参数。声明把写回槽表示成 Tile 结果，实际实现使用 fragment 参数与空返回列表。

**要留意的边界**　形状总量相等不能证明任意布局无重叠。参数化形状选取的具体探针也只能覆盖对应取值。

**查源码**　[`TileExportDesc::validate` lib.rs L488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606) · [`TileExportDesc::abi_params` lib.rs L626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641) · [`Library::verify` verify.rs L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L51-L89) · [`verify_parameters` verify.rs L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L230-L305) · [`verify_fragment` verify.rs L311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396) · [`declaration_signature` writer.rs L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L370) · [`implementation_signature` writer.rs L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L372-L380) · [`tests::declaration_entry_layout` lib.rs L193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L193-L228) · [`tests::implementation_entry_layout` lib.rs L233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L233-L276) · [`tests::parametric_declaration_entry_and_tile_type` lib.rs L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L390-L426) · [`tests::parametric_implementation_entry` lib.rs L431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L431-L470) · [`fragmap` describe.rs L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216) · [`check_export` main.rs L576](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L576-L646) · [`Layout::warp_footprints` model.rs L528](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538) · [`write_implementation` writer.rs L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L399-L455) · [`write_type` writer.rs L293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L293-L360)

**相关记录**　[Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [线程窗口、步幅与 BF16 回读](../walk/window-lab.md) · [lib.rs 逐段笔记](../walk/packages/oxide-tile-export/README.md) · [verify.rs 逐段笔记](../walk/packages/oxide-tilebc/1519-verify.rs.md) · [writer.rs 逐段笔记](../walk/packages/oxide-tilebc/1520-writer.rs.md) · [lib.rs 逐段笔记](../walk/packages/oxide-tilebc/README.md) · [describe.rs 逐段笔记](../walk/packages/oxide-tilebc/1514-describe.rs.md) · [main.rs 逐段笔记](../walk/others/2493-main.rs.md) · [model.rs 逐段笔记](../walk/packages/oxide-tilebc/1517-model.rs.md)

对读 [C22 每片传地址和元素数](C.md#c22)。ABI 适配必须在两端分别清点槽位和方向。

<a id="g33"></a>

### G33　在调用点补输出与令牌

外部声明显式标 unsafe。调用点检查形参，为隐式输出补初始 tile，生成 PreviewCall，并通过令牌把有副作用的调用串起来。

**要留意的边界**　调用处知道声明，看不见外部函数体。令牌能表达顺序，无法证明外部实现履行声明。

**查源码**　[`ForeignFnDecl::from_item_fn` foreign_decl.rs L139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L198) · [`CUDATileFunctionCompiler<'m>::compile_foreign_call` compile_foreign.rs L384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L384-L551) · [`CUDATileFunctionCompiler<'m>::foreign_call_token` compile_foreign.rs L558](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L558-L579) · [`CUDATileFunctionCompiler<'m>::seed_ffi_token` compile_foreign.rs L584](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L584-L604) · [`CUDATileFunctionCompiler<'m>::join_ffi_token_into_views` compile_foreign.rs L670](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L670-L695) · [`CUDATileFunctionCompiler<'m>::publish_ffi_token` compile_foreign.rs L700](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L700-L711) · [`zero_tile` compile_foreign.rs L778](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L778-L798) · [`inout_calls_leave_the_callers_tile_unchanged` static_tilelib.rs L1113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L1113-L1146)

**相关记录**　[Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [static_tilelib.rs 逐段笔记](../walk/packages/cutile/5419-static_tilelib.rs.md)

对读 [E14 让推断和改写认同一处调用](E.md#e14)。调用分派和参数方向需要把调用点与声明对应起来。

<a id="g34"></a>

### G34　在固定实现和按需生成间选

固定库把描述和现成 LTOIR 一起交给工具。动态 provider 先公布候选目录，选定调用后再生成相应实现。

**要留意的边界**　参数化请求需要能够生成新名字。当前候选打分同为零，接口存在并不代表已按性能择优。

**查源码**　[`create_tile_lib_command` tilelib.rs L794](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807) · [`provider_tile_lib_command` tilelib.rs L812](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L812-L825) · [`Payload::from_parts` payload.rs L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L85-L125) · [`Payload::catalog` payload.rs L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L160-L169) · [`provide_impls` ffi.rs L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L202-L306) · [`filter_and_rank` ffi.rs L308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368) · [`build_provider` tilelib_provider.rs L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L101-L219) · [`with_wrappers` codegen.rs L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L44-L76) · [`tests::filter_and_rank_scores_everything_zero` ffi.rs L1021](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L1021-L1051)

**相关记录**　[Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [DLL 评分、批量实例化与回收](../walk/provider-lab.md) · [tilelib.rs 逐段笔记](../walk/packages/cargo-oxide/190-tilelib.rs.md) · [payload.rs 逐段笔记](../walk/packages/oxide-tile-provider/1510-payload.rs.md) · [ffi.rs 逐段笔记](../walk/packages/oxide-tile-provider/1507-ffi.rs.md) · [tilelib_provider.rs 逐段笔记](../walk/packages/cargo-oxide/191-tilelib_provider.rs.md) · [codegen.rs 逐段笔记](../walk/packages/oxide-tile-provider/1505-codegen.rs.md)

对读 [E31 用实际条件确定特化](E.md#e31)。按请求生成实现时，缓存需要看见影响特化的依赖。

<a id="g35"></a>

### G35　把跨语言边界收紧

provider 校验 ABI 与输出地址，按请求汇合实现，拒绝混合架构批次，捕获回调主体可展开的 panic 并转成状态码。cuTile 确实有外部调用才链接。

**要留意的边界**　跨语言返回的目录还要按原分配方式回收。名称前缀能指示归属，却不能单独保证形状满足 warp 整除要求。

**查源码**　[`entry` ffi.rs L67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L152) · [`instantiate_calls` ffi.rs L451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624) · [`finish` ffi.rs L639](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L639-L665) · [`free_impls` ffi.rs L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L667-L678) · [`Payload::export_for_requested` payload.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L145-L154) · [`resolve_tile_libraries` tile_library.rs L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308) · [`link` tile_library.rs L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347) · [`instantiate` ffi.rs L370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432) · [`free_module` ffi.rs L680](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L680-L683) · [`free_error` ffi.rs L685](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L685-L688) · [`destroy` ffi.rs L690](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L690-L697) · [`ModuleStorage::build` module.rs L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L45-L120) · [`ModuleStorage::free` module.rs L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L126-L133)

**相关记录**　[Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [DLL 评分、批量实例化与回收](../walk/provider-lab.md) · [ffi.rs 逐段笔记](../walk/packages/oxide-tile-provider/1507-ffi.rs.md) · [payload.rs 逐段笔记](../walk/packages/oxide-tile-provider/1510-payload.rs.md) · [tile_library.rs 逐段笔记](../walk/packages/cutile-compiler/5202-tile_library.rs.md) · [module.rs 逐段笔记](../walk/packages/oxide-tile-provider/1509-module.rs.md)

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cuda-intrinsics-gen`**　从上游定义和项目规则抽取指令信息，确定性地产生声明和分派表。改生成规则后可以重建多处派生文件，代价是多了一致性验收环节。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml) · [main.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs) · [依赖依据](dependencies.md#p10) · [清单研读](../walk/packages/cuda-intrinsics-gen/Cargo.md) · [入口研读](../walk/packages/cuda-intrinsics-gen/README.md)

**`cuda-intrinsics`**　生成底层固有函数及 ABI 目录，向不同编译阶段提供共同的指令身份。实际是否能发出该指令还取决于目标和降低路径。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs) · [依赖依据](dependencies.md#p11) · [清单研读](../walk/packages/cuda-intrinsics/Cargo.md) · [入口研读](../walk/packages/cuda-intrinsics/README.md)

**`cuda-target-spec`**　统一解析 GPU 目标和 PTX 版本下限。把硬件代号、可用指令与工具版本的约束集中起来，避免构建与加载各自猜测。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs) · [依赖依据](dependencies.md#p16) · [清单研读](../walk/packages/cuda-target-spec/Cargo.md) · [入口研读](../walk/packages/cuda-target-spec/README.md)

**`cuda-artifact-finalizer`**　在无需创建驱动上下文的阶段处理 NVVM IR 与 LTOIR 的收尾工作。分离链接和模块执行，便于离线构建和复用。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs) · [依赖依据](dependencies.md#p7) · [清单研读](../walk/packages/cuda-artifact-finalizer/Cargo.md) · [入口研读](../walk/packages/cuda-artifact-finalizer/README.md)

**`libnvvm-sys`**　运行时装载 NVVM 编译接口，将 NVIDIA 编译库的存在性与主程序编译分离。此层仍需维护 C ABI 和资源释放顺序。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs) · [依赖依据](dependencies.md#p32) · [清单研读](../walk/packages/libnvvm-sys/Cargo.md) · [入口研读](../walk/packages/libnvvm-sys/README.md)

**`nvjitlink-sys`**　动态发现并封装 nvJitLink 符号，承接设备代码链接。构建成功并不等于运行环境有正确版本的动态库。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs) · [依赖依据](dependencies.md#p37) · [清单研读](../walk/packages/nvjitlink-sys/Cargo.md) · [入口研读](../walk/packages/nvjitlink-sys/README.md)

**`oxide-artifacts`**　用架构无关的数据结构描述设备产物、目标和打包格式。默认只带元数据。本次实测中只请求 object-read 或 object-write 都会经 object 同时启用两端。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs) · [依赖依据](dependencies.md#p39) · [清单研读](../walk/packages/oxide-artifacts/Cargo.md) · [入口研读](../walk/packages/oxide-artifacts/README.md)

**`oxide-tile-export`**　给暴露到 Tile 库的设备函数定义可序列化描述。宏与打包工具交换这份约定，便于分开构建。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs) · [依赖依据](dependencies.md#p40) · [清单研读](../walk/packages/oxide-tile-export/Cargo.md) · [入口研读](../walk/packages/oxide-tile-export/README.md)

**`oxide-tile-provider-sys`**　按编译器头文件生成 Tile IR 链接提供者的 C ABI，集中处理版本与布局差异。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs) · [依赖依据](dependencies.md#p41) · [清单研读](../walk/packages/oxide-tile-provider-sys/Cargo.md) · [入口研读](../walk/packages/oxide-tile-provider-sys/README.md)

**`oxide-tile-provider`**　作为动态提供者接收 Tile 汇编器回调，枚举、筛选与实例化可用实现。相较提前打包所有实现，动态选择要求调用双方保持 ABI 一致。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs) · [依赖依据](dependencies.md#p42) · [清单研读](../walk/packages/oxide-tile-provider/Cargo.md) · [入口研读](../walk/packages/oxide-tile-provider/README.md)

**`oxide-tilebc`**　根据导出描述生成 Tile 库需要的字节码。接口针对导出的库，不承担全套 cuTile 用户程序的前端编译。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs) · [依赖依据](dependencies.md#p43) · [清单研读](../walk/packages/oxide-tilebc/Cargo.md) · [入口研读](../walk/packages/oxide-tilebc/README.md)
