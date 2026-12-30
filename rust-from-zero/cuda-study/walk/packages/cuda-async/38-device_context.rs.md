# cuda-async · 谁共享 CUDA 上下文，谁能看见自定义内存池

[逐段目录](../../README.md) · [`cuda-async/src/device_context.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs) · 620 行 · 36 段 · 34 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

CUDA 设备可以跨线程共享，默认策略和池却查线程本地表。回调暂时取走表时，即便用同一条流再查，也可能看不到原来的池。　[L289–320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L289-L320)

<details>
<summary>逐段核对原文（36 段）</summary>

线程 A 在设备 0 注册池 P，线程 B 也在设备 0 工作。再把 A 已经排好流的 Future 交给 B 轮询。预测这三处各能看到哪个池时，要分清进程的设备表、线程的策略表和一次调度保存的 `ExecutionContext`。最后再试一次[同线程的嵌套查询](../../checks.md#async-pool)。

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L1-L18)**　模块说明划出三种寿命。每个设备的底层 `Context` 在进程内复用，选流策略与回收流按线程保存，编译缓存和同键编译合并交给下游 `cutile::tile_kernel`。同一线程可以管理不同设备，同一设备也可以被多个线程使用。

**[L19–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L19-L40)**　`Cell` 服务于线程本地状态，`Mutex + OnceLock` 服务于全进程表。默认设备号为 0，默认设备数 1 只会用于预留表容量。轮转池默认 4 条流，提供四个可独立排队的位置，同时也要为每个已初始化的线程、设备组合准备相应资源。

**[L41–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L41-L56)**　`FunctionKey: Hash` 的默认方法把 `DefaultHasher` 的 64 位结果格式化为十六进制，便于读日志和文件名。哈希可能碰撞，算法也未承诺跨 Rust 版本稳定。用它显示一个条目可以，找缓存时仍要拿完整键做相等判断。

**[L57–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L57-L81)**　`ValidParamType` 以枚举区分标量、指针和张量。三者都记元素类型名，指针另记可写性，张量另记 `Vec<i32>` 形状。类型名相同不保证种类一致。这里描述签名，还没有读取运行时实参，也没有把每个抽象参数拆成底层槽位。

**[L82–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L82-L91)**　`Validator` 把参数描述和 `launch_checks` 分开。后一列保存编译器移到启动前的[谓词](46-predicate.rs.md)，需要实际张量的尺寸才能判定。即使这一列为空，参数描述仍有意义。结构体本身只携带数据，检查要看消费它的代码。

**[L92–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L92-L101)**　`DEVICES` 里的 `OnceLock` 只初始化一张空表。`Mutex<HashMap<usize, Arc<Context>>>` 允许之后逐个设备加入。一次性初始化的是容器，每个设备的上下文可以等到首个请求才创建。

**[L102–117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L102-L117)**　`get_or_init_device` 在同一把锁内完成查找、创建和插入。命中时克隆 `Arc`，新建失败时 `?` 提前返回，不会留下一个失败条目。这样能阻止两个线程同时为同一序号建对象，代价是冷启动期间其他序号的查找也要等。锁中毒被映射为带设备号的错误。

**[L118–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L118-L131)**　`CompiledKernel` 把 `Module`、`Function` 和 `Validator` 三个 `Arc` 一起交给使用者。真正的键带有下游编译器的类型。若把按该键组织的表也搬进此处，公共运行时就得认识依赖它的编译层。对照[下游启动与缓存](../cutile/5347-tile_kernel.rs.md)。

**[L132–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L132-L146)**　`AsyncDeviceContext` 保存设备号、专用回收流、动态策略和可选池。`Option<Arc<MemPool>>` 区分显式注册与沿用默认分配路径，`None` 没有额外创建一只默认池。底层全局设备表与这些可配置项分开维护。

**[L147–159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L147-L159)**　`AsyncDeviceContexts` 用一只 `Cell<usize>` 保存默认设备，另一只 `Cell<Option<HashMap<…>>>` 保存整张表。`thread_local!` 给每个线程一份初始值。`None` 既可能表示还没建表，也可能表示表已暂时取走，这一点会影响闭包内再次查表。

**[L160–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L160-L183)**　`get_default_device` 直接读序号。`init_device_contexts` 面向想提前指定默认设备或容量的调用方。这里尚未枚举硬件，能读出一个默认序号，并不代表那个序号已经创建过上下文。

**[L184–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L184-L200)**　`Cell::take` 把现有表移出并在原处留下 `None`。若已有表，先 `set(Some(existing))` 再报重复初始化，否则一次无效调用就会丢掉所有活着的流、策略和池。仅在首次初始化时才改默认值并按 `num_devices` 预留容量，容量不限制后续设备号。

**[L201–206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L201-L206)**　默认初始化沿用线程当前的默认序号，再传常量 `DEFAULT_NUM_DEVICES`。先 `set_default_device(1)` 再触发惰性建表不会把序号改回 0。这里没有通过驱动确认是否存在第二块 GPU。

**[L207–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L207-L224)**　`new_device_context` 先取得共享设备，再单独请求一条回收流，传入的策略原样保存，池从 `None` 开始。它只返回新对象，没有注册到线程表内，也没有逐条核查自定义策略将来会选哪个设备的流。

**[L225–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L225-L237)**　`insert_device_context_once<T>` 先查重再调用 `FnOnce`。重复时不触发创建闭包，创建返回错误时 `insert` 尚未发生。因此既有项不会被覆写，失败的空位还能重试。泛型 `T` 让后面的测试可以用普通整数验证这两条性质。

**[L238–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L238-L259)**　`init_device` 接收一张可变表和已经装进 `Arc` 的策略，延迟到查重成功才构造上下文。示例标为 `ignore`，其中 `new(0, 8)` 与[实际构造签名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L46-L58)有出入。后者需要 `&Arc<Context>` 并返回 `Result`，不可把示例当成已编译的调用。

**[L260–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L260-L276)**　`init_with_default_policy` 把取设备、建立四条轮转流、再要一条回收流都放到创建闭包内。因而首次装入默认条目会请求五条流，回收流不参加轮转。失败时本次临时对象会被放下，已经进入进程设备表的 `Arc<Context>` 仍在。

**[L277–293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L277-L293)**　`MapLease` 在持有 `Cell` 引用的同时拥有取出的整张表。析构时用 `self.map.take()` 移回去，正常返回、`?` 短路和 panic 展开都经过同一收尾。它归还的是当前状态，闭包先前成功写入的修改不会自动回滚。

**[L294–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L294-L321)**　`with_context_map` 先取走表，空则调用默认初始化再取一次，随后把表交给守卫，以 `&mut` 运行 `f`。整个回调期间外面的 `Cell` 为空。如果回调再次通过这条路径查表，内层会临时建立另一张表。外层守卫归还时会覆盖内层放回的表，二者的条目不会合并。

**[L322–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L322-L333)**　`ensure_device_context` 按序号判断是否缺项，只在缺项时构造默认策略。已装好的自定义策略不会因普通查询被重置。设备创建、选流池创建的失败仍会沿 `?` 交回持有守卫的上层。

**[L334–359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L334-L359)**　`with_global_device_context` 与可变版本都在租出的表内确保条目存在，再把一个条目的引用交给回调。名字中虽有 `global`，回调看到的却是当前线程的 `AsyncDeviceContext`。若回调本身返回 `Result`，外层 `Ok(f(...))` 使调用方得到两层结果。

**[L360–375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L360-L375)**　`with_device_policy` 在表被取走期间借给调用者 `&Arc<dyn SchedulingPolicy>`。`global_policy` 则先克隆一个 `Arc` 返回。后者多一次引用计数，但之后调用 `schedule` 时原表已经归位，可以再次查询同一线程的池。

**[L376–396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L376-L396)**　`with_deallocator_stream` 通过线程表借回收流，入口标有 `unsafe`，没有在这里替使用者安排跨流等待。`with_device` 直接取得进程级 `Arc<Context>` 再调用闭包，无需建立线程策略。`with_cuda_context` 只是它的另一个导出名。

**[L397–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L397-L417)**　`set_default_device` 只写线程的序号格子。它不会立刻绑定驱动上下文、搬迁已排队的工作或清空其他设备的池。指定不存在的序号时，这里也不会同步报错，错误会推迟到实际获取该设备的路径。

**[L418–444](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L418-L444)**　池文档区分「注册在哪个线程」与「提交时带走了什么」。A 注册 P 后，B 自己发起的新操作不会继承这个注册。若 A 先构造了含 P 的[执行上下文](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L125-L148)，再把 Future 移到 B，保存的强引用仍可保活 P。前提是构造那一刻确实取到了 P。

**[L445–456](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L445-L456)**　`set_device_pool` 用 `pool.context().ordinal()` 和目标号比较，失败时不进入修改闭包。匹配后才把 `Some(pool)` 写进线程条目，覆盖旧注册。传给 `device_assert` 的 `format!` 会先求值，即使设备号相等也付出格式化成本。

**[L457–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L457-L478)**　`clear_device_pool` 写回 `None`，`get_device_pool` 克隆当前 `Option<Arc<_>>`。两者都走惰性创建条目的路径，所以查询或清除本身也可能返回设备错误。清空注册不会收回已被旧执行上下文克隆的池。

**[L479–489](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L479-L489)**　`pool_for_stream` 按实际流的设备号查池，把查找错误降为 `None`，接着展开可选值并检验[上下文相等](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L154-L161)。相等比较涉及设备、底层上下文句柄和序号。即使序号匹配，另一个上下文的池也不能直接用。调用方只见 `None` 时，无法从中区分未注册、查询失败和不匹配。

**[L490–503](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L490-L503)**　`with_default_device_policy` 在仍持有表时调用 `f`。比较[先选流，返回后再建上下文](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1795-L1808)与[回调内直接调度](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L774-L782)。后者通过 [`schedule`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L366-L376) 再次进入 `pool_for_stream`，可能看不到外层表的自定义池。用同一条流做[三次读数](../../checks.md#async-pool)，可把选流变化排除掉。

**[L504–513](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L504-L513)**　文件装载在 `with_device` 内调用底层同名方法，内层 `?` 转换驱动错误，闭包外的 `?` 解开取设备的结果。返回的是持有模块的 `Arc`，这一层没有建立按文件名索引的缓存。

**[L514–534](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L514-L534)**　内存入口要求 `image` 是完整、格式正确的 cubin。切片长度描述主机能读的字节，驱动却会沿映像内部偏移取数。`unsafe` 在两层入口之间传递这项前提，不能凭 `&[u8]` 的类型就判定任意文件内容都合格。

**[L535–542](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L535-L542)**　文本 PTX 走 `load_module_from_ptx_src`，让驱动对源码做 JIT。它与前两条路径都复用同一设备选择机制，输入的格式约束各异。拿到一串 PTX 文本时可以直接走该入口，无需把它伪装成 cubin 字节。

**[L543–565](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L543-L565)**　测试把线程本地状态也纳入夹具。检查函数暂时取出表、观察 `is_some` 再放回，避免检查本身破坏被测条件。`on_fresh_thread` 每次启动并等待新线程，隔离前一用例的默认设备和初始化状态。

**[L566–587](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L566-L587)**　第一个用例预放键 3，给重复注册传一个一旦执行就 panic 的创建闭包，同时核对错误设备号和旧值。第二个让键 7 的创建先失败，确认表仍空，再用同一键成功插入 42。二者分别检验查重顺序和失败后的可重试性。

**[L588–604](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L588-L604)**　重复初始化的回归在新线程上先成功一次，再断言第二次返回 `Context` 错误，并再次检查表存在。只验证返回错误会放过旧实现中「报错时顺便把表丢掉」的问题。此测试没有往表里装真实的流或池。

**[L605–620](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L605-L620)**　以 9999 为不可创建的设备序号，测试只读和可变两条失败路径，每次失败后立即查看表是否仍在。它覆盖了守卫在提前返回时的收尾。若要验证保存的具体资源身份，可对照[带真实池的两个回归](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/pool_allocation.rs#L497-L543)与[嵌套查询实验](../../checks.md#async-pool)。

</details>

<details>
<summary>按函数名查定义（34 项）</summary>

## 直接查定义

[`FunctionKey::display_hash` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L49-L54) · [`devices` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L98-L100) · [`get_or_init_device` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L106-L116) · [`get_default_device` L164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L164-L166) · [`init_device_contexts` L179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L179-L199) · [`init_device_contexts_default` L201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L201-L205) · [`new_device_context` L211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L211-L223) · [`insert_device_context_once` L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L226-L236) · [`init_device` L252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L252-L258) · [`init_with_default_policy` L260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L260-L275) · [`Drop for MapLease<'_>::drop` L289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L289-L291) · [`with_context_map` L297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L297-L320) · [`ensure_device_context` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L324-L332) · [`with_global_device_context` L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L334-L345) · [`with_global_device_context_mut` L347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L347-L358) · [`with_device_policy` L361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L361-L366) · [`global_policy` L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L372-L374) · [`with_deallocator_stream` L376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L376-L383) · [`with_device` L389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L389-L395) · [`set_default_device` L412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L412-L416) · [`set_device_pool` L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L445-L455) · [`clear_device_pool` L464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L464-L468) · [`get_device_pool` L475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L475-L477) · [`pool_for_stream` L483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L483-L488) · [`with_default_device_policy` L496](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L496-L502) · [`load_module_from_file` L507](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L507-L512) · [`load_module_from_bytes` L524](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L524-L533) · [`load_module_from_ptx` L536](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L536-L541) · [`context_map_tests::context_map_is_initialized` L553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L553-L560) · [`context_map_tests::on_fresh_thread` L562](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L562-L564) · [`context_map_tests::duplicate_device_registration_preserves_entry` L567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L567-L575) · [`context_map_tests::failed_device_registration_does_not_insert` L578](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L578-L586) · [`context_map_tests::rejected_reinit_preserves_context_map` L592](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L592-L603) · [`context_map_tests::failed_lookup_preserves_context_map` L608](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L608-L619)

</details>
