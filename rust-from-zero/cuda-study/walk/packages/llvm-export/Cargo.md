# llvm-export · IR 类型和文本打印分层

[逐段目录](../../README.md) · [`cuda-oxide/crates/llvm-export/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · 26 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L1-L10)**　既重导出 pliron-llvm，也负责打印文本。其他转换共享同一套内存类型，不用解析自己刚写出的字符串。

**[L11–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L11-L23)**　Pliron 方言建模、注册、属性解析、标志、哈希表、日志与保留符号属于普通路径。结合 [关闭 LLVM FFI 默认特性](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L61-L73) 可看出构造 IR 的机器无需为了打印器直接链接整套 LLVM。

**[L24–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L24-L26)**　快照比较与 libNVVM 绑定只在测试图中。输出文本符合预期和外部编译器接受文本可分别检验。
