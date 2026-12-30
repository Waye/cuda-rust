# mir-lower · 边界拆开参数，函数内部重建值

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/lowering.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs) · 2050 行 · 41 段 · 48 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

切片跨函数边界时拆成指针和长度，入口再重建内部值。后续基本块可以继续按原来的 Rust 值处理。　[L1–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1-L68)

<details>
<summary>逐段核对原文（41 段）</summary>

看 [混合描述符](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L135-L169) 时先写下每个源码参数对应的一段 LLVM 下标。切片扩成两格或更多，零大小类型占零格，按值描述符只占一格却能装 128 字节。引用有效性、描述符和对齐都要使用同一份下标映射。这里有两个维度，参数数目和参数字节数。

## 按源码顺序

**[L1–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1-L68)**　文件先用切片演示 prologue。把外部签名与内部控制流隔开，转换器只在入口为外来参数恢复原来的聚合值。为启动边界、返回值和动态共享内存分别保留属性名。

**[L69–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L69-L120)**　`propagate_kernel_dynamic_shared_alignments` 先对模块内的 MIR 函数建立符号表，再建调用图，收集所有带标记的函数作为根。属性顺序可能把契约放在泛型 helper 上，局部已有的更强对齐仍取最大值。

**[L121–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L121-L146)**　`collect_mir_callees` 的 visit 递归查有 callee 名字的 MirCallOp，收完子操作再排序去重。没有具名目标的操作不会产生这类静态边。

**[L147–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L147-L177)**　`propagate_alignments_through_call_graph` 每个根各自带一份 visited，用工作栈止住环，外部节点停止传播。共享 helper 对各根求 max。同一子图可被多个根重访，换来直接可核对的逐根语义。方向由声明到被调用者。

**[L178–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L178-L203)**　`dynamic_shared_alignment_attr` 读整数，`set_dynamic_shared_alignment_attr` 用无符号 64 位 APInt 写回。把结果挂到函数，后续移动 region 时不再依赖原图仍然完整。

**[L204–266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L204-L266)**　`convert_func` 获取函数名和类型，先查 grid constant 声明，再对设备入口递归寻找未知物理布局的 enum。未知表示会导致同一组宿主字节在 GPU 被错误解释。已建模的 niche 等布局不被这一条件排除。

**[L267–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L267-L291)**　转换函数类型后，对 kernel 建立下标表、找出需要额外说明的参数对齐、grid constant 与引用有效性。返回值也独立检查。先算再创建目标函数，遇到不可能的组合提前给出错误。

**[L292–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L292-L309)**　创建 llvm.func，复制调试名字和作用域，入口再传播 GPU 属性与各项参数事实，所有函数传播返回对齐和内联意图。

**[L310–325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L310-L325)**　先找 MIR 入口。移动 region 前计算函数体所需的最大共享内存对齐，再和来自契约的最低值取 max。没有使用和契约时无需创建记录。

**[L326–339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L326-L339)**　动态共享池符号同时加入 crate 命名空间和函数名，规避不同 bundle 合并时同名 extern 抢占对齐值。这也解释了 [示例验证器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L569) 按老名字精确匹配为何在这版失败。

**[L340–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L340-L365)**　从 MIR 参数类型构造 prologue，把已有块移到新的入口之后。用 rewriter 插入显式分支，让框架能继续转换原 MIR 入口的块参数。保存、恢复插入点防止后续指令错位。

**[L366–412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L366-L412)**　`propagate_kernel_attrs` 先写 gpu_kernel，再从 cluster、maxntid、minctasm、reqntid 中复制存在的整数属性。两步借用防止一边读 ctx 一边改写。

**[L413–473](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L413-L473)**　`kernel_reference_param_validities` 只转运导入器已证明的属性。参数范围必须非空，第一格必须是 LLVM 指针。长度和索引空间字段不应获得 noalias。`propagate_kernel_reference_param_validities` 按物理索引保留对齐、别名和可解引用字节数。

**[L474–510](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L474-L510)**　`KernelParameterLayout` 为每个源参数保存 MIR 类型和半开区间。`kernel_parameter_layout` 遇到切片跨过地址、长度与额外字段，透明标量和一般参数占一格，ZST 的区间为空，内部拆字段 ABI 在 kernel 入口被拒绝。

**[L511–535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L511-L535)**　累加宽度使用 checked_add，逐次检查不越界，最后还检查是否全部消费。后者能找出多出来的尾部参数，单靠前面的上界检测会漏掉。

**[L536–575](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L536-L575)**　`kernel_param_abi_alignments` 只处理一格的参数。若 Rust 要求更严格，且为二的幂，记录覆盖值。多格的切片不能用一个聚合对齐要求套住每个分量。

**[L576–646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L576-L646)**　`KernelGridConstantParam` 存物理下标、存储类型和对齐。`validate_grid_constant_attributes` 扫描所有匹配前缀的属性，要求是内核，检查数值下标可规范化、未越界、属性类型正确，并且成对出现。按已知参数顺序查找会漏掉孤儿属性。

