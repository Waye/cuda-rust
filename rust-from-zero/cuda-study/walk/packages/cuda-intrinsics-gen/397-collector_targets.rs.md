# cuda-intrinsics-gen · 生成器怎样把约束传到后端？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs) · 选读 50 / 1,263 行 · 2 段 · 全文件 18 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每条记录携带版本化标记、ABI 身份、目标约束和指令选择。带后端差异的条目另列各自的要求。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L399–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs#L399-L417)　·　[下一处 · 抽查产物](../cuda-oxide-codegen/810-warp_match.rs.md)

## 选读依据

**[L399–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs#L399-L417)**　分别为 LLVM NVPTX 与 libNVVM 序列化目标信息。每份都带 PTX 版本及硬件集合，没有后端特例时列表为空。

**[L429–459](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs#L429-L459)**　将通用下限、后端差异、选择记录和可用的 LLVM 结果信息写入同一条记录。消费者能定位到具体变体，无需重新解析整套指令描述。
