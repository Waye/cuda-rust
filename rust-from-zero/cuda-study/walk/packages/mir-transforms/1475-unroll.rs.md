# mir-transforms · 已知次数后还要防什么？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/unroll.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs) · 选读 170 / 2,145 行 · 5 段 · 全文件 42 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

完整展开会把计数器换成一串常量。必须先排除源整数类型回绕、循环外使用失效和代码增长过大。部分展开则保留原循环处理余数。

[地图 06 · 循环展开](../../../map/optimization.md#step-06)　·　[L203–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L203-L230)　·　[下一处 · 传递禁令](1473-nounroll.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L203–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L203-L230)**　对[复制数、块数和操作条数的上限](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L101-L114)分别计费。即使循环体只有一个大块也可能因操作太多被拒绝。

**[L1229–1264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L1229-L1264)**　计数器和带常量偏移的退出条件都要验证取值范围。先算出所有常量再改控制流，避免失败后留下半个变换。

**[L1299–1344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L1299-L1344)**　各副本接收上一份传来的值。最后一次执行结束的计数器还要再前进一步。无提前退出时，循环外直接引用旧头参数的地方也需要重绑定。

**[L1432–1464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L1432-L1464)**　部分展开只处理递增方向的比较。常量步长要检查整组跨度和偏移是否可表示，动态步长需要重放组内比较。

**[L1645–1671](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L1645-L1671)**　整组能执行就进入第一份副本，否则把当前值传给原循环。原来的边界判断继续负责不足一组的迭代。

</details>
