# NVVM 操作检查 · 新增指令为什么可能先把清单测红

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs) · 80 行 · 5 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs#L1-L18)**　`handwritten_ops_match_reviewed_allowlist` 从包目录定位 src/ops，只扫描第一层 rs 文件，跳过生成文件的子目录。测试的对象是手写例外集合。

**[L19–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs#L19-L37)**　从文本中找 pliron_op，再向后取首个以 pub struct 开始的行，截取 ASCII 名字。这依赖固定格式，注释中出现相同标记、修改可见性或重新换行都可能影响结果。它没有完整解析 Rust。

**[L38–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs#L38-L54)**　前一组手写项覆盖 InlinePtx、原子、集群、调试和网格同步，另有共享地址转换与描述符。文件名也属于期望值，搬目录需要一起复核。

**[L55–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs#L55-L71)**　WGMMA 的寄存器、分组、循环与管线形态分别登记，表明它们在这里视为独立操作。

**[L72–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs#L72-L80)**　对发现集合和期望数组分别排序再精确比较。目录遍历顺序不影响结果，漏掉、添加或重复一条会触发失败。这个断言检查准入路径，不能保证每个操作数的类型检查正确。
