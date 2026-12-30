# cuda-repr · 位模式相同，为什么还不能互换引用

[逐段目录](../../README.md) · [`cuda-repr/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs) · 36 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

`DeviceRepr` 同时要求布局兼容与合法值能双向解释。两个类型即使等宽，也可能因位模式或指针归属不同而不能互换。　[L18–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L18-L33)

**接着读**　[派生时检查字段](../cuda-core-derive/73-device_copy.rs.md) → [元素的位模式](../cuda-core/84-dtype.rs.md)

<details>
<summary>逐段核对原文（5 段）</summary>

用两个思考实验检查 `DeviceRepr`。一个字节里可以有 256 种取值，但 `bool` 无法接纳其中大部分。一个整数和它的原子包装即使布局完全相同，共享引用的可写能力也不同。前者卡在表示，后者卡在访问方式。

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L1-L9)**　声明 `no_std`。文件只处理两边一起理解的内存表示，不引入流、上下文或运行时状态。

**[L10–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L10-L17)**　改换的是持有整块设备缓冲区的所有者所使用的元素类型。这不移动数据，也没授权从现有普通引用凭空构造另一种引用。协议本身没有统一强制 `Copy`。

**[L18–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L18-L24)**　第一次核查形状。主机和设备都要有相同大小、对齐和兼容布局。接着核查值域，任一侧已经合法初始化的位表示必须能双向解释。填充字节一旦变成值的一部分，初始化义务就变了。

**[L25–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L25-L33)**　最后核查销毁义务。切换表示不能凭空增加释放或引用计数工作。分配和同步继续由消费者管理。空的 `unsafe trait` 把证明义务交给实现者，运行时不会再执行一次逐元素检查。

**[L34–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L34-L36)**　`Wrapping<T>` 的透明表示解决布局问题。此实现额外要求 `T: Copy` 以排除析构义务。一个具体实现选的充分条件不应当被倒推为整个 trait 的必要条件。

</details>
