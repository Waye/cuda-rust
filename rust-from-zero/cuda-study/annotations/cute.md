# CuTe 与线程布局 · 源码批注

[回到正文](../atlas/cute.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs`

- [`official_spec_for` · L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L98)　官方工具链安装规格只覆盖 Linux 的 x86_64 和 aarch64。设备被目标配置接受与本机可自动安装编译工具链是两件独立的事。

## `cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs`

- [`compile_to_cubin` · L163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L163-L232)　调用固定版本的 CUTLASS 编译器取得主机目标文件，从中提取 CUDA 镜像并按预期入口校验，通过后才发布 cubin。

- [`validate_kernel_parameter_abi` · L779](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L779-L927)　根据 CUDA 镜像中的参数记录核对实参槽位、偏移、宽度和地址空间。入口名字匹配仍可能掩盖主机与设备对参数布局的分歧。

## `cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs`

- [`validate_cutlass_compile_policy` · L845](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L845-L873)　拒绝当前 CUTLASS 路径无法兑现的编译条件，如禁止融合乘加、关闭优化、宽指针或设备调试。静默忽略这些选项会改变语义或交付内容。

- [`render_live_cutlass_mlir` · L1038](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1038-L1086)　从请求确定 GPU 架构和导出配置，直接把当前模块交给选定的翻译器，再附带该配置的版本清单渲染文本。

## `cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs`

- [`emit_mxf4_mma` · L1098](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs#L1098-L1206)　校验 A、B 与累加器的寄存器数量，再编码 SM120 的块缩放矩阵乘加操作。MXF4 与 NVF4 共用计算形状，但缩放格式和向量长度不同。

## `cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm120.rs`

- [`emit_pipeline_state_advance` · L541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm120.rs#L541-L613)　发出整数加法、比较和选择来回绕槽号，并把回绕标志与旧相位异或。能与主机测试中的三槽状态序列逐步对照。

## `cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/elementwise.rs`

- [`emit_full_tile_copy` · L1417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/elementwise.rs#L1417-L1559)　由块宽与存储元素字节数推导搬移宽度，仅接受 4、8 或 16 字节并检查对齐承诺。之后才创建对应的 universal_copy 原子。

## `cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs`

- [`CutlassFullCuteMlir22::new` · L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L135-L144)　完整 CuTe 配置显式接受五个目标，包含 sm_121a。该许可只说明可以继续检查映射，不能保证特定算子在全部目标均可用。

- [`MlirConsumerProfile for CutlassFullCuteMlir22::build_registry` · L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L166-L183)　注册当前后端容许的基础操作、NVVM 和 CuTe 翻译，再封闭注册表。一个操作能进入中间表示并不保证有相应输出映射。

- [`MlirConsumerProfile for CutlassFullCuteMlir22::verify_source_module` · L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L185-L191)　先验证 CuTe 操作图的约束，再检查 NVVM 指令与选定架构是否匹配。这样结构错误和硬件能力错误能分别定位。

- [`MlirConsumerProfile for CutlassFullCuteMlir22::translate_module` · L193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L193-L204)　按顺序校验、建立翻译映射、转换模块并补全 CUTLASS 所需的可执行模块结构。只输出内部 IR 文本还达不到这个接口的要求。

## `cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs`

- [`try_translate_cute_call` · L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L81-L851)　根据定义身份和具体方法选择翻译器，对登记的操作核对泛型约束。未登记且不属许可源码范围的 CuTe 调用会被明确拒绝。

## `cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs`

- [`canonical_def_path` · L136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L136-L144)　直接取 rustc 内部 DefPath，避免诊断输出偏好公开别名时拼出不存在的路径。更改实际定义位置时应复核编译器识别逻辑。

- [`classify_cute_call` · L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L150-L161)　把调用区分为登记过的操作、允许展开的源码抽象、外部函数和未知 CuTe 定义。只有最后一种表明识别范围内缺少明确处理方式。

## `cuda-oxide/crates/mir-importer/src/translator/cute/pipeline/emit.rs`

- [`emit_lifecycle` · L752](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/pipeline/emit.rs#L752-L872)　从管线类型提取阶段数，并根据调用种类确认游标属于生产者还是消费者。此处校验角色和槽数，后续验证器还要检查来源和实际控制流顺序。

## `cuda-oxide/crates/mir-importer/src/translator/cute/tensor/emit.rs`

- [`emit_local_tile` · L560](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/tensor/emit.rs#L560-L614)　从返回类型恢复静态块宽，依次发出 zipped_divide 和 slice。便捷方法与展开写法在这里汇合到同一份中间表示。

## `cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs`

- [`coalesce` · L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L73-L88)　相邻模式满足后一项步长等于前一项形状乘步长时即可合并。合并后步长仍可能大于一，不能单凭合并就断言可以向量访存。

- [`composition` · L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L130-L159)　把 b 的输出作为 a 的输入，可把线程到单元、单元到地址两次映射组合起来。遇到不能用现有步长结构表达的情况会返回代数错误。

- [`right_inverse` · L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L402-L440)　从目标位置反查一个可用输入，并保留原扁平坐标的步长信息。能构造右逆仍不保证覆盖所有单元，还须核对线程与值的分配。

- [`left_inverse` · L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L477-L481)　先用 complement 补上偏移中的空隙，再对扩充后的布局求右逆。恢复原始输入要求映射为单射，外来布局还要单独验证。

## `cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs`

- [`make_layout_tv` · L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79)　先组合出单元到线程和局部值的分配，再用右逆及重塑得到从线程出发的查询方向。此处没有指定一次拷贝的字节宽度。

## `cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs`

- [`logical_divide` · L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L46-L49)　用补布局描述块的重复位置，再与原布局复合。末块会补足逻辑形状，访存时要另外判断有效范围。

- [`zipped_divide` · L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L102-L128)　逐轴分块后把所有块内坐标放在一组，块坐标放在另一组。重新组织的是坐标层次，数据没有在内存里重新排列。

- [`blocked_product` · L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L250-L252)　在各模式配对内先遍历一份内容再切换副本。与交错遍历的选择会影响哪个线程取得相邻值。

- [`raked_product` · L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L275-L277)　将重复坐标置于各模式对的内侧，先走各副本的相同位置。线程与局部值布局由此可以合成整个块的归属图。

- [`tile_to_shape` · L289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L289-L341)　扩大原子布局以覆盖目标形状，同时保留每个轴的原子与重复层级。后续构造描述符时还要分别读取它们。

## `cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs`

- [`crd2idx` · L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77)　元组坐标按对应步长递归加权求和。传入扁平编号时先按最左维变化最快的顺序拆开，实际存储顺序再由步长决定。

- [`idx2crd` · L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L86-L101)　只根据形状还原逻辑坐标。这里没有传入步长，不能用它直接求任意物理地址的逆映射。

- [`Layout::size` · L659](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L659-L661)　计算逻辑位置数，只依赖形状。步长有空洞时，拿这个值申请物理存储可能偏小。

- [`Layout::checked_size` · L672](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L672-L674)　在要求正维度并检查乘积溢出的场景下返回 Option。读取外部编译属性时，首先需要能表示这个布局的大小。

- [`Layout::call` · L688](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L688-L690)　把统一的布局对象用于扁平编号或元组坐标。调用者已知坐标结构和范围时才适合走这条未检查路径。

- [`Layout::checked_call` · L703](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L703-L705)　同时拒绝坐标越界、嵌套结构错配、无效形状或算术溢出，适合作为验证未知布局的入口。

- [`Layout::cosize` · L775](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L775-L781)　对非负步长用所能达到的最大偏移加一确定跨度。四个步长为二的位置会占到第七个存储槽。

## `cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs`

- [`Swizzle::apply` · L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L230-L242)　以块内相对偏移做位域变换。若先加绝对指针，基址中的位可能污染重排结果，字节和元素两种单位也必须分清。

- [`Swizzle::is_involution` · L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L250-L258)　检查源与目标位域是否分离。在这个条件下第二次作用可以原样撤销第一次重排。

## `cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs`

- [`validate_tv_exact_coverage` · L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L75-L152)　除检查分配数等于总单元数，还逐一记录每个单元归谁。重复分配会同时造成遗漏，只比较乘积无法识别这种错误。

- [`validate_tv_layout` · L161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L161-L181)　先验证线程布局紧凑，再核对块大小及每个单元是否恰有一个所有者。构造布局和检查布局在这里可以独立进行。

- [`validate_atom_compatibility` · L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L197-L223)　分别检查总线程数、每线程值数能否整分为完整的 copy atom。工作量总和能整除仍可能在某个轴上剩下半组。

- [`validate_per_thread_atom_contiguity` · L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L344)　按真实字节布局逐线程检验一个传输单元的地址连续性和起点对齐，连固定偏移与 swizzle 也计入。逻辑覆盖正确的交错访问仍可能过不了这一关。

## `cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs`

- [`TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::new` · L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175)　把指令单元、线程布局、值布局和块布局编码到零大小计划。编译器可读取这些类型参数，设备侧无需为每个线程分配一张计划表。

- [`TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::get_slice` · L184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L184-L192)　生成只携带线程编号的 ThrCopy，其他布局信息来自类型。使用时必须提供与线程布局一致的实际线程号。

- [`ThrCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::copy` · L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L264)　把带有相同操作数角色的全局源与共享目标交给协同复制。正确的角色类型之外，整组参与、行距、地址对齐及完成等待仍由调用者保证。

## `cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs`

- [`size_in_bytes` · L237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L237-L245)　按共享布局跨度乘存储类型宽度计算搬运字节数。主循环可以从这些常量推导屏障预期量，避免独立维护一组字面数值。

- [`copy_tma_2d` · L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L274-L282)　描述符和目的共享块共享布局类型，输入坐标按块计数。真正的 TMA 操作由设备编译器识别，调用者仍要保证唯一发起者、屏障和对齐。

- [`copy_tma_s2g_2d` · L310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L310-L317)　把共享块提交给异步存储引擎。写入者必须先让普通共享内存写对 TMA 可见，并等传输结束后才能覆盖源区。

## `cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs`

- [`Mxf4AccumulatorTile2x8::zero` · L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L227-L229)　一次输出块开始时清零全部 FP32 累加值。跨 K 阶段复用同一批累加器，跨不同输出块必须重新初始化。

- [`Mxf4AccumulatorTile2x8::gemm` · L255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L255-L263)　两份 A 和八份 B 组合成十六个结果片段。所有 32 个 lane 必须共同参与，A、B 和缩放因子取自同一已完成阶段的同一 K 半段。

- [`Mxf4ScaleTile128::pairs_at_unchecked` · L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L274-L276)　从 K128 的缩放集合选出一次 K64 需要的部分。调用者要保证 half 仅为 0 或 1，并与 A、B 的选择一致。

## `cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs`

- [`Mxf4TiledMma<SharedLayout>::get_slice` · L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L56-L58)　建立当前 lane 在 warp 级 MMA 计划中的角色。返回的句柄能保留这一选择，但 lane 必须是实际调用线程的编号。

- [`Mxf4TiledMma<SharedLayout>::get_b_tile_k64` · L74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L74-L81)　记录 B 操作数对应的 warp 位置和 K 半段，后续计算才成对加载八个碎片。保留视图可让后端控制装载和消耗的顺序。

- [`Mxf4TiledMma<SharedLayout>::load_a_128` · L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L150-L157)　一次选择当前 warp 在 A 的两个行块。warp_m 必须落在四个行位置之一，并且共享槽已完成相应 K 半段的填充。

- [`Mxf4TiledMma<SharedLayout>::load_scale_atom_128` · L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L304-L312)　用不同的 Mkl 和 Nkl 标记约束 A、B 两组缩放因子的方向，由同一 warp 位置决定这次使用的缩放片段。

- [`Mxf4TiledMma<SharedLayout>::gemm` · L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L334-L347)　这个单原子接口声明了 16×8×64 的计算角色，编译器只在较大的 tiled_gemm 中生成它。直接调用会被拒绝，不能依赖函数体作为主机回退。

## `cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs`

- [`PipelineState<Producer, STAGES>::new` · L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L64-L66)　生产者从槽 0、相位 1 起步，以便第一次获取就把未填充的缓冲识别为空。

- [`PipelineState<Consumer, STAGES>::new` · L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L80-L82)　消费者从槽 0、相位 0 起步，要等第一批数据到达。同一槽号在两种角色下等待的是不同事件。

- [`PipelineState<Role, STAGES>::advance` · L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L112-L114)　游标前进到下一个槽，只有回绕时翻转相位。槽号相同的两轮任务因此有不同的等待条件。

- [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::init` · L287](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L287-L289)　从统一初始化线程和管线对象创建屏障状态。共享存储不能在初始化过程中被另一条管线同时复用。

