# cutile-compiler · 同名函数是先注册的先用吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/passes/name_resolution.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/name_resolution.rs) · 选读 77 / 2,557 行 · 3 段 · 全文件 97 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

先在调用者的作用域查找，再看核心模块。只在别处有唯一匹配时才允许最后的补查。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L1248–1278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/name_resolution.rs#L1248-L1278)　·　[下一处 · 查定义](5157-_module.rs.md)

## 选读依据

**[L1248–1278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/name_resolution.rs#L1248-L1278)**　嵌套模块内部定义和外部导入可能重名。解析器区分顶层显式导入和只在子模块内导入的情形，避免把内部可见性扩大到外部。

**[L1304–1331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/name_resolution.rs#L1304-L1331)**　无限定名先查当前模块，再查核心模块。最后若全局候选多于一个，列出模块名并要求显式选择，避免依赖载入次序。

**[L1757–1774](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/name_resolution.rs#L1757-L1774)**　四个模块的测试分别覆盖两个本地定义、一个指向第二个定义的导入，以及没有导入时的歧义。
