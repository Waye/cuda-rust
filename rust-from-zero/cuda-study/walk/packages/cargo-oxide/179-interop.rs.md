# cargo-oxide · 互操作路径怎样确认最终交付了哪些内核？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/interop.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs) · 选读 98 / 992 行 · 4 段 · 全文件 28 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

这里对照另一条命令行路径。请求直接生成 cubin 时，后端写出的目标、选项和内核清单都要读回，再把期望名字传给最终处理库。

[地图 18 · 跨模块链接](../../../map/optimization.md#step-18)　·　[L431–455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L431-L455)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L431–455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L431-L455)**　PTX 路径直接返回文件位置。cubin 路径从后端记录读目标，避免编译器实际采用的架构与命令行提示不同。

**[L456–479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L456-L479)**　读取中间表示和选项，后者必须能按约定解析。配置缺失或不合法时终止，不按默认值补齐。

**[L480–511](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L480-L511)**　另读 .kernels 清单。解析成功后把名称列表连同编译选项交给最终处理库。[链接完成后的检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L229-L245)会进一步核查入口。若根本没列出期望名字，[入口检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L29-L48)会直接返回成功。

**[L519–535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L519-L535)**　全部成功后先写临时文件，再改名为正式产物。这个步骤避免直接向最终路径写入半份镜像。它仍不能代替装载和执行实验。

</details>
