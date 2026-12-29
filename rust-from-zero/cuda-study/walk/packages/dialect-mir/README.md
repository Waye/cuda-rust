# dialect-mir · 运算定义之外还要表达哪些事实

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs) · 29 行 · 3 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L1-L15)**　模块表里除属性、操作、类型，还有常量折叠、Rust 原语、副作用、验证。若要移动或删除一个操作，只读它的返回类型无法知道有没有改变内存或同步行为。

**[L16–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L16-L20)**　MIR_DIALECT_NAME 统一保存文本名字。Pliron 的 Context 是注册接收方，与运行时绑定 GPU 的 CUDA Context 不同。

**[L21–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L21-L29)**　`register` 校验固定名称后依次登记 ops、types、attributes。没有在这里运行折叠或副作用分析。注册知识和使用知识的 pass 分开。

## 直接查定义

[`register` L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L21-L29)
