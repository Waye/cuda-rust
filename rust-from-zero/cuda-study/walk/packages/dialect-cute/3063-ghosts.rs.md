# dialect-cute · 编译器内部的视图能当普通数据传出去吗？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs) · 选读 107 / 304 行 · 3 段 · 全文件 12 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

视图用来让编译器核对语义。普通指针、聚合字段和控制流的块参数都不能充当它的隐藏通道。

[地图 04 · 识别真实定义](../../../map/optimization.md#step-04)　·　[L184–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs#L184-L234)

## 选读依据

**[L184–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs#L184-L234)**　沿函数签名、指针、元组、结构体及切片等递归找内部类型。用已见类型集合避免在递归类型上反复检查。

**[L249–285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs#L249-L285)**　对操作数和结果同时检查操作身份与直接类型，带类型的属性还有单独的元数据白名单。把内部值套进聚合仍会失败。

**[L286–304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs#L286-L304)**　块参数及块属性也要检查。[统一验证入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344)会先做局部检查和这次全局审计，再分作用域检查跨操作的顺序。
