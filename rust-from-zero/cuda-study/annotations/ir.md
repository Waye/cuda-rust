# 中间表示与转换 · 源码批注

[回到正文](../atlas/ir.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs`

- [`materialize` · L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L96-L271)　先做模块级编号和声明收集，随后解析每处事件并插入物理指令，最后清除令牌并发出元数据。该函数串联了语义层与具体 ABI。

- [`resolve_range_name` · L361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L361-L406)　缺少静态键时逆向遍历块参数的所有传入边，以已访问集合截断循环。终点必须能归结为唯一的静态范围名。

- [`insert_physical_site` · L408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L408-L438)　为载荷匹配寄存器约束，附加内存影响并保留位置。产生令牌的起点要等所有消费者清理完才能删掉。

- [`erase_token_plumbing` · L548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L548-L583)　倒序移除块参数和所有对应前驱实参，避免删除后其余参数位置错位。若令牌仍有其他用途则拒绝完成清理。

## `cuda-oxide/crates/dialect-iket/src/ops.rs`

- [`verify_name_and_payload` · L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L89-L106)　检查名称存在、非空且不含 NUL。这里允许长名，具体元数据字段长度留给输出格式处理。

- [`verify_payload_operands` · L108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L108-L130)　用令牌数加可选载荷数核对操作数个数。这个局部检查无法判断一对端点选用的载荷种类是否相同。

- [`verify_range_token_result` · L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L132-L148)　强制令牌生产者只返回一个专用类型，便于后续跨分支追踪来源和集中清理。

- [`Verify for IketRangeStartOp::verify` · L235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L235-L238)　起点同时承担事件声明与令牌定义，因此组合名称、载荷和专用结果类型三项检查。

- [`Verify for IketRangeEndOp::verify` · L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L324-L334)　要求终点首个操作数为范围令牌。跨块配对仍需后续在全模块语境恢复具体名称。

## `cuda-oxide/crates/dialect-mir/src/ops/memory.rs`

- [`PromotableAllocationInterface for MirAllocaOp::default_value` · L138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L138-L152)　尚无定义的分配槽以同类型 mir.undef 初始化，提升到 SSA 时不会无依据地把未初始化值指定为零。

- [`Verify for MirStoreOp::verify` · L285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L285-L306)　在目标仍是有元素类型的 MIR 指针时检查写入值与元素严格同型，及早暴露错误的存储视图。

- [`PromotableOpInterface for MirStoreOp::promotion_kind` · L311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L311-L321)　仅将直接命中当前分配槽且非 volatile 的存储认作可提升定义。间接使用或要求保留真实写入时停止提升。

- [`Verify for MirLoadOp::verify` · L643](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L643-L664)　将加载结果类型与原指针目标类型核对。等到 LLVM 只保留地址空间，再恢复这种检查就需要额外类型记录。

- [`PromotableOpInterface for MirLoadOp::promotion_kind` · L669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L669-L679)　即使地址恰好是候选槽，volatile 读取也不能被替换为前一次写入的值，因为真实访问本身具有可观察性。

- [`PromotableOpInterface for MirLoadOp::promote` · L681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L681-L704)　用到达当前点的 SSA 定义替换加载，并尝试在原操作位置留下调试值。即使定义来自块参数，也保留源位置。

- [`MirPtrOffsetOp::is_inbounds` · L941](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L941-L950)　缺少 inbounds 属性时默认采用普通界内偏移契约。生成允许回绕的偏移时必须显式覆盖，否则会向后端传递过强承诺。

- [`Verify for MirPtrOffsetOp::verify` · L954](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L954-L1018)　偏移可改变地址数值，却不能任意改变目标元素、可变性或地址空间，指针来源只能保持或按通用规则弱化。

- [`encode_device_global_key` · L1169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L1169-L1171)　内部全局对象键含类别前缀和载荷字节数。符号本身出现标点也能正确解析，不会与编译器生成的另一类对象混用。

- [`encode_exported_rust_static_global_key` · L1190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L1190-L1192)　将用户显式命名的静态量划入独立域，后续生成普通设备全局变量时能够保留宿主按名称查询的链接名。

- [`decode_device_global_key` · L1199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L1199-L1203)　解码时核对长度前缀和真实字节数，不完整或格式错误的键直接返回空值，避免解析出错误的静态量名。

## `cuda-oxide/crates/dialect-mir/src/types.rs`

- [`MirPointerKind::from_reference_mutability` · L223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L223-L229)　将来源为 Rust 引用的可变位映射成共享或唯一引用，与原始指针的分类分开，保留后续审查需要的来源信息。

- [`MirPointerKind::from_raw_mutability` · L232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L232-L238)　只用裸指针的可变位区分 RawMut 与 RawConst。即使允许写入，也不因此赋予独占借用语义。

- [`MirPointerKind::is_unique_reference` · L251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L251-L253)　查询是否源自 &mut T 只回答来源问题，不能直接授权在所有 LLVM 调用边界添加 noalias。

- [`MirPointerKind::can_retype_generically_to` · L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L261-L263)　仅允许保持当前指针种类或降为 Erased。普通表示转换无法把已经遗忘的信息还原成强引用保证。

- [`MirPointerKind::expected_mutability` · L268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L268-L274)　对具体种类规定相应的可变位，内部擦除指针则保留自由度，因为一个可写存储槽未必对应 Rust 的可变引用。

- [`MirPtrType::get_with_kind` · L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L334-L350)　指针类型同时携带目标类型、可变性、地址空间与来源种类。哪些操作必须保留哪一项，由各自验证器进一步约束。

- [`pointer_carriers_in_type` · L2104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L2104-L2156)　穿透数组、元组、结构体、联合和枚举寻找指针字段，并将 DisjointSlice 视为可写裸指针载体。借助已访问集合避免递归重复。

## `cuda-oxide/crates/dialect-mir/src/verification.rs`

- [`verify_pointer_kind_producers` · L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/verification.rs#L25-L45)　递归遍历区域，阻止通用 builtin.constant 直接生成含 MIR 指针的类型。构造地址必须经过能够检查其来源的操作。

## `cuda-oxide/crates/dialect-nvvm/src/ops/asm.rs`

- [`InlinePtxOp::build` · L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/asm.rs#L52-L75)　把 PTX 模板、寄存器约束、副作用与收敛属性分开记录。即使汇编没有返回值，优化器仍需知道它影响执行。

- [`Verify for InlinePtxOp::verify` · L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/asm.rs#L104-L172)　核对输出约束数与结果数，并要求含指针结果有 InlineAsm 来源授权。模板文字合法不代表类型和来源一定自洽。

## `cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs`

- [`verify_atomic_pointer` · L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L166-L178)　此阶段 GPU 原子操作的地址仍是 MirPtrType。专用操作与 Rust 类型可以共处，后续才选择 LLVM 地址表示。

- [`verify_rmw_kind` · L192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L192-L210)　将有符号和无符号最值与对应整数类型配对，并把浮点加法单独检查。相同位宽不足以决定比较语义。

- [`Verify for NvvmAtomicLoadOp::verify` · L268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L268-L291)　原子加载要求一个地址、一个结果和显式作用域，允许 Relaxed、Acquire 或 SeqCst，拒绝只对写入有意义的释放语义。

- [`Verify for NvvmAtomicStoreOp::verify` · L380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L380-L408)　原子存储按值在前、地址在后的顺序验证，并限定为 Relaxed、Release 或 SeqCst，避免把加载的顺序规则套给写入。

- [`Verify for NvvmAtomicRmwOp::verify` · L596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L596-L629)　校验读改写的旧值结果与操作数同型，同时要求指定运算、内存顺序、作用域，避免降低时猜测默认语义。

- [`Verify for NvvmAtomicCmpxchgOp::verify` · L751](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L751-L791)　要求比较值、新值和旧值同型，且失败路径不能 Release 或 AcqRel。比较失败只执行读取，不能承诺一次释放写。

- [`NvvmAtomicOpInterface for NvvmAtomicCmpxchgOp::ordering` · L797](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L797-L799)　通用原子接口只返回成功顺序。处理 CAS 的转换必须另取失败顺序，才能保留失败分支的获取语义。

## `cuda-oxide/crates/iket-lower/src/event_name.rs`

- [`encode_event_name` · L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/event_name.rs#L47-L78)　固定字段内还要容纳字符串终止符。超过字节预算时改存哈希占位符，并另存全名和独立的设备符号。

- [`EventNameTable::insert` · L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/event_name.rs#L95-L109)　哈希相同仍核对完整名称，只有原名一致才允许复用条目，防止两个事件意外共享同一份字符串元数据。

## `cuda-oxide/crates/iket-lower/src/metadata.rs`

- [`encode_metadata_objects` · L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/metadata.rs#L64-L124)　为方法、事件、范围和全名输出带对齐要求的对象。重用符号时会逐项比较字节与对齐，拒绝不一致的元数据。

## `cuda-oxide/crates/iket-lower/src/method.rs`

- [`select_instrument_method` · L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/method.rs#L65-L97)　自动模式根据唯一名称数量在两种记录格式间选择。显式指定原生模式时超出三十个名称直接报错，避免静默改变格式。

## `cuda-oxide/crates/iket-lower/src/physical.rs`

- [`placeholder_config` · L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/physical.rs#L59-L83)　按架构族选择共享内存偏移与寻址方式，sm_120 族使用 CTA 本地地址，缺少可用目标则不能生成占位指令。

- [`build_placeholder_ptx` · L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/physical.rs#L86-L149)　把记录方式和载荷宽度组合成 PTX 模板。带载荷的分支用活跃掩码选出执行存储的线程，不能据此期望每个 lane 各有一条记录。

## `cuda-oxide/crates/iket-lower/src/plan.rs`

- [`plan_instrumentation` · L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/plan.rs#L51-L71)　以有序集合对模块内名称去重，先选择整份模块共用的记录方法，再编码名字，避免重复执行位置挤占编号预算。

- [`named_event` · L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/plan.rs#L90-L100)　只有标记、令牌范围起点与入栈指令贡献新名字，终点复用起点身份，出栈指令使用保留编号。

## `cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs`

- [`translate_static_global_pointer` · L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L227-L261)　rustc 的静态重定位偏移按字节计数，先在原物理地址空间转换为 u8 指针再计算，避免按静态对象大小重复缩放。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs`

- [`emit_core_atomic_cmpxchg` · L1712](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L1712-L1843)　对 core 原子比较交换，GPU 操作只返回旧值，再用 MIR 比较恢复成功位并按照 rustc 目标类型重组元组。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/iket.rs`

- [`Marker::from_path` · L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/iket.rs#L43-L56)　按完整设备函数路径识别编译标记，防止其他模块中同名函数被误翻译为跟踪操作。

- [`try_dispatch` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/iket.rs#L82-L265)　按标记种类解出名称、类型实参、令牌与实际载荷。区间端点同时保存静态描述符键，起点有值返回时接回 MIR 控制流。

- [`literal_event_name` · L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/iket.rs#L267-L280)　事件名必须能从 MIR 常量取出并按 UTF-8 解码，设备运行时拼接的字符串无法参与编译期全模块编号。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs`

- [`emit_arith_offset` · L307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L307-L400)　将允许回绕的 arith_offset 导入为同类型的 mir.ptr_offset 并显式关闭 inbounds。偏移的许可范围与解引用是否合法是两件事。

## `cuda-oxide/crates/mir-lower/src/convert/intrinsics/asm.rs`

- [`convert_inline_ptx` · L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/asm.rs#L21-L144)　无返回值时保留位置并直接生成 void 汇编，多结果时组装 LLVM 结构体再逐项提取。副作用与收敛性跨越转换边界保留。

## `cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs`

- [`map_scope` · L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L92-L98)　将设备、块和系统作用域分别编码为两个 LLVM 命名作用域与系统作用域，供后续按目标映射成 gpu、cta、sys。

- [`map_ordering` · L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L100-L108)　把 Relaxed 译为 LLVM 的 Monotonic，其余顺序逐项对应。放宽次序不等于允许把原子读写改成普通访存。

- [`lower_for_storage` · L337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L337-L426)　地址空间已知时静态选择路径，泛型地址则查询是否位于线程本地，拆成两个基本块并在后继用块参数合并结果。

- [`convert_atomic_rmw` · L646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L646-L698)　对非私有读改写使用 Monotonic 原子核心，按原顺序在前后插入相应栅栏。单看中间一条 LLVM 原子会误读顺序。

- [`convert_atomic_cmpxchg` · L704](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L704-L757)　私有路径用加载、比较、选择和回写，其他路径生成 LLVM cmpxchg 并只提取旧值。两条路径对外保持同一个标量结果。

## `cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs`

- [`convert_ref` · L225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L225-L262)　对原值取引用时构造临时槽并写入原值，分配与存储都沿用 ABI 对齐，防止高对齐类型落到对齐不足的地址。

- [`convert_ptr_offset` · L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L272-L316)　从仍是 MIR 类型的操作结果取元素大小。仅改变指针种类的转换可能已被消去，追查输入历史未必能恢复正确步长。

## `cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/access.rs`

- [`convert_wrapping_ptr_offset_lowers_to_non_inbounds_gep` · L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/access.rs#L445-L475)　以显式关闭界内标志的 MIR 操作为输入，检查 LLVM GEP 保持无 inbounds，防止优化前提在转换时被偷偷加强。

## `cuda-oxide/crates/nvvm-transforms/src/legalize.rs`

- [`legalize_for_legacy_nvvm` · L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L60-L152)　在旧版兼容阶段先检查整份输入并收集待改写的原子操作，再修改指令。避免后面的非法作用域使前面一半操作已改写。

- [`legalize_pointer_returns` · L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L244-L285)　先检查待修改函数是否被取址，若存在就拒绝。只改直接调用与函数签名无法同步修复所有间接调用者。

- [`retype_pointer_return` · L340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L340-L375)　将函数返回类型改为泛型指针，在每条返回指令之前插入地址空间转换，让函数内部沿用原有存储类型。

- [`cast_call_result_back` · L379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L379-L413)　重建直接调用并保留属性与位置，再把泛型结果转回调用者期待的地址空间，使签名兼容改动局限在调用边界。

- [`valid_cmpxchg_ordering_pair` · L650](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L650-L660)　比较失败只允许单调、获取和顺序一致三种读取顺序，允许其强度超过成功路径，后续再求两者共同要求。

- [`combined_cmpxchg_ordering` · L662](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L662-L673)　单条 PTX CAS 只能表达一个顺序，因此将 Release 成功与 Acquire 失败合为 AcqRel。任一路要求 SeqCst 都不能忽略。

- [`cmpxchg_ptx_semantics` · L675](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L675-L686)　PTX 原子没有直接的 SeqCst 修饰符，返回获取语义和额外栅栏标志，由生成代码在同一作用域插入前置栅栏。

- [`find_cmpxchg_old_value_extract` · L688](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L688-L718)　只接受聚合结果具有唯一且同旧值类型的 extractvalue 用户。若另有消费者，直接用标量 PTX 结果替换就会丢信息。

- [`rewrite_scalar_atomic_rmw` · L835](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L835-L875)　对需要显式作用域的整数读改写输出内联 PTX。原子减法用固定宽度的二补数取负再原子加，避免拆成可交错的读写。

- [`validate_scalar_cmpxchg` · L885](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L885-L980)　根据值类型、作用域及合并顺序决定是否改写 CAS。需要带语义的 PTX 时拒绝低于 sm_70 的目标。

- [`rewrite_scalar_cmpxchg_with_ptx` · L982](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L982-L1021)　使用包含作用域和合并顺序的 PTX CAS 直接产出旧值，替换对 LLVM 聚合结果的提取，并移除已无用途的旧操作。

- [`rewrite_fneg` · L1307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L1307-L1329)　用等宽整数按位异或符号位实现浮点取负。普通的零减法难以保留带符号零和 NaN 的位级语义。

- [`tests::legacy_cmpxchg_covers_every_rust_ordering_pair_without_weakening_failure` · L3939](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L3939-L4027)　穷举五种成功、三种失败顺序，配合两种位宽和三种作用域，检查旧版转换是否保留了失败读取的顺序要求。

## `cuda-oxide/crates/nvvm-transforms/src/lib.rs`

- [`legalize_for_nvvm` · L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L38-L49)　旧版和现代 NVVM 输入都先处理非泛型指针返回，再分别运行完整旧版兼容转换或位操作宽度调整。

## `cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs`

- [`kernel_symbol` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L249-L251)　内核角色和协议版本由统一前缀表达，宏生成的函数进入 rustc 后仍能被收集器认出。调用者负责提供基础名。

- [`device_symbol` · L262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L262-L264)　普通设备函数和启动入口共享命名协议，但前缀不同。收集器可对辅助函数只遍历从入口可达的部分。

- [`device_export_symbol` · L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L275-L277)　显式导出函数有独立的名字前缀，即便模块内部没有调用者，也能把它保留为外部可达的设备代码根。

- [`device_extern_symbol` · L288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L288-L290)　标记外部提供的设备符号，配合互斥的前缀匹配规则，防止把一份外部声明当成本地定义收集。

- [`ptx_merge_required_marker` · L330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L330-L334)　为具体泛型内核构造需要 PTX 合并的标记。使用清理后的基础名，让标记能作为链接符号穿过编译边界。

- [`kernel_reference_param_validity_key` · L337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L337-L339)　按物理参数编号生成引用有效性属性名，让参数扁平化后的元数据仍然有明确归属。

- [`artifact_anchor_symbol` · L359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L359-L365)　旧版锚点只包含包名与版本，能区分同依赖的不同版本，却无法单凭它区分一个包的多个构建目标。

- [`artifact_anchor_symbol_v2` · L373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L373-L394)　在包身份之外编码 crate 名与可选二进制名。宿主引用与产物定义按同一规则选中各自目标，降低链接到同包另一份产物的风险。

- [`push_symbol_sanitized` · L398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L398-L403)　把非 ASCII 标识符字符映射成下划线以满足符号规则。这是有损转换，不能从生成名无歧义地还原原文。

- [`is_kernel_symbol` · L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L420-L422)　在整个路径里寻找当前或旧版前缀，适合宽松识别。若要判断最终路径片段本身是否入口，需另用更窄的谓词。

- [`is_current_kernel_symbol` · L425](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L425-L429)　只检查最后一个路径片段的起始位置，避免嵌套在内核下的闭包凭借父级名字成为当前协议的入口。

- [`is_legacy_kernel_symbol` · L432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L432-L437)　检查旧前缀还显式排除当前协议，阻止带有相同历史子串的新版符号被重复归类。

- [`is_exported_device_symbol` · L469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L469-L473)　导出判断限定在末段，收集外部调用根时不会把导出函数内部的辅助函数也提升为公开符号。

- [`kernel_base_name` · L573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L573-L580)　优先去掉当前内核前缀，未命中再回退到旧版。不同生成协议进入后续流程时可以复用同一基础名。

## `cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/src/main.rs`

- [`kernels::traced_vecadd` · L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/src/main.rs#L23-L41)　开始和结束包围计算路径，最后再发一个带 u32 载荷的长名标记。四处静态标注只引入三个独立名字。

- [`main` · L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/src/main.rs#L44-L79)　宿主读回向量并验证算术结果。这个检查能发现插桩破坏了计算，无法证明外部分析器已正确解码事件。
