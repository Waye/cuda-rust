# cutile · 多个 CPU 线程怎样共享一次编译

[逐段目录](../../README.md) · [`cutile-rs/cutile/src/tile_kernel/compilation_flights.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs) · 405 行 · 13 段 · 17 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一个键只让一个请求在表锁外执行编译，其他请求等待它发布结果。失败后仍须允许后续请求重试。　[L160–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L160-L184)

<details>
<summary>逐段核对原文（13 段）</summary>

只在 experimental-tune 下参与。把一次正在编译的任务和已经装进 CUDA 的缓存分开看。调用者持有结果期间，普通启动可以找到它。最后一个人放下结果时，注册表不再长期占用这份 CPU 产物。

## 按源码顺序

**[L1–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L1-L45)**　State 标明运行线程、就绪 Arc、中断或错误文本。每个 Flight 有自己的互斥锁与条件变量。Registry 的总表只留弱引用。Default 建空表，测试另有通知通道。

**[L46–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L46-L66)**　`Lease` 持有键与强引用。unregister 在表锁内先核对指针身份，因为同一个键可能已经属于一次新尝试。老任务不能删除后来者。

**[L67–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L67-L84)**　Drop 在持有总表锁时完成查强引用数、比较身份、移除与释放。如果先解锁再由字段自动释放，两名最后持有者可能各自看到计数为 2，留下无主弱引用。

**[L85–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L85-L114)**　Artifact 同时握有产物与注册租约，Deref 只返回值。OwnerGuard::drop 在展开栈时写入 Interrupted，注销并唤醒等待者，让其他人有机会接手。

**[L115–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L115-L130)**　`check` 处理可选取消令牌。interrupted 从两种包装错误里恢复 CompileInterrupted。等待者对可接手的取消和需要显式处理的编译错误反应不同。

**[L131–159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L131-L159)**　`compile` 先检取消，在总表锁内尝试升级旧弱引用，否则安装正在运行的新任务。出锁再构造本线程的 Lease。用 Option 持有只执行一次的闭包，等待期间不消费。

**[L160–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L160-L184)**　负责人在表锁外执行闭包，再检查取消。根据结果发布 Ready、Interrupted 或 Failed。失败要注销，正常返回前解除展开保护并唤醒所有等待者。

**[L185–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L185-L212)**　等待者查自己的控制令牌。成功则共享 Arc。Interrupted 回到外层重新竞选。Failed 把本次错误传给已等待的人。若正在编译者是自己，直接报递归错误，避免等自己。

**[L213–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L213-L230)**　测试可精确得知有人已等。条件变量每 10 毫秒有机会重新看取消和状态。这一时长属于等待轮询粒度，不能拿来估计编译耗时。

**[L231–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L231-L269)**　首个测试用有超时的通道对齐两个调用，第二个闭包一旦执行就 panic。最后核对两人看到同一个 Arc，作用域退出后注册表为空。

**[L270–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L270-L302)**　256 个键各持有两份结果，两个线程用屏障同步析构。它验证 L67 要求的释放时序，测试结束还要查总表是否为空。

**[L303–360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L303-L360)**　先让等待者取消，负责人仍交出 42。反过来负责人取消时，等待者用自己的闭包生成 42，不能拿到已被丢弃的 1。

**[L361–405](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L361-L405)**　普通错误不能阻止将来重试。同线程、同键嵌套必须立即退出。最后让负责人在别人开始等后 panic，等待者仍能完成编译。

</details>

<details>
<summary>按函数名查定义（17 项）</summary>

## 直接查定义

[`Default for Registry<K, V>::default` L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L37-L43) · [`Lease<'_, K, V>::flight` L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L53-L55) · [`Lease<'_, K, V>::unregister` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L56-L64) · [`Drop for Lease<'_, K, V>::drop` L68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L68-L82) · [`std::ops::Deref for Artifact<'_, K, V>::deref` L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L93-L95) · [`Drop for OwnerGuard<'_, '_, K, V>::drop` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L104-L112) · [`check` L115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L115-L120) · [`interrupted` L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L122-L129) · [`Registry<K, V>::compile` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L132-L228) · [`tests::recv` L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L236-L239) · [`tests::concurrent_callers_share_one_result_and_drop_unregisters_it` L242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L242-L268) · [`tests::simultaneous_last_holders_leave_no_stale_entries` L271](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L271-L301) · [`tests::cancelled_waiter_does_not_cancel_owner` L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L304-L331) · [`tests::interrupted_owner_is_retried_by_a_live_waiter` L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L334-L359) · [`tests::compiler_error_does_not_poison_future_attempts` L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L362-L370) · [`tests::recursive_same_key_is_an_error_instead_of_a_deadlock` L373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L373-L383) · [`tests::panic_releases_waiters_and_allows_retry` L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L386-L404)

</details>
