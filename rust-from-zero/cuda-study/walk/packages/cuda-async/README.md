# cuda-async · 为什么要把完成表和真实 GPU 反应器拆开

[逐段目录](../../README.md) · [`cuda-async/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs) · 30 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L1-L16)**　库要让 Rust 异步等待 CUDA 工作。cuda_graph、device_box、buffer、context、future、operation、error 与 launch 都公开。尤其要区分描述一次工作的对象和等待其结果的对象。

**[L17–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L17-L20)**　leak 和 loom_compat 只在内部可见。predicate 与 prelude 给外部用户组合操作与导入 API 的位置。

**[L21–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L21-L25)**　实际后端用 `AtomicU32::from_ptr` 把页锁定内存当作原子标志。loom 替换过的原子与这一表示不兼容，因此启用 loom 时排除 reactor，在 [slot_table 的后端接口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L1-L40) 侧用模拟标志检查协议。这个拆分直接限定了模型检查能证明什么。

**[L26–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs#L26-L30)**　调度策略是公开的扩展点，槽表与提交过程仍然私有。重新导出的 futures 提供统一导入路径。
