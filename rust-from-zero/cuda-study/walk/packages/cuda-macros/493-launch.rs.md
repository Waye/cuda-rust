# cuda-macros · 低层启动宏也会做同样的空指针处理吗

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/launch.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch.rs) · 选读 147 / 746 行 · 3 段 · 全文件 11 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

直接启动宏根据实参写法选择编码。这里的切片分支直接读取设备地址和长度，调用点没有经过类型化模块方法的 `kernel_slice_device_ptr`。仅凭两个槽的形状无法推出相同的地址保证。

[地图 07 · 主机传参](../../../map/compiler.md#step-07)　·　[L42–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch.rs#L42-L72)

## 选读依据

**[L42–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch.rs#L42-L72)**　`slice(expr)` 与 `slice_mut(expr)` 在语法解析时就被标为双槽参数。与模块方法从函数签名选择封送器的时机不同。

**[L259–330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch.rs#L259-L330)**　同步展开为每个实参构造局部存储。切片直接用 `cu_deviceptr()` 和 `len()`，闭包则走 `push_kernel_scalar` 以省略零大小实例。普通直接表达式另有单独路径。

**[L633–676](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch.rs#L633-L676)**　异步展开同样分开追加指针和元素数。直接表达式由构建器负责，闭包在这里显式检查大小。对比时要分别核对生成代码和实际调用的辅助函数。
