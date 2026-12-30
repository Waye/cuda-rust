# dialect-cute · 五个操作都能通过局部检查就够了吗？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs) · 选读 93 / 133 行 · 3 段 · 全文件 7 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

局部检查负责操作数类型、网格一致性和结果顺序。它无法单独证明一条退出边不会错误地执行取块操作。

[地图 13 · 常驻调度](../../../map/optimization.md#step-13)　·　[L26–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs#L26-L50)　·　[下一处 · 沿回边检查](3068-scheduler.rs.md)

## 选读依据

**[L26–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs#L26-L50)**　构造初始状态、判断有无工作、取当前块、解码、推进。每一步都能独立验证，推进返回 u64，供下一轮判断使用。

**[L53–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs#L53-L90)**　只把操作的网格从 16×16 改成 8×32，结果类型依旧记着旧网格，触发拒绝。另一个反例直接拿一个普通 u64 去取坐标，同样不合法。

**[L104–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs#L104-L133)**　固定四个结果的顺序为线性编号、M、N、批次。导入器和导出器必须就这些位置达成一致，即使 Rust 端只接收后三个。
