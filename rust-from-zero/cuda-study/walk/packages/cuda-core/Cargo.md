# cuda-core · 写在依赖清单里的安全边界

[逐段目录](../../README.md) · [`cuda-core/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · 46 行 · 5 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L1-L11)**　主机库的 edition 和最低 Rust 版本独立声明，保留在根工作区单独构建的能力。

**[L12–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L12-L18)**　三个同级包同时要求 path 和精确发布版本。在本地编译会选同一检出里的实现。注释提到根工作区的已发布依赖，核对 [当前根清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml#L1-L20) 可见此版本已没有那组 workspace.dependencies。这里以实际 path 声明为准。

**[L19–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L19-L28)**　bytemuck 的 NoUninit 与 AnyBitPattern 提供不同方向的保证。min_const_generics 让不同长度数组也能参与，half 的特性把半精度存储纳入约束。`oxide-artifacts` 请求 object-read。查找嵌入物和负责写目标文件有不同的依赖需求。

**[L29–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L29-L35)**　trybuild 在开发阶段验证拒绝与接受的类型。空的 `f16` 特性控制语言本身尚有条件的原生类型，和总在依赖中的 half 库分开。

**[L36–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L36-L46)**　对 loom 条件名做 lint 登记，集中列出允许的 Clippy 例外。这类声明不会创建新的执行路径。
