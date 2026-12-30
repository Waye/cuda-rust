# dialect-cute · 怎样独立验证三种归还动作？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs) · 选读 83 / 395 行 · 3 段 · 全文件 19 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

保持乘加形状不动，分别删除最终释放、许可交还和累加槽归还。三种错误都能得到对应诊断。

[地图 03 · 张量内存寿命](../../../map/optimization.md#step-03)　·　[L113–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs#L113-L137)

## 选读依据

**[L113–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs#L113-L137)**　固定两个 B 分区和每个 CTA 的局部布局。测试将输入流水线设为五槽，零传输字节的累加器流水线设为单槽。

**[L290–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs#L290-L333)**　正例使用 group 2、512 列和完整操作。对照组分别省掉释放、漏交许可、换成单 CTA 或缩减到 256 列，逐项断言错误原因。

**[L359–372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs#L359-L372)**　仅移除 `sm100_accumulator_release` 仍会失败。最终释放整块 TMEM 不能替代每轮计算之间的累加槽交接。
