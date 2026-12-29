# mir-lower · 降低阶段为什么不直接生成 LLVM 文本

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml) · 26 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L1-L10)**　输出目标是 LLVM 方言。仍在有类型和使用关系的 IR 上工作，之后还可以按 libNVVM 的要求做兼容改写。

**[L11–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L11-L22)**　依赖 Pliron、llvm-export、MIR 与 NVVM 方言、MIR 变换、保留符号等。对 unroll 提示处理与 LLVM 指令创建的衔接见 [转换前的最后几步](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L404-L417)。

**[L23–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L23-L26)**　combine 仅在测试构造合成源码位置时使用。普通输入位置由前面的阶段携带。
