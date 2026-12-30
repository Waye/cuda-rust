# lean-exporter · 一个下标比较怎样成为可移除的候选？

[逐段目录](../../README.md) · [`cuda-oxide/crates/lean-exporter/src/translate/program.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs) · 选读 95 / 4,380 行 · 5 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

从条件出发跟踪到指针，再跟到真正访问它的操作。共享内存路径要求下标值、声明长度、数组身份和实际使用共同匹配。

[地图 17 · 保留断言](../../../map/optimization.md#step-17)　·　[L1376–1382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L1376-L1382)　·　[下一处 · 检查证明](1128-runner.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L1376–1382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L1376-L1382)**　到达前驱数量不为一的块时清空尚未配对的检查，防止把一条分支上的判断错误地归给合流后的访问。

**[L2599–2622](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L2599-L2622)**　所有断言都先记录编号与条件。可以识别为切片长度比较或常量上界比较的，再保存原操作句柄，等待后续地址计算。

**[L3380–3407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L3380-L3407)**　共享数组先核对元素大小。逆向查找相同下标值和相同上界的候选，取出后还要确认该数组列入防越界验证范围，才把这条检查绑定到新指针。

**[L3480–3496](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L3480-L3496)**　处理共享读取时再检查元素大小，取走指针对应的记录并去重。只做地址运算而没有实际读取，无法在这里把检查提升为候选。

**[L4221–4239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L4221-L4239)**　输出字段 proven_assert_ops 来自候选集合。此处还要检查跨块值逃逸，真正调用证明工具和擦除 IR 的步骤都在外层。

</details>
