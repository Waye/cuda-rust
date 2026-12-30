# oxide-tile-provider-sys · 读生成绑定要盯住所有权、标签与回调时序

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs) · 1442 行 · 35 段 · 34 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

读生成绑定时先看调用点记录的字段布局和指针归属。其余重复的偏移断言可以留到核查 ABI 时再查。　[L819–864](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L819-L864)

<details>
<summary>逐段核对原文（35 段）</summary>

这是固定提交带的 bindgen 输出，反映该快照的实验 ABI。按 64 位布局读取。每组匿名 const 用已知常数与实际 size_of、align_of、offset_of 的差去索引单项数组，非零偏差在编译期就会失败。各组手写外观的 Default 使用 MaybeUninit 清零后取值。清零只提供表示起点，例如上下文的“未指定”按协议应填 −1。它不会让一个零填充结构自动成为有效请求。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1-L17)**　生成工具版本、试验状态和版本号分列。ABI 为 0.0.1，请求信封格式为 1。provider_score 与动态库入口符号以零结尾字节串保存。它们与 Tile IR 13.5 字节码属于不同版本域。

**[L18–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L18-L48)**　APIVersion 三个 u32，占 12 字节，对齐 4。开发期要求三个数字完全相等。Opaque handle 指向零长占位结构，外部不该根据占位结构大小分配实际 provider。

**[L49–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L49-L86)**　LPResult 用透明的 c_uint 包装，0 是成功，1 至 6 区分通用错误、坏参数、不兼容、内存不足、未实现、部分调用未解决。未知值不算成功。ExecutionScope 也用独立整数标签，从元素到线程、warp、四个 warp、CTA、CGA。

