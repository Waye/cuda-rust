# cutile-compiler · 调用者只覆盖一个参数时，其余值还在吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/hints.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/hints.rs) · 选读 85 / 537 行 · 4 段 · 全文件 32 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

入口声明按架构分组，调用者提供的可选值逐字段覆盖。调试与优化等级另由一个互斥状态表示，两类设置的合并规则不能混用。

[地图 13 · 工作线程束](../../../map/decisions.md#step-13)　·　[L79–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/hints.rs#L79-L101)　·　[下一处 · 区分临时设置](5187-jit_env.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L79–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/hints.rs#L79-L101)**　同一声明中重复设置工作 warp 会报错，解析要求整数字面量。读到一个 i32 只完成语法转换，合法的值域还须查版本。

**[L142–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/hints.rs#L142-L170)**　完整调试使用优化级别 0。显式设置优化级别会回到优化模式，并仅在原有行信息模式下保留行信息。配置顺序会影响最终状态。

**[L391–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/hints.rs#L391-L407)**　如果没有给出架构提示就直接返回。否则选当前目标的分组，目标名字缺失时本函数用 `sm_100`。这只是合并逻辑的后备键，不能据此推断实际设备。

**[L408–423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/hints.rs#L408-L423)**　只写入提供过的字段。把工作 warp 改为 8 不会同时清掉其他条目，未覆盖的声明可能继续影响编译。

</details>
