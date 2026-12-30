# cuTile Python · 怎样避免只搜字符串产生的假阳性

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py) · 242 行 · 11 段 · 0 个 Rust 函数或声明

同时核对字节码版本、调用指令和目标名，可以排除目标名只出现在字符串表里的假阳性。　[L123–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L123-L144)

<details>
<summary>逐段核对原文（11 段）</summary>

## 按源码顺序

**[L1–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L1-L27)**　两个内核按 128 个元素调用同一套库。dry-run 只检查前端。脚本依赖预览扩展与多个私有模块，复现实验需要固定它们的来源和版本。

**[L28–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L28-L55)**　全局 PROVIDER 在跟踪前设置。固定库版本、默认路径和调用操作码。把库对象留在编译期可见位置，主机传入内核的仍只有张量。

**[L56–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L56-L71)**　relu_tile 取 block id，加载 tile，构造纯输出槽。foreign_call 写出库、声明名、空常量、实参与结果规格，拆开一元组再写回。

**[L72–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L72-L86)**　relu_any_tile 改成参数化名字，constant_params 携带 TILE。两次调用的实际数据形状相同，所以不能从最终形状判断常量参数列表。

**[L87–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L87-L122)**　KERNELS 把函数、内核名和被调名分开。dry_run_one 采用两个同样的一维不别名约束和 Python v2 调用约定，要求 13.5 字节码与末端 IR，关闭生成 cubin。

**[L123–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L123-L144)**　同时检查头部版本与预览位、变长编码的调用操作码和末端 IR 的目标名。只搜 relu 会被 relu_tile 自己匹配。即便全通过，仍未解析库中的实现。

**[L145–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L145-L163)**　full_run 在本进程补充前端已知的版本候选，最终还要与工具求交集。该变更依赖内部实现，不能赋予一个旧编码器本来不具备的功能。

**[L164–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L164-L177)**　CuPy 生成 4,096 个输入，同一流上分别运行两个内核，各 32 块。把结果复制到主机和 NumPy 参考值逐项比较，异常和数值错误走不同路径。

**[L178–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L178-L208)**　explain 尝试区分后端版本与前端支持。tileiras_versions 查 PATH 和几个安装根，遇启动异常或超时继续，取首个成功进程的列表。此探测与 Rust 的环境覆盖逻辑并不相同。

**[L209–229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L209-L229)**　main 解析参数。仅 dry-run 且文件缺失时才在临时目录造占位文件，让要求路径存在的编译配置走通。占位文件不含可用实现。

**[L230–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L230-L242)**　完整运行必须有真实库，且第二个函数需要 provider。缺文件诊断只列出默认打包命令，照这条命令只会得到静态项，实际需参照 [provider 命令](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L80-L83)。

</details>
