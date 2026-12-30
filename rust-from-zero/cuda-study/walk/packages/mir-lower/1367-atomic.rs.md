# mir-lower · 没被合并的读改写怎样保留更强顺序？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs) · 选读 80 / 801 行 · 3 段 · 全文件 20 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

共享的读改写路径保留作用域，按顺序在 LLVM 原子指令前后补围栏。判断最终语义要连同周围指令一起看。

[地图 08 · 合并原子加](../../../map/optimization.md#step-08)　·　[L89–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L89-L123)

## 选读依据

**[L89–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L89-L123)**　Device 和 Block 映射为不同的命名作用域，System 用默认系统范围。浮点加继续映射为 FAdd。

**[L652–675](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L652-L675)**　对私有存储另走专门路径。对其余存储，Release 和 AcqRel 先生成释放围栏，SeqCst 先生成顺序一致围栏。

**[L676–696](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L676-L696)**　读改写自身用 Monotonic，Acquire 或 AcqRel 在后方追加获取围栏，SeqCst 再加顺序一致围栏。返回值仍取这条原子指令的旧值。
