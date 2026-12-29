# 教学副本 · DeviceRepr 的表示约束

[逐段目录](../README.md) · [`rust-from-zero/upstream/cuda-repr/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/upstream/cuda-repr/src/lib.rs) · 36 行 · 4 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/upstream/cuda-repr/src/lib.rs#L1-L9)**　这个教学副本与 [根目录的 cuda-repr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L1-L36) 在快照中共享同一 Git blob。计文件时是两条路径，解释代码变化时应归为同一份实现。`no_std` 让两端都能引用它。

**[L10–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/upstream/cuda-repr/src/lib.rs#L10-L17)**　`DeviceRepr<Inner>` 允许有所有权的缓冲切换元素表示。原子包装器和普通整数即便存储相同，通过共享引用能否修改却不同，所以这个接口不兑换引用。

**[L18–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/upstream/cuda-repr/src/lib.rs#L18-L33)**　需要两个目标上大小、对齐与双向有效位模式一致，也不能让填充变成未初始化的数值字节，不能凭换型引入析构或引用计数义务。借用和跨流同步仍由使用者维持。

**[L34–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/upstream/cuda-repr/src/lib.rs#L34-L36)**　`Wrapping<T>` 透明表示满足布局层面的要求。`T: Copy` 在这里排除两侧的析构义务，trait 本身未一律要求 Copy。
