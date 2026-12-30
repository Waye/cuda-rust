# llvm-export · 声明、定义和公开符号如何对齐

[逐段目录](../../README.md) · [`cuda-oxide/crates/llvm-export/src/export/module.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs) · 选读 141 / 923 行 · 3 段 · 全文件 15 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

写文本前先登记模块符号、调试作用域与外部声明。交付内容还包括公共符号清单，供后面的工具决定应保留哪些定义。

[地图 05 · 后端选择](../../../map/compiler.md#step-05)　·　[L570–612](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L612)　·　[下一处 · 链接并复核](../cuda-oxide-codegen/822-ptx.rs.md)

## 选读依据

**[L570–612](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L612)**　导出配置同时决定指针格式、地址布局和调试策略。先建索引，再写数据布局与固定的 NVPTX 目标三元组，防止前后两处用不同约定。

**[L614–681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L614-L681)**　相同链接名的已验证声明只写一次。外部定义决定函数级优化属性，窄整型的返回值和参数仍按 ABI 写出符号扩展或零扩展。第二次遍历跳过已处理的声明。

**[L723–752](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L723-L752)**　补上所需的内核注解、NVVM 版本、循环和调试元数据。返回文本及公共符号之前，还要通过旧方言文本检查。
