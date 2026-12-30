# dialect-iket · 作者想观察什么

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-iket/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs) · 30 行 · 3 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

IKET 先表达想观察的事件，把插桩方式与缓冲区管理留给后续阶段。这样可在生成指令前选择或移除观测点。　[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs#L1-L12)

<details>
<summary>逐段核对原文（3 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs#L1-L12)**　事件意图不携带具体记录方法或运行时缓冲区管理。下游可以消除观测操作，也可以按所需协议编码。同一段计算代码就能支持不同的跟踪配置。

**[L13–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs#L13-L21)**　独立的 attributes、ops、types 共享方言名 iket。表示事件所需的属性和值类型和一条可执行的观测动作有不同职责。

**[L22–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs#L22-L30)**　`register` 先在调用者的 Pliron Context 注册名字，再登记属性、类型、操作。它让上下文认识这些构件，不会启动 GPU 记录。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`register` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs#L22-L30)

</details>
