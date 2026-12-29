# CUDA Rust · 逐段读源码

[返回学习目录](../README.md) · [架构推导](../atlas/architecture.md) · [此前的批注](../atlas/README.md)

这里按固定提交 `b6464743a` 的物理行序做笔记。每个文件从第一行到末行分成连续区间，行号可直接打开 GitHub 原文。注释、用例、构建条件与导出也放回它们所属的区间。区间说明总结关键操作和取舍，不给空行逐条写解释。函数表按源码定义自动抽取，不能替代正文的分析。

| 核对范围 | 读过并写成连续区间的文件 | 对应行数 |
| --- | ---: | ---: |
| 仓库中全部 `lib.rs` | 12 / 69 | 1,214 / 27,111 |
| 51 个主要包的入口，含单独的三个 `main.rs` | 13 / 51 | 1,222 / 24,799 |
| 51 个主要包各自的 Cargo.toml | 14 / 51 | 502 / 1,269 |
| 根、Oxide、cuTile 三个工作区清单 | 3 / 3 | 306 / 306 |
| 全仓 Rust 文件，含测试、生成文件、示例及教学副本 | 30 / 2,412 | 3,440 / 1,263,409 |

各行有交集。以上范围内实际收录 **51 份文件、4,296 行、287 个连续区间**。这些文件含 139 个 Rust 函数或无体声明。与此前 903 条批注有交集。行段脚本只核对路径、边界、连续性和链接，不能代替语义判断。动机若非原文明确给出，按可用反例检验的设计解释阅读。

## 带着三个问题读

1. **编译期看得见的函数能否在运行时调用？** [头文件生成器](packages/cuda-bindings/64-build.rs.md) 决定 Rust 名字与签名，[动态加载器](packages/cuda-bindings/65-dyn_load.rs.md) 决定库和符号是否可得，[调用适配](packages/cuda-bindings/README.md) 再考虑旧接口是否等价。可用性布尔值只能回答其中一部分。
2. **谁负责给某种表示做担保？** 对照 [DeviceRepr](packages/cuda-repr/README.md)、[派生的隐藏函数](packages/cuda-core-derive/73-device_copy.rs.md) 与 [四个编译正反例](packages/cuda-core/125-device_copy_derive.rs.md)。写出 `bool`、全零不是有效值的枚举和主机引用的区别。
3. **并发测试测到哪一层？** [异步入口](packages/cuda-async/README.md) 在 loom 条件下排除了真实 reactor，决定了模拟并发测试的边界。

[逐轮实测与排除项](checks.md) 单独记录。
## 一段代码的两个读者

从 [256 个值分成 4 块](packages/cutile/README.md) 开始。第一位读者是 rustc，需要[模块宏](packages/cutile-macro/README.md)给出可类型检查的 Rust。第二位是 JIT，靠[链接时登记的函数指针](packages/cutile-compiler/5198-registry.rs.md)取回原始定义。把一个算子从一个目录移到另一个目录，即使 Rust 侧重新导出同名函数，JIT 仍可能读不到旧路径。用[算子迁移兼容层](packages/cutile-kernels/5300-compat.rs.md)检查自己能否解释为什么还要改 AST。


## 工作区

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [Cargo.toml](build/host-workspace.md)<br>根工作区为什么要显式排除两棵子树 | 20 | 2 | 0 |
| [cuda-oxide/Cargo.toml](build/oxide-workspace.md)<br>Oxide 的 Cargo 图 · 先决定哪些类型必须相同 | 175 | 11 | 0 |
| [cutile-rs/Cargo.toml](build/tile-workspace.md)<br>cuTile 工作区 · 宏生成代码也有版本契约 | 111 | 6 | 0 |

