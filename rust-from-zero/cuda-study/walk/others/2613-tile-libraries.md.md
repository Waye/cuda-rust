# Oxide 手册 · 从导出者角度审视 Tile 库

[逐段目录](../README.md) · [`cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md) · 150 行 · 8 段 · 0 个 Rust 函数或声明

查互调能力时优先核对实际导出类型和参数顺序。手册与同一快照内的示例也可能不同步。　[L74–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L74-L79)

<details>
<summary>逐段核对原文（8 段）</summary>

建议与 [消费者手册](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L35-L54) 和 [两条 Rust 链实测](../tilelib-lab.md) 对读。前者介绍何时有库可用，后者让你写声明，这一对齐工作在普通静态依赖图里看不出来。

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L1-L18)**　开篇按决策发生的时刻区分固定与参数化，静态图里一份 LTOIR 加两类描述才形成归档。这里将 Rust 调用者写成计划项。相同快照已包含 [调用编译器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L1-L29)，另写的实验已完成启动。仍须区分“内置跨项目测试”和“能否组成调用”。

**[L19–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L19-L56)**　四个导出依次展现按值、可写参数、跨 lane 归约和参数化。先读第一项的一次标量调用，再把其复制到 128 个逻辑位置。最后一项的 Rust 函数体没有出现 N，原因是布局约定每次只交付一个元素。

**[L57–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L57-L66)**　表格连接名字、符号、架构及同步范围。规则中的 `N % (32 * F)` 要先扣除单个线程持有的 F 个元素，再考虑一次同步的 32 个线程。

**[L67–73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L67-L73)**　参数表将值与只读引用都写成 in，但其 C 表示有分歧。返回值在 C 层变成最后一个地址，直接写引用才是原地的 inout。

**[L74–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L74-L79)**　文档说不支持 bf16，另称 in 先于 inout。当前示例自己的 scale 就先写可变引用，再写标量 factor。[过程宏](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L1-L38)、[BF16 位型验证](../window-lab.md)和[实际缩放](../tilelib-lab.md)可用于判断该提交的行为。别把一次编译成功扩大为所有同名拼法或算术都受支持。

**[L80–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L80-L104)**　静态打包和动态打包各有一条 CLI。预览版本约束在最后封装和消费的工具上。原生模拟调用能单独检验包装及链接。本机 Windows 对生成物扩展名有额外步骤，详见实验。

**[L105–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L105-L127)**　C++ 外部声明显式给第二个槽，内核以分块视图提供两个值。实现用法要与 [实际示例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L1-L27) 对读。书中小段代码缺少完整的主机入口和分配。

**[L128–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/advanced/tile-libraries.md#L128-L150)**　Python 将名称、常量列表、输入和期望结果写在调用处，显式创建零填充槽。该示例不含主机调度，也没有列入这次 Rust 和 C++ 的运行计数。

</details>
