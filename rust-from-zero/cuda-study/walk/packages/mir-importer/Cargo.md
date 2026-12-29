# mir-importer · rustc 耦合实际到哪里结束

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml) · 33 行 · 4 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L1-L10)**　目标是把 Rust MIR 翻译到 Pliron，并对接后段编译流水线。

**[L11–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L11-L21)**　多个方言和布局进入同一上下文，说明导入不只做普通算术翻译。特殊调用需要找到目标方言能承载的表示。

**[L22–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L22-L31)**　与 mir-lower、finalizer、产物及通用 codegen 直接相连。若想给另一种语言做前端，先比较 [独立模块入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L39-L64) 需要的输入，未必需要这层 Rust 翻译。

**[L32–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L32-L33)**　rust-analyzer 标出 rustc_private。实际引用的 rustc 包见 [extern crate](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L81-L89)。所以插件独立 workspace 并不意味着主工作区里绝对没有编译器私有依赖。