## 主机运行时

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-async/Cargo.toml](packages/cuda-async/Cargo.md)<br>cuda-async · 把并发验证放进开发条件 | 39 | 4 | 0 |
| [cuda-async/src/lib.rs](packages/cuda-async/README.md)<br>cuda-async · 为什么要把完成表和真实 GPU 反应器拆开 | 30 | 4 | 0 |
| [cuda-bindings/Cargo.toml](packages/cuda-bindings/Cargo.md)<br>cuda-bindings · 生成 ABI 与加载驱动属于不同阶段 | 39 | 3 | 0 |
| [cuda-bindings/src/lib.rs](packages/cuda-bindings/README.md)<br>cuda-bindings · 拿不到 v2 时能否退回 v1 | 267 | 15 | 13 |
| [cuda-core-derive/Cargo.toml](packages/cuda-core-derive/Cargo.md)<br>cuda-core-derive · 为什么主机库要多一个包 | 29 | 3 | 0 |
| [cuda-core-derive/src/lib.rs](packages/cuda-core-derive/README.md)<br>cuda-core-derive · 入口只选择派生语法和 trait 路径 | 24 | 3 | 1 |
| [cuda-core/Cargo.toml](packages/cuda-core/Cargo.md)<br>cuda-core · 写在依赖清单里的安全边界 | 46 | 5 | 0 |
| [cuda-core/src/lib.rs](packages/cuda-core/README.md)<br>cuda-core · 从导出面还原资源模型 | 56 | 6 | 0 |
| [cuda-repr/Cargo.toml](packages/cuda-repr/Cargo.md)<br>cuda-repr · 把最低层的约束留在零依赖包 | 9 | 1 | 0 |
| [cuda-repr/src/lib.rs](packages/cuda-repr/README.md)<br>cuda-repr · 位模式相同，为什么还不能互换引用 | 36 | 5 | 0 |

## cuTile

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cutile-rs/cuda-tile-rs/Cargo.toml](packages/cuda-tile-rs/Cargo.md)<br>cuda-tile-rs · 空 dependencies 背后的 C++ 构建 | 22 | 2 | 0 |
| [cutile-rs/cuda-tile-rs/src/lib.rs](packages/cuda-tile-rs/README.md)<br>cuda-tile-rs · 一块外借字节如何交给 MLIR | 140 | 8 | 7 |
| [cutile-rs/cutile-benchmarks/Cargo.toml](packages/cutile-benchmarks/Cargo.md)<br>cutile-benchmarks · 测算子和测提交路径要分开 | 63 | 5 | 0 |
| [cutile-rs/cutile-benchmarks/src/main.rs](packages/cutile-benchmarks/README.md)<br>cutile-benchmarks · 跑 main 为什么没有数据 | 8 | 1 | 1 |
| [cutile-rs/cutile-compiler/Cargo.toml](packages/cutile-compiler/Cargo.md)<br>cutile-compiler · 输入 AST 与输出可执行体在一处会合 | 33 | 3 | 0 |
| [cutile-rs/cutile-compiler/src/lib.rs](packages/cutile-compiler/README.md)<br>cutile-compiler · 从模块可见性还原 JIT 的边界 | 38 | 5 | 0 |
| [cutile-rs/cutile-examples/Cargo.toml](packages/cutile-examples/Cargo.md)<br>cutile-examples · GPU 样例为什么也会卡在 CPU 指令 | 43 | 5 | 0 |
| [cutile-rs/cutile-examples/src/lib.rs](packages/cutile-examples/README.md)<br>cuTile 示例 · 看懂参考实现，也要复核参考值的量纲 | 160 | 10 | 8 |
| [cutile-rs/cutile-ir/Cargo.toml](packages/cutile-ir/Cargo.md)<br>cutile-ir · 描述程序的库可以脱离驱动 | 21 | 3 | 0 |
| [cutile-rs/cutile-ir/src/lib.rs](packages/cutile-ir/README.md)<br>cutile-ir · 为什么要单独提供读回器 | 34 | 4 | 0 |
| [cutile-rs/cutile-kernels/Cargo.toml](packages/cutile-kernels/Cargo.md)<br>cutile-kernels · 让可复用算子独立演进 | 22 | 2 | 0 |
| [cutile-rs/cutile-kernels/src/lib.rs](packages/cutile-kernels/README.md)<br>cutile-kernels · 为什么预热表里也有 cuBLAS | 88 | 6 | 1 |
| [cutile-rs/cutile-macro/Cargo.toml](packages/cutile-macro/Cargo.md)<br>cutile-macro · 走进编译器之前的生成层 | 29 | 3 | 0 |
| [cutile-rs/cutile-macro/src/lib.rs](packages/cutile-macro/README.md)<br>cutile-macro · 同一段 DSL 为什么需要两种表示 | 134 | 8 | 1 |
| [cutile-rs/cutile/Cargo.toml](packages/cutile/Cargo.md)<br>cutile · 用户只导入一包，底下需要哪些角色 | 44 | 5 | 0 |
| [cutile-rs/cutile/src/lib.rs](packages/cutile/README.md)<br>cutile · 沿一次向量加法读懂公开 API | 207 | 14 | 0 |

## 编译与中间表示

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml](packages/rustc_codegen_cuda/Cargo.md)<br>rustc_codegen_cuda · 为什么单独编一个 dylib | 63 | 6 | 0 |
