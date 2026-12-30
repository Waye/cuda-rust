<a id="e"></a>

# E　cuTile 即时编译

[导图总览](README.md) · [对应章节](../atlas/tile.md) · [逐段研读](../walk/README.md)

把工作单位提高到张量分区。宏保存程序，运行时结合实际布局做特化，编译器把没能静态证明的条件交回启动器或设备。

[E1 一段代码由谁解释？](#e1) · [E2 形状和边界何时确定？](#e2) · [E3 命中缓存还要查什么？](#e3)

<a id="e1"></a>

## E1　一段代码由谁解释？

rustc 处理主机包装和类型分派。宏另存可重建的模块表示，运行期编译器据此解析设备程序、推断类型并生成 Tile IR。

若只保留展开后的主机函数，JIT 到拿到具体形状时已看不到原来的 DSL 结构和跨模块调用。

<a id="e11"></a>

### E11　宏从一份模块分出两路

module 递归处理项目。module_inner 既产出主机代码，也保留可重建的模块 AST、正文和源码位置。

**要留意的边界**　取不到原文时只能退回 token 字符串，注释等信息可能丢失。单模块摘要还看不见依赖模块变化。

**查源码**　[`module` lib.rs L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L132-L134) · [`module` _module.rs L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L198-L223) · [`process_items` _module.rs L242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L242-L350) · [`module_inner` _module.rs L353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L353-L444) · [`emit_module_ast_self_and_registry_entry` _module.rs L1173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1173-L1217)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/cutile-macro/README.md)

