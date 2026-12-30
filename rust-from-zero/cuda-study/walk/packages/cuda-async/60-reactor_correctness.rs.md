# cuda-async · 为完成、通知和可见性分别设断言

[逐段目录](../../README.md) · [`cuda-async/tests/reactor_correctness.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs) · 376 行 · 12 段 · 15 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

唤醒只说明任务获得了再次轮询的机会。逐轮换一个填充值再读回，才能检验通知后数据是否已经可见。　[L160–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L160-L184)

<details>
<summary>逐段核对原文（12 段）</summary>

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L1-L30)**　设计刻意分两层。每个 Future 在它自己的调度线程上 poll，多个线程能共同使用进程内的 reactor。需要确定尚未完成时，显式用 [设备等待门](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L54-L73)。同步模式从进程启动环境传入。

**[L31–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L31-L51)**　每个用例在新线程运行，避免继承前一个用例的线程本地上下文。MemsetOp 存储地址、大小、轮次、写入值和可选门。

**[L52–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L52-L83)**　`execute` 先用 ctx 保活并安装门，再把多次异步填充排入同一个流。遇到驱动错误提前退出。`into_future` 从默认设备策略调度，保留失败路径。

**[L84–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L84-L111)**　绑定设备、申请裸缓冲区和同步读回是一组测试专用辅助函数。`slow_op` 默认做 16 轮填充，耗时不作为判断是否 Pending 的条件。裸分配在本文件无逐次 free。

**[L112–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L112-L137)**　`FlagWaker` 把“收到了通知”保存在布尔原子里，再 unpark 当前等待线程。两只 waker 可指向同一线程，仍有独立标记。这里能区分收件者，无法从布尔量恢复通知总次数。

**[L138–159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L138-L159)**　`block_on_with_deadline` 每次 Pending 后最多停 1 ms，再次 poll。20 s 是超时上界。定时重试足以检查最终完成，要证明真正有 wake 还须显式观察标志。

**[L160–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L160-L184)**　8 轮分别写 0xA0 到 0xA7。每轮等待后读回缓冲区开头 4096 字节，逐字节核对。验证的是所抽样内容，不覆盖整块 64 MiB。

**[L185–213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L185-L213)**　关门后首次 Pending，随后主动触发四次 wake，每次重新 poll 都必须 Pending。放行后再等正常完成，避免在 Ready 后重复 poll。

**[L214–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L214-L254)**　先以 A 再以 B 登记。开门后循环只观察 B 的原子标志，不靠 poll 猜通知已到。随后要求 A 没被通知且 B 的下一次 poll 得到 Ready。这一例能发现只保存初始 waker 的实现。

**[L255–296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L255-L296)**　一次备好 32 个门，避开页锁定内存分配释放可能引起的同步。先预热，每一轮确认 Pending 后取消再放行。显式同步设备，之后再执行八轮并读回正确值。槽位精确回收次序另由模型测试约束。

**[L297–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L297-L321)**　200 次顺序小操作，各填充两次 8 MiB，末尾抽查最后的 199。连续成功不能证明某一刻扫描线程已 park，注释明确保留了这个区别。

**[L322–376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L322-L376)**　并发用例先在协调线程建立设备，每个工作线程再初始化自己的视图和独立缓冲区。8 线程各做 40 次，每线程写不同字节并检查自己的结果。join 把子线程的失败传回。它给共享注册和收割路径施加负载，不穷举所有调度。

</details>

<details>
<summary>按函数名查定义（15 项）</summary>

## 直接查定义

[`on_fresh_thread` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L31-L33) · [`DeviceOp for MemsetOp::execute` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L54-L69) · [`IntoFuture for MemsetOp::into_future` L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L75-L81) · [`alloc_device` L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L84-L92) · [`read_device` L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L94-L99) · [`slow_op` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L102-L110) · [`ArcWake for FlagWaker::wake_by_ref` L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L123-L126) · [`flag_waker` L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L129-L136) · [`block_on_with_deadline` L139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L139-L155) · [`notification_path_completes_and_data_is_visible` L168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L168-L183) · [`spurious_wake_repolls_to_pending_then_completes` L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L191-L212) · [`completion_wakes_the_latest_registered_waker` L218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L218-L253) · [`cancellation_does_not_corrupt_later_pipelines` L259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L259-L295) · [`sequential_submissions_complete` L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L301-L320) · [`concurrent_submitters_share_one_reactor` L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L331-L376)

</details>