**[L647–695](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L647-L695)**　`kernel_grid_constant_params` 按源下标取类型与对齐，允许两项都没有。单独一项或对齐宽于 64 位会失败。

**[L696–742](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L696-L742)**　要求不可变的泛型地址空间 SharedRef 与记录的 pointee 一致，只映射到一个 LLVM 指针，且对齐为非零二次幂。经过专门的存储类型转换才可进入按值传递路径。不能把任何 ptr 都视为地址大小的实参。

**[L743–786](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L743-L786)**　`function_return_abi_alignment` 将每种函数的直接聚合返回值也纳入比较。没有返回值、未知对齐或自然对齐已足够就省略，超出自然值要复核二次幂。内部函数也能返回 packed 聚合。

**[L787–852](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L787-L852)**　`propagate_kernel_param_abi_alignments` 按物理下标写额外对齐。`propagate_kernel_grid_constants` 同时写 pointee 与对齐，两者都换成 LLVM 属性名，后续导出器无需再推测源参数位置。

**[L853–908](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L853-L908)**　`propagate_return_abi_alignment` 只写存在的覆盖值。`lower_inline_intent_attr` 把 Hint、Always、Never 翻译成 inlinehint、alwaysinline、noinline 并保留其余属性。真正是否发生内联仍需查看优化产物。

**[L909–963](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L909-L963)**　`build_entry_prologue` 在独立的 LLVM 入口维护参数游标、最后插入位置与恢复后的 MIR 参数序列。切片消耗 2 加实际布局字段数，先验剩余个数，再提取地址、长度和附加值。

**[L964–1016](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L964-L1016)**　内部结构体按指定字段数恢复。透明标量只取一个底层值。零大小类型创建 undef 供原入口使用，游标不前进。普通值直接传递，每个需要消费参数的分支都检查剩余个数。

**[L1017–1078](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1017-L1078)**　`ReconstructKind` 将五种恢复策略显式化。`classify_argument_type` 优先辨认 ZST，常规切片无空间字段，DisjointSlice 只统计非零大小的布局字段。必须与签名转换算法保持一致。

**[L1079–1110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1079-L1110)**　全部字段为空的结构也没有位置。只有 kernel 处且具有透明标记时验证唯一的非 ZST 字段。普通结构体在 kernel 边界整块传递，内部函数才能按非空字段个数拆开。

**[L1111–1160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1111-L1160)**　`reconstruct_slice` 从 undef 先插入地址和长度，再逐个填 2+i 的空间字段。遗漏行宽会让二维索引使用未定义的数据，即使最常见的指针和长度已经正确。

**[L1161–1190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1161-L1190)**　`reconstruct_transparent_scalar` 从唯一有效字段向下递归，到最内层再逐层包回。标记字段保留类型意义，无需占用入口参数。

**[L1191–1252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1191-L1252)**　`reconstruct_struct` 取得实际布局和槽位表。按内存顺序找到声明字段，再换到 LLVM 槽位。跳过零大小字段与填充槽，结束时检测字段实参数量偏多或偏少。

**[L1253–1266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1253-L1266)**　`insert_op_sequentially` 第一次选块首，后续接在前一条之后，保证每次 insertvalue 都能用上一次结果。

**[L1267–1313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1267-L1313)**　`compute_max_dynamic_smem_alignment` 在只读遍历阶段收集每条 mir.extern_shared 的请求、所指类型与位置。若结果连指针都不是就给定位错误。第二阶段才可变借用 ctx 做类型转换。

**[L1314–1335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1314-L1335)**　对每条取请求和真实存储对齐较大者，再在函数内求最大。未知对齐拒绝猜测。它与 L147 的跨函数传播分工，分别处理类型具体需求和调用链上的契约。

**[L1336–1353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1336-L1353)**　`anyhow_to_pliron` 把通用错误改成无定位的验证错误。此文件的 `register` 是空占位，真正的转换由调用 convert_func 的驱动执行。

**[L1354–1404](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1354-L1404)**　graph 构造小型邻接表。测试同时固定了共享点取 256、环两端都是 64、标记 helper 传 128、外部与不可达不出现四种行为。

**[L1405–1493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1405-L1493)**　透明 ABI 测试的 make_ctx、u32_ty 与 transparent_struct 建立带完整布局和显式 ABI 标签的例子。首三例对照透明、带空标记的透明和普通单字段结构体，字段数相同也可能有不同 ABI。

**[L1494–1596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1494-L1596)**　packed 测试固定同一五字节结构在 kernel 保持聚合，在内部拆成两格，LLVM 仍保持 Packed。后两例对照 align 1 与 2，仅第二个参数需要覆盖，作为返回值也需要 2。

**[L1597–1640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1597-L1640)**　嵌套透明整数最终到 32 位，透明指针仍是指针。两个实际有值的字段即使标记透明也要拒绝。

**[L1641–1781](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1641-L1781)**　引用有效性测试故意打乱切片、ZST、裸指针和引用。源序号 0、2、5、6 对应物理 0、1、4、6。个数同为七仍可能错位，因此还要断言属性和物理类型。

