# cutile-compiler · 所有提示都附在入口上吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/optimization_hints.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/optimization_hints.rs) · 选读 67 / 141 行 · 3 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

入口调度、单次访存和条件判断分别绑定自己的操作。名字、位置和属性类型必须一起读。

[地图 13 · 工作线程束](../../../map/decisions.md#step-13)　·　[L69–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/optimization_hints.rs#L69-L96)　·　[下一处 · 核对覆盖结果](../../others/5447-optimization_hints.rs.md)

## 选读依据

**[L69–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/optimization_hints.rs#L69-L96)**　遍历架构分组，挑出最少驻留块数、集群块数、占用提示和工作 warp 数，以整数属性送往入口。合并对象里的其他字段不会自动出现在这里。

**[L97–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/optimization_hints.rs#L97-L106)**　空架构跳过，所有分组都空时返回无属性。缺省表示会交给下一层处理，显式给零还需要判断该字段是否允许零。

**[L113–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/optimization_hints.rs#L113-L141)**　访存提示在非空时要求目标名字已经确定。`allow_tma` 编成布尔，其他值在此编码成整数。即便都叫优化提示，也不能把访存参数挪到入口上。
