# cuda-core · 读懂 fork 和 join 的方向

[逐段目录](../../README.md) · [`cuda-core/src/stream.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs) · 70 行 · 5 段 · 5 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

`a.join(b)` 让 a 后续的工作等待 b 已经排入的工作。调用返回时，主机仍不能据此直接读取设备结果。　[L40–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L40-L48)

<details>
<summary>逐段核对原文（5 段）</summary>

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L1-L28)**　模块重导出 Stream 与旧名 CudaStream。`priority` 在上下文绑定后通过驱动读实际优先级。只有调用成功才从 MaybeUninit 取整数，数值越小优先级越高。

**[L29–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L29-L39)**　`fork` 创建新非阻塞流，让新流 join 当前流。得到一个分叉点，两条流此后可以继续排各自的工作。

**[L40–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L40-L48)**　`join` 的接收者是消费者。在 other 上 record_event，把等待插进 self。它只覆盖对方记录点以前的工作，不能约束对方后来入队的写入。

**[L49–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L49-L61)**　`record_event` 创建并立即在本流记录。None 默认关闭计时，适合建立顺序。要测耗时需启用计时，此快照的实现名见 [Event::elapsed_time](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L670-L686)。不能只照注释里的旧名称猜调用。

**[L62–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L62-L70)**　`wait` 委托 [wait_event](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L857-L879)。这里只安排后续设备工作等待事件。主机要读取设备完成后的结果，另有 synchronize 或完成通知路径。

</details>