- [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::producer_acquire` · L302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L302-L304)　生产者等待当前槽为空，保护仍被消费者读取的共享内存。一个槽在推进前不可重复获取。

- [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::producer_expect_tx` · L319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L319-L324)　为本槽登记确切的传输字节数，返回接收所有本阶段 TMA 完成通知的屏障。漏挂一次复制会让承诺和实际传输不一致。

- [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::consumer_wait` · L333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L333-L335)　每个消费 warp 都要等当前槽的完整传输完成，后续矩阵加载才能读取该轮的数据。

- [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::consumer_release` · L350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L350-L352)　每个消费 warp 只由 lane 0 贡献一次释放通知，且必须发生在该 warp 最后一次读取之后。整块释放取决于实际参与数。

- [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::producer_tail` · L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L367-L369)　从生产者当前位置再等待完整一圈，确认已用槽都能安全复用。持久化调度中这个操作放在最后一个工作块之后。

- [`tests::slot_wrap_flips_phase_once_per_ring` · L591](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L591-L598)　三槽测试给出了两个完整回绕的相位序列，可用于手算跨输出块的下一次等待应落在哪个槽上。

## `cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs`

- [`Tile1D<TILE>::is_full` · L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L146-L148)　以有效元素数等于 TILE 判断能否覆盖整块。这只确认长度，完整向量访存还要求地址对齐。

- [`Tile1D<TILE>::valid_len` · L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L153-L160)　对起点已经越界的块返回零，末块则截到剩余元素数。这样可同时描述完整块、尾块和额外线程。

- [`Tensor<'a, T, Contiguous1D, T>::local_tile` · L983](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L983-L988)　等价于先 zipped_divide 再 slice，返回选定的视图。此时只改变访问坐标，读数据要等 load。

- [`Tensor<'a, T, Zipped1D<TILE>, T>::slice` · L998](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L998-L1000)　将块编号固定下来，得到带静态宽度的 Tile1D。显式的选块步骤给后端保留了判断地址与尾段的依据。

- [`Tensor<'a, T, Tile1D<TILE>, T>::is_full` · L1015](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1015-L1017)　把完整性查询留在张量视图上，编译器可追到具体选择的块。只检查 a 的条件无法推出 b 和输出的长度。

- [`Tensor<'a, T, Tile1D<TILE>, T>::load` · L1040](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1040-L1042)　从完整视图加载寄存器块，要求长度覆盖、起点对齐、传输宽度受支持。这里的 unsafe 对应一次有具体硬件条件的内存操作。

- [`TensorMut<'a, T, Contiguous1D, T>::write_disjoint_tile` · L1123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1123-L1156)　结合 LinearTiles、有效线程身份与逐元素边界检查执行独占写入。短尾中仍写入合法项，布尔返回值说明是否整块都完成。

- [`TensorMut<'a, T, Tile1D<TILE>, T>::store` · L1356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1356-L1358)　一次存入整个寄存器块，除了长度和对齐还要求其他执行线程没有冲突访问。独占持有一个 Rust 视图无法单独证明跨线程地址不重叠。

- [`tests::local_tile_equals_zipped_divide_then_slice` · L1472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1472-L1503)　直接比较 local_tile 与展开后的分块再切片路径，防止方便写法改变基址或尾块语义。

## `cuda-oxide/cute-rs-preview/cute-rs/src/tensor/partition.rs`

- [`partition` · L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/partition.rs#L124-L142)　按轮转方式分配元素，先单独处理分区起点已经超出总长度的情形，避免末尾减法下溢。

- [`StridedTensor<'a, Element, Layout, Storage>::local_partition` · L410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/partition.rs#L410-L419)　将局部位置映射为分区编号加上局部位置乘分区数。底层指针不变，仅用复合布局描述跨步访问。

- [`StridedTensorMut<'a, Element, Layout, Storage>::local_partition` · L681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/partition.rs#L681-L690)　消费原可写视图后返回对应轮转子视图，保留分区数这个类型参数。映射正确性与真正参与的线程仍需对照核函数检查。

## `cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs`

- [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::for_worker` · L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L169-L179)　以显式工作者编号和工作者总数建立持久化调度器，便于在 CPU 枚举覆盖关系。零工作者或非法编号会得到 None。

- [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::has_work` · L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L189-L191)　把工作是否耗尽的判断独立于坐标展开。只有当前编号有效时才应调用 get_current_work 解释行、列和批次。

- [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::advance_to_next_work` · L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L209-L211)　每次按整个物理网格的宽度推进工作编号，因此同一驻留 CTA 能依次计算多个不同的输出块。

- [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::get_grid_shape` · L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L236-L248)　在逻辑块总数和设备可同时容纳的块数之间取较小值。寄存器与动态共享内存消耗会经过占用率查询影响启动规模。

- [`tests::grid_stride_170_covers_the_full_16_by_16_problem_once` · L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L512-L535)　用 170 个工作者覆盖 256 个逻辑块，末波并不满。检查每个位置恰好出现一次，可发现调度步长错误造成的重复或遗漏。

## `cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs`

- [`require_mma_lane` · L131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L131-L142)　追溯 lane 是否来自合法的 tiled_mma_slice。即使一个普通整数能表示相同编号，也缺少这条语义来源。

- [`require_smem_overlay_pair` · L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L145-L173)　要求共享基址和容量来自同一次有类型的覆盖视图。混用两块存储的基址与容量会让后续范围判断失去含义。

- [`verify_mma_use_closure` · L476](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L476-L516)　逐一审查 MMA 相关中间值的用途，拒绝无法识别的转发或逃逸。仅保证最初构造正确无法约束之后的消费者。

## `cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs`

- [`verify_cute_semantics` · L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344)　先逐条验证，再检查只供编译使用的值是否泄漏，并按作用域核对调度、管线、TMA、矩阵计算及输出交接。运行时参与和真实指针范围保留给调用者。

## `cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs`

- [`expected_tma_transaction_bytes` · L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L128-L165)　沿 expect_tx 返回的完成屏障枚举直接 TMA 复制，核对操作数位置并累计去重后的字节数。只看生产者声明会漏掉多传或少传一块。

- [`require_producer_pipeline_order` · L293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L293-L312)　用控制流支配和可达关系检查生产者从创建、获取、登记、推进到收尾的先后顺序，避免把源码出现顺序误认为实际执行顺序。

- [`verify_pipeline_story` · L315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L315-L623)　把游标来源、生命周期事件和句柄绑定联系起来，再验证传输承诺。单独检查每次函数调用的类型无法发现跨操作的错配。

## `cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tensor.rs`

- [`verify_tensor_story` · L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tensor.rs#L83-L131)　从张量构造、分块和切片结果沿使用链检查消费者。验证依赖关系的目的，是让完整块传输和标量尾部操作都能追溯到合法视图。

## `cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs`

- [`rejects_pipeline_lifecycle_state_from_the_wrong_role_root` · L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L667-L695)　故意把来自错误角色的游标接到生命周期操作，验证器需要追到原始创建点，不能只看最后的标量类型。

- [`rejects_mma_base_and_capacity_from_unrelated_same_typed_overlays` · L764](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L764-L793)　把相同类型的两个共享覆盖视图拆开拼接基址与容量。这个负例专门测量来源一致性检查能否发现跨对象混用。

- [`rejects_expect_tx_when_direct_tma_bytes_do_not_match` · L906](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L906-L958)　把 8 字节的完成承诺接到实际移动 16 字节的 TMA 复制。测试要求同时报告两个值，使跨操作错配能够直接定位。

## `cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs`

- [`kernels::blockscale_gemm` · L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386)　一个 CTA 内用八个 warp 计算，第九个 warp 的 lane 0 发起搬运。累加器随输出块重置，三槽管线游标贯穿整个调度循环。

- [`pack_mxf4_view` · L442](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L442-L456)　把连续四个 K 位置的四位编码打包进同一个 16 位载体。这里按位构造 f16，传输格式和参与乘法的数值格式要分别理解。

- [`pack_canonical_scales` · L460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L460-L474)　用统一的缩放布局从行和 K 组求偏移，再按小端组合为 u16 载体。设备看到的缩放原子顺序由这一步固定。

- [`main` · L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L487-L703)　根据设备能力筛选运行条件，并用专门构造的输入生成可精确比较的参考结果。这种位级检查不能直接推广到任意浮点 GEMM 输入。

## `cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs`

- [`kernels::add_f32` · L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L45-L65)　每线程负责四个 f32，完整块走 16 字节向量访存，最后三项走标量循环。只检查 a 的完整性，因而依赖主机提供相容的 b 和 c。

- [`kernels::add_f16` · L69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L69-L90)　把每线程元素数增至八个 f16，仍保持 16 字节传输。2005 个元素让最后一次写只覆盖五项，可检验尾段处理。

- [`kernels::add_f32_safe` · L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L96-L110)　将输入长度分别检查，越界输入贡献的槽位填零，再通过 LinearTiles 权限写入。这条安全写法与原向量路径的短输入行为不同。

- [`main` · L119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L119-L218)　按每线程处理的块数构造启动配置，并用逐项位模式比对核对结果。额外启动的线程应由内核内的边界处理阻止写入。
