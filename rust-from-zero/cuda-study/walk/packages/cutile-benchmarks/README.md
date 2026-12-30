# cutile-benchmarks · 跑 main 为什么没有数据

[逐段目录](../../README.md) · [`cutile-rs/cutile-benchmarks/src/main.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs) · 8 行 · 1 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

这个 `main` 是空的。要查实际测量内容，直接看包清单中单独声明的基准目标。　[L1–8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs#L1-L8)

<details>
<summary>逐段核对原文（1 段）</summary>

## 按源码顺序

**[L1–8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs#L1-L8)**　文件注释称 benchmark runner。真正执行的 `fn main() {}` 没有语句。需要查 [八个自定义目标](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L24-L54)，例如 `cargo bench -p cutile-benchmarks --bench gemm`。计时是否包含 JIT 也必须去目标文件确认。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`main` L8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs#L8)

</details>
