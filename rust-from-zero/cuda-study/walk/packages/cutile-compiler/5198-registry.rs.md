# 运行时怎样找到别的 crate 中的内核模块

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/registry.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs) · 54 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L1-L12)**　JIT 从内核的 use 关系出发，需要“绝对路径 → 此模块 AST”的查询。各模块独立登记，让基础库不必知道未来有哪些用户模块。

**[L13–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L13-L23)**　linkme 用平台段属性标记静态值，链接器把对应段拼成可遍历区域。可见性依赖最终链接进二进制的注册项。一个模块仅仅存在于仓库路径上还不够。

**[L24–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L24-L32)**　再导出 linkme，宏生成代码可以经由框架引用它。终端用户无需为了宏展开偷偷使用的名字再加一个直接依赖。

**[L33–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L33-L48)**　`CutileModuleEntry` 只有静态路径及 `fn() -> Module`。函数指针让构造可以推迟到查找时。每次只建当前模块，依赖遍历交给 JIT，避免在每个构造器中重复拼接传递依赖。

**[L49–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L49-L54)**　`CUTILE_MODULES` 声明收集点。要找注册内容需要反查所有 distributed_slice 写入点，例如 [两个 API 别名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L174-L186)。本文件没有实现去重、冲突处理或图遍历。
