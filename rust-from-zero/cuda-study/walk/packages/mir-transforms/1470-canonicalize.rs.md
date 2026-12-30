# mir-transforms · 同一个块两次跳回循环头会丢值吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/canonicalize.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/canonicalize.rs) · 选读 107 / 1,146 行 · 3 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

合并时记录终结指令的具体后继槽位。新块接收各条边携带的参数，统一转发给循环头。

[地图 06 · 循环展开](../../../map/optimization.md#step-06)　·　[L305–354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/canonicalize.rs#L305-L354)　·　[下一处 · 算迭代数](1466-induction.rs.md)

## 选读依据

**[L305–354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/canonicalize.rs#L305-L354)**　先验证所有终结指令及分支接口。每个来源块只枚举一次，但同一条指令中多处指向头部的后继要分别记录。任何参数数目错误都在改图前返回。

**[L355–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/canonicalize.rs#L355-L387)**　已经是唯一无条件跳转时原样保留。否则新建与头部参数同型的转发块，先装好跳转，再重定向旧边。

**[L447–470](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/canonicalize.rs#L447-L470)**　范围迭代器常先构造 Some 或 None 再汇合匹配。若各自结果确定，可直达循环体或退出块，让真实步进重新可见。两边都能到达的使用点会限制这种改写。
