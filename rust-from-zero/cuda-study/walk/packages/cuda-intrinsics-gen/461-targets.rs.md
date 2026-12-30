# cuda-intrinsics-gen · 为什么有些指令不能只存一个最低版本？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs) · 选读 104 / 923 行 · 3 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

普通条目可直接写 SM 和 PTX 的下限。带选择条件的条目须把每种硬件与对应 PTX 要求保留在一起。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L18–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L18-L58)　·　[下一处 · 生成表项](397-collector_targets.rs.md)

## 选读依据

**[L18–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L18-L58)**　先取适用的原生硬件下限，再查目标库记录的架构引入版本。若声明的 PTX 版本连这个目标都不能表达，生成阶段就拒绝。

**[L600–628](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L600-L628)**　多份硬件条件必须共享同一套选择字段名及其顺序。缺少候选或选择字段互不兼容都会报错。

**[L694–727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L694-L727)**　为具体选择值找到唯一条目后，返回其各候选的最低 PTX 摘要，同时保留完整候选表。后续按具体架构选用配对的版本。
