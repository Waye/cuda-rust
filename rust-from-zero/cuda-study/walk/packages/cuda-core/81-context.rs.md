# cuda-core · 查询硬件能力与调整上下文状态

[逐段目录](../../README.md) · [`cuda-core/src/context.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs) · 548 行 · 19 段 · 28 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

块大小、网格和共享内存各有设备上限。用当前上下文查询这些上限后，还要核对具体函数的资源需求。　[L312–343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L312-L343)

<details>
<summary>逐段核对原文（19 段）</summary>

把查询和写入拆开。硬件支持什么、当前上下文选了什么、调用线程绑定了什么，是三种事实。尤其区分普通上下文操作和按设备指定主上下文的调度标志读写。

## 按源码顺序

**[L1–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L1-L40)**　重导出 Context 与旧名 CudaContext。`StreamPriorityRange` 把优先级的语义名与整数分开，least 数值最大，greatest 数值最小。驱动可能把请求限制到有效端点。

**[L41–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L41-L75)**　least、greatest 直接给出两端。is_supported 比较两端是否不同，contains 用包含端点的区间，clamp 预测范围外请求落在哪端。确认实际结果仍可查 [流优先级](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L13-L28)。

**[L76–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L76-L104)**　`ContextLimit` 注释强调主上下文被共享，修改参数对其他使用者可见。printf 和设备堆还受此前启动情况约束。省去若干新版本特有的图形互操作选项可减少头文件探测条件。

**[L105–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L105-L128)**　StackSize 涉及每线程保留，PrintfFifoSize 和 MallocHeapSize 控制设备输出、分配缓冲。不能把设备 printf 的环形 FIFO 当作无损日志，注释特别说明满时会覆盖旧记录。

**[L129–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L129-L154)**　DevRuntimeSyncDepth 和 PendingLaunchCount 涉及设备侧再启动的资源。两种 L2 参数偏向提示，不能把请求值当作硬件保证。并非所有设备支持每项限制。

**[L155–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L155-L177)**　`to_raw` 对七种限制穷举翻译到驱动常量，将 Rust 枚举的稳定接口与绑定名称分开。这里不做运行时能力判断，支持性由实际调用给出。

**[L178–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L178-L203)**　`SyncPolicy` 描述主机线程等待 GPU 时的策略。Auto、Spin、Yield、BlockingSync 的选择针对 CPU 占用和唤醒延迟，不能借此改变内核的流间依赖。

**[L204–229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L204-L229)**　`to_raw` 编码四个值，`from_raw` 先掩去非调度位，不能解释的保留值返回 None。这样驱动调用成功而值未知，和调用失败可以分别表达。

**[L230–261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L230-L261)**　`device_attribute` 绑定当前线程、通过输出指针查属性，只有成功后才 assume_init，并拒绝无法转 u32 的值。`stream_priority_range` 在同一次调用取到两端。

**[L262–305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L262-L305)**　`device_name` 用 256 字节的 u8 数组缓解平台 c_char 符号差别，按首个 NUL 截断并容错解码。`compute_capability` 分两次查询主次号，两者都成功才交付。

**[L306–343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L306-L343)**　`launch_limits` 仅聚合通用上限，含每块线程、网格与块的三个轴及普通共享内存。更专门的属性延迟到契约需要时才问，常规启动不被一项新能力查询绑住。

**[L344–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L344-L366)**　`max_opt_in_shared_memory_per_block` 单列更大的可选资源。supports_cooperative_launch、supports_cluster_launch 以非零转换为布尔。可查询只是第一步，特定内核还得满足具体资源与几何限制。

**[L367–383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L367-L383)**　multiprocessor_count 与 max_threads_per_multiprocessor 是硬件规模参数。两者乘积可以帮助估算每线程栈的总量，不能直接当成当前内核实际驻留线程数。

**[L384–412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L384-L412)**　`limit` 和 `set_limit` 绑定上下文后转给 cuCtx 系列接口。请求可能被舍入，写操作也可能阻塞，实验应保留读回值并避免在无关任务运行时改共享设置。

**[L413–436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L413-L436)**　`stack_size` 与 `set_stack_size` 固定枚举选项。注释用每线程字节数乘 SM 数和每 SM 驻留上限做粗估。用量级预估代价后还要实际测量，尤其注意同一主上下文中的其他用户。

**[L437–474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L437-L474)**　`set_sync_policy` 读主上下文标志，清掉调度位后与新值合并再写回，保留其他位。读改写之间没有互斥，多个写者可能互相覆盖。接口指定 cu_device，借入其他上下文时也要注意操作的对象。

**[L475–493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L475-L493)**　`sync_policy` 读设备主上下文状态，只解码调度位，不把 active 当作返回值。Result 外层表示驱动是否成功，Option 内层表示能否解释这个位组合。

**[L494–516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L494-L516)**　`check_err` 用原子 swap 同时取出并清零。`record_err` 仅在 Err 时以 Relaxed 覆盖槽。方便 Drop 延迟上报一次错误，不保全多个错误和发生顺序，也没有替 GPU 建立同步。

**[L517–548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L517-L548)**　`default_stream` 返回无所有权的零句柄。`new_stream_with_priority` 绑定后直接创建新的非阻塞流，保留上下文并标记自有。最终能否归池按 [实际优先级](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L761-L779)和上下文拥有关系判断。

</details>

<details>
<summary>按函数名查定义（28 项）</summary>

## 直接查定义

[`StreamPriorityRange::least` L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L43-L45) · [`StreamPriorityRange::greatest` L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L48-L50) · [`StreamPriorityRange::is_supported` L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L57-L59) · [`StreamPriorityRange::contains` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L63-L65) · [`StreamPriorityRange::clamp` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L71-L73) · [`ContextLimit::to_raw` L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L157-L175) · [`SyncPolicy::to_raw` L205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L205-L212) · [`SyncPolicy::from_raw` L217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L217-L227) · [`Context::device_attribute` L231](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L231-L243) · [`Context::stream_priority_range` L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L249-L261) · [`Context::device_name` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L267-L282) · [`Context::compute_capability` L286](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L286-L305) · [`Context::launch_limits` L312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L312-L343) · [`Context::max_opt_in_shared_memory_per_block` L348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L348-L352) · [`Context::supports_cooperative_launch` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L354-L359) · [`Context::supports_cluster_launch` L361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L361-L366) · [`Context::multiprocessor_count` L368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L368-L372) · [`Context::max_threads_per_multiprocessor` L379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L379-L383) · [`Context::limit` L389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L389-L396) · [`Context::set_limit` L409](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L409-L412) · [`Context::stack_size` L418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L418-L420) · [`Context::set_stack_size` L434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L434-L436) · [`Context::set_sync_policy` L458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L458-L474) · [`Context::sync_policy` L480](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L480-L493) · [`Context::check_err` L498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L498-L505) · [`Context::record_err` L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L512-L516) · [`Context::default_stream` L518](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L518-L525) · [`Context::new_stream_with_priority` L527](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L527-L547)

</details>
