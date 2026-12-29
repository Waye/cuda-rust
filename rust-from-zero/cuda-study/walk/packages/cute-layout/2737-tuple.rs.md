# cute-layout · 形状、坐标、步长为什么共用一种树

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs) · 126 行 · 4 段 · 6 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L1-L34)**　IntTuple 只有一个 i64 叶或递归有序子节点。((2,3),4) 用三个数表示两个顶层模式，第一个模式还有自己的局部坐标。括号决定了分组。

**[L35–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L35-L70)**　size 把全部叶子相乘，用在形状上表示逻辑个数。这里不检查符号与溢出。is_congruent 只比较节点类型、各层长度与对应子树，不比较整数值。

**[L71–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L71-L96)**　flatten 分配一个向量，collect_leaves 递归按从左到右追加。丢失结构后仅能看到数列，无法推回原来的括号。

**[L97–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L97-L126)**　rank 在叶子上为 1，在元组上取直接子节点数。restructure 以当前对象为模板，遇叶子就从迭代器消耗一项。过少触发 expect，过多时此函数不会主动查看剩余项。
