# cuda-async · 用 GPU 事件观测取消后的析构时刻

[逐段目录](../../README.md) · [`cuda-async/tests/drop_in_flight.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs) · 289 行 · 13 段 · 16 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

堵住流，轮询一次再丢弃 Future。观察析构时尾部事件是否完成，就能区分取消等待和提前释放。　[L196–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L196-L219)

<details>
<summary>逐段核对原文（13 段）</summary>

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L1-L30)**　判据是输出最后一次析构时，同一流在工作尾部的事件是否已完成。测试让 GPU 在明确的门前等待，避免用“这次应该足够慢”猜测工作仍在运行。

**[L31–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L31-L43)**　新线程隔离线程本地状态，join 传出失败。无状态 RawWaker 的 clone 复制相同 vtable，通知和销毁不触碰空指针。主动 poll 只用于检测状态，唤醒行为另由 [替换测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L214-L253) 检查。

**[L44–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L44-L57)**　绑定第零号设备后用原始驱动分配，返回码成功才 assume_init。内存指针是测试夹具的裸地址，这个文件没有配对的显式释放，不能直接照搬成长期运行的分配器。

**[L58–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L58-L79)**　`Tracked::drop` 查询自带的设备事件，把成功完成记为 true。查询错误也按未完成处理。日志共享给测试线程，避免靠打印先后猜析构顺序。

**[L80–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L80-L119)**　`SlowOp::execute` 先累加执行次数。需要门时，先把门的 Arc 留给提交再在流首排等待。接着提交多次异步 memset 并检查每次状态。尾部记录事件，向 ctx 留一份 Tracked，另交给普通返回值。

**[L120–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L120-L154)**　`into_future` 使用设备策略调度，调度失败变成失败 Future。慢操作在同一块 64 MiB 上重复 32 次，`gated_op` 在普通配置上只增加门。

**[L155–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L155-L172)**　`block_on_with_deadline` 用一次 poll 加一次短睡眠反复探测，超时即失败。它能检测不完成，却无法证明依赖通知的执行器一定收到唤醒。

**[L173–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L173-L195)**　首先在不设门的路径上预热，避免驱动、扫描线程及槽位表的初始化被锁在等待之后。

**[L196–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L196-L219)**　连做四轮。关门时第一次 poll 必须 Pending，drop 后日志数量保持原值。只有检查完才主动开门，然后限时等待多一条记录。由此分别观察取消可以及时返回与资源延迟退休。

**[L220–232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L220-L232)**　最后核对恰有四条且事件全为已完成。只看事件会漏掉永不释放，只看数量会漏掉过早释放。

**[L233–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L233-L249)**　未经 poll 直接取消，执行计数必须为零且无输出析构。这里检验惰性提交的边界。

**[L250–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L250-L267)**　正常交付后日志仍空。由调用者丢掉最后一份结果才观察到一次 true，说明 Future 完成与结果所有权转移可以分别检查。

**[L268–289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L268-L289)**　连续八次轮询后取消，再完整运行四轮。断言后继操作能完成且已观察到的析构都安全。这里没逐个要求前八轮为 Pending，严格的在途证明在前面的关门用例。

</details>

<details>
<summary>按函数名查定义（16 项）</summary>

## 直接查定义

[`on_fresh_thread` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L31-L33) · [`noop_waker` L35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L35-L42) · [`noop_waker::noop` L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L36) · [`noop_waker::clone` L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L37-L39) · [`bind_device` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L44-L48) · [`alloc_device` L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L50-L56) · [`Drop for Tracked::drop` L74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L74-L77) · [`DeviceOp for SlowOp::execute` L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L93-L117) · [`IntoFuture for SlowOp::into_future` L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L123-L129) · [`slow_op` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L137-L146) · [`gated_op` L148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L148-L153) · [`block_on_with_deadline` L155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L155-L171) · [`dropping_in_flight_future_returns_promptly_and_retires_owners` L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L180-L231) · [`dropping_unpolled_future_submits_nothing` L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L236-L248) · [`delivered_result_is_owned_by_the_caller` L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L253-L266) · [`later_pipelines_complete_after_cancellations` L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L270-L289)

</details>
