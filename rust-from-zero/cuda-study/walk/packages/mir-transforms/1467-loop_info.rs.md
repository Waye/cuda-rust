# mir-transforms · 含多个 continue 的循环怎么算一个？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs) · 选读 83 / 316 行 · 3 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

从控制流的支配关系识别回边，按共同的循环头分组。回到同一个头的两条边可以属于同一循环。

[地图 06 · 循环展开](../../../map/optimization.md#step-06)　·　[L97–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs#L97-L116)　·　[下一处 · 合并回边](1470-canonicalize.rs.md)

## 选读依据

**[L97–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs#L97-L116)**　若后继支配当前块，这次跳转就回到一个此前必经的块。按后继分组，避免按源码位置猜哪些跳转是循环。

**[L118–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs#L118-L151)**　从各条回边的起点逆向收集前驱。先把头放入已见集合，避免继续越过循环入口。按区域顺序处理循环头，编号不受指针哈希顺序影响。

**[L226–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs#L226-L254)**　提取循环外通向头部的唯一前驱。缺少入口或存在多个外部前驱时返回空值，下游不能随意挑一个初值。