**[L1782–1893](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1782-L1893)**　grid constant 测试用 record 同时写入源类型和对齐。组合普通或 packed 结构、数组、普通指针和地址空间 3 指针。目标相关的共享指针在按值描述符里被拒绝。

**[L1894–1975](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1894-L1975)**　重叠字段可作为按偏移寻址的模型，无法直接作为顺序 LLVM 结构体值传递。另一组测试逐个制造越界、前导零、非数字、非 kernel 和不完整声明，确保不会被静默忽略。

**[L1976–2050](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1976-L2050)**　关键对照是 `[0..2, 2..2, 2..3, 3..4, 4..5]`。第一个切片多占一格，紧随的 ZST 恰好又少一格。两个 64 对齐的描述符、引用有效性使用相同位置。末尾改成不一致的 pointee 或对齐 3 都必须报错。

</details>

<details>
<summary>按函数名查定义（48 项）</summary>

## 直接查定义

[`propagate_kernel_dynamic_shared_alignments` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L81-L119) · [`collect_mir_callees` L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L121-L145) · [`collect_mir_callees::visit` L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L122-L138) · [`propagate_alignments_through_call_graph` L147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L147-L176) · [`dynamic_shared_alignment_attr` L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L178-L186) · [`set_dynamic_shared_alignment_attr` L188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L188-L202) · [`convert_func` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L214-L364) · [`propagate_kernel_attrs` L370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L370-L411) · [`kernel_reference_param_validities` L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L419-L453) · [`propagate_kernel_reference_param_validities` L455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L455-L472) · [`kernel_parameter_layout` L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L482-L534) · [`kernel_param_abi_alignments` L537](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L537-L574) · [`validate_grid_constant_attributes` L585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L585-L645) · [`kernel_grid_constant_params` L647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L647-L741) · [`function_return_abi_alignment` L750](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L750-L785) · [`propagate_kernel_param_abi_alignments` L787](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L787-L813) · [`propagate_kernel_grid_constants` L815](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L815-L851) · [`propagate_return_abi_alignment` L853](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L853-L877) · [`lower_inline_intent_attr` L890](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L890-L907) · [`build_entry_prologue` L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L1015) · [`classify_argument_type` L1043](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109) · [`reconstruct_slice` L1122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1122-L1159) · [`reconstruct_transparent_scalar` L1167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1167-L1189) · [`reconstruct_struct` L1202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1202-L1251) · [`insert_op_sequentially` L1254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1254-L1265) · [`compute_max_dynamic_smem_alignment` L1282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1282-L1334) · [`anyhow_to_pliron` L1340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1340-L1346) · [`register` L1352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1352) · [`dynamic_shared_contract_tests::graph` L1358](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1358-L1368) · [`dynamic_shared_contract_tests::propagation_is_transitive_cycle_safe_and_takes_shared_helper_maximum` L1371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1371-L1402) · [`transparent_scalar_abi_tests::make_ctx` L1411](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1411-L1416) · [`transparent_scalar_abi_tests::u32_ty` L1418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1418-L1420) · [`transparent_scalar_abi_tests::transparent_struct` L1422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1422-L1444) · [`transparent_scalar_abi_tests::kernel_transparent_scalar_reconstructs_from_one_field` L1447](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1447-L1456) · [`transparent_scalar_abi_tests::kernel_transparent_scalar_ignores_zst_markers` L1459](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1459-L1470) · [`transparent_scalar_abi_tests::ordinary_one_field_kernel_struct_stays_aggregate` L1473](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1473-L1492) · [`transparent_scalar_abi_tests::packed_kernel_struct_stays_by_value_and_internal_path_reconstructs_fields` L1495](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1495-L1529) · [`transparent_scalar_abi_tests::packed_two_kernel_param_carries_rust_abi_alignment_override` L1532](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1532-L1568) · [`transparent_scalar_abi_tests::packed_two_return_carries_rust_abi_alignment_override` L1571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1571-L1595) · [`transparent_scalar_abi_tests::nested_transparent_scalar_reaches_underlying_integer` L1598](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1598-L1612) · [`transparent_scalar_abi_tests::transparent_pointer_reaches_underlying_pointer` L1615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1615-L1625) · [`transparent_scalar_abi_tests::malformed_transparent_scalar_fails_closed` L1628](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1628-L1638) · [`reference_param_validity_tests::reference_param_validity_maps_only_to_physical_pointer_components` L1658](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1658-L1779) · [`grid_constant_abi_tests::record` L1797](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1797-L1820) · [`grid_constant_abi_tests::grid_constant_storage_applies_by_value_layout_and_pointer_width_rules` L1823](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1823-L1892) · [`grid_constant_abi_tests::grid_constant_storage_rejects_unrepresentable_source_layout` L1895](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1895-L1921) · [`grid_constant_abi_tests::malformed_grid_constant_declarations_cannot_be_dropped` L1924](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1924-L1974) · [`grid_constant_abi_tests::grid_constants_share_mapping_with_reference_validity_after_slice_and_zst` L1977](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1977-L2049)

</details>
