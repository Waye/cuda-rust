# 跨包的具体内核 · 为什么普通链接还要锚点

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs) · 54 行 · 5 段 · 2 个 Rust 函数或声明

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs#L1-L15)**　回归 #72 中两个非泛型内核的设备对象已放进库的 rlib。旧对象没有被引用的定义，链接器可以跳过它，运行期按包名查找才失败。锚符号和加载器里的引用把保留条件变成普通符号解析。

**[L16–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs#L16-L24)**　注释还让包名带连字符，要求符号清洗与匹配一致。对照 [泛型包合并](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs#L6-L13)，这里优先查最终文件是否有包，后者才是已有包里是否有实例。

**[L25–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs#L25-L33)**　根模块本身没有直接内核，两个入口都在 ops 下。只有调用根加载方法就应足以让链接器提取对象，不能依赖调用者碰巧引用某个子视图。

**[L34–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs#L34-L43)**　`scale_f32` 把标量乘只读元素，写入经索引授权的位置。它不需要等待使用方补齐类型参数，因而适合测试随库编译的产物。

**[L44–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/kernel-lib/src/lib.rs#L44-L54)**　`add_f32` 再增加一个只读切片，把同一包里多个具体入口一起带过链接。两者都在输出槽的成功分支内读取，输入长度约束仍要由使用者核对。
