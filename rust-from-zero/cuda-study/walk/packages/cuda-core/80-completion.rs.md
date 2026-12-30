# cuda-core · 让事件决定何时析构

[逐段目录](../../README.md) · [`cuda-core/src/completion.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs) · 107 行 · 9 段 · 4 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

后台回收器等事件确认完成才析构。查询失败时会保留资源，因为此时无法排除设备仍在访问。　[L48–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L48-L58)

<details>
<summary>逐段核对原文（9 段）</summary>

这里没有等待某个 Future 再运行的逻辑。完成证据保存在流的事件里，待释放的所有者已经转移进闭包。对照 [显存租约](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L375)与 [显式异步释放](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1031-L1065)。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L1-L17)**　`Cleanup` 装下只能执行一次且能跨线程移动的闭包。`Pending` 用可选事件统一两类工作，一类只需离开当前线程，另一类要先观察流上的完成点。

**[L18–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L24)**　`enqueue` 首次进入时构造一次通道及工作线程。OnceLock 内保存 Option，创建失败也会成为已经初始化的状态，后续提交不会不断重试创建线程。

**[L25–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L25-L32)**　工作线程用带 1 ms 超时的接收兼顾新工作与既有事件轮询，随后 try_iter 拿走已到达的剩余项。这是检查节奏的参数，线程调度和扫描成本都可能让回收更晚。

**[L33–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L33-L47)**　扫描向量时，无事件等于可执行。事件未就绪才递增下标，swap_remove 把末项换过来时复用当前下标。就绪闭包在 catch_unwind 内执行，直到清理完成仍保持事件和其上下文有效。

**[L48–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L48-L58)**　查询出错时主动忘记该项，保留存储和租约。通道断开时对剩余项采取同样策略。若完成尚无把握，自动析构捕获对象可能让设备仍在访问的地址提前失效。

**[L59–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L59-L71)**　spawn 失败、发送失败时也不能让失败分支自动丢弃 Pending。这里有意接受可能的永久保留。入队函数本身不把这些后台错误转给调用者。

**[L72–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L72-L78)**　`defer` 不带事件，适合所有访问者都已退出后再去驱动释放的情况。它只转移执行线程，不建立新的 GPU 顺序。

**[L79–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L79-L101)**　`retain_until_complete` 在给定流上记录尾事件，失败时忘记 owner 并返回错误。成功把 owner 捕获进闭包，完成后才在后台 drop。返回成功不能证明事件后来一定可查询。

**[L102–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L102-L107)**　`retain_until_event` 接收调用者已有的 Arc 事件，避免为同一个完成点再录一次。访问表和待回收项因而可以共用同一份完成证据。

</details>
