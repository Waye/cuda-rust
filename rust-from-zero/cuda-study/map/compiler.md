<a id="top"></a>

# 从 Rust 函数追到设备代码

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#trace) · [完整矢量图](compiler.svg) · [分批计数与复验](../walk/checks.md#compiler-trace) · [第 8–9 周 · 从切片到 PTX](../../roadmap/README.md#week-08)

**只看主线**　先看[为什么只收部分分支](#step-01)，再把[编译器拆分切片](#step-02)与[主机打包切片](#step-07)对起来，最后看[交付 PTX 还是 NVVM IR](#step-05)。研究 cuTile 可直接跳到[磁盘缓存](#step-08)。图中箭头表示建议阅读顺序。

[![编译器关键判断与源码](compiler.svg)](compiler.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 分支选择](#step-01) | 先按目标缩小候选边，再核对每个实例的控制流。保留所有块号，只填充可达块。 | [D21](D.md#d21) · [D15](D.md#d15) |
| [02 · 切片与别名](#step-02) | 先按 Rust 源参数证明引用属性。切片拆开后，只有数据指针能继承这些保证，长度只是整数。 | [D31](D.md#d31) · [C25](C.md#c25) · [D33](D.md#d33) |
| [03 · 消除局部槽](#step-03) | 先证明读写可以用值替代，再决定合流时如何传值。仍需要地址的局部变量还可以另行调整分配位置。 | [D23](D.md#d23) · [D22](D.md#d22) · [D24](D.md#d24) · [D25](D.md#d25) |
| [04 · 指针偏移](#step-04) | 元素类型决定一步有多大，源操作决定能否声称计算始终在界内。这两项信息要分别保留到 LLVM。 | [D34](D.md#d34) · [D32](D.md#d32) · [D33](D.md#d33) |
| [05 · 后端选择](#step-05) | 先问谁负责解析外部符号，再选内建函数的调用约定。PTX 和 NVVM IR 都会经过 LLVM 表示，交给下一层的产物不同。 | [G15](G.md#g15) · [G14](G.md#g14) · [D35](D.md#d35) · [G24](G.md#g24) |
| [06 · 泛型入口](#step-06) | 主机和后端分别从同一个具体函数项算入口名。收集顺序、去重和运行时查找各有各的依据。 | [D13](D.md#d13) · [D12](D.md#d12) · [D14](D.md#d14) · [D15](D.md#d15) |
| [07 · 主机传参](#step-07) | 装载解决从哪份设备包找函数。启动还要按签名准备每个物理参数，尤其是空切片的地址和零大小值的位置。 | [C22](C.md#c22) · [C23](C.md#c23) · [C25](C.md#c25) · [G23](G.md#g23) |
| [08 · cuTile 缓存](#step-08) | 磁盘缓存用实际字节码和汇编条件找 cubin，只省去本次汇编。启动点或进程缓存命中得更早。本次网格与实参仍须满足编译时留下的条件。 | [E34](E.md#e34) · [E31](E.md#e31) · [E32](E.md#e32) · [E33](E.md#e33) · [E35](E.md#e35) |

<a id="step-01"></a>

## 01　谁决定设备端走哪条分支

先按目标缩小候选边，再核对每个实例的控制流。保留所有块号，只填充可达块。

[收下实例](../walk/packages/mir-importer/1172-pipeline.rs.md) → [核对身份](../walk/packages/mir-importer/1199-facts.rs.md) → [筛选可达块](../walk/packages/mir-importer/1175-body.rs.md) → [填充基本块](../walk/packages/mir-importer/1174-block.rs.md) → [生成跳转或陷阱](../walk/packages/mir-importer/1320-mod.rs.md)

**整数归约走哪一边**　假定完整 warp 走 [redux_full_warp](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/cooperative_groups.rs#L927-L950)，且原始后继同时包含快慢两条边。这里比较的是导入条件，未测指令速度。

| 推演 | 结果 | 为什么 |
| --- | --- | --- |
| sm_75 | 保留慢路 | 显式下限 75，选择假分支。例子以异或洗牌逐级合并，距离依次为 16、8、4、2、1。 |
| sm_80 | 保留快路 | 显式下限 80，选中真分支。后继只剩一个时直接跳转，不再用临时布尔值判一次。 |
| 被改写 | 保留原边 | 若下一块对同一局部变量再次赋值，导入器不做这次缩减。仍有多条边时按原判别式翻译。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 用固定工具链 1.99.1 运行 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 collector_reachability_requires_the_same_public_mir_cfg emitted_function_set_is_replaced_per_run dropped_panic_block_lowers_to_marked_trap_then_unreachable panic_entry_paths_agree_with_the_collector_predicate switch_arm_constants_are_built_at_the_discriminant_width`，5 项通过。测试核对边表形状、实例集合替换、panic 名字、陷阱标记和分支常量位宽。两种架构的整数归约是源码推演，未运行真实内核。

</details>

[交互推演](index.html#trace/1) · [所属层次](system.md#s2) · [D21](D.md#d21) · [D15](D.md#d15) · [回到总图](#top)

<a id="step-02"></a>

## 02　切片拆成两个参数，谁能带上引用保证

先按 Rust 源参数证明引用属性。切片拆开后，只有数据指针能继承这些保证，长度只是整数。

[对齐源参数](../walk/packages/mir-importer/1175-body.rs.md) → [查证引用](../walk/packages/mir-importer/1199-facts.rs.md) → [分开记录](../walk/packages/dialect-mir/945-attributes.rs.md) → [校验标记](../walk/packages/dialect-mir/958-function.rs.md) → [拆分参数](../walk/packages/mir-lower/1430-func_abi.rs.md) → [写出属性](../walk/packages/llvm-export/1144-function.rs.md)

**同样用指针传递，能告诉 LLVM 什么**　对照 [rustc 的优化与未优化用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L1151-L1202)。下表前三行取优化级别 3。字节数为零表示没有可解引用的下限保证。

| 测试 | 结果 | 为什么 |
| --- | --- | --- |
| 共享标量 | 4 字节 | `&f32` 有非空、4 字节对齐、noalias 和 4 字节可解引用保证。共享引用也可能带有 noalias。 |
| 共享切片 | 长度可为零 | `&[f32]` 的数据指针非空、按 4 字节对齐，带 noalias。长度未知，不能据此读第一个元素。 |
| 内部可变 | 只保证非空与对齐 | `&UnsafeCell<f32>` 在这组用例中不带 noalias，也没有可解引用字节数保证。 |
| 关闭优化 | 保留较少属性 | 同一组用例在优化级别 0 有 12 个引用仍保留对齐信息，均未给出 noalias 或正的可解引用字节数。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 执行 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词`。`mir-importer` 用 `reference_param_validity_` 通过 2 项。`mir-lower` 用 `reference_param_validity_maps_only_to_physical_pointer_components grid_constants_share_mapping_with_reference_validity_after_slice_and_zst` 通过 2 项。后者核对切片和零大小参数打乱编号后的映射。

另跑 `cargo test --offline --locked -j 1 -p llvm-export --test export_test -- --test-threads=1 reference_validity`，5 项通过。它们分别验证文本拼写、属性独立性和非法标记，未测设备端的内存访问性能。

</details>

[交互推演](index.html#trace/2) · [所属层次](system.md#s3) · [D31](D.md#d31) · [C25](C.md#c25) · [D33](D.md#d33) · [回到总图](#top)

<a id="step-03"></a>

## 03　局部变量何时可以直接传值

先证明读写可以用值替代，再决定合流时如何传值。仍需要地址的局部变量还可以另行调整分配位置。

[选择优化时机](../walk/packages/cuda-oxide-codegen/821-prep.rs.md) → [证明只读](../walk/packages/mir-transforms/1474-scalarize_borrowed_aggregate_reads.rs.md) → [替换直接读写](../walk/packages/dialect-mir/959-memory.rs.md) → [拆开合流值](../walk/packages/mir-lower/1444-scalarize_block_args.rs.md) → [安放剩余槽](../walk/packages/mir-lower/1439-entry_allocas.rs.md)

**局部数组的一次读取能省掉吗**　假定数组字段来自按值传入的结构体。比较读写方式，每次只改变一个条件。这里检查 MIR 操作是否还存在，最终物理寄存器数要由后端决定。

| 测试 | 结果 | 为什么 |
| --- | --- | --- |
| 只有读取 | 从值中取元素 | 初始化后只有可识别的投影与普通读取，改用字段和元素提取。即使数组很大，索引候选很少时仍有机会。 |
| 再写一次 | 保留读取 | 再写入整个结构或经派生指针写入，都会让初始值失去代表性。整个候选槽退出这项重写。 |
| 易失读 | 保留访问 | 即使算得出值，volatile 也要求执行这次访问。用一个已知值替换会删掉必须保留的行为。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 使用 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词`。`cuda-oxide-codegen` 的 `second_mem2reg_promotes_slot_exposed_by_pointer_slot_promotion debug_mode_rejects_ full_variable_debug_rejects_high_level_tensor_operations_early` 通过 4 项。`mir-transforms` 的 `additional_store_rejects_the_entire_slot volatile_load_rejects_the_entire_slot store_through_derived_pointer_rejects_the_entire_slot bounded_rem_rewrites_large_array_with_small_candidate_set same_block_argument_snapshot_reads_are_forwarded_only_after_unique_initialization` 通过 5 项。

`mir-lower` 用 `scalarize_block_args::tests:: mem2reg_salvages_` 通过 7 项。再将 `--lib` 换成 `--test entry_allocas`，不加过滤词，6 项通过。涵盖重复边、调试值、拆分上限，以及循环中的地址能否复用。

</details>

[交互推演](index.html#trace/3) · [所属层次](system.md#s2) · [D23](D.md#d23) · [D22](D.md#d22) · [D24](D.md#d24) · [D25](D.md#d25) · [回到总图](#top)

<a id="step-04"></a>

## 04　同样挪动两个元素，为什么 LLVM 标记会不同

元素类型决定一步有多大，源操作决定能否声称计算始终在界内。这两项信息要分别保留到 LLVM。

[普通偏移](../walk/packages/mir-importer/1210-expr.rs.md) → [回绕偏移](../walk/packages/mir-importer/1315-memory.rs.md) → [限制类型变化](../walk/packages/dialect-mir/964-types.rs.md) → [核对偏移](../walk/packages/dialect-mir/959-memory.rs.md) → [确定步长](../walk/packages/mir-lower/1409-access.rs.md) → [核对 LLVM](../walk/packages/llvm-export/1151-ops.rs.md)

**给一个 i32 指针加 2，在哪看出差异**　假定索引为 2，普通偏移满足自身前提。两种写法都按 i32 的步长计算，差别要看生成的 getelementptr（GEP）标记。作为对照，再看按字节计数的动态共享内存。

| 推演 | 结果 | 为什么 |
| --- | --- | --- |
| 普通偏移 | 相差 8 字节 | 以 i32 为单位计算。MIR 没有显式标记时默认允许发出 inbounds。这个标记将前提交给优化器，不产生运行时边界检查。 |
| 允许回绕 | 步长仍为 4 | arith_offset 明确关闭 inbounds。步长保持不变，GEP 的无回绕标记为空。允许算出一个地址并不保证能在该处读取。 |
| 共享内存 | 另按字节计 | [动态共享内存用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/shared.rs#L983-L1013)直接检查导出文本里是普通的 `getelementptr i8`。这里的偏移单位就是字节。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 用 `cargo test --offline --locked -j 1 -p dialect-mir --test ops_test -- --test-threads=1 test_mir_ptr_offset_verify test_pointer_kind_laundering_requires_explicit_authority test_mir_pointer_kind_mutability_consistency_verify` 核对标记与类型规则，3 项通过。

同样的串行参数，`-p mir-lower --lib` 用 `convert_ptr_offset_ convert_wrapping_ptr_offset_ extern_shared_byte_offset_gep_` 通过 3 项。`-p llvm-export --test export_test` 用 `legacy_gep_rejects_a_result_address_space_different_from_its_base` 通过 1 项。偏移测试从构造的 MIR 起跑，数字 2 是演算示例。

</details>

[交互推演](index.html#trace/4) · [所属层次](system.md#s3) · [D34](D.md#d34) · [D32](D.md#d32) · [D33](D.md#d33) · [回到总图](#top)

<a id="step-05"></a>

## 05　同一个 sin 调用为什么有时交付 PTX，有时交付 NVVM IR

先问谁负责解析外部符号，再选内建函数的调用约定。PTX 和 NVVM IR 都会经过 LLVM 表示，交给下一层的产物不同。

[决定产物](../walk/packages/cuda-oxide-codegen/820-pipeline.rs.md) → [选目标方言](../walk/packages/cuda-oxide-codegen/728-export.rs.md) → [适配 NVVM](../walk/packages/nvvm-transforms/1489-legalize.rs.md) → [导出 LLVM](../walk/packages/llvm-export/1149-module.rs.md) → [链接并复核](../walk/packages/cuda-oxide-codegen/822-ptx.rs.md)

**能在本次编译中解决数学库调用吗**　以 [sin 的两个对照测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1822-L1863)为起点。前两项允许外部链接且未强制指定 NVVM IR。第三项要求单独可加载的 PTX，已允许使用数学库。

| 推演 | 结果 | 为什么 |
| --- | --- | --- |
| 工具齐全 | PTX | 既有 libdevice 位码，也有与 llc 匹配的 llvm-link。在 LLVM 层按需链接，再走 NVPTX 后端。 |
| 不能预链接 | NVVM IR | 仍需数学库，调用方又能做后续链接。提前选择 libNVVM 的调用约定，返回 IR，由下游完成设备构建。 |
| 只收 PTX | 缺工具就报错 | 若同样缺链接条件，无法把外部符号留给调用方。即便工具退出成功，最后也要检查 PTX 中残留的数学库声明。 |
| 只有舍入 | 默认仍走 PTX | 只用这组舍入占位调用、未强制 NVVM 时可以直接用 LLVM 内建操作。显式选择 NVVM IR 才改变这组调用对数学库的依赖。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 按 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词` 复核。`cuda-oxide-codegen` 的 `typed_libdevice_ rounding_only_module_ float_rem_module_is_predicted_as_strict_libdevice_use explicit_nvvm_and_standalone_ptx_choose_distinct_intrinsic_abis libdevice_availability_ automatic_nvvm_target_ compatible_explicit_nvvm_target_ explicit_nvvm_target_ unresolved_libdevice_ptx_declarations_` 通过 14 项。

`nvvm-transforms` 的 `pointer_return_legalization_rejects_an_address_taken_function_before_mutation invalid_float_atomic_add_leaves_the_complete_module_unchanged common_nvvm_bit_legalizer_leaves_modern_operations_untouched invalid_bswap_i8_is_rejected_without_mutating_the_module legacy_f64_atomic_add_rejects_pre_pascal_target_before_mutation legacy_f32_atomic_add_accepts_pre_pascal_target` 通过 6 项。

`-p llvm-export --test export_test` 的 `device_extern_rejects_same_name_declaration_shape_without_a_call modern_device_extern_emits_signext_zeroext_for_small_integer_params modern_device_extern_signext_return_type` 通过 3 项。测试覆盖选择逻辑、合法化和导出，未用真实工具链分别编译这四个场景。

</details>

[交互推演](index.html#trace/5) · [所属层次](system.md#s4) · [G15](G.md#g15) · [G14](G.md#g14) · [D35](D.md#d35) · [G24](G.md#g24) · [回到总图](#top)

<a id="step-06"></a>

## 06　跨包调用一个泛型内核，主机怎样找到正确的入口

主机和后端分别从同一个具体函数项算入口名。收集顺序、去重和运行时查找各有各的依据。

[判定特化](../walk/packages/cuda-macros/491-mod.rs.md) → [保留函数项](../walk/packages/cuda-macros/490-codegen.rs.md) → [收集设备实例](../walk/packages/rustc_codegen_cuda/2576-collector.rs.md) → [核对合并要求](../walk/packages/rustc_codegen_cuda/2580-materialize.rs.md) → [诊断入口缺失](../walk/packages/cuda-host/355-entry_registry.rs.md)

**设备模块里只有 scale 的另一种特化，会怎样**　假定泛型查找已失败，模块由 [PTX 合并加载器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L135-L149)登记。用 scale 的不同特化模拟，主机能查到的只有名字。先确认请求的类型和常量实参确实被打包，再检查工具链。

| 推演 | 结果 | 为什么 |
| --- | --- | --- |
| 同名异号 | 报告两个名字 | 找到相同基本名与不同合法后缀，诊断会提示主机和设备的类型标识不一致。若模块只装了另一种特化，名字比较本身无法排除漏打包。 |
| 只有助手 | 保留原错误 | 即使 `.func` 也有同名的类型后缀，登记时只收集 `.entry`，不会把辅助函数当成另一个可启动入口。 |
| 后缀不合格 | 保留原错误 | 只接受非空基本名和严格的 32 位小写十六进制后缀。名字偶然含有 `_TID_` 不足以触发诊断。 |
| 不能登记 | 保留原错误 | 驱动已装载而解析器读不懂，或者模块没有经合并入口登记，均无名称证据可用。登记失败不影响已完成的装载。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下用 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词`。`cuda-macros` 的 `generic_kernel_routes_entry_directives_without_losing_cfg generic_expansion_confines_grid_constant_marker_to_entry generic_kernel_forwards_only_exact_top_level_configuration_markers` 通过 3 项。`cuda-host` 的 `entry_registry::tests:: generic_kernel_names_are_allocated_once_per_specialization` 通过 9 项。本机给构建进程指定现有工具包和 libclang 路径。

后端有独立工作区。仍在 `cuda-oxide` 执行 `cargo test --offline --locked -j 1 --manifest-path crates/rustc-codegen-cuda/Cargo.toml --target-dir target --lib -- --test-threads=1 generic_kernel_roots_follow_argument_order closure_generic_kernel_roots_ignore_metadata closures_inside_kernel_bodies_are_not_entry_points unsupported_collection_models_fail_without_tools`，通过 4 项。前两项在内存中让 rustc 收集两组元数据下的单态实例，另两项检验闭包入口识别和预生成限制。没有触发真实驱动的缺失入口错误。

</details>

[交互推演](index.html#trace/6) · [所属层次](system.md#s2) · [D13](D.md#d13) · [D12](D.md#d12) · [D14](D.md#d14) · [D15](D.md#d15) · [回到总图](#top)

<a id="step-07"></a>

## 07　模块已经装载，切片还要做什么才能交给内核

装载解决从哪份设备包找函数。启动还要按签名准备每个物理参数，尤其是空切片的地址和零大小值的位置。

[选择设备包](../walk/packages/cuda-macros/487-mod.rs.md) → [定位所属映像](../walk/packages/cuda-host/354-mapped_image.rs.md) → [绑定入口](../walk/packages/cuda-macros/486-launchers.rs.md) → [组织参数](../walk/packages/cuda-host/357-launch.rs.md) → [对照启动宏](../walk/packages/cuda-macros/493-launch.rs.md)

**空切片和空闭包各占几个参数位置**　看 `#[cuda_module]` 生成的同步方法。假设依次传入无捕获的零大小闭包、一个空的 u32 切片和一个 u32 标量。对照[设备端的参数展开](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L525-L569)。

| 推演 | 结果 | 为什么 |
| --- | --- | --- |
| 空闭包 | 不占位置 | 闭包没有需要传递的字节，主机和设备都跳过这个值。后面切片的数据指针排在第一位。 |
| 空切片 | 仍占两位 | 第一个参数保存按 u32 对齐的非空占位地址，第二个保存 0 个元素。全包最后仍有第三个参数放标量。占位地址不能用来取元素。 |
| 零大小元素 | 仍占两位 | 把切片换成 8 个零大小元素。字节数仍为零，指针使用占位值，但长度仍为 8。元素数与分配字节数不能混用。 |
| 动态行宽 | 切片部分占三位 | 换成携带运行时行宽的设备视图，指针和元素数之后还要写入 u32 行宽，最后的标量顺延到第四位。 |

<details>
<summary>核查范围与证据</summary>

在 Windows 上复用 `cuda-oxide` 的两个单元测试程序并串行执行。可以用 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词` 复核。`cuda-host` 的 `test_kernel_slice_device_ptr_ test_push_kernel_device_slice_records_pointer_and_len test_push_kernel_scalar_records_argument_address test_push_kernel_scalar_accepts_copy_closure` 通过 10 项。

`cuda-macros` 的 `cfg_gated_generic_uses_the_same_gate_for_marker_and_loader non_generic_cuda_module_loads_from_the_binary_that_maps_its_anchor nested_generic_marker_inherits_every_ancestor_cfg disjoint_slice_packet_shape_is_bound_to_the_resolved_type grid_constant_uses_one_by_value_host_argument` 通过 5 项。检查的是宏产物与参数值，未在 Linux 或 Android 运行映像定位，也没有把上面的示例发给 GPU。

</details>

[交互推演](index.html#trace/7) · [所属层次](system.md#s5) · [C22](C.md#c22) · [C23](C.md#c23) · [C25](C.md#c25) · [G23](G.md#g23) · [回到总图](#top)

<a id="step-08"></a>

## 08　cuTile 磁盘命中省了哪一步

磁盘缓存用实际字节码和汇编条件找 cubin，只省去本次汇编。启动点或进程缓存命中得更早。本次网格与实参仍须满足编译时留下的条件。

[协商版本](../walk/packages/cutile-ir/5271-toolchain.rs.md) → [生成读取操作](../walk/packages/cutile-compiler/5166-compile_cuda_tile_op.rs.md) → [完成模块](../walk/packages/cutile-compiler/5156-_function.rs.md) → [检查能力](../walk/packages/cutile-ir/5257-capabilities.rs.md) → [写字节码](../walk/packages/cutile-ir/5256-writer.rs.md) → [核对缓存键](../walk/packages/cutile-compiler/5186-jit_cache.rs.md) → [命中与恢复](../walk/packages/cutile-compiler/5180-cuda_tile_runtime_utils.rs.md)

**连续请求，汇编器一共运行几次**　Windows 上用真实的 Tile IR 写入器、磁盘存储和编译分派，汇编子进程只解码输入、计数并写测试字节。直接从第二阶段调用，排除进程内的函数缓存。按下面的顺序读累计次数。

| 模拟实测 | 结果 | 为什么 |
| --- | --- | --- |
| 首次请求 | 1 次 | 模拟汇编器声明接受 13.2 和 13.3，自动选 13.3，显式 13.4 被拒绝。最小入口生成 143 字节，首次请求调用一次汇编子进程。 |
| 相同输入 | 仍为 1 次 | 加载磁盘条目并验证，得到与前一次相同的字节。这个命中没有再运行汇编子进程。 |
| 改变选项 | 2 次 | 只打开 sanitize_memcheck，保持字节码和目标不变，编译输入已经改变，另起一次汇编。 |
| 截短原条目 | 3 次 | 恢复原选项，故意给原键放一个不完整的测试条目。检查失败后重编译并回填。再次请求命中，仍为 3 次。 |
| 主动重试 | 4 次 | 直接调用拒绝后的恢复函数，旧条目被移除，绕开缓存再编译。实际驱动拒绝的条件只按源码核对，这里没向 GPU 装载模拟字节。 |

<details>
<summary>核查范围与证据</summary>

在 `cutile-rs` 用 Rust 1.98.0，执行 `cargo test --offline --locked -j 1 -p cutile-ir --lib -- --test-threads=1 probe_module_is_representative_and_valid parses_bytecode_version_override probe_reports_an_unlaunchable_tileiras_as_an_error`，通过 3 项。换用 `--test bytecode_version` 和 `current_version_roundtrip reject_unsupported_version worker_warps_hint_` 通过 4 项。`--test requirements` 的 `all_registry_entries_require_both_version_and_architecture writer_versions_come_from_the_registry` 与 `--test bytecode_13_4` 的 `arch_and_version_are_conjunctive_not_numeric_generation_shortcuts all_five_new_ops_roundtrip_and_reject_older_wire_versions` 各通过 2 项。

`-p cutile-compiler --lib` 的 `jit_cache::tests::entry_ jit_cache::tests::key_ jit_cache::tests::tile_libraries_are_key_material_only_when_linked jit_cache::tests::l2_key_preimage_is_pinned_to_the_schema` 通过 10 项。上述 21 项独立于模拟实验。

本机 CUDA 13.0 没有 cuTile 要求的汇编器。对照仓库的 [Unix 缓存测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L2102-L2147)，在临时目录用 `FileSystemJitStore` 与 `compile_bytecode_cached_with_toolkit` 做了上表的 Windows 实验。测试入口只有 return，目标参数为 sm_90。子进程调用次数只统计带字节码的编译，不含查询版本。没有生成真实 cubin。[复验程序](../walk/checks.md#compiler-trace)可在 Windows 重现这组计数。

</details>

[交互推演](index.html#trace/8) · [所属层次](system.md#t4) · [E34](E.md#e34) · [E31](E.md#e31) · [E32](E.md#e32) · [E33](E.md#e33) · [E35](E.md#e35) · [回到总图](#top)
