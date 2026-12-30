# dialect-nvvm · 换成值以后怎样防止漏掉一组寄存器？

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs) · 选读 68 / 1,507 行 · 3 段 · 全文件 49 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

NVVM 方言把槽数、结果数和描述符对数关联起来。即使上游生成了错误的扁平列表，这里也能按数量和类型检查。

[地图 07 · 异步累加器](../../../map/optimization.md#step-07)　·　[L1416–1441](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs#L1416-L1441)　·　[下一处 · 核指令顺序](../mir-lower/1389-wgmma.rs.md)

## 选读依据

**[L1416–1441](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs#L1416-L1441)**　读取等待深度属性。结果数必须是非零的 32 的倍数，除以 32 后须等于 N+1。

**[L1442–1462](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs#L1442-L1462)**　去掉同样多的累加输入后，剩下的每两个描述符对应一次提交。提交数至少覆盖全部槽，奇数个描述符会失败。

**[L1464–1484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs#L1464-L1484)**　累加输入与输出逐项要求 f32，描述符逐项要求 u64。这里验证接口，槽身份和等待先后已经在融合前核对。
