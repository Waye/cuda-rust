# cuda-async · 设备写一个标志，谁来唤醒任务

[逐段目录](../../README.md) · [`cuda-async/src/reactor.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs) · 260 行 · 13 段 · 7 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

GPU 写完成标志，主机扫描线程负责取出等待者并唤醒任务。定位卡住的 Future 时要分别检查这两步。　[L131–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L131-L191)

<details>
<summary>逐段核对原文（13 段）</summary>

把事件处理拆成两个问题。哪个槽的完成位已经到达，哪个任务应收到通知？前者由设备对页锁定存储写入，后者由主机发布的 Registration 回答。访问交接规则放在 [独立槽表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L102-L205)。

## 按源码顺序

**[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L1-L35)**　模块说明将分散的回调换成流尾写入与共享扫描线程的动机。正常扫描只看内存，故障时仍要回到驱动，因为不可恢复错误可能让排在故障之后的标志写入永远不会执行。

**[L36–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L36-L53)**　槽数为 1024，连续空转 10000 轮后进入较慢的处理阶段，停滞时约每 2 ms 考虑探测一次。线程调度和其他活跃请求会改变实际时刻，常量并不保证故障响应上界。

**[L54–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L54-L74)**　`CudaFlags` 封装宿主可见地址，flag 以 AtomicU32 暴露对应槽。静态存活、有效映射、对齐与设备写对主机可见共同支撑这次 unsafe 转换。原子 API 单独并不能把普通任意地址变成设备可见。

**[L75–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L75-L88)**　`Registration` 保存共享唤醒状态及流。`Reactor` 持有带这一载荷的槽表、设备侧地址和扫描线程句柄。宿主读和设备写使用不同地址表示，指向同一份映射存储。

**[L89–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L89-L98)**　internal 统一包装初始化及登记错误。`reactor` 在首个有当前上下文的注册线程上通过 OnceLock 初始化，结果含失败信息也会缓存。

**[L99–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L99-L130)**　申请可映射且 PORTABLE 的页锁定区，清零后取得设备别名。再启动扫描线程，建槽表并保存可用于 unpark 的句柄。本文件没有在映射后续初始化失败分支回收先前的分配。

**[L131–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L131-L153)**　`scan_loop` 等初始化结果可见，复用 woken 与 faulted 两个向量，避免每次扫描都重建输出容器。普通扫描有进展时先离开槽表操作再逐一 signal，缩短临界区。

**[L154–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L154-L168)**　可休眠的条件是 n_armed 为零。本轮零收获可能只是设备还没写完，不能据此休眠。idle→active 的线程令牌让提前到达的 unpark 在下一次 park 仍然可用。

**[L169–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L169-L192)**　长时间无进展后按时间决定是否探测。已完成的记录调用 signal，故障路径仅 wake，再交 [下一次轮询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L394-L443)读取驱动状态。之后让出时间片。

**[L193–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L193-L212)**　`probe_stale_slots` 每一轮创建小向量，按流句柄复用这一轮的探测结果，同一流上多个排队任务减少重复驱动查询。扫描向量查重的成本仍取决于活跃流的数量。

**[L213–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L213-L224)**　`stream_is_faulted` 绑定失败先返回 false，保留待处理项。只有明确探测为 Faulted 才按故障处理。回收的前提是旧写入不会在以后落到复用的槽中。

**[L225–247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L225-L247)**　`register` 要求流有效且上下文当前。领不到槽即返回内部错误。先清零再排入 cuStreamWriteValue32，按槽号和 u32 大小计算设备地址，驱动拒绝写入时立刻归还未发布的槽。

**[L248–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L248-L260)**　注册对象保留唤醒状态与流，publish 返回是否发生了从空到非空的转换。只有这时 unpark。代码注释的吞吐量百分比来自原作者场景，本机结果另见[实验记录](../../checks.md)。

</details>
