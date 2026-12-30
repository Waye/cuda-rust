# mir-lower · 两个分支都去同一块，为什么必须复用提取结果

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs) · 选读 142 / 731 行 · 4 段 · 全文件 12 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

合流处的结构体已经成了块参数，依赖栈槽的优化难再拆它。拆成标量后，同一前驱送来的重复边必须给出同一个 SSA 值。

[地图 03 · 消除局部槽](../../../map/compiler.md#step-03)　·　[L59–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L59-L64)　·　[下一处 · 安放剩余槽](1439-entry_allocas.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L59–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L59-L64)**　每个参数最多拆出 16 个标量叶子，限制寄存器压力。超过预算就保留整个参数，[递归检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L327-L362)对嵌套字段共用计数。

**[L100–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L100-L128)**　用终结操作和后继序号记录每条边。同一终结操作可以有两条边都指向本块。跳过入口块，避免改变函数参数。

**[L166–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L166-L202)**　先确认所有前驱都能通过分支接口修改。逐叶添加新块参数，再在块头重组原值，旧用户暂时不用改变。

**[L203–272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L203-L272)**　把提取结果按终结操作和原聚合值缓存。若两边独立重算，值虽等价却有不同的 SSA 身份，导出 PHI 会失败。最后倒序删旧参数，避免下标漂移。

</details>
