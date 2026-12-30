# mir-transforms · 禁止展开的标记最后落在哪里？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-transforms/src/nounroll.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs) · 选读 76 / 174 行 · 3 段 · 全文件 5 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

把循环体中的标记解析成唯一回跳指令。这样后续阶段可精确找到该循环，无需保留额外的提示操作。

[地图 06 · 循环展开](../../../map/optimization.md#step-06)　·　[L43–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs#L43-L61)

## 选读依据

**[L43–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs#L43-L61)**　输出把回边指令和未生效的警告分开。不可达提示直接删除，其他无法应用的提示会留下原因。

**[L74–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs#L74-L119)**　每轮只处理一个循环，找到最内层归属。合并回边一旦改变控制流，重新计算循环信息后再取指令，防止复用失效的图结构。

**[L122–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs#L122-L132)**　一次清理同一个循环里的所有提示，避免块合并后为同一回边重复登记。
