# cuda-host · 从打包文件、加载位置到泛型 PTX 合并

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/embedded.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs) · 1102 行 · 34 段 · 32 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

先确认包是否存在、里面有没有可用载荷，再追踪合并与装载。缺失模块和驱动拒绝需要不同的处理。　[L37–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L37-L57)

<details>
<summary>逐段核对原文（34 段）</summary>

把“怎样进入主机文件”和“怎样在运行时发现”拆开。锚引用可以让静态库成员进入主机程序。真正利用锚地址查找映像还取决于平台。[宏生成加载器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L165-L205) 在 Windows 转到读取当前可执行文件，启用泛型内核时还会转向全局 PTX 合并。

## 按源码顺序

**[L1–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1-L36)**　包格式和基础读取接口来自 cuda_core。映像查找子模块只在 Linux、Android 编译。EmbeddedModuleError 首先区分找不到映像、读包失败、查不到特定包。

**[L37–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L37-L57)**　无包、无可用载荷、PTX 不能安全合并、工具链失败、驱动拒绝落在不同错误类型。后续选择“是否试下一包”正要依赖这种区分。

**[L58–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L58-L76)**　load_embedded_module 扫当前可执行文件中的包，找到第一个同名就交给 load_bundle。同名候选多时没有按目标、日期等进一步竞争。

**[L77–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L77-L102)**　load_embedded_module_from_anchor 以锚的实际地址找到原映像，再取名字。共享库与可执行文件可能各有自己的包，即使工作目录改了也应找到正确的来源。

**[L103–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L103-L122)**　artifact_bundles_containing 在 Linux、Android 从映射文件读字节并解包，失败不自动换映像。其他平台手动调用这条路径直接返回 Unsupported。宏对 Windows 的兼容是在另一个文件中实现的。

**[L123–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L123-L150)**　泛型可能在使用方 crate 单态化。load_all_ptx_bundles_merged 因而汇集整个可执行文件的 PTX，装入后再向入口登记表记录名字，以便区分真缺内核与相同基名、不同类型标识。

**[L151–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L151-L175)**　merge_ptx_bundles 把文本处理与 GPU 分开。累积最大文件号、已出现函数、调试节首次出现顺序和两种调试数据的字节基址。散列表用于按名汇聚，同时保留向量维护顺序。

**[L176–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L176-L183)**　遍历所有包并跳过没有 PTX 的项。首个真正有 PTX 的包保留模块头。UTF-8 失败归到不支持的载荷。去除所有尾零与 [单尾零的 FFI 规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L603-L624) 略有差别。

**[L184–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L184-L202)**　每一段以此前最大文件号作为偏移，把修改后的正文追加并补末尾换行。包序号来自原迭代器，跳过的非 PTX 包仍占编号。

**[L203–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L203-L234)**　先算当前包首次出现的 .debug_abbrev 和 .debug_info 所占字节，再用此前的累积量重写各节。节名只在第一次时进入顺序表。同名内容在一个节内逐段追加。

**[L235–256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L235-L256)**　使用饱和加法累积下一轮偏移。未遇到任何 PTX 报 NoModules。最后按首次顺序重建节块，空节也保留大括号。这条路径没有把不同 .target 的能力需求做集合合并。

**[L257–287](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L257-L287)**　测试辅助函数为单包初始化空名字集，并将取出的节重新拼回。它能独立检查删除模块头、文件号平移与格式异常，不需要 GPU。

**[L288–315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L288-L315)**　prepare_bundle_body_with_functions 先构建结构化 PTX 文档和修改表。只看非 extern 的 .func 定义，同名若在先前包已见则加包序号，等遍历完本包才更新已见集。

**[L316–355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L316-L355)**　后续包统一重命名标签。扫描 .local 的参数 token，在方括号前记住最后一个非指令非纯数字的词，覆盖局部存储区常见声明形式。属于针对当前生成文本的规则。

**[L356–367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L356-L367)**　遍历词 token 以整词替换定义和引用，注释和字符串不参与名字匹配。没有在这里为任意用户定义的同后缀符号再次分配全新唯一名。

**[L368–408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L368-L408)**　后续包的三个结构头按整行删除。.file 与 .loc 在参数范围内去掉空白和注释后只平移文件号。位置指令里的 inlined_at 也要单独更新，行号和列号保留。

**[L409–449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L409-L449)**　先应用修改，再对新文本重解析。extract_ptx_sections 通过作用域的头语句识别 .section，取出名字与体，并删除块和紧随的空白换行。用新文档能避免套用旧字节位置。

**[L450–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L450-L490)**　无节时直接返回文本。debug_section_byte_size 识别四种宽度，一行用逗号数加一计项，大小用饱和运算。解析失败按零计算，不能替代通用 DWARF 编码器。

**[L491–535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L491-L535)**　adjust_debug_section_body 对 .debug_info 的 .b32 .debug_abbrev 引用追加先前字节量。仅接受约定的行首形式和明确边界。标为声明或调用源文件的 .b8 数字大于零时也加本包文件偏移。

**[L536–558](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L536-L558)**　.debug_pubnames 和 .debug_pubtypes 的 .debug_info 位置用另一类累计偏移。其他节原样返回。此处按生成格式具体识别，不会任意改写所有调试数据。

**[L559–585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L559-L585)**　shift_file_index 必须拿到完整十进制词，区分语法错、超过 u64、平移溢出。在偏移为零时不修改原文本。与上面按注释处理的 .b8 数字走不同路径。

