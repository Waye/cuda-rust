# mir-lower · 哪些信息必须在降低之前用完

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs) · 465 行 · 28 段 · 10 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

先在 MIR 层用完 Rust 类型和借用信息，再转成 LLVM 操作。降到普通指针后，已经丢掉的保证很难恢复。　[L386–457](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457)

**接着读**　[参数边界](1442-lowering.rs.md) → [动态共享内存](1413-extern_shared.rs.md) → [目标约束](../nvvm-transforms/README.md)

## 优化专题

[07 · 异步累加器](../../../map/optimization.md#step-07)　[证明轮转](1446-wgmma_deferred_accumulator.rs.md) → [核指令顺序](1389-wgmma.rs.md)

[08 · 合并原子加](../../../map/optimization.md#step-08)　[保留顺序](1367-atomic.rs.md)

[16 · 枚举判别值](../../../map/optimization.md#step-16)　[定位字节](1429-enum_layout.rs.md) → [编码变体](1398-enum_layout.rs.md) → [还原编号](1399-enums.rs.md)

[17 · 保留断言](../../../map/optimization.md#step-17)　[拆失败块](1407-control_flow.rs.md) → [截断后继](1373-debug.rs.md)

[18 · 跨模块链接](../../../map/optimization.md#step-18)　[解析调用](1404-call.rs.md)

<details>
<summary>文件与研读范围（9 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [wgmma_deferred_accumulator.rs](1446-wgmma_deferred_accumulator.rs.md) | 选读 193 / 2,570 行 | 4 | 57 |
| [convert/intrinsics/wgmma.rs](1389-wgmma.rs.md) | 选读 104 / 1,178 行 | 4 | 43 |
| [convert/intrinsics/atomic.rs](1367-atomic.rs.md) | 选读 80 / 801 行 | 3 | 20 |
| [convert/types/enum_layout.rs](1429-enum_layout.rs.md) | 选读 102 / 2,698 行 | 5 | 50 |
| [convert/ops/aggregate/enum_layout.rs](1398-enum_layout.rs.md) | 选读 92 / 220 行 | 3 | 5 |
| [convert/ops/aggregate/enums.rs](1399-enums.rs.md) | 选读 145 / 2,205 行 | 5 | 24 |
| [convert/ops/control_flow.rs](1407-control_flow.rs.md) | 选读 91 / 1,315 行 | 4 | 28 |
| [convert/intrinsics/debug.rs](1373-debug.rs.md) | 选读 66 / 147 行 | 3 | 2 |
| [convert/ops/call.rs](1404-call.rs.md) | 选读 82 / 1,590 行 | 4 | 26 |

</details>

## 决策实验

[04 · 字段与填充](../../../map/decisions.md#step-04)　[求跨度](1432-layout.rs.md) → [建立槽表](1436-struct_layout.rs.md) → [按槽构造](1397-construct.rs.md) → [还原字段](1400-fields.rs.md) → [计算地址](1392-addressing.rs.md)

[05 · 共享指针宽度](../../../map/decisions.md#step-05)　[限定形状](1434-packed_shared_shape.rs.md) → [替换存储类型](1426-target_stable_storage.rs.md) → [追踪局部地址](1443-packed_shared_local_storage.rs.md) → [定位字段](1395-carrier_field_addr.rs.md) → [核对数组](1394-carrier_array_element_addr.rs.md)

[06 · 局部数组代价](../../../map/decisions.md#step-06)　[在 SSA 中选](1393-array_extract.rs.md) → [保留来源](1410-common.rs.md)

[08 · 乘加舍入](../../../map/decisions.md#step-08)　[标记普通乘加](1403-arithmetic.rs.md) → [区分快速运算](1408-float_math.rs.md)

[17 · 指针重定位](../../../map/decisions.md#step-17)　[还原存储布局](1412-device_global.rs.md)

[19 · 异步补零](../../../map/decisions.md#step-19)　[区分两个后端](1372-cp_async.rs.md)

<details>
<summary>文件与研读范围（16 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [convert/types/layout.rs](1432-layout.rs.md) | 选读 69 / 691 行 | 3 | 17 |
| [convert/types/struct_layout.rs](1436-struct_layout.rs.md) | 选读 140 / 619 行 | 5 | 13 |
| [convert/ops/aggregate/construct.rs](1397-construct.rs.md) | 选读 57 / 1,001 行 | 3 | 14 |
| [convert/ops/aggregate/fields.rs](1400-fields.rs.md) | 选读 103 / 675 行 | 4 | 10 |
| [convert/ops/aggregate/addressing.rs](1392-addressing.rs.md) | 选读 125 / 2,066 行 | 5 | 29 |
| [convert/types/packed_shared_shape.rs](1434-packed_shared_shape.rs.md) | 选读 49 / 71 行 | 3 | 2 |
| [convert/target_stable_storage.rs](1426-target_stable_storage.rs.md) | 选读 134 / 335 行 | 5 | 3 |
| [packed_shared_local_storage.rs](1443-packed_shared_local_storage.rs.md) | 选读 155 / 1,466 行 | 5 | 37 |
| [convert/ops/aggregate/carrier_field_addr.rs](1395-carrier_field_addr.rs.md) | 选读 78 / 130 行 | 3 | 1 |
| [convert/ops/aggregate/carrier_array_element_addr.rs](1394-carrier_array_element_addr.rs.md) | 选读 50 / 83 行 | 3 | 1 |
| [convert/ops/aggregate/array_extract.rs](1393-array_extract.rs.md) | 选读 90 / 358 行 | 3 | 11 |
| [convert/ops/memory/common.rs](1410-common.rs.md) | 选读 38 / 189 行 | 2 | 8 |
| [convert/ops/arithmetic.rs](1403-arithmetic.rs.md) | 选读 67 / 1,097 行 | 4 | 31 |
| [convert/ops/float_math.rs](1408-float_math.rs.md) | 选读 83 / 1,627 行 | 4 | 38 |
| [convert/ops/memory/device_global.rs](1412-device_global.rs.md) | 选读 90 / 482 行 | 3 | 6 |
| [convert/intrinsics/cp_async.rs](1372-cp_async.rs.md) | 选读 204 / 399 行 | 6 | 10 |

</details>

## 编译追踪

[02 · 切片与别名](../../../map/compiler.md#step-02)　[拆分参数](1430-func_abi.rs.md)

[03 · 消除局部槽](../../../map/compiler.md#step-03)　[拆开合流值](1444-scalarize_block_args.rs.md) → [安放剩余槽](1439-entry_allocas.rs.md)

[04 · 指针偏移](../../../map/compiler.md#step-04)　[确定步长](1409-access.rs.md)

<details>
<summary>文件与研读范围（4 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [convert/types/func_abi.rs](1430-func_abi.rs.md) | 选读 99 / 1,055 行 | 2 | 24 |
| [scalarize_block_args.rs](1444-scalarize_block_args.rs.md) | 选读 142 / 731 行 | 4 | 12 |
| [entry_allocas.rs](1439-entry_allocas.rs.md) | 全文 153 / 153 行 | 6 | 3 |
| [convert/ops/memory/access.rs](1409-access.rs.md) | 选读 53 / 316 行 | 2 | 5 |

</details>

<details>
<summary>逐段核对原文（28 段）</summary>

读法是先看 L386 的总流程，再回到 L269 的转换驱动。一个阶段能否前移或后移，取决于它读取的事实何时产生、何时被擦掉，以及它本身会改动哪些事实。

## 按源码顺序

**[L1–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L1-L23)**　这里把带 Rust 信息的 MIR 操作变为 LLVM 方言。普通 PTX 方向随后走 llvm-export，libNVVM 方向中间还需 [特定合法化](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L38-L49)。两个方向并非只在最后调用不同工具。

**[L24–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L24-L54)**　图描述 rustc、导入、降低、导出与 llc 的大顺序。更细的 mem2reg、unroll 归属结合 [导入器的图](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L18-L43) 和共享 codegen 读。

**[L55–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L55-L74)**　Pliron 的 DialectConversion 负责遍历、定义先于使用、类型变换和块参数修补。每个操作声明自己的转换接口，跨操作的状态留在驱动中。

**[L75–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L75-L97)**　类型和操作分开，普通操作再分运算、内存、控制流、常量、转换、聚合和调用。GPU 操作里线程 ID、warp、屏障、拷贝、MMA 又有不同约束。

**[L98–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L98-L123)**　调用者提供注册过方言的可变 Context 和模块。能直接表达的原语可落到 LLVM intrinsic，缺少等价接口或需要细控时可落到 inline PTX。涉及共同执行的操作还要保留 convergent 的语义。

**[L124–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L124-L158)**　导出转换接口、类型、辅助函数、入口槽与块参数标量化等模块。打包共享存储和延迟累加器模块私有。导入的重写器和记录器用于后面结构修改。

**[L159–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L159-L177)**　`IntrinsicBackend` 在改写任何操作前选 LLVM NVPTX 或 LibNvvm。两边允许的 intrinsic 签名有差别。选择一次并传给转换器，避免一半操作按一种 ABI、一半按另一种 ABI。

**[L178–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L178-L187)**　`LoweringOptions` 把普通乘加能否融合与显式 mul_add 分开，并带上传给后端的 ABI。禁用隐式融合不会重写用户明确要求的 fused 指令。

**[L188–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L188-L207)**　`module_disambiguator` 解决“在各自模块内唯一，文本拼接后重名”的问题。两包都用同一静态对象或都从零编号时会撞名。重复定义可能报错，重复 extern 更隐蔽，可能沿用第一份对齐值。打算合并时需传跨 crate 可区分的标识。

**[L208–217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L208-L217)**　`default` 允许隐式 FMA，选 LlvmNvptx，模块标识留空。使用默认值意味着要另行判断产物会不会跨模块合并。

**[L218–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L218-L242)**　驱动持有共享全局、设备全局和动态共享对齐表。无键共享分配的编号归属于单次模块转换。若改成全进程计数器，同一输入可能因其他编译的先后顺序产生不同符号。

**[L243–268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L243-L268)**　`is_mir_or_nvvm_op` 识别两个源方言。`is_signed_builtin_constant` 补上 SCCP 可能产生的有符号或无符号 builtin 整数常量。这里的 signed 条件包括 unsigned，排除的是 signless。

**[L269–280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L269-L280)**　`can_convert_op` 只纳入上述范围。对 ui32 常量转换一次得到无符号性标注的 i32 后就不再命中谓词。若把所有 builtin 常量继续放回工作队列，可能反复改写同一形态。

**[L281–295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L281-L295)**　`can_convert_type` 先区分整数的 signedness，再询问其他类型是否实现 MirConvertibleType。`convert_type` 统一把失败转成 Pliron 输入错误。

**[L296–316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L296-L316)**　`rewrite` 先记 op ID 和源码位置。函数转换要访问共享对象与动态对齐状态，故直接分派到 convert_func。

**[L317–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L317-L346)**　静态共享分配拿共享表与无键序号，普通全局分配拿设备全局表，extern shared 同时使用共享表和动态对齐表。用参数就能辨认出各自需要跨哪些操作共享事实。

**[L347–359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L347-L359)**　余下操作动态查询 MirToLlvmConversion 接口。缺转换实现时携带位置和 op 名报错，避免带着未降低操作一路走到文本导出才失败。

**[L360–381](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L360-L381)**　`lower_mir_to_llvm` 把默认配置交给完整入口。结果里返回没能应用的 nounroll 警告，允许区分“编译成功但提示未采纳”和硬错误。

**[L382–396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L382-L396)**　`lower_mir_to_llvm_with_options` 做指针来源与完整 IR 验证，再写入配置。原因是独立调用者可能跳过共享前处理，不能把上游验证当成无条件保证。

**[L397–403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L397-L403)**　WGMMA 异步累加器融合趁控制流和无符号常量仍在时完成。只有能闭合异步生命期的受支持形状才按显式 SSA 处理，剩下的继续走延迟指针组路径。

**[L404–411](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L404-L411)**　WGMMA 可能改变循环，因此在其后再确定 nounroll 的 latch 并写禁展开标记。否则提示可能留在旧回边上。即使调试构建跳过通用准备也要执行这一段。

**[L412–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L412-L417)**　在最后一次能产生 MIR 的变换后再做一次指针和结构验证。第一次证明的是输入，第二次证明的是即将擦除类型信息的那份模块。

**[L418–426](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L418-L426)**　先从完整调用图向内核传播 helper 的动态共享对齐，再验证窄 AS3 载体的地址使用链。调用、未知使用、返回或嵌套投影等不能直接被当成来源证明。这一步若拖到逐函数改写之后，调用图可能已不完整。

**[L427–435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L427-L435)**　初始化各映射和本模块计数器，调用 apply_dialect_conversion，只关心是否成功。Changed 与 Unchanged 都允许继续。

**[L436–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L436-L443)**　noreturn 可能删除原分支，造成后继没有可达前驱。移除不可达块可避免无法提供输入的 PHI 留给导出器。

**[L444–450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L444-L450)**　mem2reg 也会留下整个枚举或结构体的块参数。对 `Option<(f32,f32)>` 这样的循环合并值，LLVM 的 SROA 已经没有 alloca 可拆。这里直接拆成标量 PHI，给后续消去多余分支的机会。

**[L451–458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L451-L458)**　把合适的固定尺寸临时槽搬到函数真正的入口。转换函数时新建的序言可能让原 bb0 不再是 entry。最后只返回 nounroll 的警告。

**[L459–465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L459-L465)**　`register` 目前没有任何操作。只调用它不会触发 lowering，实际需要调用上面的入口。这也是沿函数体核对架构图的一个简单例子。

</details>

<details>
<summary>按函数名查定义（10 项）</summary>

## 直接查定义

[`Default for LoweringOptions::default` L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L209-L215) · [`is_mir_or_nvvm_op` L243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L243-L247) · [`is_signed_builtin_constant` L258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L258-L267) · [`DialectConversion for MirToLlvmConversionDriver::can_convert_op` L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L270-L279) · [`DialectConversion for MirToLlvmConversionDriver::can_convert_type` L281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L281-L290) · [`DialectConversion for MirToLlvmConversionDriver::convert_type` L292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L292-L294) · [`DialectConversion for MirToLlvmConversionDriver::rewrite` L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L296-L357) · [`lower_mir_to_llvm` L375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L375-L380) · [`lower_mir_to_llvm_with_options` L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457) · [`register` L463](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L463-L465)

</details>

<details>
<summary>同包文件与测试（4 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/mir-lower/src/context.rs](1326-context.rs.md)<br>mir-lower · 同一声明和同一名字各由谁保证 | 207 | 11 | 5 |
| [cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs](1413-extern_shared.rs.md)<br>mir-lower · 为什么动态共享内存是零长外部数组 | 213 | 9 | 2 |
| [cuda-oxide/crates/mir-lower/src/convert/ops/memory/mod.rs](1414-mod.rs.md)<br>mir-lower · 哪些访存改写需要跨函数信息 | 74 | 4 | 0 |
| [cuda-oxide/crates/mir-lower/src/lowering.rs](1442-lowering.rs.md)<br>mir-lower · 边界拆开参数，函数内部重建值 | 2050 | 41 | 48 |

</details>
