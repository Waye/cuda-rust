# 编译、链接与产物 · 源码批注

[回到正文](../atlas/link.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs`

- [`require_expected_kernels` · L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L29-L56)　预期为空就跳过清点，有明确期望时区分清单不可读与缺少指定名字。额外入口不会导致失败。

- [`parse_expected_kernels_sidecar` · L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L77-L87)　严格检查独立 .kernels 文件的版本行和逐行名字，拒绝空行、空白字符及不明头部。

- [`cubin_entry_names` · L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L92-L126)　沿 ELF 符号表关联到字符串表，只计入函数类型且带 STO_CUDA_ENTRY 的记录，避免把设备辅助函数算成启动入口。

- [`ptx_entry_names` · L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L130-L141)　解析 PTX 语法后筛选 Entry 类调用对象。文本里恰好出现同名 .func 不会让入口检查通过。

- [`tests::a_dropped_kernel_fails_the_link_even_in_a_well_formed_image` · L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L229-L247)　分别构造入口全丢和部分丢失的镜像，证明合格 ELF 与预期内核完整性需要两套独立的断言。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs`

- [`Finalizer::materialize_nvvm_ir` · L221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238)　单模块先变为带名字的 LTOIR，再连同预期内核集合传入链接器。中间结果只需在内存中存活到本轮链接结束。

- [`live_tests::live_link_fails_when_nvjitlink_drops_an_expected_kernel` · L485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L485-L511)　故意去掉 @llvm.used，要求两种输出都显式报告缺失 kernel。这个依赖本机 Toolkit 的测试标为默认忽略。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs`

- [`LtoLinker::link_ptx_to_cubin` · L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L146-L168)　对 PTX 输入执行名字、非空和逻辑文本检查，随后固定走生成 cubin 的路径，并保留预期入口集合。

- [`LtoLinker::link_inputs` · L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L170-L206)　仅在请求资源统计且工具报告未知选项时去掉诊断标志重试。第二次仍保留目标和入口校验。

- [`LtoLinker::run_link` · L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L259)　根据输入和输出选择选项，按原顺序加入每个模块。读取结果后先检查整体结构，再核对指定的内核是否都在。

- [`LtoLinker::ptx_artifact_digest` · L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L275-L290)　计算 PTX 产物身份前先去掉可选终止符，以免同一逻辑文本因 FFI 缓冲区表示不同形成两个缓存项。

- [`ltoir_artifact_digest_parts` · L363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L363-L388)　按序纳入每个 LTOIR 名称、内容、输出策略与工具身份。把输入列表改成无序集合会丢失这些差异。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs`

- [`NvvmCompiler::discover_with_expected` · L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L63-L79)　单独发现并读入 libdevice，摘要和编译使用同一份字节，随后才装载关联的 libNVVM 工具。

- [`NvvmCompiler::compile_nvvm_ir_to_ltoir` · L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L146)　先加载 libdevice 再加载用户 IR，以实际编译结果为准。这样既保持固定输入顺序，也避开验证器误拒原子读写的问题。

- [`validate_nvvm_frontend` · L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L171-L202)　先要求 NVVM IR 2.0，在库支持版本查询时再核对目标选择的是 LLVM 7 还是现代方言。两道检查定位不同的版本错配。

- [`load_nvvm_tool` · L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L204-L233)　获取进程内已装入的工具时先走快速路径，进入锁后再检查一次，避免并发发现时重复加载和计算摘要。

- [`loaded_tool_digest_with_expected` · L257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L267)　只有预期记录带 Unix 文件身份且实际文件匹配时才直接复用已有摘要，其他情况重新读取工具文件。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs`

- [`FinalizationOptions::nvvm_compile_options` · L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L102)　向 libNVVM 传 compute_ 目标、生成 LTO 的开关与融合乘加策略。完整调试额外要求 -g 和 -opt=0。

- [`FinalizationOptions::nvjitlink_ltoir_options` · L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L104-L111)　接收 LTOIR 时用 sm_ 目标和 -lto，需要 PTX 输出再加 -ptx。输出种类会实际改变链接调用。

- [`FinalizationOptions::ptxas_options` · L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L132-L143)　把相同浮点和调试策略翻译成 ptxas 所需的长选项格式，说明跨工具共享的是策略而非命令行文本。

- [`FinalizationOptions::nvjitlink_diagnostic_options` · L163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L163-L174)　针对 cubin 的资源报告要求详细日志、汇编统计和关闭工具缓存。PTX 输出仅启用详细日志。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs`

- [`MaterializerHandshakeV1::has_consistent_provenance` · L159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L159-L167)　重新组合两个动态库与 libdevice 的摘要并检查协议版本，仅能说明握手内部一致，实际使用的文件仍须核验。

- [`with_revalidated_tool_identity` · L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L187-L205)　有预期身份时，在工具调用前后各核对一次。即使工具调用成功，期间身份发生变化仍会拒绝其结果。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs`

- [`PtxAssembler::assemble_ptx_impl` · L358](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L358-L413)　每次调用独立建立临时目录，写入逻辑 PTX，再检查子进程状态和 cubin 格式。此路径本身未接收预期内核清单。

- [`ptxas_candidates` · L416](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L416-L445)　独立汇编器的候选从 CUDA_OXIDE_PTXAS 开始，再查工具根与 PATH。不能直接套用示例寻找 nvcc 的顺序。

## `cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs`

- [`is_valid_cubin` · L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L17-L151)　除 ELF 标记还检查位宽、字节序、CUDA 机器类型和表边界。即使返回真，也没有比较入口名称。

- [`has_supported_cuda_elf_version` · L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L153-L166)　兼容运行时 JIT 链接 ABI 的 CUDA 12 版本编码，同时限定适用 ABI，避免宽泛放行任意 e_version。

## `cuda-oxide/crates/cuda-target-spec/src/lib.rs`

- [`CudaArch::new` · L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L44-L59)　统一校验数值下限与 a、f 后缀，让按字段构造和按文本解析遵守同一语法。满足语法还不保证后端支持。

- [`CudaArch::uses_legacy_llvm` · L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L77-L79)　用计算能力是否小于 100 区分预期的 LLVM 7 与现代输入方言，后续可据实查询动态库并报告不符。

- [`FromStr for DeviceArch::from_str` · L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L107-L122)　实机架构必须用 sm_ 前缀且不能是 f 家族。把编译用的 sm_100f 当作一台具体设备会被拒绝。

- [`FromStr for CudaArch::from_str` · L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L146-L168)　解析 sm_ 与 compute_ 两种工具拼写，共享数字和后缀检查。转换工具时可保留架构特化信息。

- [`recorded_ptx_floor` · L475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L475-L483)　以数值和后缀共同查找已记录的 PTX 下限，未知项显式报错，避免套用邻近设备的默认值。

- [`is_known_nvvm_target` · L490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L490-L493)　NVVM 的已知目标额外包含 107 系列。这说明能否走 NVVM 与 LLVM 的记录表能否给出默认 PTX 版本是两个判断。

- [`PtxSpelling::round_up` · L516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L516-L522)　从有限的 PTX 特性集合中找第一个不低于所需版本的值。没有足够新的一项时返回空，避免生成工具不认识的拼写。

- [`PtxSpelling::feature_beyond_floor` · L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L549-L555)　只有目标 PTX 高于后端记录的默认下限才补显式特性。多余标志可能掩盖后端自身的选择。

- [`resolve_sm_floor` · L596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L596-L606)　显式目标优先，自动发现的设备只能降低默认的 80 下限。较新的构建机不会无意扩大设备库对指令的依赖。

- [`sm_floors_at_most` · L609](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L609-L614)　把目标转换成所有不高于它的能力档位。累积条件使高架构仍能复用只要求较早能力的实现。

## `cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs`

- [`root_candidates_from_env` · L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L106-L146)　显式 Toolkit 环境变量先参与选根。Windows 还按数值降序加入 CUDA_PATH_V 系列和默认安装目录，最后去重。

- [`windows_runtime_library_candidates` · L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L202-L222)　每个 Toolkit 根下的目录优先于 PATH 中的目录。即使 PATH 中有版本更高的 DLL，跨目录的优先顺序仍然有效。

- [`windows_path_dirs` · L232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L232-L239)　拆分 Windows PATH 后只保留绝对目录，空项或相对项不会被当成当前目录中的候选 DLL 来源。

- [`versioned_windows_dlls` · L243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L243-L268)　只收集名称可解析的普通文件，先按数字版本倒序，再用文件名和路径打破平局，消除目录枚举顺序的影响。

- [`libnvvm_dll_candidates_from_roots` · L339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L339-L358)　Windows 在 nvvm/bin/x64 与 nvvm/bin 下扫描版本化 DLL，Linux 则直接构造 nvvm/lib64 中的共享库路径。

- [`nvjitlink_dll_candidates_from_roots` · L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L362-L376)　nvJitLink 的 Windows 目录位于 Toolkit 的 bin 下，Linux 同时尝试 lib64 和 lib。与 libNVVM 共用根选择，分别处理安装布局。

- [`libdevice_candidates_from_roots` · L380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L380-L385)　libdevice 作为固定路径的位码文件参与编译，发现它不需要扫描 DLL 名称或解析动态库导出。

- [`toolkit_executable_filename` · L389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L389-L395)　目标为 Windows 且名称没有扩展名时才补 .exe。调用者传入已带后缀的工具名也能得到同一路径。

- [`toolkit_executable_candidates_from_roots_and_path` · L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L399-L428)　为工具程序先列 PATH 中的绝对目录，再列 Toolkit 下的 bin 与 Windows 的 bin/x64。排查版本错位时还要单独核对 DLL 的来源。

## `cuda-oxide/crates/libnvvm-sys/src/lib.rs`

- [`LibNvvm::load_from_root` · L248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L248-L254)　显式根目录路径直接拼出 nvvm/lib64/libnvvm.so。它适用于这一布局，不能据此推断显式根加载已经覆盖 Windows。

- [`LibNvvm::from_opened` · L266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L266-L293)　把必需函数一次性解析到结构体并保留动态库句柄。按架构查询 LLVM 版本的入口单独设为可选。

- [`LibNvvm::loaded_file_if_unchanged` · L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L304-L308)　只有同时保存文件、身份并确认仍一致时才借出句柄，防止在无法确认加载对象时错误复用缓存。

- [`LibNvvm::ir_version` · L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L324-L344)　向库查询 IR 主次版本及调试信息版本。此处返回的是输入格式能力，与安装目录上标注的 Toolkit 版本分开。

- [`LibNvvm::llvm_version` · L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L354-L364)　把目标转换成 compute_ 拼写后查询所选 LLVM 主版本，缺少查询函数时返回 None，调用失败则保留错误。

- [`Program<'a>::add_module` · L407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L407-L419)　模块字节用地址和长度传递，名称另外转为 C 字符串。由此同一个入口能接收文本 IR 和带零字节的位码。

- [`Program<'a>::verify` · L423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L423-L434)　验证和编译是两次独立 API 调用。验证器对某些原子指令的接受范围更窄，finalizer 没把它当成进入编译的前置步骤。

- [`Program<'a>::compile` · L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L450-L473)　调用期间保持所有选项字符串存活，成功后先问尺寸再分配结果。输出直接保留字节，便于传给下一阶段。

- [`windows_module_path` · L766](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L766-L792)　从实际模块句柄反查宽字符路径，缓冲区不足时逐步扩大。这样能用加载结果核对候选路径所指的文件。

- [`open_windows_library` · L795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L795-L816)　装入 Windows DLL 时把 DLL 自身目录纳入依赖查找范围，再从实际句柄取得路径用于身份比对。

- [`open_library_path` · L818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L818-L883)　Windows 缓存路径核对预打开文件与模块所在文件。核对失败仍可返回已加载的库，但不提供可复用的文件身份。

## `cuda-oxide/crates/nvjitlink-sys/src/lib.rs`

- [`NvJitLinkError::is_unrecognized_option` · L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L180-L185)　以明确的未识别选项状态码控制重试。只匹配日志中的某段文字可能把其他链接故障误当成兼容性问题。

- [`symbol_names` · L238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L238-L244)　先尝试公开导出名，再按顺序尝试带 _13_0 和 _12_0 后缀的厂商名字，屏蔽不同版本符号表的差异。

- [`LibNvJitLink::load_inner` · L310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L310-L345)　cubin 读出接口必须存在，PTX 读出与版本查询按可选能力解析。缺少后两者的动态库仍有机会完成普通链接。

- [`LibNvJitLink::version` · L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L367-L377)　版本入口缺失与版本查询失败都返回 None，因此仅凭这个值无法断定库未安装。

- [`Linker<'a>::add` · L467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L467-L480)　先按输入种类规范化字节，再同时传递种类、大小和名称。临时补齐的 PTX 缓冲区活到 AddData 返回。

- [`Linker<'a>::finish_with_info_log` · L500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L500-L521)　通过消费 self 完成链接，防止同一实例继续添加模块。结果保留信息日志，供上层提取资源用量。

- [`Linker<'a>::finish_ptx_with_info_log` · L537](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L537-L566)　取 PTX 前先确认尺寸查询与内容读取两个符号都存在，缺少其一便报告该输出不可用。

- [`logical_ptx` · L614](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L614-L624)　把一个末尾零字节视为表示细节，拒绝中间的零及重复结尾。缓存与链接器由此能使用同一个逻辑文本。

- [`normalize_input` · L626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L626-L644)　二进制输入原样借用。PTX 已有终止符时复用原切片，只有缺失时才复制一份并补零。

- [`tests::installed_toolkit_links_non_nul_terminated_ptx_with_poisoned_adjacent_byte` · L1447](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L1447-L1468)　测试在合法 PTX 切片之外紧挨着放一个 X，再让真实工具链接。它排除了碰巧读到相邻零字节而通过的情况。

## `cuda-oxide/crates/oxide-artifacts/src/lib.rs`

- [`ArtifactCompileOptions::from_bits` · L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L113-L118)　拒绝未知策略位以及同时请求两种调试模式的记录。读取器无法兑现的编译意图不会静默回落到默认值。

- [`ArtifactCompileOptions::from_sidecar_text` · L138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L138-L158)　按完整的规范文本解析 .options，兼容早期仅记录 FMA 的版本，并识别新版本的行号与完整调试策略。

- [`build_host_object_for_target_with_legacy_anchor` · L732](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L732-L748)　目标专用强符号与旧包级弱别名放进同一对象，兼顾旧宏的链接引用和同一包多目标时的重名风险。

- [`build_host_object_for_target_with_fallbacks` · L759](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L759-L785)　在选择主锚和兼容锚后继续传递外部符号列表，给 COFF 写入器生成未解析引用的替代映射。

- [`build_host_anchor_object_for_target` · L796](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L796-L813)　对被过滤的 crate，只在 .oxlink 放一个字节及弱锚。旧宏能完成链接，扫描 .oxart 时仍看不到虚构的设备包。

- [`HostObjectTarget::parse` · L892](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L892-L918)　根据宿主目标确定处理器、端序和 ELF 或 COFF。即使设备目标相同，Windows GNU 也无法通过这里的 MSVC 格式判断。

- [`HostObjectTarget::section_flags` · L921](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L921-L932)　ELF 依赖分配与 GNU 保留标志，COFF 标记只读的已初始化数据。相同载荷在两个宿主链接器中需要不同节属性。

- [`validate_spec` · L942](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L942-L966)　拒绝缺少名字、目标、载荷或有效入口名的描述，但未强制存在内核入口，允许仅包含设备函数的包。

- [`tests::host_object_round_trips_section_on_supported_formats` · L1295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L1295-L1329)　把同一份禁用 FMA 的 PTX 包写成四种宿主对象再回读，覆盖格式与策略往返。该测试没有真正运行四种系统的链接器。

## `cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs`

- [`local_foreign_fn_link_symbols` · L1155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1155-L1172)　从当前 crate 的外部函数获取真实链接名，过滤字符并排序去重。这里没有逐一确认每个外部函数都只在 GPU 使用。

- [`embedded_compile_options` · L1174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1174-L1196)　只为需要携带策略的载荷记录融合乘加和调试选项，原有 PTX 与直接生成的 cubin 维持历史默认编码。

- [`materialize_artifact_for_embedding` · L1213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264)　收到提前生成请求时只处理 NVVM IR 和 LTOIR，并将结果统一替换为命名 cubin，原始 PTX 或已有 cubin 会明确报错。

- [`write_artifact_object` · L1396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1396-L1426)　按宿主和输出名隔离目录，用进程号及原子计数器区分对象。还修补旧 ELF 头部的 GNU ABI 标志以支持节保留。

## `cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs`

- [`request_from_env` · L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L123-L154)　启用预生成 cubin 后还要求来源摘要、工具身份握手与代码生成指纹。仅设置布尔开关不足以建立可验证的构建。

- [`validate_collection` · L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L176-L191)　存在设备外部引用或仍需合并 PTX 包时拒绝提前生成 cubin，给尚未完成的跨模块解析保留机会。

- [`checked_finalizer` · L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L250-L262)　对照实际发现的工具组合与外部期望，来源无法验证或不一致都返回错误，避免直接相信握手中声明的值。
