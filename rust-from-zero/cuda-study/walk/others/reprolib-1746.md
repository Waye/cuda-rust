# 跨包递归 · 依赖中的函数体为什么也得保留

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs) · 14 行 · 2 段 · 1 个 Rust 函数或声明

## 按源码顺序

**[L1–8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs#L1-L8)**　文件头明确给出回归所需的三个条件。`rec1` 位于依赖中、非泛型、没有 `inline`。递归还阻止把整条调用链内联掉，借此检查 `-Zalways-encode-mir` 是否真正覆盖依赖。

**[L9–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs#L9-L14)**　`rec1` 对空切片返回零，非空时取首元素递归处理严格变短的尾片。`wrapping_add` 固定溢出语义以免把另一个错误分支带进例子。这里检验的是函数体可见性，不提供任意输入下栈深度安全的保证。
