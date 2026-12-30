# cute-rs · 有限的线程块怎样覆盖更大的问题？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs) · 选读 113 / 601 行 · 5 段 · 全文件 31 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

设物理网格宽度为 W，逻辑编号 i 只会交给编号 i % W 的线程块。各线程块独自按固定步长前进，无需争用全局计数器。代价是工作量按块数均分，慢块的耗时不会自动转给别人。

[地图 13 · 常驻调度](../../../map/optimization.md#step-13)　·　[L163–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L163-L179)　·　[下一处 · 保留形状](../mir-importer/1191-mod.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L163–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L163-L179)**　CPU 构造器排除零个执行者和越界的编号。合法状态只需要当前编号和步长。这里允许执行者多于工作块，超出的执行者第一次检查就会退出。

**[L229–248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L229-L248)**　主机把 SM 数乘以每个 SM 可同时驻留的线程块数，再用逻辑块数封顶。乘法先扩到 64 位，最后检查返回值能否放进 u32。每个 SM 的容量要按编译后内核的资源占用查询。

**[L422–449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L422-L449)**　先判断线性编号严格小于总数。解码用两次除法，先拆 M，再拆 N，最后剩批次。改变维度顺序会改变地址，即使总块数不变。

**[L463–469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L463-L469)**　步长是物理网格宽度。饱和加法使已经走出末尾的游标不会因无符号回绕重新变成有效编号。

**[L512–552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L512-L552)**　测试给 256 块输出配 170 个执行者。位图分别检查重复和遗漏，还将坐标编码回原编号。另一个断言核对 86 个执行者各跑两轮，其余各跑一轮。

</details>
