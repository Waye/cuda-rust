# mir-importer · 为什么两次编译不能共用一张函数表

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/facts.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs) · 选读 87 / 1,350 行 · 3 段 · 全文件 35 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

只有本轮确实会生成定义的实例，才可作为某些无返回调用的直接目标。同名泛型函数的其他特化不能替它作证。

[地图 01 · 分支选择](../../../map/compiler.md#step-01)　·　[L63–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L63-L94)　·　[下一处 · 筛选可达块](1175-body.rs.md)

## 选读依据

**[L63–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L63-L94)**　`KnownDefs` 保存驱动解析出来的语言项身份，缺项保持 `None`。另一张表用 rustc 的链接名记录单态实例。两张表的有效范围都受本次编译约束。

**[L96–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L96-L128)**　`set_emitted_functions` 直接覆盖旧集合。`is_emitted_function` 查询当前实例的修饰名，避免一个函数因为模块内改名顺序不同而被判成不存在。线程本地存储隔离线程，主动替换隔离同一线程上的多次编译。

**[L1328–1349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L1328-L1349)**　测试先登记 `first_run_die`，再把整张表换成只含 `second_run_spin`。第二次必须拒绝第一个名字，最后清空也不能残留。否则[无返回调用的判断](1320-mod.rs.md)可能保留一个在本模块没有定义的符号。
