# mir-importer · 看到函数名为什么还要看类型？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs) · 选读 80 / 2,058 行 · 3 段 · 全文件 42 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

整数和浮点共享方法名，只有结合接收者的元素类型，才能得到整数 Add 或浮点 FAdd。

[地图 08 · 合并原子加](../../../map/optimization.md#step-08)　·　[L196–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L196-L214)　·　[下一处 · 验原子语义](../dialect-nvvm/980-atomic.rs.md)

## 选读依据

**[L196–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L196-L214)**　浮点减法也走 FAdd 入口，差别落在增量是否取负。因此只看最终操作种类，无法断定原始方法名。

**[L606–624](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L606-L624)**　浮点减法先建取负操作。只接受直接浮点常量的后续变换还要看取负有没有被折叠，不能假定所有常量减法都会命中。

**[L626–667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L626-L667)**　把地址、增量、结果类型、操作种类、顺序和作用域一并交给 NVVM 操作。旧值仍写回准备好的目标，随后才转入正常后继。
