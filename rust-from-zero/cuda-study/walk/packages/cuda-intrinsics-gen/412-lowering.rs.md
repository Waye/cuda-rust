# cuda-intrinsics-gen · 哪些信息由生成器写死，哪些仍留给编译时判断？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/render/lowering.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/lowering.rs) · 选读 79 / 2,370 行 · 3 段 · 全文件 43 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

每个方言操作派生一个转换实现，固定策略与宽度，下游公用转换器再按所选后端构造调用或汇编。

[地图 19 · 异步补零](../../../map/decisions.md#step-19)　·　[L1108–1134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/lowering.rs#L1108-L1134)　·　[下一处 · 区分两个后端](../mir-lower/1372-cp_async.rs.md)

## 选读依据

**[L1108–1134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/lowering.rs#L1108-L1134)**　把缓存策略、固定字节数、有无额外参数和 LLVM 标识符放进生成的调用。实际要读的字节数仍在原操作里，没有变成编译选项。

**[L1135–1157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/lowering.rs#L1135-L1157)**　同一生成路径给提交和两类等待选择不同操作名。完成条件不会从前一条复制的宽度推算。

**[L1158–1186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/lowering.rs#L1158-L1186)**　对接 mbarrier 时还要区分普通到达和不增加计数的到达，以及指针所在空间。不能把这组操作当作普通等待组的另一种拼法。
