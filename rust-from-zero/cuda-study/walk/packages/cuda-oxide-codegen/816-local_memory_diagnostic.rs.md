# cuda-oxide-codegen · 没收到提示，是否就没有局部内存？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs) · 选读 99 / 538 行 · 4 段 · 全文件 29 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

这项诊断只查提交给 llc 前仍有来源标识的栈分配。它不读取最终设备资源属性，也不覆盖后续寄存器分配产生的所有开销。

[地图 06 · 局部数组代价](../../../map/decisions.md#step-06)　·　[L6–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs#L6-L16)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L6–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs#L6-L16)**　观察点放在常规优化后。这样已经能被提升的局部量不会过早触发提示。其结论只覆盖这条 LLVM 工具路径。

**[L127–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs#L127-L168)**　同时筛选 `alloca` 和可解码的来源名称。允许优化器给名称追加后缀，仍要求原始编码有明确终点和有效长度。无标记的分配不会被列出。

**[L182–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs#L182-L200)**　先检查动态下标，再看地址逃逸，最后才给通用解释。多个原因同时存在时，显示的是按这个次序选出的提示，无法证明唯一原因。

**[L244–270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs#L244-L270)**　在派生指针所在的 GEP 中定位基址后，再查后面的索引是否含变量。这种文本识别可以指导查找代码，无法代替优化器的支配关系或范围证明。

</details>
