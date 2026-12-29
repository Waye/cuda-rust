# cuda-async · 为什么要把完成表和真实 GPU 反应器拆开

[逐段目录](../../README.md) · [`cuda-async/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs) · 30 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L1-L16)**　库要让 Rust 异步等待 CUDA 工作。cuda_graph、device_box、buffer、context、future、operation、error 与 launch 都公开。尤其要区分描述一次工作的对象和等待其结果的对象。

**[L17–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L17-L20)**　leak 和 loom_compat 只在内部可见。predicate 与 prelude 给外部用户组合操作与导入 API 的位置。

**[L21–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L21-L25)**　实际后端用 `AtomicU32::from_ptr` 把页锁定内存当作原子标志。loom 替换过的原子与这一表示不兼容，因此启用 loom 时排除 reactor，在 [slot_table 的后端接口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L1-L40) 侧用模拟标志检查协议。这个拆分直接限定了模型检查能证明什么。

**[L26–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L26-L30)**　调度策略是公开的扩展点，槽表与提交过程仍然私有。重新导出的 futures 提供统一导入路径。

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-async/REACTOR_AB_REPORT.md](33-REACTOR_AB_REPORT.md.md)<br>cuda-async · 如何解释唤醒策略的 A/B 报告 | 91 | 8 | 0 |
| [cuda-async/src/cuda_graph.rs](35-cuda_graph.rs.md)<br>cuda-async · 图捕获、更新与回放的三种生命期 | 705 | 25 | 15 |
| [cuda-async/src/device_future.rs](39-device_future.rs.md)<br>cuda-async · 把一次设备操作接到 Future::poll | 562 | 23 | 24 |
| [cuda-async/src/device_operation.rs](40-device_operation.rs.md)<br>cuda-async · DeviceOp 组合器如何把执行推迟到选定流之后 | 1994 | 59 | 121 |
| [cuda-async/src/loom_compat.rs](45-loom_compat.rs.md)<br>cuda-async · 在标准库和 loom 间更换同步原语 | 49 | 3 | 2 |
| [cuda-async/src/reactor.rs](48-reactor.rs.md)<br>cuda-async · 设备写一个标志，谁来唤醒任务 | 260 | 13 | 7 |
| [cuda-async/src/slot_table.rs](50-slot_table.rs.md)<br>cuda-async · 活跃位图不等于完成标志 | 658 | 21 | 20 |
| [cuda-async/src/submission.rs](51-submission.rs.md)<br>cuda-async · 即使交付对象消失也要留住设备资源 | 206 | 11 | 18 |
| [cuda-async/tests/drop_in_flight.rs](55-drop_in_flight.rs.md)<br>cuda-async · 用 GPU 事件观测取消后的析构时刻 | 289 | 13 | 16 |
| [cuda-async/tests/reactor_correctness.rs](60-reactor_correctness.rs.md)<br>cuda-async · 为完成、通知和可见性分别设断言 | 376 | 12 | 15 |
| [cuda-async/tests/support/gate.rs](61-gate.rs.md)<br>cuda-async · 把主机可控的等待条件插入设备流 | 128 | 6 | 6 |
