# cuda-async · 把一次设备操作接到 Future::poll

[逐段目录](../../README.md) · [`cuda-async/src/device_future.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs) · 562 行 · 23 段 · 24 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

第一次轮询才执行已调度的操作。放弃等待会丢掉交付给调用者的结果，在途资源由提交对象继续持有。　[L239–274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L274)

<details>
<summary>逐段核对原文（23 段）</summary>

重点跟踪两条互相独立的线。任务可以因为驱动故障被唤醒，所以唤醒不保证成功。返回值也可能早已丢失，提交者仍须让设备使用的资源留到真正完成。

## 按源码顺序

**[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L1-L35)**　模块图给出正常路径 Idle → Executing → Complete，源码还包含构造时失败、短查询直接成功和提交错误。取消只影响主机等待者。忘记整个 Future 会连随身的提交对象一起保留。

**[L36–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L36-L53)**　`DeviceFutureState` 描述交付状态。Failed 携带初始错误，Idle 还未消费操作，Executing 通常已经注册通知。Complete 还能表示已经交付错误，不能只用它判定设备结果可读。

**[L54–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L54-L86)**　`StreamCallbackState` 有独立的 AtomicWaker 和完成位。new 从初始空状态开始。signal 用 Release 先发布完成，再通知任务。wake 只通知，留给 poll 判断可能的设备故障。

**[L87–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L87-L127)**　`StreamHealth` 区分捕获、忙、闲和错误。`probe_stream` 先问是否捕获，用成功返回保证输出指针已初始化。遇捕获直接返回，其他情况才 query，避免普通查询破坏录图。

**[L128–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L128-L148)**　`DeviceFuture` 分别保存一次性操作、执行上下文、结果、错误、状态和共享回调。回调只需要唤醒状态，操作输出的 T 可以带借用，设备保活另由执行上下文里的 Submission 负责。

**[L149–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L149-L186)**　`new` 只建空闲壳。`scheduled` 复用提供的设备、流和池，却调用 fresh_submission 重新分组，防止一个 Future 完成就解除同一上下文上其他 Future 的保活。`failed` 走首次 poll 直接交付错误的构造分支。

**[L187–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L187-L220)**　`register_callback` 要求存在有效执行上下文。内部 host_task_sync_mode 首次读取 CUDA_ASYNC_HOST_SYNC 后缓存。spin 与 block 两种显式选择绕过 reactor，使用设定等待方式的主机回调。

**[L221–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L221-L237)**　未指定模式且未开启 loom 时先试 [设备标志槽](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L225-L260)。如果初始化、领槽或入队失败，降到普通主机回调。显式 v2 模式报错则直接向上传，两个分支的失败语义有区别。

**[L238–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L238-L253)**　`execute` 从 Option 取走操作，使用现有 ctx 做一次不安全提交，再将输出暂存。这里生成输出句柄的时间可以早于设备写完数据的时间。

**[L254–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L276)**　`take_completed_result` 在已有完成证据时先结束提交保活再取结果。`release_in_flight_result` 和 Drop 仅放下宿主结果，独立资源的后续处置见 [提交析构](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L145-L179)。

**[L277–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L277-L291)**　Default 的操作和上下文为空，仅产生初始状态。显式 Unpin 允许 poll 中移动各个 Option 内的值，没有向用户暴露固定在 Future 地址上的内部引用。

**[L292–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L292-L309)**　poll 对 Failed 先转终态再取错误，省掉回调状态分配。正常分支懒建 Arc 供各次 poll 和通知方共享。

**[L310–328](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L310-L328)**　Idle 取得线程本地执行锁，防止同一线程在提交中再次进入。RAII 让提前返回和可展开 panic 都能解锁。先注册当前 waker 再 execute，避免过早完成时没人可通知。

**[L329–349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L329-L349)**　`inline_spin_budget_us` 用一次性缓存读 CUDA_ASYNC_SPIN_BUDGET_US，缺失或解析失败采用 20 微秒。设为零可让测试经过通知路径。默认值来自源码注释中的工作负载，不能当成本机最佳值。

**[L350–383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L350-L383)**　先查询流，再与截止时间比较。完成就直接交付，故障就转 Driver 错误，仍忙且过预算才进入通知注册。预算控制循环是否继续，单次查询本身可能花得更久。

**[L384–393](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L384-L393)**　注册失败也转为已交付错误的终态。成功保存 Executing 并返回 Pending。下一次 poll 不会再次取得操作或重复入队。

**[L394–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L394-L418)**　Executing 先用 Acquire 看完成位。若尚未置位，可能只是一次额外轮询、故障通知，或完成信号比实际结束晚。尝试在当前线程重新绑定，代码对这一次绑定的 Result 用 let _ 忽略，再去探测。

**[L419–431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L419-L431)**　故障交给上层，空闲可以在回调落后时提前交付，仍忙或捕获继续等待。此处与 Submission::drop 针对同一健康状态承担不同职责，一方决定返回什么，一方决定何时放掉资源。

**[L432–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L432-L443)**　先换上最新的 waker，再读一次完成位。若旧 waker 在第一次读和重新注册之间被叫醒，第二次检查仍能观察已经到达的完成，避免新任务永远睡下去。

**[L444–456](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L444-L456)**　完成后再次 poll 明确 panic。Failed 已在入口处理，匹配到此分支被视为不可达。这两个检查把 Future 的一次性交付契约落到代码上。

**[L457–502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L457-L502)**　`future_in_state` 在没有 CUDA 上下文时直接构造状态，配合带借用的输出类型。取消用例核对 Drop 只发生一次，预先失败的 Future 也可直接丢弃。实际设备用例见 [drop_in_flight](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L1-L26)。

**[L503–547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L503-L547)**　`CountingWaker` 用计数原子量代替执行器。没有 waker 的情况下连续 signal 两次也能安全置位。已注册时核对单次通知和标志两个条件。

**[L548–562](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L548-L562)**　再注册新 waker 后只允许最新的一份计数加一。它支撑任务切换执行器上下文后的更新逻辑，不能由此推出所有设备故障都能及时被扫描器探测。

</details>

<details>
<summary>按函数名查定义（24 项）</summary>

## 直接查定义

[`StreamCallbackState::new` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L63-L65) · [`StreamCallbackState::signal` L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L72-L75) · [`StreamCallbackState::wake` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L82-L84) · [`probe_stream` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L106-L126) · [`DeviceFuture<T, DO>::new` L151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L151-L153) · [`DeviceFuture<T, DO>::scheduled` L158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L158-L169) · [`DeviceFuture<T, DO>::failed` L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L176-L185) · [`DeviceFuture<T, DO>::register_callback` L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L191-L237) · [`DeviceFuture<T, DO>::register_callback::host_task_sync_mode` L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L209-L220) · [`DeviceFuture<T, DO>::execute` L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252) · [`DeviceFuture<T, DO>::take_completed_result` L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L262) · [`DeviceFuture<T, DO>::release_in_flight_result` L266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L266-L268) · [`Drop for DeviceFuture<T, DO>::drop` L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L272-L274) · [`Default for DeviceFuture<T, DO>::default` L278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L278-L287) · [`Future for DeviceFuture<T, DO>::poll` L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454) · [`Future for DeviceFuture<T, DO>::poll::inline_spin_budget_us` L341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L341-L349) · [`release_tests::future_in_state` L467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L467-L479) · [`release_tests::cancellation_drops_borrowed_outputs_without_waiting` L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L482-L493) · [`release_tests::cancellation_drops_borrowed_outputs_without_waiting::Drop for Borrowed<'_>::drop` L485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L485-L487) · [`release_tests::dropping_failed_future_is_a_noop` L496](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L496-L500) · [`callback_state_tests::ArcWake for CountingWaker::wake_by_ref` L516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L516-L518) · [`callback_state_tests::signal_without_registered_waker_is_a_noop` L526](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L526-L532) · [`callback_state_tests::signal_wakes_registered_waker_and_sets_complete` L538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L538-L546) · [`callback_state_tests::signal_wakes_only_the_latest_registered_waker` L552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L552-L561)

</details>
