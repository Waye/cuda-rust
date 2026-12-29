# dialect-ptx · 何时拒绝新版本的 PTX

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-ptx/src/version.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs) · 63 行 · 3 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs#L1-L18)**　对控制流、寄存器更名和作用域展平共用本仓审阅过的语义上限 9.3。与 [原文结构解析](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L214-L243) 的兼容性要求分开。

**[L19–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs#L19-L42)**　缺版本、版本字面量非法、版本超过上界三种错误提供不同修复线索。Display 对超限给出当前与可接受上限。

**[L43–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs#L43-L63)**　`validate_ptx_version` 取第一份 .version，去空白后按第一个点拆成两个 u16，按整数二元组比较，避免把 9.10 当成 9.1。它不独立验证目标 GPU、所有操作码或多个版本声明的一致性。
