# llvm-export · 何时可以用枚举排除矛盾状态？

[逐段目录](../../README.md) · [`cuda-oxide/crates/llvm-export/src/export/state.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/state.rs) · 选读 33 / 491 行 · 3 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

上限和精确形状在收集阶段需要并存，进入导出状态时已经有足够信息二选一。把这个时间点放错会丢掉前面的矛盾检查。

[地图 01 · 线程块形状](../../../map/decisions.md#step-01)　·　[L34–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/state.rs#L34-L48)　·　[下一处 · 写入 NVVM](1147-metadata.rs.md)

## 选读依据

**[L34–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/state.rs#L34-L48)**　`MaxThreads` 携带一个数，`ExactBlock` 携带三轴。一个枚举值无法同时发出两个互斥声明。但枚举不验证输入是否合法，也不能单独保证整个列表没有重复记录。

**[L50–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/state.rs#L50-L58)**　最少驻留块数另存为可选字段。选中精确形状后仍可保留这项资源分配提示。没有几何限制的入口不需要单独造一条虚假上限。

**[L111–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/state.rs#L111-L119)**　尺寸限制、集群配置、内核清单和参数对齐分表收集。查询一个入口的约束要按身份关联，不能假设第 n 项对应同一个内核。
