<a id="b"></a>

# B　异步与调度

[导图总览](README.md) · [对应章节](../atlas/host.md) · [逐段研读](../walk/README.md)

区分操作描述、入队、设备完成和结果交付。沿着资源所有者而非 await 的语法找边界。

[B1 计算从哪一刻开始？](#b1) · [B2 丢掉 Future 会怎样？](#b2) · [B3 图重放要留下什么？](#b3)

<a id="b1"></a>

## B1　计算从哪一刻开始？

DeviceOp 描述将要提交的操作。选流、提交和完成各有自己的时点，同步与异步路径复用提交协议。

若把构造 Future 当成执行，既会误判计时起点，也解释不了组合器为什么能在没有 CPU 等待的情况下连续提交。

<a id="b11"></a>

### B11　区分选流、查池与提交

schedule 选流并构造执行上下文，Future 首次轮询时才提交。直接调用 sync 走阻塞路径。

**要留意的边界**　同一条流也可能查到不同的池。默认策略回调暂时取走线程本地表，在回调中嵌套查池可能得到 None。　[同一条流的三次查池](runtime-support.md#host-async)

**查源码**　[`DeviceOp::schedule` device_operation.rs L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L367-L376) · [`DeviceOp::sync` device_operation.rs L551](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L551-L554) · [`IntoFuture for AsyncKernelLaunch<'a>::into_future` launch.rs L777](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L777-L782)

**相关记录**　[device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md)

**类型关系**　[`DeviceFuture`](types.md#t20) · [`DeviceOp`](types.md#t29) · [`ExecutionContext`](types.md#t28) · [`CompiledKernel`](types.md#t13)

<a id="b12"></a>

### B12　按负载特性选策略

轮询策略靠原子序号分流，单流策略一直克隆同一条流。前者给独立任务更多并发机会，后者方便依赖推理。

**要留意的边界**　Relaxed 计数器只负责分配序号，无法让一条 GPU 流自动看见另一条流的结果。

**查源码**　[`SchedulingPolicy for StreamPoolRoundRobin::next_stream` scheduling_policies.rs L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L61-L67) · [`SchedulingPolicy for SingleStream::next_stream` scheduling_policies.rs L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L95-L97) · [`Stream::join` stream.rs L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48)

**相关记录**　[stream.rs 逐段笔记](../walk/packages/cuda-core/96-stream.rs.md)

**类型关系**　[`Stream`](types.md#t174)

对读 [A14 在线程上重新绑定](A.md#a14)。主机执行线程与设备流是两个维度，切换执行线程仍要处理上下文。

对读 [H14 先跑基线再扰动时序](H.md#h14)。一次时序扰动与一次轮询选流都不构成跨流顺序证明。

<a id="b13"></a>

### B13　首轮只消费一次操作

第一次 poll 用 Option::take 取走操作，把 execute 的结果暂存起来。后续唤醒只推进完成检查。

**要留意的边界**　此时可能已经有可传递的输出句柄，句柄指向的数据却还在生成中。

**查源码**　[`DeviceFuture<T, DO>::execute` device_future.rs L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252) · [`Future for DeviceFuture<T, DO>::poll` device_future.rs L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454) · [`DeviceOp::execute` device_operation.rs L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L362-L365)

**相关记录**　[device_future.rs 逐段笔记](../walk/packages/cuda-async/39-device_future.rs.md) · [device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md)

**类型关系**　[`DeviceFutureState`](types.md#t17) · [`DeviceFuture`](types.md#t20) · [`DeviceOp`](types.md#t29)

对读 [C24 先记槽号，提交前再取地址](C.md#c24)。入队过程中先稳定主机参数，再把设备资源留到真正完成。

<a id="b14"></a>

### B14　组合器在同流串接

AndThen 的两次 execute 共享 ExecutionContext。闭包直接接到上游的句柄并构造下游操作，GPU 按队列顺序消费。

**要留意的边界**　闭包在主机提交阶段就运行。此时读取尚未完成的主机结果，或在闭包内偷偷另起流，都可能打破依赖。

**查源码**　[`DeviceOp::then` device_operation.rs L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L387-L396) · [`DeviceOp for AndThen<I, DI, O, DO, F>::execute` device_operation.rs L1047](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1047-L1054) · [`IntoFuture for AndThen<I, DI, O, DO, F>::into_future` device_operation.rs L1065](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1065-L1074) · [`acquire_execution_lock` device_operation.rs L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L49-L64) · [`DeviceOp for AndThenUnchecked<I, DI, O, DO, F>::execute` device_operation.rs L1102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1102-L1115)

**相关记录**　[device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md)

**类型关系**　[`DeviceOp`](types.md#t29)

对读 [E13 从入口签名生成启动器](E.md#e13)。上游传给下游的是张量或缓冲句柄，数值可能还没有写好。

<a id="b15"></a>

### B15　同步接口也要收尾

sync_on 保存提交结果后尝试同步，再按完成状态释放登记。async_on 在返回前就解除运行时登记。

**要留意的边界**　换用 unchecked 或调用方承担约束的接口时，外部代码要自行保留资源，尤其要处理部分入队后的报错。

**查源码**　[`DeviceOp::sync` device_operation.rs L551](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L551-L554) · [`DeviceOp::async_on` device_operation.rs L569](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L569-L580) · [`DeviceOp::sync_on` device_operation.rs L586](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L586-L595) · [`tests::owners_outlive_recovered_or_projected_results` submission.rs L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L186-L195) · [`tests::forgotten_submission_keeps_owners` submission.rs L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L198-L205)

**相关记录**　[device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md) · [submission.rs 逐段笔记](../walk/packages/cuda-async/51-submission.rs.md)

**类型关系**　[`DeviceOp`](types.md#t29)

对读 [H22 分离提交与等待开销](H.md#h22)。同步返回点和批量等待的位置会改变测量边界。

<a id="b2"></a>

## B2　丢掉 Future 会怎样？

Future 管等待和结果，Submission 管已提交工作的在途资源。取消等待后，GPU 仍然可能继续执行。

若把全部资源只放在 Future 的结果里，调用者一旦丢弃结果，设备正在使用的分配也可能随之失效。

<a id="b21"></a>

### B21　先把资源交给提交对象

启动前保留函数和每块登记存储，并在实际流上取得租约。结果句柄仍可独立交给后续操作。

**要留意的边界**　只留下设备地址就没有分配所有者，也丢了读写意图。访问表无法保护没有登记的对象。

**查源码**　[`AsyncKernelLaunch<'a>::launch` launch.rs L571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658) · [`AsyncKernelLaunchBuilder<'a>::retain_buffer` launch.rs L430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L430-L432) · [`ExecutionContext::retain_buffer` device_operation.rs L165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L165-L176) · [`ReplayResource for BufferAccess::retain_for_launch` device_operation.rs L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L114-L119) · [`DeviceOp for OwnedAsyncKernelLaunch<R>::execute` launch.rs L788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L788-L792)

**相关记录**　[device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md)

**类型关系**　[`ExecutionContext`](types.md#t28) · [`Submission`](types.md#t96) · [`BufferAccess`](types.md#t27)

对读 [A21 所有权落在分配对象](A.md#a21)。分配所有权要通过提交对象跨过异步边界。

对读 [A33 先取得租约再提交](A.md#a33)。部分提交已经产生影响，启动前就要备好资源。

对读 [C24 先记槽号，提交前再取地址](C.md#c24)。驱动读取主机参数和设备使用显存有两个不同的结束点。

<a id="b22"></a>

### B22　短查询后再注册通知

poll 先限时探测，再尝试设备写完成位或主机回调。槽位不足时还可回退，登记唤醒器后会复查。

**要留意的边界**　短任务省掉通知开销，长任务避免一直占着 CPU。复查必不可少，否则可能错过恰好发生的完成。

**查源码**　[`Future for DeviceFuture<T, DO>::poll` device_future.rs L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454) · [`DeviceFuture<T, DO>::register_callback` device_future.rs L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L191-L237) · [`probe_stream` device_future.rs L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L106-L126) · [`register` reactor.rs L232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L232-L260) · [`notification_path_completes_and_data_is_visible` reactor_correctness.rs L168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L168-L183) · [`spurious_wake_repolls_to_pending_then_completes` reactor_correctness.rs L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L191-L212) · [`concurrent_submitters_share_one_reactor` reactor_correctness.rs L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L331-L376)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [device_future.rs 逐段笔记](../walk/packages/cuda-async/39-device_future.rs.md) · [reactor.rs 逐段笔记](../walk/packages/cuda-async/48-reactor.rs.md) · [reactor_correctness.rs 逐段笔记](../walk/packages/cuda-async/60-reactor_correctness.rs.md)

**类型关系**　[`SlotTable`](types.md#t86) · [`Reactor`](types.md#t79) · [`DeviceFutureState`](types.md#t17) · [`StreamCallbackState`](types.md#t18)

对读 [A15 有条件地回退入口](A.md#a15)。回调入口与等待策略共同决定通知路径。

<a id="b23"></a>

### B23　唤醒与完成分开发布

复用槽先清零，设备写入完成标志，通知信息准备好后发布活跃位。扫描器区分完成和故障，任务收到唤醒会重新判断。

**要留意的边界**　驱动故障也能唤醒。若把每次 wake 当成成功，就可能交付尚未完成的结果。

**查源码**　[`SlotTable<P, F>::reset_flag` slot_table.rs L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L104-L106) · [`SlotTable<P, F>::publish` slot_table.rs L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L118-L125) · [`SlotTable<P, F>::scan_inner` slot_table.rs L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L205) · [`StreamCallbackState::signal` device_future.rs L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L72-L75) · [`StreamCallbackState::wake` device_future.rs L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L82-L84) · [`probe_stale_slots` reactor.rs L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L196-L211) · [`tests::loom_single_slot_handoff` slot_table.rs L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L244-L288) · [`tests::probing_scan_retires_dead_slots_and_keeps_live_ones` slot_table.rs L396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L396-L438) · [`completion_wakes_the_latest_registered_waker` reactor_correctness.rs L218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L218-L253)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [slot_table.rs 逐段笔记](../walk/packages/cuda-async/50-slot_table.rs.md) · [device_future.rs 逐段笔记](../walk/packages/cuda-async/39-device_future.rs.md) · [reactor.rs 逐段笔记](../walk/packages/cuda-async/48-reactor.rs.md) · [reactor_correctness.rs 逐段笔记](../walk/packages/cuda-async/60-reactor_correctness.rs.md)

**类型关系**　[`SlotTable`](types.md#t86) · [`Reactor`](types.md#t79) · [`Registration`](types.md#t78) · [`StreamCallbackState`](types.md#t18)

对读 [F31 槽号之外再跟踪相位](F.md#f31)。复用通知槽都要区分新旧任务，主机标志与设备屏障各有协议。

<a id="b24"></a>

### B24　取消时只丢弃结果

DeviceFuture 的 Drop 主动销毁尚未交付的结果。最后一份 Submission 析构时，才按流状态决定资源去向。

**要留意的边界**　取消发生在首次轮询前和真正提交后，后果不同。已经入队的工作无法通过销毁等待者撤回。

**查源码**　[`Drop for DeviceFuture<T, DO>::drop` device_future.rs L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L272-L274) · [`DeviceFuture<T, DO>::execute` device_future.rs L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252) · [`Drop for Submission::drop` submission.rs L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178) · [`dropping_in_flight_future_returns_promptly_and_retires_owners` drop_in_flight.rs L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L180-L231) · [`dropping_unpolled_future_submits_nothing` drop_in_flight.rs L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L236-L248) · [`delivered_result_is_owned_by_the_caller` drop_in_flight.rs L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L253-L266)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [device_future.rs 逐段笔记](../walk/packages/cuda-async/39-device_future.rs.md) · [submission.rs 逐段笔记](../walk/packages/cuda-async/51-submission.rs.md) · [drop_in_flight.rs 逐段笔记](../walk/packages/cuda-async/55-drop_in_flight.rs.md)

**类型关系**　[`Registration`](types.md#t78) · [`DeviceFutureState`](types.md#t17) · [`DeviceFuture`](types.md#t20) · [`Submission`](types.md#t96)

对读 [A34 用事件决定回收时间](A.md#a34)。取消等待留下的资源仍有回收路径。

<a id="b25"></a>

### B25　忙时转交完成事件

正常完成时先解除提交保活，再交付结果。若最后的提交引用提前消失，忙流交给事件跟踪，无法确认完成则保留资源。

**要留意的边界**　有些错误路径会延长资源寿命。只按 Rust 对象的析构时间估算显存峰值就会偏低。

**查源码**　[`DeviceFuture<T, DO>::take_completed_result` device_future.rs L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L262) · [`Drop for Submission::drop` submission.rs L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178) · [`retain_until_complete` completion.rs L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100) · [`enqueue` completion.rs L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L70)

**相关记录**　[device_future.rs 逐段笔记](../walk/packages/cuda-async/39-device_future.rs.md) · [submission.rs 逐段笔记](../walk/packages/cuda-async/51-submission.rs.md) · [completion.rs 逐段笔记](../walk/packages/cuda-core/80-completion.rs.md)

**类型关系**　[`AllocationLease`](types.md#t120) · [`Event`](types.md#t175) · [`DeviceFuture`](types.md#t20) · [`ExecutionContext`](types.md#t28) · [`Submission`](types.md#t96)

对读 [A25 释放沿用原来的流](A.md#a25)。析构和设备完成分离后，释放需要独立的完成证据。

对读 [A32 把访问变成一份租约](A.md#a32)。访问记录的寿命跟随提交与完成。

对读 [F34 最后一次读完才能释放](F.md#f34)。消费未结束之前禁止复用存储，这一原则跨越两种时间尺度。

<a id="b3"></a>

## B3　图重放要留下什么？

捕获记录可重用的工作与资源描述。回放面对的是新的流上状态，必须重新申请访问并保活图。

把一次捕获视为永久读写授权，会让回放绕开捕获之后才出现的写入冲突。

<a id="b31"></a>

### B31　结束捕获也处理失败

capture_on 在记录失败或可展开的 panic 后仍尝试结束捕获并清理句柄。末尾同步等待图上传。

**要留意的边界**　上传完成只说明可执行图已准备好。图中记录的计算还需要实际回放。

**查源码**　[`capture_on` cuda_graph.rs L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L189-L235) · [`CudaGraph<T>::capture` cuda_graph.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L261-L274)

**相关记录**　[cuda_graph.rs 逐段笔记](../walk/packages/cuda-async/35-cuda_graph.rs.md)

**类型关系**　[`GraphExecHandle`](types.md#t1) · [`CudaGraph`](types.md#t0) · [`Scope`](types.md#t3)

对读 [H23 用同流事件包围图重放](H.md#h23)。捕获开销和重放开销属于不同时间区间。

对读 [H25 按产品请求界定范围](H.md#h25)。测量请求时先决定是否把捕获、初始化等一次性准备算进去。

<a id="b32"></a>

### B32　保留描述并合并权限

捕获时保存缓存访问描述。按分配身份去重，同一块存储有一次写就保留写意图。

**要留意的边界**　去重若只取第一处读访问，会漏报后面的写。合并为写又会让部分共享机会消失。

**查源码**　[`GraphExecHandle::adopt_capture` cuda_graph.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165) · [`ExecutionContext::retain_buffer` device_operation.rs L165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L165-L176) · [`RawDeviceBuffer::allocation_id` allocation.rs L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251)

**相关记录**　[cuda_graph.rs 逐段笔记](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md) · [allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md)

**类型关系**　[`Access`](types.md#t115) · [`ExecutionContext`](types.md#t28) · [`GraphExecHandle`](types.md#t1) · [`ReplayResource`](types.md#t26) · [`Scope`](types.md#t3) · [`BufferAccess`](types.md#t27)

对读 [A31 登记整块分配的读写](A.md#a31)。按分配合并访问让图重放也能复用跨流保护。

<a id="b33"></a>

### B33　句柄与计算结果分开

take_output 用 Option::take 交出一次捕获期产生的句柄。地址和形状能先进入主机逻辑。

**要留意的边界**　捕获期并未算出数值。读取设备结果仍要在一次有效回放完成以后。

**查源码**　[`CudaGraph<T>::take_output` cuda_graph.rs L285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L285-L287) · [`CudaGraph<T>::capture` cuda_graph.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L261-L274)

**相关记录**　[cuda_graph.rs 逐段笔记](../walk/packages/cuda-async/35-cuda_graph.rs.md)

**类型关系**　[`CudaGraph`](types.md#t0)

<a id="b34"></a>

### B34　更新输入也要排队

update 在图的流上排入输入更新，并把执行上下文纳入待处理集合。

**要留意的边界**　若改在另一条流回放，需要核对更新与读取的顺序，避免图读到上一轮的数据。

**查源码**　[`CudaGraph<T>::update` cuda_graph.rs L338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L338-L354) · [`Stream::join` stream.rs L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48)

**相关记录**　[cuda_graph.rs 逐段笔记](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [stream.rs 逐段笔记](../walk/packages/cuda-core/96-stream.rs.md)

**类型关系**　[`GraphLaunch`](types.md#t2) · [`CudaGraph`](types.md#t0)

对读 [A35 跨流依赖显式定向](A.md#a35)。图的更新流与执行流不同，必须明确谁在等谁。

<a id="b35"></a>

### B35　回放时重新获取访问

GraphLaunch::execute 核验上下文，保留图句柄，逐个申请捕获资源的访问，然后才发出 cuGraphLaunch。

**要留意的边界**　复用图减少重复描述的工作，资源检查仍要逐次执行。否则捕获结束后产生的新冲突会消失在检查之外。

**查源码**　[`DeviceOp for GraphLaunch::execute` cuda_graph.rs L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433) · [`ReplayResource for BufferAccess::retain_for_launch` device_operation.rs L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L114-L119) · [`GraphExecHandle::adopt_capture` cuda_graph.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165)

**相关记录**　[cuda_graph.rs 逐段笔记](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [device_operation.rs 逐段笔记](../walk/packages/cuda-async/40-device_operation.rs.md)

**类型关系**　[`Access`](types.md#t115) · [`GraphLaunch`](types.md#t2) · [`GraphExecHandle`](types.md#t1) · [`ReplayResource`](types.md#t26)

对读 [E23 给分区规定覆盖权限](E.md#e23)。可写分区仍需在回放时重新申请当前流上的访问。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cuda-async`**　把惰性描述、调度、事件唤醒和完成后资源回收分离。提前丢弃 Future 时，已入队工作必须保留分配和访问记录。用额外状态换取 CPU 不必同步等待。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs) · [依赖依据](dependencies.md#p1) · [清单研读](../walk/packages/cuda-async/Cargo.md) · [入口研读](../walk/packages/cuda-async/README.md)
