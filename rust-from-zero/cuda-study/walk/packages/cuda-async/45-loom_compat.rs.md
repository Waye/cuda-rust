# cuda-async · 在标准库和 loom 间更换同步原语

[逐段目录](../../README.md) · [`cuda-async/src/loom_compat.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/loom_compat.rs) · 49 行 · 3 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一份并发代码可以换用 loom 的同步原语来检查交错。真实驱动写入完成标志的行为仍需单独验证。　[L18–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/loom_compat.rs#L18-L33)

<details>
<summary>逐段核对原文（3 段）</summary>

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/loom_compat.rs#L1-L17)**　模块把槽表算法与使用的并发原语隔离。相同的发布和扫描过程一份用于运行时，一份换成模型检查器能追踪的对象，减少测试复制实现后产生的偏差。

**[L18–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/loom_compat.rs#L18-L33)**　通过 cfg(loom) 互斥地重导出原子整数、内存序、Arc 和 Mutex。允许不同配置下存在未使用的导入，防止模型配置给普通生产构建增加依赖。

**[L34–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/loom_compat.rs#L34-L49)**　标准路径的 UnsafeCell 封装只提供 new 和 with_mut，后者将内部裸指针交给闭包。互斥由槽位协议保证，这个薄层没有加锁。loom 配置下直接使用它提供的同形类型，让检查器观察访问区间。

</details>
