# cuda-async · 轮转分配的是流，谁来排执行顺序

[逐段目录](../../README.md) · [`cuda-async/src/scheduling_policies.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs) · 98 行 · 8 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

轮转计数器决定下一次选哪条流。跨流依赖仍须用事件或资源登记约束，选流顺序无法保证完成顺序。　[L61–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L61-L67)

<details>
<summary>逐段核对原文（8 段）</summary>

在有两条流的池里依次取三次，拿到的可以是 A、B、A。假如第二次操作读第一次的输出，轮转计数器能让 B 等到 A 写完吗？从 `next_stream` 的返回类型开始找证据。

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L1-L12)**　这里与驱动资源相接的类型只有 `Context` 和 `Stream`。策略保存、交出的是流的共享所有权。操作本身、完成事件和用户结果没有进入这些字段，选流与执行可以分开替换。

**[L13–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L13-L29)**　`SchedulingPolicy: Send + Sync` 只要求 `next_stream(&self) -> Result<Arc<Stream>, DeviceError>`。方法没有泛型参数，可经 `dyn SchedulingPolicy` 调用。它能报告选流失败，却没接收操作间的数据依赖。同流按实际提交顺序执行，跨流需要另外建立等待关系。

**[L30–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L30-L35)**　`impl<P: SchedulingPolicy + ?Sized> ... for Arc<P>` 先 `as_ref` 再转发。放宽 `Sized` 后，`Arc<dyn SchedulingPolicy>` 也能传给按策略泛型编写的[调度入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L366-L376)。克隆 `Arc` 会共享游标，各调用者不会分别从 0 开始。

**[L36–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L36-L45)**　`StreamPoolRoundRobin` 把流放在固定的 `Vec<Arc<Stream>>` 中，只有下一个序号需要内部可变性。池中没有忙闲标记，刚刚轮到的流即使排着长任务，也不会因另一条流空闲而被跳过。

**[L46–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L46-L59)**　`new` 预留容量后逐个请求流，全部成功才返回从 0 开始的策略。中途出错会放下已经收集的 `Arc`。构造器允许 `num_streams = 0`，循环一次也不跑，仍返回 `Ok`。默认池大小[另定为 4](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L27-L39)。

**[L60–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L60-L69)**　`fetch_add(1, Relaxed)` 取旧值再加一，旧值对池长取余后克隆相应的流。原子操作足以协调同一个计数器，不会替 GPU 生成依赖，也不保证先拿号的主机线程先提交。空池到这里才会因除数为零而 panic，`Result` 没有接住这个前提。

**[L70–93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L70-L93)**　`SingleStream::from_stream` 接受现成的 `Arc`，便于沿用调用者已经排过工作的队列。`new` 才向设备请求流并传播错误。`stream()` 借出内部 `Arc`，只观察时无需增加引用计数。

**[L94–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L94-L98)**　单流策略每次克隆同一个句柄，省去计数和取余。相邻工作确实提交到同一条流时可以利用流内顺序。若需要让另一条流消费结果，仍要在合适位置[记录事件并等待](../cuda-core/96-stream.rs.md)。

</details>

<details>
<summary>按函数名查定义（8 项）</summary>

## 直接查定义

[`SchedulingPolicy::next_stream` L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L27-L27) · [`SchedulingPolicy for Arc<P>::next_stream` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L31-L33) · [`StreamPoolRoundRobin::new` L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L48-L57) · [`SchedulingPolicy for StreamPoolRoundRobin::next_stream` L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L61-L67) · [`SingleStream::from_stream` L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L77-L79) · [`SingleStream::new` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L82-L86) · [`SingleStream::stream` L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L89-L91) · [`SchedulingPolicy for SingleStream::next_stream` L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L95-L97)

</details>
