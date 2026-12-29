# 前向声明之后仍应得到完整字段

[逐段目录](../../README.md) · [`cuda-bindings/tests/forward_declared_struct.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/forward_declared_struct.rs) · 38 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/forward_declared_struct.rs#L1-L22)**　小输入把头文件缩减成两个 typedef 和一个晚出现的定义。编译成功并不保证绑定有完整字段，特别是 libclang 返回前向声明时。

**[L23–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/forward_declared_struct.rs#L23-L38)**　将生成出来的 Rust 再解析为 AST，找出 Packet_st。断言字段名按 address、count 排列。这能发现占位空结构，未直接比较大小、对齐或字段类型。
