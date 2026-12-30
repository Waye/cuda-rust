# cutile-compiler · 内联后还能找回调用者的推断结果吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/compile_inline.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_inline.rs) · 选读 78 / 635 行 · 3 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

有已选方法就复用实现和泛型绑定。进入方法体时换成本地的结果表，返回后恢复外层表，局部编号就不会互相覆盖。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L372–408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_inline.rs#L372-L408)

## 选读依据

**[L372–408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_inline.rs#L372-L408)**　把接收者作为首个参数编译，优先使用保存的模块、impl、方法和泛型变量。缺少选择记录时才按实际接收者和实参类型重新查找。

**[L409–420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_inline.rs#L409-L420)**　用户方法保留内联调用栈，核心方法采用调用点。前一阶段保存的源码位置在这里影响调试器显示。

**[L544–572](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_inline.rs#L544-L572)**　给方法体重新编号和推断。先保存编译结果，再恢复调用者的结果表，最后才向上传播错误，避免失败路径遗留被调方法的状态。
