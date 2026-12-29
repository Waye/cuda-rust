# 主机资源与异步 · 源码批注

[回到正文](../atlas/host.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-async/src/cuda_graph.rs`

- [`GraphExecHandle::adopt_capture` · L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165)　按底层存储身份去重，只要某个节点写入就保留写权限描述。回放时同一存储只需一份租约，同时不会遗漏写冲突。

- [`capture_on` · L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L189-L235)　无论记录返回错误还是发生可展开的 panic 都会尝试结束捕获并清理图句柄。末尾同步等待的是图上传，已记录的计算还没运行。

- [`CudaGraph<T>::capture` · L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L261-L274)　在专用捕获上下文执行一次操作描述，将记录资源交给图持有。主机句柄可以返回，设备结果要等重放完成。

- [`CudaGraph<T>::take_output` · L285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L285-L287)　通过 Option::take 最多取走一次捕获时产生的结果句柄。其地址和形状已可用，读取计算值仍需等待回放。

- [`CudaGraph<T>::update` · L338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L338-L354)　把输入更新排到图的流上，连同执行上下文加入待处理集合。回放若选不同流，还需解决输入更新与读取之间的顺序。

- [`DeviceOp for GraphLaunch::execute` · L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433)　回放时核验上下文，保留图并为捕获的每块存储重新申请访问，最后才提交 cuGraphLaunch。跨流冲突得以在执行前报告。

## `cuda-async/src/device_box.rs`

- [`DeviceBox<[T]>::from_buffer` · L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L123-L132)　把 DeviceBuffer 的地址、长度、访问模式和原存储一并转交给 DeviceBox。只转交裸指针会失去共享的访问记录。

- [`DeviceBox<[T]>::into_buffer` · L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L135-L140)　消耗 DeviceBox 后基于同一存储恢复有类型的缓冲。通过所有权转移避免额外显存复制，也避免留下两个独立的可写宿主句柄。

## `cuda-async/src/device_context.rs`

- [`get_or_init_device` · L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L106-L116)　把设备序号映射到进程共享的 Arc<Context>，允许不同线程取得同一上下文创建的模块。初始化时持有全局表锁会串行化首次创建。

- [`insert_device_context_once` · L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L226-L236)　先拒绝重复键，再调用创建闭包，成功后才插入。这样即使重复注册报错，也不会误替换仍在工作的策略和流。

- [`Drop for MapLease<'_>::drop` · L289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L289-L291)　通过析构把暂时取出的线程本地映射放回，避免闭包中的提前返回或栈展开让整个线程的执行策略丢失。

- [`with_context_map` · L297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L297-L320)　用临时守卫保存取出的线程本地表，缺失时才初始化。当前线程的调度状态和进程范围内共享的驱动上下文分开管理。

- [`load_module_from_ptx` · L536](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L536-L541)　在指定设备的上下文里载入 PTX 文本，得到可共享的 Module。内核符号的查找由后续步骤负责。

## `cuda-async/src/device_future.rs`

- [`StreamCallbackState::signal` · L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L72-L75)　先以 Release 写入完成位，再唤醒任务。轮询方的 Acquire 读取让它观察到与完成通知相关的先前写入。

- [`StreamCallbackState::wake` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L82-L84)　只通知执行器重新轮询，保留未完成标志。驱动故障也能触发唤醒，不能把唤醒本身解释为成功。

- [`probe_stream` · L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L106-L126)　先检查流是否处于图捕获状态，再决定能否查询进度。把捕获、忙、空闲和故障分开，防止探测本身破坏捕获。

- [`DeviceFuture<T, DO>::register_callback` · L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L191-L237)　显式等待策略可走主机回调，默认尝试设备写标志。槽位用尽或设备写入不可用时仍有主机回调作为后备。

- [`DeviceFuture<T, DO>::execute` · L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252)　通过 Option::take 取走操作并保存提交返回的结果，防止后续轮询重复执行。结果已经存在时 GPU 仍可能尚未完成。

- [`DeviceFuture<T, DO>::take_completed_result` · L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L262)　确认完成后先释放提交所持资源，再取出结果交给调用者。调用者可继续保有结果，其他临时资源无需一同延寿。

- [`Drop for DeviceFuture<T, DO>::drop` · L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L272-L274)　只主动丢弃尚未交付的结果。已经提交的 GPU 操作继续运行，仍需保活的资源交由独立的 Submission 处理。

- [`Future for DeviceFuture<T, DO>::poll` · L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454)　首次轮询提交后先限时查询，长任务再走通知路径。重新注册唤醒器后复查完成位，避免完成恰好发生在更换唤醒器的间隙。

## `cuda-async/src/device_operation.rs`

- [`Drop for ExecutionLockGuard::drop` · L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L42-L44)　退出执行区时清除当前线程的重入标记。即使用户闭包 panic 并展开栈，后续操作也不会永久看到执行中状态。

- [`acquire_execution_lock` · L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L49-L64)　线程本地标记拒绝在一次提交过程中再启动另一套执行流程，防止闭包绕开既定流顺序。它不会把所有主机线程串行化。

- [`ReplayResource for BufferAccess::retain_for_launch` · L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L114-L119)　在真正使用的流上申请存储访问，把租约交给执行上下文。录制阶段和回放阶段复用相同描述，登记时机不同。

- [`ExecutionContext::retain_buffer` · L165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L165-L176)　为一次缓冲访问建立读写描述并注册，捕获图时再保存该描述。保存一个地址无法代替每次重放重新登记访问。

- [`DeviceOp::execute` · L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L362-L365)　实现者须在提交前独立保留仍被 GPU 使用的资源，因为操作结果可能立即被组合器丢弃。调用端在验证完成前也不能读取未完成的主机结果。

- [`DeviceOp::schedule` · L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L367-L376)　策略先选流，操作和执行上下文再一起装入 Future。此处还没有调用 execute，调度成功早于 GPU 提交。

- [`DeviceOp::then` · L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L387-L396)　把前一操作和闭包包装成 AndThen。闭包在提交期间就会运行，适合转移显存句柄，不能据此直接读取设备计算结果。

- [`DeviceOp::sync` · L551](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L551-L554)　从默认策略取流再转给 sync_on，明确阻塞当前调用线程。异步操作对象也能以此方式执行，不要求驱动 Future。

- [`DeviceOp::async_on` · L569](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L569-L580)　返回前直接调用 complete 释放运行时登记，即使 execute 报错也如此。调用方必须自行维持所有已提交资源和访问顺序。

- [`DeviceOp::sync_on` · L586](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L586-L595)　在显式指定的流执行，先保存执行结果再同步，即使提交只成功了一部分也尝试等待。确认完成后才解除资源登记。

- [`DeviceOp for AndThen<I, DI, O, DO, F>::execute` · L1047](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1047-L1054)　上下游共享同一个 ExecutionContext，前一个操作的返回值直接喂给闭包，随后提交第二个操作。同流排序让两次提交之间无需主机等待。

- [`IntoFuture for AndThen<I, DI, O, DO, F>::into_future` · L1065](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1065-L1074)　整条 AndThen 链只选择一次流，绑定一个执行上下文。两个子操作不会各自轮询到不同流。

- [`DeviceOp for AndThenUnchecked<I, DI, O, DO, F>::execute` · L1102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1102-L1115)　仅在运行用户闭包时临时放开重入保护，闭包结束后恢复。允许嵌套执行的代价是跨流竞态由使用者自行排除。

## `cuda-async/src/launch.rs`

- [`KernelArgStorage::push` · L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L203-L259)　先用内联槽保存按值参数，空间不足转到堆上，超高对齐单独装箱。槽使用 MaybeUninit，以免把结构体填充字节误读成有效整数。

- [`KernelArgStorage::with_param_ptrs` · L265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L265-L320)　完成参数收集后才生成指针数组，避免扩容或移动让早先保存的地址悬空。内联路径可把指针表放在栈上。

- [`AsyncKernelLaunchBuilder<'a>::retain_buffer` · L430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L430-L432)　在参数之外登记底层存储和写入意图。只有设备地址无法说明哪一块分配应保活，也无法推断读写关系。

- [`AsyncKernelLaunchBuilder<'a>::finalize_unchecked` · L538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L538-L549)　消耗可变构造器并冻结配置、参数及资源，生成可调度操作。转换时没有检查任意 PTX 的签名，调用者须证明布局和并发条件匹配。

- [`AsyncKernelLaunch<'a>::launch` · L571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658)　检查函数和流的上下文后，在发起驱动调用前保留函数及每块登记存储。即使后续出现错误或 Future 被丢弃，已提交工作仍有独立所有者。

- [`IntoFuture for AsyncKernelLaunch<'a>::into_future` · L777](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L777-L782)　把借用式启动包交给默认策略调度，调度失败也封装成 Future，在首次轮询时按相同的 Result 接口返回。

- [`DeviceOp for OwnedAsyncKernelLaunch<R>::execute` · L788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L788-L792)　启动后把传入的资源原样交给后续操作，便于复用同一缓冲。结果句柄的所有权传递和运行时的在途保活是两条独立路径。

## `cuda-async/src/predicate.rs`

- [`Term::stage` · L192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L192-L198)　取所有变量最晚可知的阶段作为整个表达式可计算的最早阶段。只含常量时可以在 JIT 折叠，含线程运行时变量则须延后。

- [`Term::add` · L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L202-L215)　用系数表合并同类项并删除零系数。检查整数溢出后返回 None，避免用回绕产生的伪等式提前消除检查。

- [`Term::eval` · L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L283-L290)　通过调用方提供的解析器取得变量值，再用受检查的乘加求值。变量未知和整数溢出都会阻止得出确定结论。

- [`Predicate::eval` · L375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L375-L384)　把等零、非零、正数、整除等关系求值成 Option<bool>。无法求值保留为 None，调用方可区分未知与已证伪。

## `cuda-async/src/reactor.rs`

- [`probe_stale_slots` · L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L196-L211)　慢速扫描中按流句柄缓存一次故障查询结果，避免同一条故障流上的多个槽反复调用驱动。每轮重建缓存以观察新状态。

- [`register` · L232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L232-L260)　先占槽清零，再排入设备写 1 的命令，最后发布通知对象。只有从空闲变为活跃时才唤醒扫描线程，降低频繁跨核通知的代价。

## `cuda-async/src/scheduling_policies.rs`

- [`SchedulingPolicy for StreamPoolRoundRobin::next_stream` · L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L61-L67)　对计数器做原子自增后按池大小取模，轮流选择流。Relaxed 在这里分配序号即可，GPU 数据依赖还需流或事件保证。

- [`SchedulingPolicy for SingleStream::next_stream` · L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L95-L97)　每次克隆同一个流的 Arc，让依次提交的操作遵循队列顺序。调试依赖关系更直接，独立任务也失去了分散到多流的机会。

## `cuda-async/src/slot_table.rs`

- [`SlotTable<P, F>::reset_flag` · L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L104-L106)　复用槽位前必须先清掉上一轮的完成位。若把清零挪到设备写入之后，快速完成的任务可能丢掉唯一通知。

- [`SlotTable<P, F>::publish` · L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L118-L125)　先放入唤醒信息，再递增活跃数，最后以 Release 发布位图。扫描器看见活跃位时，计数和对象都已经就绪。

- [`SlotTable<P, F>::scan_inner` · L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L205)　扫描器用 Acquire 读取活跃位图，将正常完成与故障槽分别收集。只有真正完成的槽能触发成功通知。

## `cuda-async/src/submission.rs`

- [`Drop for AccessLease::drop` · L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L40-L42)　租约携带所有者和访问编号，析构时通知对应存储解除这次访问。该动作可以晚于用户丢弃计算结果。

- [`Drop for Submission::drop` · L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178)　最后一次提交引用消失时探测流状态，空闲立即释放，忙时转交事件，无法证明完成则保留资源。这样取消等待不会转化为提前释放。

## `cuda-bindings/build.rs`

- [`run` · L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133)　先确定真正使用的 cuda.h，再分别探测新版入口和生成类型、函数表。重新构建条件也包含目标目录选择表，避免换目标后沿用旧声明。

- [`resolve_cuda_toolkit` · L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L144-L158)　按优先级找到首个显式路径便验证并返回，连空字符串也报错。只有未指定路径时才启动默认发现，便于复现构建环境。

- [`validate_cuda_toolkit` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L249-L277)　验证从候选目录中选出的 cuda.h 及其版本下限。通过这道检查只能证明构建脚本找到了合适的头文件，运行时驱动需另行判断。

- [`generate_type_bindings` · L320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L356)　屏蔽函数以单独生成类型，对列出的非负枚举统一为 c_uint。这样上层不必到处适配 MSVC 与 Linux 的签名差异，但枚举名单和生成文本格式都要维护。

- [`emit_layout_cfgs` · L360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L360-L365)　将生成后的结构布局转换成 cfg 条件，使用方只需选择正确的字段路径，避免将工具包版本号当成结构布局的替身。

- [`cu_mem_location_uses_anon_union` · L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L367-L383)　用 syn 定位 CUmemLocation_st 内的匿名联合字段。该检测依赖 bindgen 的命名规则，解析失败会走未检测到联合的分支。

- [`generate_dynamic_api` · L385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L385-L402)　生成动态函数表时允许个别入口缺失，让旧驱动能继续提供已有功能。具体调用必须处理缺符号情形。

- [`generate_shims_from_generated_api` · L410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L410-L436)　重新解析 bindgen 生成的结构，按 API 规格注入加载器和两种失败值。复用真实签名减少手抄 C 声明的漂移。

- [`generate_field_shims` · L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L445-L506)　包装器保持 extern C 函数指针兼容性，加载库失败与入口缺失分开返回。跨 C 边界不能依赖 Rust panic 展开来报告错误。

## `cuda-bindings/src/dyn_load.rs`

- [`load_api` · L109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L122)　按平台候选名顺序尝试打开库，一旦成功即停止。所有候选失败时保留名称列表及最后一次底层错误，便于追查动态库路径。

- [`cached_api` · L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L124-L129)　OnceLock 缓存 Result，失败也被缓存。对走该辅助函数的 cuRAND 路径，修复本进程的库搜索环境后再次调用不会主动重试。

- [`load_and_verify_cuda_driver` · L134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L155)　能成功查询驱动版本时，只在运行时主版本低于构建主版本时拒绝。查不到版本仍可返回表，不能据此推断所有新入口可用。

- [`cuda_driver` · L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L157-L161)　CUDA 驱动槽位保存加载与校验结果。多个线程共用同一次初始化，加载失败也会保持到进程结束。

- [`is_cuda_driver_available` · L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169)　此处只检查动态表加载结果，不枚举设备，也没有创建上下文。检测通过后 Context::new 仍然可能失败。

## `cuda-bindings/src/lib.rs`

- [`set_mem_location_id` · L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L19-L28)　编译期按结构布局选择 loc.id 或匿名联合中的 id，把不同头文件的字段路径隔离在同一辅助函数内。

- [`cu_launch_host_func` · L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L79-L99)　头文件声明 v2 时尝试新入口，再按返回码与等待模式决定能否回退。头文件没有 v2 声明的构建直接调用旧版本，忽略 sync_mode。

- [`host_func_v2_outcome` · L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L120-L128)　只把 NOT_FOUND 当作缺失入口，阻塞模式可降到 v1，其他请求报告不支持。驱动已经返回的其他错误直接保留，避免重试掩盖原始原因。

## `cuda-bindings/toolkit_target.rs`

- [`toolkit_target_dirs` · L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L42-L51)　Linux 按目标架构枚举安装树，AArch64 才会尝试 sbsa-linux 和 aarch64-linux。限制候选集可防止机器同时装有多目标头文件时选错架构。

- [`resolve_toolkit_include_candidates` · L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L71-L87)　显式指定 CUDA_TOOLKIT_TARGET_DIR 时只保留这一条候选，避免主机 include 链接掩盖交叉编译设置。拼错目录会在后续检查中直接报错。

## `cuda-core-derive/src/device_copy.rs`

- [`impl_device_copy` · L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L15-L69)　为结构体、联合生成 unsafe impl 和字段类型检查。枚举另有判别值约束，逐字段检查无法证明全零有效，因此宏统一拒绝枚举。

- [`add_bound_to_generics` · L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L71-L80)　为每个类型参数附加 DeviceCopy 条件，保留原有泛型约束。这种保守生成也可能约束仅出现在标记字段中的类型。

- [`type_check_struct` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L82-L97)　命名和元组字段交给同一检查器，单元结构体没有字段条件。字段位置和字段名不会改变生成的 trait 约束。

- [`type_check_union` · L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L99-L105)　遍历联合的所有字段类型，不靠选择某个活跃成员缩小检查范围。检查依据来自字段类型，宏没有分析运行时位模式。

- [`check_fields` · L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L107-L115)　为字段类型生成 assert_impl::<字段类型>()，借助 rustc 的 trait 求解拒绝不满足约束的嵌套类型。验证函数无需执行。

## `cuda-core-derive/src/lib.rs`

- [`device_copy` · L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L20-L24)　把输入解析为 syn 语法树，传入绝对路径 ::cuda_core::DeviceCopy。宏与同名 trait 可一起从 cuda-core 导出，使用者无需依赖整套内核宏。

## `cuda-core/src/allocation.rs`

- [`Accesses::register` · L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76)　先清除事件已确认完成的访问，再检查非录图状态下的跨流写冲突。保护粒度是整块分配，分开的字节区间也可能被保守拒绝。

- [`Drop for Allocation::drop` · L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126)　最后持有者把实际释放交给后台线程，按分配方式选择同步释放或在原流释放。借入与外部所有的内存不由此处直接释放。

- [`RawDeviceBuffer::foreign` · L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L214-L225)　保留外部所有者的 Arc 并限制可见字节数，使外部内存能参与相同的生命周期管理。外部直接访问的互斥仍需接入方保证。

- [`RawDeviceBuffer::allocation_id` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251)　身份来自宿主侧 Allocation 的 Arc 地址，切片改变设备指针时标识仍可保持一致。该数值只在这个所有者的生命周期内有意义。

- [`RawDeviceBuffer::slice_bytes` · L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L254-L266)　用 checked_add 同时阻止溢出和越界，叠加父偏移并克隆两份共享标记。子视图仍与原分配共享冲突记录。

- [`RawDeviceBuffer::is_unique` · L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L270-L272)　只数调用者可见的视图，避免后台回收速度影响唯一性判断。即使为真，也不能推断另一个流已结束工作。

- [`RawDeviceBuffer::acquire` · L276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288)　先比对上下文身份，再以流句柄登记整块分配的访问。返回的租约必须跨越 GPU 实际执行阶段。

- [`RawDeviceBuffer::acquire_on_stream` · L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L294-L310)　锁住每块分配自己的访问表，注册后生成含所有者和记录编号的租约。只有流句柄的这个入口不负责验证上下文。

- [`Drop for AllocationLease::drop` · L340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L340-L349)　按唯一编号移除自己的访问记录。即使并发访问改变了向量下标，也不依赖旧位置来解除排斥。

- [`AllocationLease::retain_until_complete` · L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374)　同一个事件供新访问查询和后台回收使用，缩短已完成却尚未清理的误拒绝窗口。记录事件失败时宁可保留租约。

## `cuda-core/src/api.rs`

- [`launch_kernel` · L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L48-L70)　把网格、线程块和参数指针表直接交给 cuLaunchKernel。此层没有保留设备分配所有者，也没有同步等待，生命周期必须由上层保证。

## `cuda-core/src/completion.rs`

- [`enqueue` · L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L70)　后台队列按事件查询结果逐项清理，未完成项不会阻塞其他已完成项。查询出错或无法投递时保留所有者，以避免提前释放。

- [`retain_until_complete` · L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100)　在流尾记录完成点并把所有者移交独立队列，使上层对象提前析构也无法缩短资源寿命。事件无法记录时故意遗留所有者。

## `cuda-core/src/context.rs`

- [`Context::check_err` · L498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L498-L505)　原子交换取走最近一次记录的错误并清零，下一次检查不会重复报告。它保存一个状态码，无法重建多个析构失败的先后顺序。

- [`Context::record_err` · L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L512-L516)　析构函数无法返回 Result，于是把错误转交上下文。较晚的错误可能覆盖较早的，排障时要考虑报告位置和起因不同。

- [`Context::default_stream` · L518](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L518-L525)　用空句柄和 owned=false 包装传统默认流，同时克隆上下文。调用方拿到统一的 Arc<Stream>，析构时无需销毁驱动默认流。

## `cuda-core/src/device_buffer.rs`

- [`DeviceBuffer<T>::enqueue_access` · L182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L182-L193)　先登记访问，再提交操作，最后把租约交给事件回收。即使提交返回错误也尝试保留租约，兼顾已有部分工作入队的情况。

- [`DeviceBuffer<T>::from_storage` · L219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L219-L240)　恢复有类型视图时检查总字节数和起始地址对齐。任何旧别名日后写入的位模式是否仍是有效 T，无法从地址得知，故调用者承担这一条件。

- [`DeviceBuffer<T>::slice` · L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263)　先验证元素区间，再将起点与长度换成字节。子视图与父缓冲共用存储和访问记录，偏移变化不会让冲突检测失效。

- [`DeviceBuffer<T>::cast_elem` · L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L371-L380)　用 NoUninit 保证源字节都已初始化，用 AnyBitPattern 保证目标接受所有这些字节。由此可把 bool 看成 u8，反向则受限。

- [`DeviceBuffer<T>::wrap_elem` · L401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L401-L405)　消耗缓冲所有权，把同一分配换成满足 DeviceRepr 的包装元素。允许原子包装通过共享引用写，因此内部先把共享访问当作写来追踪。

- [`DeviceBuffer<T>::peel_elem` · L412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L412-L421)　借助 DeviceRepr 的双向表示保证恢复内部类型，同时把共享访问标记恢复为普通读取。转换本身没有等待 GPU。

- [`DeviceBuffer<T>::relabel` · L429](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L429-L448)　核对元素大小和对齐后搬移存储句柄、地址和长度。字节能否当成新类型已由各个公开入口的不同约束负责。

- [`DeviceBuffer<T>::cast_chunks` · L495](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L495-L516)　按总字节数重算元素个数，给宽向量内核复用标量分配。不能整除或地址未对齐时交还原缓冲，调用者仍能选择标量路径。

- [`DeviceBuffer<T>::from_storage_copy` · L550](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L550-L557)　在原始存储布局校验之上，利用 DeviceCopy 的普通值约束恢复共享读权限，避免无谓地排斥另一个流的读取。

- [`DeviceBuffer<T>::from_host` · L577](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L577-L602)　先让 DeviceBuffer 接管显存，随后即使传输出错也有清理路径。非空输入在返回前同步流，借出的 CPU 数据可立即复用。

- [`DeviceBuffer<T>::from_host_async_unchecked` · L614](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L614-L639)　只排队复制，返回时 GPU 可能还在读主机切片。Rust 的借用已结束，源数据的生命周期与防改写责任延伸到实际完成点。

- [`DeviceBuffer<T>::zeroed` · L700](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L700-L722)　非空分配完成异步清零后显式同步，保证构造成功即可被其他流读取。对 bool 等只允许少数位模式的类型，初始化顺序关乎值的有效性。

- [`DeviceBuffer<T>::to_host_vec` · L728](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L728-L758)　先预留 Vec 容量，复制及同步均成功后才设置长度。同步失败时保留主机内存和访问租约，以防驱动仍在写入。

- [`DeviceBuffer<T>::uninitialized_async` · L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L922-L939)　在流上分配并保留该流用于后续释放，避免异步分配丢失自身的排序信息。尚未初始化的内容须在被任何操作读取前写入。

- [`DeviceBuffer<T>::copy_from_device_async` · L944](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L944-L980)　检查长度、上下文和区间重叠，相同起始地址直接返回。真实复制同时为目标登记写、为来源登记读，共同保护一条传输。

- [`DeviceBuffer<T>::drop_async` · L1054](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1054-L1065)　先检查上下文，必要时让指定流等待原分配流，再把存储托付给完成事件。第三条流上的未登记使用仍需要调用方建立依赖。

- [`DeviceBuffer<T>::zero_async` · L1068](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1068-L1075)　与构造时的 zeroed 不同，这里给已有缓冲登记写访问，清零后通过事件保留租约，调用者无需当场阻塞。

- [`allocation_size` · L1078](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1078-L1082)　用 checked_mul 把元素个数转为字节数。极端长度的乘法溢出变成驱动风格错误，避免实际分配过小。

- [`chunk_cast_len` · L1090](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1090-L1101)　将整除、地址对齐和非零大小收敛为一处纯计算，让预检和实际转换使用同一组条件，也便于脱离 GPU 测试。

## `cuda-core/src/embedded.rs`

- [`EmbeddedModule::new` · L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L24-L28)　先筛出含有可装载载荷的产物包，给后续 load 建立不变量。这里只判断载荷存在性，不能保证目标 GPU 接受它。

- [`loadable_payload` · L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L101-L105)　先从产物包选 cubin，缺少时再选 PTX。选择发生在调用驱动前，因此这段代码没有在 cubin 加载失败后重试 PTX。

## `cuda-core/src/launch.rs`

- [`LaunchConfig::for_num_elems` · L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52)　每块固定 256 线程，网格大小向上取整。非整倍数需要内核处理尾部，配置器没有读取参数长度或验证算法。

- [`PreparedLaunch<C>::__prepare` · L899](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L1043)　先核对静态契约，再查询设备与具体函数限制。动态共享内存按契约最大值配置，避免并发准备较小请求时降低另一份已准备启动所需的上限。

## `cuda-core/src/launch_raw.rs`

- [`launch_kernel_on_stream` · L39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L39-L58)　绑定流所属上下文并提取驱动句柄。调用方仍须保证函数归属、参数布局和线程几何正确，返回成功只说明启动请求已提交。

## `cuda-core/src/memory.rs`

- [`malloc_async` · L33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L33-L42)　分配在指定流中生效，返回设备地址并不保证其他流立即可用。跨流使用必须另建依赖。

- [`free_async` · L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L61-L66)　释放也作为流中的操作入队。调用方需要让分配及所有使用先于释放，即使它们来自不同队列。

- [`memcpy_htod_async` · L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L111-L118)　只向驱动传地址、字节数和流，没有拥有主机切片。源数据必须活到传输完成，要让传输可靠异步还需考虑页锁定内存。

## `cuda-core/src/module.rs`

- [`Context::load_module_from_image` · L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L24-L41)　把 PTX 文本补成以零结尾的映像，再统一交给 cuModuleLoadData。驱动返回成功后才读取输出句柄，模块保留父上下文。

- [`ConstantHandle::write_async_staged` · L103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L103-L154)　复制后在同一流排入回调来释放暂存字节。若回调排队失败则尝试同步，连同步都失败时保留内存，避免 DMA 继续读已释放数据。

## `cuda-core/src/peer.rs`

- [`can_access_peer` · L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L28-L39)　只查询特定方向是否支持对等访问，因此返回 true 后仍需单独启用。查询硬件能力与改变上下文权限是两个不同动作。

- [`enable_peer_access` · L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L52-L60)　先绑定访问发起方，再对目标开启单向访问，已启用也视为成功。若需要反向访问，还要交换参数另做一次。

## `cuda-core/src/pinned_host_buffer.rs`

- [`PinnedHostBuffer<T>::allocate` · L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157)　额外预留对齐空间并保存原始分配基址，对外提供按 T 对齐的内部指针。空缓冲用非空悬垂指针表示，避免申请零字节。

- [`Drop for PinnedHostBuffer<T>::drop` · L161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L161-L167)　释放时使用原始页锁定内存地址而非对齐后的内部地址，失败交给上下文记录。异步借用该内存的调用方仍需保证完成前不析构。

## `cuda-core/src/runtime.rs`

- [`Drop for Context::drop` · L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L133-L151)　拥有主上下文的包装器在释放前移除对应的空闲流池，防止以后取到已经失效的句柄。借入的上下文直接返回。

- [`PartialEq for Context::eq` · L155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L155-L159)　判断身份同时比较设备句柄、CUDA 上下文句柄和序号。同号 GPU 上的两个不同上下文不能仅凭设备号混用。

- [`ordinal_to_c_int` · L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L166-L169)　用有检查的整数转换拒绝超过 C int 范围的设备序号，防止截断让调用意外指向别的 GPU。

- [`Context::new` · L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L176-L191)　先校验序号，再初始化驱动、取得设备并持有其主上下文，最后绑定当前线程。返回 Arc 让流与模块能独立延长上下文寿命。

- [`Context::bind_to_thread` · L290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L290-L299)　先取出延迟上报的错误，再比较当前线程的 CUDA 上下文。只有缺失或不匹配时才切换，兼顾执行器跨线程调度与重复调用成本。

- [`Context::synchronize` · L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L304-L307)　等待范围覆盖整个上下文中的工作。只需一个流的结果时，放大同步范围会连带等待无关任务。

- [`Context::new_stream` · L316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L316-L337)　自有上下文按真实句柄从池中取回空闲流，借入上下文则新建非阻塞流。避免把外部上下文接到本库维护的主上下文流池上。

- [`Event::record` · L638](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L638-L647)　先确认事件和目标流属于同一上下文，再把事件记录到队列中。事件描述此前已排队的工作，后续追加的工作不在该记录点内。

- [`Event::query` · L660](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L660-L668)　驱动的 NOT_READY 被解释为仍在执行，其他错误原样返回。若把所有错误都解释为未完成，后台回收可能一直空转。

- [`Drop for RetiredStream::drop` · L736](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L736-L758)　只回收自有且非零的流句柄。可复用的流入池，其余在正确上下文销毁，绑定失败时保留上下文以避免错误释放。

- [`Drop for Stream::drop` · L762](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L762-L779)　将流、上下文与外部保活凭证交给 RetiredStream。空闲可直接回收，忙时挂到完成事件，状态不明则保留资源。

- [`Stream::synchronize` · L843](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L843-L846)　先绑定父上下文，再阻塞调用线程直至该流完成。一次显式等待可能同时覆盖先前排队的多个操作。

- [`Stream::wait_event` · L864](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L864-L879)　比较上下文后在消费流插入事件等待。该依赖约束此流后续提交的执行顺序，主机可以继续提交工作。

## `cuda-core/src/stream.rs`

- [`Stream::fork` · L35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L35-L39)　新建流后立即让它依赖父流已有工作。分叉点之前的结果可见，之后两条队列仍能各自推进。

- [`Stream::join` · L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48)　在生产流记录事件，让消费流等待该点。依赖方向由接收者决定，consumer.join(producer) 让 consumer 等待。

- [`Stream::record_event` · L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L54-L61)　未指定标志时默认关闭计时，降低仅用于排序的事件成本。要测 GPU 时间应显式选择允许计时的标志。

## `cuda-core/src/vmm.rs`

- [`PhysicalAllocation::new` · L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L64-L78)　按设备和粒度申请物理存储，获得可映射的句柄。拿到此句柄后还需分配虚拟地址并建立映射。

- [`VirtualReservation::new` · L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L122-L132)　在设备虚拟地址空间保留一个范围，不分配对应的物理页。把地址选择与物理存储分开使分段映射成为可能。

- [`Mapping::new` · L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L172-L182)　把物理句柄的一段映射到预留地址，驱动在映射有效期内保留物理存储。解除映射和释放最初的物理句柄是两个动作。

- [`set_access` · L233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L233-L249)　逐设备建立读写权限描述符并一次提交。建立地址映射后仍需授权，映射存在不能推出某块 GPU 已可访问。
