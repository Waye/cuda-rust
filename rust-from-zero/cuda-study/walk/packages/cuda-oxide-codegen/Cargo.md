# cuda-oxide-codegen · 适合放在哪一层的编译逻辑

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml) · 36 行 · 4 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L1-L12)**　包的边界是无需 rustc 链接的设备后端。编译器插件之外也能构造输入并复用转换。

**[L13–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L13-L23)**　同时依赖目标规格、Pliron、PTX 解析器、MIR、IKET、NVVM、CuTe 方言和 Lean、MLIR 导出。多个消费者共用数据模型，不要求一次编译走完这些分支。

**[L24–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L24-L29)**　IKET 降低、MIR 降低与优化、LLVM 导出、NVVM 合法化、系统绑定独立成包。清单没有把 rustc_private 带给这些阶段。

**[L30–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L30-L36)**　临时文件、符号反修饰、摘要、动态库、对象文件和保留符号涵盖从内存 IR 到工具进程与落盘产物的衔接。`rustc-demangle` 的存在不等于链接 rustc_driver。
