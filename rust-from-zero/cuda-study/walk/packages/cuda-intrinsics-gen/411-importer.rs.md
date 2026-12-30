# cuda-intrinsics-gen · 同为一个整数，为什么源长度可以运行时给，等待组数却不行？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/render/importer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/importer.rs) · 选读 93 / 3,415 行 · 3 段 · 全文件 61 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

复制长度直接翻译成操作数。等待指令使用立即数，导入时就检查 MIR 操作数是否为常量。

[地图 19 · 异步补零](../../../map/decisions.md#step-19)　·　[L1954–1976](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/importer.rs#L1954-L1976)　·　[下一处 · 生成降级入口](412-lowering.rs.md)

## 选读依据

**[L1954–1976](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/importer.rs#L1954-L1976)**　正式路径和兼容路径共享匹配分支。按记录要求两个或三个参数，依次翻译共享目的地址与全局源地址。

**[L1977–2010](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/importer.rs#L1977-L2010)**　动态形式多翻译一个源长度。生成操作后附来源标记、位置并连接后继块，不能因为结果为空就丢掉这条语句。

**[L2012–2047](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/importer.rs#L2012-L2047)**　只有 `wait_group` 带参数。生成的分支先检查常量形式再翻译操作数，其他两类控制操作直接构造。
