# cutile-compiler · 普通函数和改写出来的方法在哪分开？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/compile_expression.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_expression.rs) · 选读 94 / 4,530 行 · 3 段 · 全文件 39 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

普通路径按定义上的属性选择 Tile 操作、外部函数、编译器操作或内联。改写出来的方法进入独立的方法分派。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L3776–3806](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_expression.rs#L3776-L3806)　·　[下一处 · 复用实现](5170-compile_inline.rs.md)

## 选读依据

**[L3776–3806](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_expression.rs#L3776-L3806)**　发射时使用与推断相同的模块解析入口。解析失败在函数路径处报错。进入原生 Tile 操作时记录新增值对应的访存信息。

**[L3807–3838](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_expression.rs#L3807-L3838)**　先分辨外部函数和编译器专用操作，再内联普通函数。找到同名函数仍不足以决定发射方式。

**[L3873–3903](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_expression.rs#L3873-L3903)**　带边界的分区和全局方法有专门处理，未处理的方法才进入普通方法内联。由此可反查某个调用是否会使用推断表。
