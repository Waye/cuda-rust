# cuda-macros · 能把普通引用直接标成按值常量吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/common.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/common.rs) · 选读 51 / 207 行 · 2 段 · 全文件 12 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

宏只接受只读引用，且引用的有效期不能伸到这次启动之外。被引用的类型随后还要接受实际布局检查。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L157–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/common.rs#L157-L177)　·　[下一处 · 对照主机](498-cuda_module.rs.md)

## 选读依据

**[L157–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/common.rs#L157-L177)**　属性必须只出现一次而且不带参数。没有标记时返回空值，避免把所有引用都改成按值传递。

**[L178–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/common.rs#L178-L207)**　拒绝可变引用、具名或静态生命周期、直接切片。匿名生命周期可以保留。返回的是引用目标类型，供主机端构造参数。
