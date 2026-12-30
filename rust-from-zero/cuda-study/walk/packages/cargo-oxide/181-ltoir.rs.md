# cargo-oxide · 命令行怎样留下可继续链接的模块？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs) · 选读 114 / 221 行 · 4 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

单个 SIMT crate 可以先交付 LTOIR，后续再组合多个模块。目标和编译选项随中间产物一起保存，让下一步知道如何处理。

[地图 18 · 跨模块链接](../../../map/optimization.md#step-18)　·　[L39–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs#L39-L57)　·　[下一处 · 核对入口](179-interop.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L39–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs#L39-L57)**　若元数据已列出多份互操作设备包，emit-ltoir 要求改用单一设备包。它把架构名称统一解析，分别满足 libNVVM 的 compute 写法和链接阶段的 sm 写法。

**[L78–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs#L78-L107)**　先取得后端写出的 LLVM 文本和同名选项文件。解析失败就停止。仅凭后缀为 .ll 无法判断当时是否允许浮点融合。

**[L109–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs#L109-L158)**　写入前清理旧的目标和选项记录，再依次写 LTOIR、编译选项、带完成标记的目标文件。若中途停止，旧目标文件不会继续替新产物作证。

**[L207–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs#L207-L221)**　将记录的调试策略和浮点融合开关传给最终编译选项。这里保留生成时的选择，不能只按当前命令行的默认值重推。

</details>
