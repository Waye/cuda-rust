# IR 精读｜一个指针、一次比较交换、一段计时，最后各留下什么？

[traced_vecadd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/src/main.rs#L22-L41) 的第 26 行拿到一个 `compute`，第 32 行又把它交还给追踪系统。假设接口让调用者在两端手填同一个数字，便能省去这种令牌类型。为什么这里要让编译器接手？看似简单的数字背后有三个不同的决定。起点和终点应该如何配对，由程序结构决定。编号取决于整个模块有哪些事件。真正写入哪种记录，还取决于设备架构。

这也是阅读 `cuda-oxide` 中间表示（IR）的一条线索。每看到一次 lowering，就问两个问题。**此刻已经知道什么？再往后，哪条信息就找不回来了？** 下文以提交 `b6464743` 为准，测试用例用来说明预期行为，未在本次阅读中重新运行。

## 01 / 指针往后移三个单位，三个什么？

给一个指向 `i32` 的指针加 3，常规位移是 12 字节。若输入来自一条静态对象的重定位记录，其中的 3 已经是字节数，再乘四就错了。这两种情况最终都能表示成 LLVM 的 `getelementptr`（GEP），其差别在计算时采用的元素类型。

先看 [MirPtrType::get_with_kind](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L333-L350)。它同时记录目标类型、可变性、地址空间和 Rust 指针种类。这四项分别决定如何计算步长、能否保留原可变属性、指向哪片存储、先前是否具有某类引用语义。[静态地址导入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L314-L356) 遇到内部偏移时先在原地址空间把指针转成指向 `u8` 的指针，再给它字节偏移。零偏移且目标类型吻合时才走直接路径。

[MirPtrOffsetOp 的验证](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L976-L1015) 规定输入与输出的目标类型、地址空间和可变位必须一致。于是 [convert_ptr_offset](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L264-L314) 即使面对已经转换过的输入，也可以从操作自身尚未被替换的**结果类型**取出元素类型。这是个微妙的顺序依赖。一个仅改变来源分类的 `mir.cast` 可能早已被直接转发，沿输入反查旧类型的记录就会断掉。若无依据地退回 `i8`，第一种情况便从 12 字节悄悄变成 3 字节。

还有两项承诺得分开看。

- [指针种类规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L246-L273) 允许普通重写保持原分类，或把信息降为 `Erased`。它不允许靠一次表示转换把裸指针变成唯一引用。即便识别出 `UniqueRef`，源码也要求单独审查具体边界后才能推导 LLVM 别名属性。[模块检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/verification.rs#L25-L44) 还阻止普通常量直接构造含指针的值。
- [界内标记](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L937-L949) 缺省为真，但 [允许回绕的 arith_offset](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L371-L385) 会显式将它关闭。[两组测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/access.rs#L426-L475) 一组检查 GEP 的元素是 32 位且带 `inbounds`，另一组要求标记为空。允许进行这样的地址计算，并不自动赋予越界解引用的权利。

**设计推断**是能在带类型的操作上检查的约束，应在擦除前检查。再看 [一次加载的提升](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L667-L703)，普通局部槽可替换为到达该点的 SSA 值，带 `volatile` 的访问必须留下。这里删掉的是访存动作，能否删除取决于动作本身是否可观察。

## 02 / 为什么一次比较交换会出现两个“成功位”？

找 [core 原子操作的导入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L1776-L1828)。Rust 内部的比较交换需要返回 `(旧值, 是否成功)`。导入器创建 `NvvmAtomicCmpxchgOp`，让它只返回旧值，再用 `MirEqOp` 比较旧值与期望值，最后按 rustc 目标布局重新组装元组。这里的 GPU 操作可以直接和 MIR 比较、元组构造共处一个基本块。所谓方言，是一组有自己类型、操作和检查规则的词汇。

| 阅读位置 | 仍然可见的语义 | 下一层做的选择 |
| --- | --- | --- |
| [dialect-nvvm 的 CAS 校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L751-L790) | 旧值类型、期望值、新值、成功和失败顺序、同步作用域 | 类型必须兼容，失败只读，拒绝 `Release` 或 `AcqRel` 的失败顺序 |
| [mir-lower 的存储分流](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L349-L425) | 地址究竟在私有还是共享可见的存储中 | 已知地址空间直接选路径，泛型地址要查询 `isspacep.local`，拆块后合并结果 |
| [两条实际生成路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L717-L756) | 对外都返回旧值 | 线程私有路径用加载、比较、选择和写回，非私有路径生成 LLVM `cmpxchg`，提取第零项 |

LLVM `cmpxchg` 自己也有成功位，但这里取出的只有旧值。外层早已有一条产生布尔值的 MIR 比较。**推断**是让每条实现路径都只交付旧值，可以让私有路径和后面的标量 PTX 共用一种接口。代价是中间表示可能出现冗余，不能凭源码断定最终机器码中还会重复比较。

### 两个都叫 NVVM 的库在处理不同问题

`dialect-nvvm` 描述 GPU 操作，`nvvm-transforms` 则在 [需要输出 NVVM IR 的分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L603-L639) 调整已经降到 LLVM 方言的模块。[分派函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L25-L49) 先处理非泛型指针返回，再按目标选择现代位操作修正或旧版 LLVM 7 兼容流程。不能把后者的限制推到所有直接生成 PTX 的构建上。

取一个 32 位 CAS，成功顺序为 `Release`，失败顺序为 `Acquire`。旧版分支的 [改写依据](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L877-L891) 是后端可能接受有顺序的操作，却生成缺失顺序的指令。PTX 的单条 CAS 只能写一个顺序，因此 [合并函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L650-L685) 选 `AcqRel`。若任一侧要求 `SeqCst`，生成器会在同一作用域先放 `fence.sc`，再发 `acquire` CAS。这样可能加强某一条路径的约束，换来两条路径都不会被削弱。

这个替代有明确边界。[验证器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L943-L978) 对需要该改写的目标要求至少 `sm_70`，还要确认聚合值 [只有一个提取旧值的使用点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L688-L717)。满足后才 [用 PTX 返回的标量替换提取结果](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L991-L1020)。若有人新增一个读取 LLVM 成功位的用户，就不能照搬现有替换。最好的复习材料是 [5 × 3 种顺序组合表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L3939-L3993)，它还横跨两种位宽和三种作用域。

## 03 / IKET 接到了哪里？

IKET 是内核内事件追踪。先数 [示例中的四个位置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/src/main.rs#L22-L41)，进入标记、计算起点、计算终点、带索引的完成标记。它们只有三个独立名字，终点沿用起点身份。下面三步都在当前源码中有实际调用路径。

### 让一个零大小值在控制流里有意义

[range_start!](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/iket.rs#L123-L169) 在展开点声明局部描述符类型，返回只带 `PhantomData` 的 `RangeToken<R>`。这个值没有运行时数据，类型仍能区分起点。[导入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/iket.rs#L205-L237) 把标记翻译为专用操作，同时在两个端点保存静态键。方言分别核对 [起点的结果类型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L132-L145) 和 [终点的首个操作数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/ops.rs#L324-L334)。

局部形状正确还不能说明配对正确。[物化阶段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L217-L250) 优先检查静态键和两端载荷类型。没有键时，[沿 SSA 逆向追踪](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L361-L405) 会穿过块参数，检查每条传入边。假如一个合流值可以来自两个不同名字的范围，编译器会拒绝猜测。这样的检查覆盖静态身份，不能单凭它断言每条动态路径上的事件一定成对。

### 编号和长名字遵守不同限制

[模块规划](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/plan.rs#L51-L99) 先用有序集合去重。[兼容配置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/method.rs#L44-L95) 决定自动模式下至多 30 个独立名字采用 NativeDump，第 31 个名字会把整份模块切到扩展格式，后者最多容纳 4,031 个用户名字。循环里执行一百万次同一个标记，仍然只占一个名字。

另一个限制恰好也涉及 31。[名称编码器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/event_name.rs#L47-L77) 的内联字段有 32 字节，含末尾零。超过 31 个 UTF-8 字节时写入哈希占位符，完整名字仍作为 [元数据对象](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/metadata.rs#L69-L104) 输出。[代码生成器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L635-L656) 会把这些对象标记为保留的设备全局量。因此示例中的超长标记不必触发扩展格式。

### 只在目标确定后生成 PTX

[主流程](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L268-L298) 先处理关闭选项。在仍有标记且只有设备提示时，编译器会提前固定目标，防止后面选出的架构与占位指令不一致。启用插桩时 [不支持保留完整变量的调试模式](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L333-L339)，实际 [物化调用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L387-L394) 在准备阶段之后。

以 `sm_120` 为例，[物理布局](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/physical.rs#L59-L83) 使用 CTA 本地地址，不读集群排名。带 32 位载荷的 [模板](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/physical.rs#L96-L110) 用活跃掩码选出执行存储的线程，因此不应期待所有 lane 各留一个索引。[插入指令](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L414-L437) 时保留副作用和收敛属性，清理时再 [倒序删除块参数与对应的前驱实参](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L548-L581)。此时范围身份已经落到编号和元数据上，令牌才可以消失。

**接入边界**可从两处独立核对。[集成测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L1051-L1064) 要求物化后的模块能继续降到 LLVM。[示例的宿主断言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/src/main.rs#L71-L79) 只验证向量结果。实际采集和生成 Perfetto 时间线仍由 [外部 run-iket](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/iket_trace/README.md#L27-L46) 负责。一次普通启动成功，无法替代对采集结果的核验。

## 04 / IR 消失后，什么还必须留下？

编译完成后还有链接器和模块加载器。此时内核、导出设备函数和库内辅助函数的角色要靠 [共享符号规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L420-L473) 传递。看 [收集器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1378-L1404)，有内核时，普通辅助函数随调用图进入，外部可调用的导出函数则自己成为根。只检查末段前缀可以排除嵌套闭包。

还有一类符号决定整份设备产物会不会被链接器丢掉。[宏生成的引用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L946-L969) 和 [后端写入的定义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1117-L1147) 在启用目标级选择时共用 [v2 锚点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L367-L394)，把 crate 名和可选二进制名加入包名、版本。若同包库与示例可以互相满足引用，链接即使成功，也可能保留了错误的设备产物。**设计推断**是判断一条信息何时可以丢弃，应先找出最后一个会用到它的组件。对指针步长而言是 GEP 构造器，对设备产物身份而言则可能是链接器。

---

[对照本章的 90 条源码批注](../annotations/ir.md) · [全部章节](README.md)
