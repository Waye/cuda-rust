# cuda-intrinsics-gen · 哪些量可以动态改变？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/model/contracts/memory.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/model/contracts/memory.rs) · 选读 69 / 470 行 · 3 段 · 全文件 5 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

缓存策略、传送宽度、源长度形式和适配方式是独立字段。决定动态传入多少字节之前，已经选定复制宽度。

[地图 19 · 异步补零](../../../map/decisions.md#step-19)　·　[L172–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/model/contracts/memory.rs#L172-L195)　·　[下一处 · 限制合法组合](428-cp_async.rs.md)

## 选读依据

**[L172–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/model/contracts/memory.rs#L172-L195)**　结构拒绝未知字段，缓存策略和三种传送宽度分别建模。枚举能表达一个组合，尚不足以证明它有可用的后端实现。

**[L197–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/model/contracts/memory.rs#L197-L219)**　宽度枚举映射到 4、8、16，源长度另选完整或运行时提供。后者需要携带一个额外参数，不能把最后的整数误当成宽度选择器。

**[L222–243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/model/contracts/memory.rs#L222-L243)**　控制操作另有适配方式。提交、等全部和等到剩余若干组分开，只有最后一种需要编译期常量。
