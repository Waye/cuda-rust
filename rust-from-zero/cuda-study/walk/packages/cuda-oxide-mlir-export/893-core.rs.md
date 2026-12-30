# cuda-oxide-mlir-export · 同一约束怎样换一种表示送到 CUTLASS？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs) · 选读 74 / 2,057 行 · 3 段 · 全文件 53 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先处理精确形状，再处理余下的上限和驻留提示。处理顺序决定了是否会把两份互斥信息一起交出去。

[地图 01 · 线程块形状](../../../map/decisions.md#step-01)　·　[L163–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L163-L191)

## 选读依据

**[L163–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L163-L191)**　带正确内核标记的函数才进入这条分支。转换几何和集群属性后再展开切片 ABI。普通辅助函数无需承接入口的几何约束。

**[L310–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L310-L333)**　三轴要么全无，要么齐备且是正数。齐备时移除旧上限并写入一个三元素数组。少一个轴就报错，避免把不完整信息当成较宽松的启动承诺。

**[L335–355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L335-L355)**　剩下的总数上限才改为三元素数组。最少驻留块数独立变成带命名空间的整数属性。如果只在前端保留这个数，下游的寄存器预算就缺少对应输入。
