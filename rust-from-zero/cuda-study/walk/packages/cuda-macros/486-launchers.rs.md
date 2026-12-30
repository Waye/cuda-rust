# cuda-macros · 泛型函数何时查名字，参数又何时变成驱动格式

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs) · 选读 158 / 1,741 行 · 3 段 · 全文件 39 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

宏生成的方法从签名确定如何封送参数。非泛型函数在装载时取得，泛型函数则按本次特化在当前模块的缓存里查找。

[地图 07 · 主机传参](../../../map/compiler.md#step-07)　·　[L1303–1356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356)　·　[下一处 · 组织参数](../cuda-host/357-launch.rs.md)

## 选读依据

**[L1303–1356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356)**　标量、只读切片、可写切片和带行宽视图分别交给主机辅助函数。指针、长度和宽度都先落在局部变量里，传给驱动的是保存这些值的主机地址。

**[L1412–1462](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1412-L1462)**　泛型键来自本次实例的 `ptx_name`。命中就克隆句柄，缺失才请求模块查找，成功后放入缓存。失败路径调用[入口诊断](../cuda-host/355-entry_registry.rs.md)。非泛型直接引用预存字段。

**[L1587–1639](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1587-L1639)**　在未选程序化依赖启动的分支，集群维度和协作模式决定四种调用方式。它们继续使用同一份参数数组，因此切换调度方式无须重新定义切片布局。
