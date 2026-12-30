# cargo-oxide · 旧缓存缺一份记录时，会怎样处理？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/backend.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs) · 选读 105 / 3,362 行 · 4 段 · 全文件 134 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

能确认不匹配和缺乏信息是两种情况。工具链记录缺失时继续比较其他依据，已知要求 Git 提交时则必须能对上记录。

[地图 07 · 增量构建](../../../map/decisions.md#step-07)　·　[L416–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L416-L443)　·　[下一处 · 汇总有效配置](176-fingerprint.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L416–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L416-L443)**　外层先确认共享缓存中有对应主机的后端文件。命中可以清掉恢复标记。若指定了项目依赖且发现工具链改变，则返回未命中，让构建回到该依赖来源。

**[L583–632](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L583-L632)**　状态函数按工具链、依赖提交、命令程序时间、源码时间的顺序判断。若连文件元数据或时间都不可读，这个内部函数采用宽松返回，不能把它当作对后端可装载性的完整检验。

**[L694–701](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L694-L701)**　读不到当前工具链或旧指纹时没有得出不匹配的结论。时间戳等后续检查仍可能判旧。

**[L726–744](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L726-L744)**　空提交记录与没有记录一样。项目明确要求某一提交时，两者都会造成不匹配。否则早期从浮动分支得到的缓存可能被错误沿用。

</details>
