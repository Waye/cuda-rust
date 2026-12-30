# cuda-oxide-codegen · 为什么默认构建看不到这个变换？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs) · 选读 43 / 340 行 · 2 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

合并是一个按名称选择的 MIR 变换，注册位置在 mem2reg 之后。空配置不会因为注册表中有它就自动执行。

[地图 08 · 合并原子加](../../../map/optimization.md#step-08)　·　[L90–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs#L90-L123)　·　[下一处 · 按地址分组](840-warp_aggregate_constant_fp_atomics.rs.md)

## 选读依据

**[L90–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs#L90-L123)**　先把所有名字解析完，再拒绝重复，最后按阶段筛选。后半段写错时不会先运行前半段。

**[L145–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs#L145-L153)**　注册名是 `warp-aggregate-constant-fp-atomics`。构建配置从[可选流水线变量](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L210-L223)取选择串，适合单独对比开启与关闭的结果。
