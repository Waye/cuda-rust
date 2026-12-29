# cuda-macros · 特性合并为什么会影响另一个包

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml) · 57 行 · 5 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L1-L13)**　proc-macro 编译时输出 TokenStream。它实际引用哪些下游路径，取决于下面的特性选择。

**[L14–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L14-L23)**　包默认开 host，工作区依赖则关默认。生成 LoadedModule、调用器和非泛型 CudaKernel impl 会引用 cuda_host、cuda_core。只含设备函数的包通常不需要这些名字。

**[L24–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L24-L37)**　混合依赖图中另一条边启用了 host，宏可能也为设备包产出宿主代码，而设备包自己的 extern prelude 没有 cuda_host。清单建议把可选依赖和宏 host 绑在同一转发开关上，解决 E0433 的根因。

**[L38–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L38-L46)**　quote、syn、proc-macro2 提供语法能力。保留符号与 Tile 导出描述使用共享 crate，序列化交给描述包，减少多份名称和 JSON 规则漂移。

**[L47–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L47-L57)**　trybuild 的负例要对真实宿主类型检查，因而测试图需要回指依赖宏的 cuda-host，并启用 async。分析发布依赖时记得区分这种 dev 环。
