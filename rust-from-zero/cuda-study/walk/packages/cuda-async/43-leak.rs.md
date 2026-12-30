# cuda-async · 等不到完成凭据时由谁保留结果

[逐段目录](../../README.md) · [`cuda-async/src/leak.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/leak.rs) · 20 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

无法证明 GPU 已写完时，过早释放结果可能让它写进已复用的内存。这里负责报告泄漏，是否放弃析构由调用者决定。　[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/leak.rs#L1-L13)

<details>
<summary>逐段核对原文（2 段）</summary>

顺着[缓存结果的那条错误路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L752-L778)读。记录事件、报告失败和放弃析构这三个动作分别在哪里发生？

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/leak.rs#L1-L13)**　模块说明给出取舍。如果生产流上的工作可能仍会写结果，主机又无法证明工作已结束，立刻释放可能让后续写入落到已被复用的内存。调用方在这一分支宁可损失可回收的资源，也要保留内存寿命。没有拿到完成凭据本身并不能证明设备一定还在写。

**[L14–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/leak.rs#L14-L20)**　`pub(crate) report_leak` 只借用 `fmt::Arguments`，锁住标准错误流后写一行，忽略写入错误。调用方可以传 `format_args!`，不必先分配完整字符串。这里没有接收结果所有权，也没有测试专用分支。真正阻止析构的是[报告之后的 `mem::forget(value)`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L768-L775)，不能靠是否看见日志判断资源有没有释放。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`report_leak` L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/leak.rs#L17-L20)

</details>
