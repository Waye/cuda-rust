# 算子迁移要同时保住 Rust 导入与 JIT 路径

[逐段目录](../../README.md) · [`cutile-rs/cutile-kernels/src/compat.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs) · 116 行 · 7 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L1-L8)**　原文件的兼容性要求包括同名模块和相对 helper 导入。仅 re-export 已经能让宿主编译通过，但 JIT 还要用旧路径解析源码。

**[L9–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L9-L14)**　`legacy_group!` 生成旧名 pub mod，并把一到多组新模块的公开内容重新导出。为每个登记项使用匿名 const，隔开重复的 PATH 和 ENTRY 名。

**[L15–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L15-L32)**　`module_path!` 拼具体模块名，提交到 CUTILE_MODULES。builder 取该模块自己的 AST，再把返回副本里的绝对路径写成旧路径。只给注册键取别名会让相对导入从错误的父路径出发。

**[L33–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L33-L49)**　argmax 同时来自 cutile 和 tileir，attention 组除公开入口还登记 causal_attention_body。旧代码中被调用的 helper 也要可解析。

**[L50–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L50-L74)**　attention_f32、embedding、KV 更新、linalg、norm、pointwise、位置编码和 rowwise 逐项映射。多个目录都含名为 kernels 的子模块，所以绝对路径在这里有实际区分作用。

**[L75–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L75-L104)**　experimental 名下归拢调度型注意力、融合、不同 GEMM、KV 搬运、MoE、归一化与 QKV。嵌套模块使兼容路径保留 experimental 这一级。

**[L105–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L105-L116)**　又从分组中选一部分函数平铺导出，方便旧宿主调用。这里的函数清单与上面的 AST 登记模块清单有不同粒度。