**[L87–113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L87-L113)**　StringView 是一个借用地址和字节数，总长 16。没有结尾零的要求。Default 给空内容，消费方若需越过回调期限必须复制，如 [text](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/view.rs#L18-L29)。

**[L114–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L114-L180)**　ErrorKind 只区分普通与未解决调用。UnresolvedCall 的 24 字节包含输入数组下标与借用原因，UnresolvedCallsError 是指向这些记录的 16 字节数组视图。复制记录不取得原因字符串的所有权。

**[L181–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L181-L238)**　LPError 要求 code 与函数返回值一致，kind 决定 union 如何解读。先读消息和详情，再按类别读取 16 字节的联合体。整个结构为 56 字节。未知 kind 时不能猜测有效成员。

**[L239–274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L239-L274)**　ExecutionContext 的 40 字节用于两种场景。存进 ForeignImpl 的是实现限制，存进 ResolvedCall 的是实际选择。两个计数为 i64，未知时填 −1，架构未知用空串。清零的 Default 并不表达这些业务约定。

**[L275–334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L275-L334)**　维度 kind 为 0 读符号名，1 读 i64。两个成员在联合体中均为偏移 0，槽大小按较大的 16 字节字符串视图计算，外层含标签共 24。复杂表达式有单独表示。

**[L335–379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L335-L379)**　DataTypeKind 包含 0 到 15，覆盖无效、各宽整数、不同浮点与指针。DataType 本身是 4 字节的描述符。这里的 F32 编号是 8，[类型表中的编码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L85-L98) 则是 7，两处数字不能互换。

**[L380–422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L380-L422)**　ForeignTypeKind 当前只定义 Tile。ForeignType 在 32 字节内携带外层种类、维度数组地址与长度、元素描述。此处只借类型数据，不携带数值地址。高级调用里的 token 不在这个边界出现。

**[L423–470](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L423-L470)**　ConstantArgumentKind 的五种实参从整数到递归元组。元组结构由连续子记录和数量组成，最外层和全部子记录都共享编译器借出的寿命。

**[L471–535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L471-L535)**　ConstantArgument 把 i64、f64、字符串、类型和元组压在 16 字节 union 内。每个成员偏移都为零。外层带标签且对齐到 8，共 24。Default 对应零表示，不能凭裸字节判断原活跃成员。

**[L536–575](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L536-L575)**　ConstantParameter 保存名字与形参的种类，区分整数、形状、dtype、字符串。形参与常量实参的种类标签不同，例如形状实参以元组承载。

**[L576–607](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L576-L607)**　SymbolicExpressionKind 描述发现时尚未求值的树。0 至 5 为常量、名字、内建和元组等基本项，6 至 12 还包括普通除法、FloorDiv 与 CeilDiv。不要退化成只处理整数实参的模型。

**[L608–685](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L608-L685)**　符号元组用指针和数量，二元式用两个子树地址，都是 16 字节。Builtin 的名字后另有结果种类，占 24。三组分别给出位移断言和零初始化 Default。

**[L686–754](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L686-L754)**　SymbolicExpression 最大的联合体成员为 24 字节，外层共 32 字节。变量、元组、二元式、内建和负号的单操作数各走独立成员。[打印器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/view.rs#L136-L186) 递归读取，所有边都只借用。

**[L755–818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L755-L818)**　AccessKind 以 0、1、2 表示 in、out、inout。ForeignDecl 的 80 字节依次存符号与四组指针加长度，分别为常量形参、数据参数、结果、逐参数权限。参数与所属调用的具体类型序列相同。权限数应当等于参数数。

**[L819–864](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L819-L864)**　Callsite 的 72 字节含发现序号、IR 先序、声明指针和三组借用数组。形状已定，编译期常量仍可符号化。id 只在该次发现序列里标识调用点，不能拿去当下游实例化数组下标。

**[L865–906](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L865-L906)**　ContextValueKind 区分尚未求值和具体 i64。ContextValue 存名字、标签与数值，仅对应标签下数值有意义。协议允许忽略不认识的名字，避免每新增一种上下文值都要求改变结构体。

**[L907–967](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L907-L967)**　CompilationContext 的 48 字节中有架构、两项计数与上下文值列表。上下文内建量未解析时保留其符号状态。LPHint 只是 32 字节的两个字符串视图，影响候选或排序的建议不应越过硬兼容性。

**[L968–1010](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L968-L1010)**　ProvideImplsRequest 用 88 字节传版本、待解析调用数组、编译上下文和提示数组。虽然表示是数组，版本 1 每次只送一个尚未被认领的调用。前端负责从 IR 提取这些字段。

**[L1011–1041](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1011-L1041)**　ForeignImpl 是所选符号、目标声明与执行限制，计 72 字节。CTA 级同步可由物理参与数固定宽度，较窄的同步无需固定 CTA 宽度。执行限制与最终上下文要分别看。

**[L1042–1088](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1042-L1088)**　ResolvedCall 共 88 字节。提供声明和已选实现指针、具体执行上下文、常量实参数组和具体数据参数类型。此时选择已经冻结，实例化失败没有保证换候选重试。

**[L1089–1137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1089-L1137)**　Provenance 标记候选来自前端或 provider。FilterCandidate 的 120 字节给一对调用与实现，含本批分组 id、稳定序、来源、初始分和完整解析调用。这个 id 与发现 id 可以不同。

**[L1138–1173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1138-L1173)**　FilterAndRankRequest 占 72 字节。按模块和提供者成批交付通过硬检查的候选，发生在布局推断之后、冻结之前。提供者只看请求中公开的数据。

**[L1174–1210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1174-L1210)**　RankDisposition 区分未填哨兵、剔除与打分。RankResult 用 16 字节携带动作和 i64。默认清零正好保留未写状态，编译器可检查有无遗漏。

**[L1211–1226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1211-L1226)**　OutputType 区分可重定位 cubin、LTO IR、PTX、fatbin 与显式 unknown，后者允许交由链接器检测。未定义的数字是协议错误。和返回码的数字意义完全独立。

**[L1227–1269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1227-L1269)**　CodeBuffer 共 56 字节。存字节地址和长度、格式、符号数组以及日志用名字。列出符号要求载荷非空。模块内一个导出名必须仅属于一份缓冲。名字用于诊断，不参与链接解析。

**[L1270–1333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1270-L1333)**　ResolvedCallSymbol 占 24 字节，记录输入号与真正导出的符号。ForeignModule 的 32 字节分成两对指针长度。每个输入一次映射，多次调用能共用符号，额外辅助函数可以无需映射。

**[L1334–1349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1334-L1349)**　VTable 带协商版本。provide_impls 成功非空时只交实现候选字节码，编译器负责最终过滤。返回成功、空指针、零长度表示不认领。按链接顺序第一个支持者获得此调用，前端直接实现仍可能参加后续竞争。

**[L1350–1359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1350-L1359)**　filter_and_rank 一次填写每个候选的结果。若提交分数，它是最终值，较高优先，同分按 stable_ordinal。顺序先前端后 provider。提供者还可以为前端候选打分，但不负责为前端生成代码。

**[L1360–1369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1360-L1369)**　instantiate 对每个已加载提供者执行一次，可能收到空批次。非空成功必须覆盖全部输入。若明确报告 unresolved，须给出所有已知失败的唯一合法下标。任何失败都不能使用部分结果。

**[L1370–1402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1370-L1402)**　free_impls、free_module、free_error、destroy 分别回收目录、编译模块、错误和句柄。VTable 内 api_version 占开头，首个函数指针因对齐从偏移 16 起，七个指针总计让表长达到 72。

**[L1403–1435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1403-L1435)**　Instance 在偏移 0 放 handle，偏移 8 放整张表，偏移 80 放名字视图，共 96 字节。名字由提供者保活直到 destroy。失败创建的空实例不能调用。

**[L1436–1442](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1436-L1442)**　`TileIRCreateLinkageProviderFn` 是可空的 C 函数指针，按值传编译器支持版本，输出实例，直接返回状态。入口未提供结构化报错槽，所以失败时最先查三段版本和两端二进制来源。

</details>

<details>
<summary>按函数名查定义（34 项）</summary>

## 直接查定义

[`Default for TileIRStringView::default` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L106-L112) · [`Default for TileIRLPUnresolvedCall::default` L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L144-L150) · [`Default for TileIRLPUnresolvedCallsError::default` L173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L173-L179) · [`Default for TileIRLPError__bindgen_ty_1::default` L211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L211-L217) · [`Default for TileIRLPError::default` L231](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L231-L237) · [`Default for TileIRExecutionContext::default` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L267-L273) · [`Default for TileIRDim__bindgen_ty_1::default` L312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L312-L318) · [`Default for TileIRDim::default` L327](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L327-L333) · [`Default for TileIRDataType::default` L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L372-L378) · [`Default for TileIRForeignType::default` L415](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L415-L421) · [`Default for TileIRConstantArgumentTuple::default` L463](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L463-L469) · [`Default for TileIRConstantArgument__bindgen_ty_1::default` L511](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L511-L517) · [`Default for TileIRConstantArgument::default` L528](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L528-L534) · [`Default for TileIRConstantParameter::default` L568](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L568-L574) · [`Default for TileIRSymbolicExpressionTuple::default` L626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L626-L632) · [`Default for TileIRSymbolicExpressionBinary::default` L652](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L652-L658) · [`Default for TileIRSymbolicExpressionBuiltin::default` L678](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L678-L684) · [`Default for TileIRSymbolicExpression__bindgen_ty_1::default` L729](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L729-L735) · [`Default for TileIRSymbolicExpression::default` L747](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L747-L753) · [`Default for TileIRForeignDecl::default` L811](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L811-L817) · [`Default for TileIRLPCallsite::default` L857](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L857-L863) · [`Default for TileIRLPContextValue::default` L899](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L899-L905) · [`Default for TileIRLPCompilationContext::default` L935](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L935-L941) · [`Default for TileIRLPHint::default` L960](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L960-L966) · [`Default for TileIRLPProvideImplsRequest::default` L1003](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1003-L1009) · [`Default for TileIRForeignImpl::default` L1034](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1034-L1040) · [`Default for TileIRResolvedCall::default` L1081](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1081-L1087) · [`Default for TileIRLPFilterCandidate::default` L1130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1130-L1136) · [`Default for TileIRLPFilterAndRankRequest::default` L1166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1166-L1172) · [`Default for TileIRLPRankResult::default` L1203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1203-L1209) · [`Default for TileIRCodeBuffer::default` L1262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1262-L1268) · [`Default for TileIRResolvedCallSymbol::default` L1291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1291-L1297) · [`Default for TileIRForeignModule::default` L1326](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1326-L1332) · [`Default for TileIRLinkageProviderInstance::default` L1428](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1428-L1434)

</details>
