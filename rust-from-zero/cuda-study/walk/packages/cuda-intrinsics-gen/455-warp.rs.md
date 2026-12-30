# cuda-intrinsics-gen · 地址匹配为什么不能误选 32 位变体？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs) · 选读 97 / 1,702 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

比较掩码同为 u32，比较的键却有 32 和 64 位两种。做地址分组时要保留完整的 64 位键。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L594–640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs#L594-L640)　·　[下一处 · 拆开门槛](461-targets.rs.md)

## 选读依据

**[L594–640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs#L594-L640)**　同样选择 Any，32 位条目使用 i0045，64 位条目使用 i0046。后者同时指定 Rust 的 u64、LLVM 的 i64、NVVM 操作名及四种指令选择。

**[L690–728](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs#L690-L728)**　核对执行 lane、掩码参与约定、操作数编码、ABI 编号和公开路径。原始调用仍保留 unsafe 和必须使用结果的约束。

**[L744–754](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs#L744-L754)**　核对 warp 范围、收敛要求、效果与两个版本下限。仅从返回值是一个整数掩码，推不出这是一条可以任意移动的纯计算。
