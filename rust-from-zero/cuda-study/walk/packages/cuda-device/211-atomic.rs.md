# cuda-device · 同样是 fetch_add，哪些行为能被观察到？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/atomic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs) · 选读 28 / 633 行 · 2 段 · 全文件 0 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

作用域由原子类型表达，顺序由调用参数表达，返回值是本次写入前的旧值。即使不接收旧值，其他线程也可能观察到中间状态。

[地图 08 · 合并原子加](../../../map/optimization.md#step-08)　·　[L13–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L13-L31)　·　[下一处 · 恢复操作](../mir-importer/1227-atomic.rs.md)

## 选读依据

**[L13–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L13-L31)**　Device、Block、System 决定参与范围。Relaxed、Acquire 等决定顺序要求，两者是独立条件。不能由 Relaxed 推出只在 warp 内可见。

**[L446–454](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L446-L454)**　浮点接口仍会返回更新前的值。设备外执行会进入不可达分支，不能直接用主机调用该函数测试 GPU 行为。