**类型关系**　[`Specialization`](types.md#t4513)

对读 [G31 让导出声明与实现同源](G.md#g31)。宏同时保存可调用代码与另一端能读懂的描述。

<a id="e12"></a>

### E12　注册后沿依赖恢复程序

宏把绝对模块路径和 AST 构造函数放到链接期注册表。JIT 从 kernel 出发沿 use 扩展，按注册键与真实模块路径分别去重。

**要留意的边界**　同一实现可能经过多个名字重导出。依赖公开名字做唯一标识会重复收集，或使路径变化影响解析。

**查源码**　[`emit_ast_self_and_registry` _module.rs L1227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1227-L1279) · [`CUDATileModules::from_kernel` _module.rs L356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L356-L456)

**类型关系**　[`Specialization`](types.md#t4513)

对读 [D14 只遍历可达的设备分支](D.md#d14)。两种前端都要找对依赖集合，依赖单位各有不同。

<a id="e13"></a>

### E13　从入口签名生成启动器

[决策实验 03 · 同样做加法，入口为什么从 11 项变成 4 项？](decisions.md#step-03)

先规范化别名，验证参数，再推导启动器应存储、封送和归还哪些参数。Tensor 与映射分区采用不同传参规则。

**要留意的边界**　只读、可写与封装访问权的包装器承担不同约束。统一按值搬走所有 Tensor 会丢失这层区别。

**查源码**　[`function` _module.rs L661](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L661-L734) · [`validate_entry_point_parameters` validate_dsl_syntax.rs L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L106-L155) · [`kernel_launcher` _module.rs L863](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L863-L1111) · [`generate_kernel_launcher` kernel_launcher_generator.rs L502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344) · [`get_tensor_code` kernel_launcher_generator.rs L1745](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1745-L1936)

**相关记录**　[validate_dsl_syntax.rs 逐段笔记](../walk/packages/cutile-macro/5332-validate_dsl_syntax.rs.md)

**类型关系**　[`Partition`](types.md#t4485)

对读 [B14 组合器在同流串接](B.md#b14)。上游传给下游的是张量或缓冲句柄，数值可能还没有写好。

<a id="e14"></a>

### E14　让推断和改写认同一处调用

[优化专题 11 · 嵌套两次的方法调用会选错实现吗？](optimization.md#step-11)

给表达式编号，结合具体泛型推断类型，再依据选中的实现改写适用的分派调用。宿主侧还有按秩生成的辅助 trait。

**要留意的边界**　只按同名函数替换会误选实现。多个独立的秩参数也会让生成的组合数量增长。

**查源码**　[`assign_expr_ids` node_ids.rs L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L28-L31) · [`infer_function` type_inference.rs L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L402-L433) · [`lower_function` typed_dispatch_lowering.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L79-L84) · [`emit_shadow_dispatch` shadow_dispatch.rs L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/shadow_dispatch.rs#L82-L104)

对读 [G13 沿定义识别 thread_idx_x](G.md#g13)。同名调用必须结合具体实现身份才能决定如何降低。

对读 [G33 在调用点补输出与令牌](G.md#g33)。调用分派和参数方向需要把调用点与声明对应起来。

<a id="e15"></a>

### E15　独立编译出 IR 与启动规则

前端 KernelCompiler 能在没有驱动时导出模块、检查统计与启动条件。提供目标能力后可在编译阶段筛掉不支持的操作。

**要留意的边界**　这只检查前端及目标约束。汇编器能否接受字节码、驱动能否加载以及数值正确性仍要另外验证。

**查源码**　[`KernelCompiler<F>::compile` compile_api.rs L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L263-L265) · [`KernelCompiler<F>::compile_resolved` compile_api.rs L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L332) · [`CUDATileFunctionCompiler<'m>::compile` _function.rs L1009](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1009-L1041) · [`CUDATileFunctionCompiler<'m>::compile_entry_function` _function.rs L1168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1168-L1318)

**相关记录**　[compile_api.rs 逐段笔记](../walk/packages/cutile-compiler/5153-compile_api.rs.md)

**类型关系**　[`Validator`](types.md#t12) · [`KernelCompileJob`](types.md#t4533)

对读 [D15 跨过 rustc 依赖边界](D.md#d15)。把可独立测试的中间表示与特定的前端上下文分开。

<a id="e2"></a>

## E2　形状和边界何时确定？

布局描述哪些地址可达，分区定义允许处理的块。编译器从静态推断开始，将能外提的约束交给启动器，其余按策略留下设备检查。

只看逻辑元素数可能低估存储跨度。只看总块数又会漏掉某一个维度上多出来的工作。

<a id="e21"></a>

### E21　从步长算可达跨度

形状 [2,3]、步长 [5,1] 只有 6 个位置，最大偏移为 7，需要能访问 8 个元素的跨度。换成连续视图前还要验证连续性和总字节数。

**要留意的边界**　逻辑大小不能直接作为外部指针需要担保的存储范围。忽略洞会把行间距当成有效数据。

**查源码**　[`addressable_bytes` tensor.rs L989](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L989-L1016) · [`validate_view_shape_for` tensor.rs L963](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L963-L981)

**相关记录**　[tensor.rs 逐段笔记](../walk/packages/cutile/5346-tensor.rs.md)

**类型关系**　[`StorageHandle`](types.md#t4490) · [`Tensor`](types.md#t4495) · [`TensorView`](types.md#t4498)

对读 [C14 二维坐标到目标再展平](C.md#c14)。最终线性偏移合法，无法替代对原始各维坐标的检查。

对读 [F12 区分 size 与 cosize](F.md#f12)。逻辑计数与物理跨度的区别同时出现在 Tensor 与 Layout。

对读 [F13 用组合串联两次映射](F.md#f13)。复合布局同样需要追踪实际可达偏移。

对读 [F11 形状解码，步长寻址](F.md#f11)。逻辑位置转成偏移后才能判断外部存储需要多大。

<a id="e22"></a>

### E22　偏移后重新计算对齐

切片累计 offset_bytes。重新 view 时用基址加实际偏移计算对齐、整除和步长提示，交给 JIT。

**要留意的边界**　基址 16 字节对齐，偏移 4 字节后就不能沿用原承诺。仓库同时查提示值和真实宽块复制。

**查源码**　[`TensorView<'a, T>::view` tensor.rs L1656](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1656-L1673) · [`TensorView<'a, T>::slice` tensor.rs L1679](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1679-L1708) · [`compute_spec` specialization.rs L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187) · [`view_of_offset_slice_keeps_measured_alignment` tensor_views.rs L280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L280-L296) · [`view_of_offset_slice_launches_with_wide_tiles` tensor_views.rs L299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L299-L318) · [`DivHint::from_ptr` specialization.rs L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L62-L67) · [`tests::sliced_meta_spec_matches_real_across_offsets` specialization_tests.rs L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L275-L288)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [tensor.rs 逐段笔记](../walk/packages/cutile/5346-tensor.rs.md) · [specialization.rs 逐段笔记](../walk/packages/cutile-compiler/5199-specialization.rs.md) · [tensor_views.rs 逐段笔记](../walk/packages/cutile/5467-tensor_views.rs.md) · [specialization_tests.rs 逐段笔记](../walk/packages/cutile-compiler/5200-specialization_tests.rs.md)

**类型关系**　[`Tensor`](types.md#t4495) · [`TensorView`](types.md#t4498) · [`SpecializationBits`](types.md#t4159)

对读 [A22 切片共享分配身份](A.md#a22)。两种切片都移动可见起点，一侧关心访问身份，另一侧还要重新评估对齐。

对读 [F23 按实际字节验证复制单元](F.md#f23)。真实起点对齐会影响是否可以做宽复制。

对读 [F15 重排使用相对偏移](F.md#f15)。偏移的单位和基准点一起决定后续对齐判断。

<a id="e23"></a>

### E23　给分区规定覆盖权限

可写分区要求底层唯一。1025 项按 128 分块得到 9 块。Exact 要求逐轴精确覆盖，AtMost 允许前缀，只有上界时启动器拒绝猜测。

**要留意的边界**　取得最外层 Tensor 的所有权，底下仍可能有别的视图。块数相同的两种分区也可以有不同的覆盖要求。

**查源码**　[`Tensor<T>::assert_unique_storage` tensor.rs L1360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1360-L1365) · [`IntoPartition for Tensor<T>::partition` tensor.rs L1789](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1789-L1799) · [`TryPartition<T> for Arc<Tensor<T>>::try_partition` tensor.rs L1878](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1878-L1893) · [`partition_launch_grid` tensor.rs L916](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L916-L954) · [`KernelOutputStored<T> for Partition<Tensor<T>>::grid_bound` tensor.rs L2111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2111-L2118) · [`infer_launch_grid` tile_kernel.rs L1430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1430-L1459)

**相关记录**　[tensor.rs 逐段笔记](../walk/packages/cutile/5346-tensor.rs.md) · [tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md)

**类型关系**　[`StorageHandle`](types.md#t4490) · [`Tensor`](types.md#t4495) · [`Partition`](types.md#t4485)

对读 [B35 回放时重新获取访问](B.md#b35)。可写分区仍需在回放时重新申请当前流上的访问。

对读 [C31 先算足够的线程块](C.md#c31)。存在尾块时，覆盖要求决定网格应向上取整还是只处理前缀。

<a id="e24"></a>

### E24　用视图边界约束网格

对能识别为单个块号的索引，编译器把实际块数不超过目标轴分片数写成待验证的条件。启动器拿本次网格和尺寸来核对。

**要留意的边界**　块号小于网格尺寸，仍可能越过当前视图。视图只有两片时，四块网格中的块号 3 不能直接拿来作片号。　[从块数推到视图的分片数](runtime-support.md#host-predicates)

**查源码**　[`CUDATileFunctionCompiler<'m>::form_axis_goals` goals.rs L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L129-L150) · [`fold_static` goals.rs L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L102-L115) · [`CUDATileFunctionCompiler<'m>::discharge_by_block_id_axiom` goals.rs L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282) · [`validate_grid_bounds` tile_kernel.rs L1278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1278-L1304) · [`validate_launch_checks` tile_kernel.rs L1346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356) · [`launch_checks_are_enforced_at_launch` differential_placement.rs L690](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L690-L701)

**相关记录**　[tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md)

**类型关系**　[`Partition`](types.md#t4485) · [`SpecializationBits`](types.md#t4159) · [`Validator`](types.md#t12)

对读 [H13 用差分检查优化前后](H.md#h13)。编译器生成的条件要用运行时拒绝测试闭环验证。

<a id="e25"></a>

### E25　安排剩余检查的位置

[优化专题 10 · 边界检查能移到循环外吗？](optimization.md#step-10)

普通访问把残余检查放在安全的循环前置位置或访问点。有界分区缺乏证明时直接报错，严格策略也能禁止设备内检查。

**要留意的边界**　含 continue 的循环可能根本不访问某个极端坐标。把检查无条件外提，就会改变哪些程序能正常结束。

**查源码**　[`CUDATileFunctionCompiler<'m>::compile_check_partition_access` mod.rs L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L78-L250) · [`CUDATileFunctionCompiler<'m>::compile_check_bounded_partition_access` mod.rs L258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L258-L401) · [`CUDATileFunctionCompiler<'m>::classify_hoist` placement.rs L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L97-L254) · [`CUDATileFunctionCompiler<'m>::place_residual_check` placement.rs L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654) · [`CUDATileFunctionCompiler<'m>::deny_residual_check` _function.rs L480](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L480-L497) · [`placement_is_outcome_refining` differential_placement.rs L604](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665)

**类型关系**　[`Validator`](types.md#t12)

对读 [H13 用差分检查优化前后](H.md#h13)。外提检查的效果应通过逐次检查版本对照。

<a id="e3"></a>

## E3　命中缓存还要查什么？

启动点记最近一次特化，进程缓存去重并发编译，可选磁盘缓存保存设备产物。它们复用的对象和有效范围不同。

命中了二进制并不等于本次实参已获批准。特化键、产物完整性和当前网格要分别判断。

<a id="e31"></a>

### E31　用实际条件确定特化

设备、泛型、步长、对齐提示、选项和工具链参与匹配，链接库沿用同一份解析快照。不同地址可有相同提示。

**要留意的边界**　每个地址都生一份代码会抑制复用。反过来若忽略对齐或外部库变化，旧代码可能带着失效前提运行。

**查源码**　[`_specialization_from_context` tile_kernel.rs L383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433) · [`compute_spec` specialization.rs L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187) · [`TileKernel::jit_compile` tile_kernel.rs L1547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1547-L1576) · [`resolve_tile_libraries` tile_library.rs L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308) · [`TileLibrarySnapshot::unchanged` tile_library.rs L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442) · [`tests::stride_div_is_in_elements_not_bytes` specialization_tests.rs L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L107-L132) · [`tests::base_ptr_div_is_in_bytes` specialization_tests.rs L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L135-L168) · [`FileStamp::of` tile_library.rs L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170) · [`FileStamp::settled` tile_library.rs L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184) · [`hash_file` tile_library.rs L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) · [`a_rebuilt_library_recompiles_through_a_hot_launch_site` static_tilelib.rs L784](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L784-L833)

**相关记录**　[Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md) · [specialization.rs 逐段笔记](../walk/packages/cutile-compiler/5199-specialization.rs.md) · [tile_library.rs 逐段笔记](../walk/packages/cutile-compiler/5202-tile_library.rs.md) · [specialization_tests.rs 逐段笔记](../walk/packages/cutile-compiler/5200-specialization_tests.rs.md) · [static_tilelib.rs 逐段笔记](../walk/packages/cutile/5419-static_tilelib.rs.md)

**类型关系**　[`LaunchSite`](types.md#t4514) · [`TensorView`](types.md#t4498) · [`SpecializationBits`](types.md#t4159) · [`TileLibrarySnapshot`](types.md#t4173) · [`TileFunctionKey`](types.md#t4511) · [`Specialization`](types.md#t4513)

对读 [H21 分开冷启动和热缓存](H.md#h21)。特化键决定预热对之后的哪个请求有效。

对读 [G34 在固定实现和按需生成间选](G.md#g34)。按请求生成实现时，缓存需要看见影响特化的依赖。

<a id="e32"></a>

### E32　启动点和进程分层查找

启动点只留最近一次函数与校验器，进程级按完整键共享初始化槽，失败允许重试。清理缓存时推进世代使启动点失效。

**要留意的边界**　两个特化来回切换会让最近一次缓存频繁失效。清理之前还要由调用者确认相关流空闲。

**查源码**　[`LaunchSite::get` tile_kernel.rs L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546) · [`LaunchSite::store` tile_kernel.rs L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L549-L553) · [`compile_for_launch_site` tile_kernel.rs L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252) · [`bump_kernel_cache_epoch` tile_kernel.rs L618](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L618-L620) · [`clear_kernel_cache` tile_kernel.rs L647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L647-L649) · [`alternating_specializations_through_one_site_stay_correct` launch_site.rs L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L43-L57) · [`cache_eviction_invalidates_hot_launch_sites` launch_site.rs L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L60-L91) · [`Registry<K, V>::compile` compilation_flights.rs L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L132-L228) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile::Drop for DisableStore::drop` pipeline_preparation.rs L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L78-L80) · [`set_default_tile_libraries` tile_library.rs L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91) · [`TileLibraryStamps::unchanged` tile_library.rs L376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L376-L380)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md) · [launch_site.rs 逐段笔记](../walk/packages/cutile/5412-launch_site.rs.md) · [compilation_flights.rs 逐段笔记](../walk/packages/cutile/5348-compilation_flights.rs.md) · [pipeline_preparation.rs 逐段笔记](../walk/packages/cutile/5450-pipeline_preparation.rs.md) · [tile_library.rs 逐段笔记](../walk/packages/cutile-compiler/5202-tile_library.rs.md)

**类型关系**　[`LaunchSite`](types.md#t4514) · [`SiteResolution`](types.md#t4515) · [`TileFunctionKey`](types.md#t4511) · [`CompiledKernel`](types.md#t13) · [`PreparedKernel`](types.md#t4534) · [`KernelCompileJob`](types.md#t4533)

对读 [H22 分离提交与等待开销](H.md#h22)。启动点评估和查缓存也会占用主机提交时间。

对读 [A12 缓存驱动加载结果](A.md#a12)。两种缓存的失败处理恰好不同，观察重试时先问缓存里存的是结果还是成功值。

<a id="e33"></a>

### E33　序列化前协商能力

[决策实验 13 · 写进了工作 warp 数，块就有这么大吗？](decisions.md#step-13)

[优化专题 12 · 能解码就能确定 Tile IR 正确吗？](optimization.md#step-12)

先核对工具支持的字节码版本、目标架构与所需操作，再检查支配关系和块内编号。输出的版本与字节一起进入后续处理。

**要留意的边界**　工具存在不代表该版本和目标可用。IR 的引用可见性正确，也仍可能因写入时编号不一致而失效。

**查源码**　[`negotiate_bytecode_version` toolchain.rs L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108) · [`TargetCapabilities::validate_module` capabilities.rs L143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L143-L187) · [`serialize_tile_ir_bytecode_for_version` cuda_tile_runtime_utils.rs L595](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633) · [`Module::verify_dominance` module.rs L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L226-L248) · [`Module::verify_bytecode_indices` module.rs L341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L341-L384) · [`write_bytecode_version` writer.rs L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L44-L136)

**类型关系**　[`KernelBinary`](types.md#t4516)

对读 [G14 联合检查架构和 PTX](G.md#g14)。字节码格式版本和目标硬件能力需要分别检查。

<a id="e34"></a>

### E34　持久化按实际输入复用

[编译追踪 08 · cuTile 磁盘命中省了哪一步](compiler.md#step-08)

可选磁盘缓存依据字节码、目标、编译选项、汇编器指纹和实际链接库生成键，校验条目后复用。未配置持久存储时直接编译。

**要留意的边界**　算键本身可能先要生成字节码。库若在链接期间变化，跳过写缓存可避免用旧条件发布新结果。

**查源码**　[`KernelCompiler<F>::l2_cache_key` compile_api.rs L234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L234-L258) · [`l2_key` jit_cache.rs L738](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L738-L765) · [`decode_entry` jit_cache.rs L856](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L856-L894) · [`compile_bytecode_cached_at_controlled` cuda_tile_runtime_utils.rs L1013](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112) · [`main` jit_disk_cache.rs L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L34-L74) · [`tests::dependencies_and_settings_are_key_material` tile_library.rs L491](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L491-L510) · [`tests::stamps_notice_a_rebuilt_library` tile_library.rs L550](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L550-L562) · [`Specialization<F>::l2_cache_key` tile_kernel.rs L336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L336-L371) · [`encode_entry` jit_cache.rs L824](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L824-L850) · [`l2_cache_key_matches_the_runtime_key_with_a_tile_library` static_tilelib.rs L712](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L712-L740)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [Rust 设备函数与 Tile 库实测](../walk/tilelib-lab.md) · [compile_api.rs 逐段笔记](../walk/packages/cutile-compiler/5153-compile_api.rs.md) · [tile_library.rs 逐段笔记](../walk/packages/cutile-compiler/5202-tile_library.rs.md) · [tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md) · [static_tilelib.rs 逐段笔记](../walk/packages/cutile/5419-static_tilelib.rs.md)

**类型关系**　[`TileLibrarySnapshot`](types.md#t4173) · [`TileFunctionKey`](types.md#t4511) · [`KernelBinary`](types.md#t4516) · [`Specialization`](types.md#t4513) · [`PreparedKernel`](types.md#t4534) · [`KernelCompileJob`](types.md#t4533)

对读 [G24 明确交给哪一套工具](G.md#g24)。磁盘产物的身份必须包含外部编译和链接输入。

对读 [G21 留下尚待解析的引用](G.md#g21)。外部符号未解析完之前就持久化，需要清楚缓存了哪个阶段。

<a id="e35"></a>

### E35　装载成功仍要校验实参

驱动若拒绝命中的 cubin，按原键清条目并绕过缓存重编译。所有路径汇合后都核对本次网格及转交的启动条件。

**要留意的边界**　文件校验、驱动加载和跨张量形状检查各自能独立失败。可复用的是校验器，每次的判断结果要重算。

**查源码**　[`compile_kernel_binary` tile_kernel.rs L803](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L803-L925) · [`load_kernel_binary` tile_kernel.rs L928](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L1034) · [`generate_kernel_launcher` kernel_launcher_generator.rs L502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344) · [`validate_grid_bounds` tile_kernel.rs L1278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1278-L1304) · [`validate_launch_checks` tile_kernel.rs L1346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356) · [`evaluate_launch_check` tile_kernel.rs L1363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1363-L1418) · [`PreparedKernel::install` preparation.rs L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L204) · [`prepared_binary_preserves_hoisted_launch_checks_on_cache_hits` pipeline_preparation.rs L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L216-L253)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [tile_kernel.rs 逐段笔记](../walk/packages/cutile/5347-tile_kernel.rs.md) · [preparation.rs 逐段笔记](../walk/packages/cutile/5349-preparation.rs.md) · [pipeline_preparation.rs 逐段笔记](../walk/packages/cutile/5450-pipeline_preparation.rs.md)

**类型关系**　[`SiteResolution`](types.md#t4515) · [`Validator`](types.md#t12) · [`KernelBinary`](types.md#t4516) · [`CompiledKernel`](types.md#t13) · [`PreparedKernel`](types.md#t4534)

对读 [C32 把不变条件放进准备阶段](C.md#c32)。复用准备结果以后，本次实参仍要重新校验。

对读 [G23 先定位包再分派格式](G.md#g23)。缓存取回的是候选产物，实际装载仍可能失败。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cutile`**　面向用户的张量、分区及启动 API，把可写输出区域转为工作网格，组织编译缓存和执行。存储是否有其他别名仍需运行时核实。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs) · [依赖依据](dependencies.md#p369) · [清单研读](../walk/packages/cutile/Cargo.md) · [入口研读](../walk/packages/cutile/README.md)

**`cutile-macro`**　读取模块和入口属性，生成主机启动包装、参数与形状处理逻辑。生成代码负责把编译时决定保留的条件带到每次执行。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs) · [依赖依据](dependencies.md#p368) · [清单研读](../walk/packages/cutile-macro/Cargo.md) · [入口研读](../walk/packages/cutile-macro/README.md)

**`cutile-compiler`**　把内核语法、实参特化和目标能力转为 Tile IR，决定哪些边界检查可以消除或移到主机。编译条件和实际启动必须对应。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs) · [依赖依据](dependencies.md#p364) · [清单研读](../walk/packages/cutile-compiler/Cargo.md) · [入口研读](../walk/packages/cutile-compiler/README.md)

**`cutile-ir`**　用纯 Rust 表达 Tile IR 与序列化字节码，使 IR 结构测试可与 GPU 执行分开。最终可执行性仍要由工具链验证。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs) · [依赖依据](dependencies.md#p366) · [清单研读](../walk/packages/cutile-ir/Cargo.md) · [入口研读](../walk/packages/cutile-ir/README.md)

**`cutile-kernels`**　复用逐元素、矩阵及模型算子。它给分区、布局与精度抽象提供真实调用方，不能用单个算子的性能替代整个模型表现。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs) · [依赖依据](dependencies.md#p367) · [清单研读](../walk/packages/cutile-kernels/Cargo.md) · [入口研读](../walk/packages/cutile-kernels/README.md)

**`cuda-tile-rs`**　构建上游 C++ 转换器并提供字节码解码入口。昂贵的 LLVM 构建被隔离在默认工作区成员之外。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs) · [依赖依据](dependencies.md#p358) · [清单研读](../walk/packages/cuda-tile-rs/Cargo.md) · [入口研读](../walk/packages/cuda-tile-rs/README.md)
