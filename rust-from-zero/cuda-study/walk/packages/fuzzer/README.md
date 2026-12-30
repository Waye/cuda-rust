# fuzzer · 用小型 trace 比较两个执行结果

[逐段目录](../../README.md) · [`cuda-oxide/crates/fuzzer/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs) · 26 行 · 2 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

设备端把中间值压进一份短 trace，便于快速对比两个后端。摘要相同并不能证明每个中间值相同。　[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs#L1-L15)

<details>
<summary>逐段核对原文（2 段）</summary>

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs#L1-L15)**　设备侧用单个 u64 状态，将不同标量的中间值通过 TraceValue、TraceDump 汇入。比逐步回传所有中间量省传输，但最终一个数相同不能证明所有中间步骤都完全相同。

**[L16–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs#L16-L26)**　测试构建允许主机 std，其余构建使用 no_std。trace_reset、dump_var、trace_finish 组成一轮记录的入口。源码生成和多次运行的组织由外部工具负责。

</details>