**[L586–599](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L586-L599)**　load_first_embedded_module 只有遇到 UnsupportedPayload 才试下一包。一旦候选格式支持却装载失败就交回错误，避免悄悄改用另一个模块。

**[L600–618](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L618)**　load_bundle 在同包内先选 cubin，随后 PTX，二者直接交给 Driver。只有走 IR 路线才从入口表筛 Kernel 作为期望名字，设备函数不列入清单。

**[L619–640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L619-L640)**　NVVM IR 取记录的原目标和上下文的实际能力，按 [路线判定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372) 选择构建原生 cubin 或先产出 PTX。两条都保留包里的编译选项与名字要求。

**[L641–667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L641-L667)**　LTOIR 省去 libNVVM 编译，仍走相同的原目标判定与入口检查。没有任何一种可用载荷才返回 UnsupportedPayload。

**[L668–692](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L668-L692)**　先取显式环境供备用，交给 resolve_source_target 让记录目标优先。仅旧式 libdevice 与 nvvm-ir 哨兵视为未记录，其他错误拼写必须抛错。

**[L693–762](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L693-L762)**　用空包和 PTX 包两种小构造器分开验证目标及合并。sm_90 是具体目标。合并正反两种顺序都只能有一个头，保留正文顺序，只给空包要得到 NoModules。

**[L763–787](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L763-L787)**　删除结构头时保留注释里长得像目标的文字。平移文件号时路径里的数字、注释和标签里的 inlined_at 字串也都不能变。

**[L788–807](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L788-L807)**　缺索引、负数、带尾随字符、缺失内联参数、整数太大与累加越界分别作反例。最后一类还能区别于无法解析的原始整数。

**[L808–872](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L808-L872)**　第一包使用文件号 1、2，中间无调试信息，第三包的 1 应变成 3。定义、位置引用与内联引用一起检查，再对所有声明去重计数。

**[L873–925](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L873-L925)**　两个包都定义 shared_helper。检查原名和加后缀的版本各只出现一次，第二个包的实际调用也已指向新的函数名。

**[L926–1022](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L926-L1022)**　两份带栈空间、代码标签、调试节和公开名字表的输入刻意重复局部名，其中还有空节。第二包必须同步处理代码、地址引用和调试节内的标签差值。

**[L1023–1048](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1023-L1048)**　合并后四种节各保留一个，第二包的符号引用整体更新。关键数值为缩写表加 3 字节、信息表加 28 字节、源文件号变为 2，三个单位不能相互替换。

**[L1049–1102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1049-L1102)**　compute_90 归为 sm_90，两个旧哨兵必须额外指定来源。已记录的 90 覆盖外部指定的 120，sm_90x 拒绝。最后一个以主程序锚对照当前可执行文件的测试只在指定平台编译。

</details>

<details>
<summary>按函数名查定义（32 项）</summary>

## 直接查定义

[`load_embedded_module` L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L64-L75) · [`load_embedded_module_from_anchor` L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L89-L101) · [`artifact_bundles_containing` L103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L103-L121) · [`load_all_ptx_bundles_merged` L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L135-L149) · [`merge_ptx_bundles` L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L160-L255) · [`prepare_bundle_body` L260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L260-L286) · [`prepare_bundle_body_with_functions` L292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L292-L412) · [`extract_ptx_sections` L417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L417-L457) · [`debug_section_byte_size` L461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L461-L489) · [`adjust_debug_section_body` L493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L493-L557) · [`shift_file_index` L560](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L560-L584) · [`load_first_embedded_module` L587](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L587-L598) · [`load_bundle` L600](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666) · [`target_arch_for_bundle` L668](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L668-L673) · [`target_arch_for_bundle_with_explicit` L675](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L675-L680) · [`concrete_bundle_target` L682](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L682-L691) · [`tests::bundle_with_target` L697](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L697-L705) · [`tests::target_arch_uses_bundle_sm_target` L708](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L708-L715) · [`tests::ptx_bundle` L717](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L717-L730) · [`tests::merges_bundles_in_iteration_order_with_one_header_set` L737](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L737-L761) · [`tests::strips_only_structural_ptx_module_headers` L764](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L764-L775) · [`tests::debug_indices_ignore_comments_paths_and_label_substrings` L778](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L778-L786) · [`tests::malformed_debug_indices_and_overflow_return_errors` L789](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L789-L806) · [`tests::merged_bundles_renumber_debug_file_indices_per_bundle` L809](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L809-L871) · [`tests::merged_bundles_disambiguate_colliding_helper_functions` L874](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L874-L924) · [`tests::merged_bundles_coalesce_debug_sections_and_disambiguate_labels_and_local_depots` L927](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L927-L1047) · [`tests::target_arch_uses_bundle_compute_target` L1050](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1050-L1057) · [`tests::target_arch_falls_back_for_non_arch_target` L1060](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1060-L1066) · [`tests::legacy_bundle_without_recorded_target_requires_explicit_target` L1069](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1069-L1080) · [`tests::recorded_bundle_target_overrides_explicit_environment_target` L1083](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1083-L1087) · [`tests::target_arch_rejects_malformed_bundle_target` L1090](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1090-L1092) · [`tests::bundles_of_an_executable_anchor_match_the_current_exe` L1096](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L1096-L1101)

</details>
