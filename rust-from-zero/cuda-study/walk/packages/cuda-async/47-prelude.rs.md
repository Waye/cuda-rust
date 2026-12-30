# cuda-async · 一行通配导入给操作增加了哪些方法

[逐段目录](../../README.md) · [`cuda-async/src/prelude.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs) · 46 行 · 6 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

导入 `DeviceOp` 后才能用 trait 提供的 `schedule` 和 `sync`。`prelude` 本身不会创建流或启动内核。　[L12–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L12-L16)

<details>
<summary>逐段核对原文（6 段）</summary>

读 `use cuda_async::prelude::*;` 时，分别找能直接写出的名字、能参与方法查找的 trait 和可以调用的宏。这里全是重新导出，所以没有新增函数定义。

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L1-L11)**　文件头给出一行标为 `ignore` 的使用示例。导入只改变当前作用域能解析的名字，不会初始化设备、创建流或运行操作。需要精确控制可见名字时也可从原模块单独导入。

**[L12–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L12-L16)**　`DeviceOp` 把 `schedule`、`sync` 等方法带入作用域，`ExecutionContext` 描述一次执行选择的资源。`GraphNode` 是[额外的标记约束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L603-L617)，实现 `DeviceOp` 的类型并不自动获得被图捕获的资格。

**[L17–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L17-L22)**　`value` 将已有结果包装成操作，`with_context` 把构造推迟到获得执行上下文时。`IntoDeviceOp` 允许[已有操作原样通过，部分普通值包成操作](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L935-L966)。`DeviceOpUnwrapArc` 提供 `unwrap_arc`，它在[真正执行时](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1006-L1023)才尝试拆出唯一所有者，仍有别的强引用会 panic。

**[L23–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L23-L35)**　`Zippable` 与 `Unzippable1` 到 `Unzippable6` 提供组合与拆分的方法，`zip!`、`unzip!` 则从 crate 根重新导出。看[`unzip!` 的展开](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1751-L1757)，宏体还要调用 `.unzip()`。把宏和接收者对应的 trait 一并导入，才能同时解决宏名和方法名。

**[L36–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L36-L41)**　`BoxedDeviceOp`、`DeviceOpVec`、`SharedDeviceOp` 与 `Value` 都是可写进类型签名的具体名字。组合器产生的其余中间类型仍可依靠推断，通配导入没有把整个 [`device_operation` 模块](40-device_operation.rs.md)搬进来。

**[L42–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/prelude.rs#L42-L46)**　图相关导出把 `CudaGraph`、`GraphLaunch` 和 `Scope` 放在一起。[`Scope::record`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L569-L592) 记录工作时可以返回元数据，设备计算要等重放。末尾另导出 [`DeviceError`](41-error.rs.md)。若还要自行选流或逐项装填参数，应从 `scheduling_policies`、`launch` 等原模块取相应类型。

</details>
