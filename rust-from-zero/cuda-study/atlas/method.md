# 如何核查这份研究

分析对象是 Waye/cuda-rust 的 `study/rust-from-zero` 分支，固定提交 `b6464743ab49bf4fc058e22fd180bc52c0556fcd`。学习分支包含教学材料，不能自动把这里的所有文件和注释归于上游。本文把源码可直接观察的行为、作者注释或历史描述、根据约束归纳的设计推断和实机结果分别使用。各章中“未运行”指该章自己的静态推演，统一选测结果见下表。

## 1　覆盖到了什么粒度

| 层次 | 依据 | 能查到什么 |
| --- | --- | --- |
| 仓库 | git ls-tree 与 cat-file | 5,617 个条目，其中 5,616 个 blob，含 2 个符号链接，另有 1 个 gitlink。二进制仅展示元数据 |
| 包 | 373 份 Cargo.toml | 369 个 package 与 4 个虚拟清单。51 个主要包单独解释职责，其余按示例、模型、教学副本、工具和用例归类 |
| Rust 文件 | 2,412 个 .rs 文件 | 模块、定义、类型、引用、所在包、源码和可疑语法位置。文件归到最近清单，包含未参与默认构建的代码 |
| Rust 函数 | 32,740 个带体项，326 个无体项 | 共 33,066 项。含方法、测试、嵌套函数、生成文件与条件编译分支。14,285 项邻近位置提取到注释 |
| 其他符号 | 共计 37,151 条，已包含上述 Rust 函数 | 另列 192 个 Rust 宏定义，以及 Python、C/C++、Shell、JS、PowerShell、Lean、LLVM、MIR 和 MLIR 中识别到的定义或声明 |
| 精读 | 237 个文件里的 900 个不同 Rust 函数与 1 个宏定义 | 共 903 条批注，两个函数各有两个阅读角度。覆盖 50 个含函数的主干包，另给没有函数的 cuda-repr 写了文件批注 |
| 指令 | 1,066 条生成器目录记录 | ABI、公开路径、语义、目标条件、方言类型、可用的 LLVM 映射与预期 PTX |
| 关系 | 源码表达式、目录、清单和 Cargo 实际解析结果 | 396,778 个调用或宏调用表达式，46,024 个候选目标，另有 2,685 条文件关联线索 |

按文件类别拆开，33,066 条 Rust fn 里，实现类文件有 16,003 项，生成类 7,237，测试与夹具 5,651，示例与基准 3,304，Rustlantis 537，教学材料 150，诊断用例 141，构建脚本 43。该分类按路径和文件头规则优先匹配，一份实现文件内部仍可能带单元测试。因此 **16,003 不能解读为生产函数精确数**。

对所有 33,066 条 Rust 函数及声明，进一步按语法树拆解了 53,838 个形参，含 20,541 个外层共享借用、6,482 个外层独占借用。按值传递看不出值内部的借用，类型别名也可能隐藏真实表示。签名表列举泛型、约束和源码中声明的返回类型，不替代 trait 求解。

每条函数记录都可查签名与所在源码，若有则展示相邻注释、条件分支、局部绑定、尾表达式、直接调用和需要复核的工程问题。标有“精读”的段落是结合上下文写下的解释。其余函数的自动分析能用来定位行为，不等于已经逐个论证设计意图。故障假设、阅读提示和作者明确写出的理由要分开看。

## 2　为什么要用两套 Rust 解析器

Tree-sitter 从 Git 快照提取语法结构。另用 Rust 的 syn 遍历干净工作树中的 Signature，以文件、函数名和行号对账。两边共同命中 33,033 项，syn 独有 0 项。Tree-sitter 额外识别的 33 项都是带 foreign 属性的无体声明。可以直接观察 [fft 的语法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/foreign_calls.rs#L42-L54)。它们计入 326 个无体项，没有当成 33 个函数实现。

另有 387 处宏内 fn 文本线索，可能是模板，也可能由宏参数携带。它们没有被重复计入函数总数。比如 [元组的 trace_write](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L222-L241)是一份模板，可用多种元组长度来展开。具体构建中产生多少函数，还会受 cfg、泛型实例化、内联和优化影响。匿名闭包、函数指针类型、编译器合成项以及构建目录中的生成结果不属于这个数字。

Tree-sitter 在 10 份 Rust 和 14 份 C++ 类文件中产生过错误或缺失节点。两套分析对 Rust 函数名的相互核验并不能保证每个函数体的子表达式都完整。Python、C/C++、Shell 与 JS 采用相应语法树。Lean、PowerShell、LLVM、MIR 和 MLIR 以声明模式辅助检索，可能漏掉特殊写法，结束位置也是近似值。CUDA C++ 的扩展语法尤其要看原文。

## 3　哪些箭头可信

**Cargo 声明。** 针对根、cuda-oxide、独立后端与 cutile-rs 四个入口，分别把本地 path 依赖的名称、路径和用途与 `cargo metadata --no-deps --locked` 核对，四组没有差异。另保存 Windows MSVC 目标上 Cargo 解析出的仓库内依赖，包括补丁造成的变化。这些记录描述解析结果，不能保证每个目标都实际编译过。教学副本中有 10 条无法继承的工作区依赖，页面标为 unresolved。

**文件。** `mod` 使用候选目录映射，另从字面量 `include!`、`include_str!`、`include_bytes!`、`path` 属性、同名诊断快照和清单惯例建立关系。动态拼接路径以及某些内联模块需要人工确认。`cutile-rs/cuda-tile-rs/cuda-tile` 是外部子模块，保留了父仓库锁定的提交号，未把子模块源码纳入这一轮清点。

**调用。** 同文件同作用域的 self 或 Self、同文件的裸名称、同清单下满足筛选条件的唯一名称，只用作候选跳转。没有类型检查、动态分派解析和完整宏展开，跨包的实际调用要结合正文、导入和类型复核。表达式数包括重复出现与嵌套调用，宏内部某些调用无法单独识别。候选数既不是边覆盖率，也不是运行频次。空白不能证明没有调用方。

## 4　哪些结论有实测支持

本机为 Windows，NVIDIA GeForce RTX 5070 Laptop GPU，驱动 621.24。实验脚本选择 CUDA Toolkit 13.0，cargo-oxide 运行时识别为 sm_120a。以下 1,440 项均为本轮选测通过的 Rust 测试，按日志中的完整测试名和包内符号匹配。测试名可以在左侧索引检索。计数不含下面的示例运行、生成器 check 或 sanitizer。

| 实际执行的组 | 通过 | 能支持的判断 |
| --- | ---: | --- |
| cuda-core 和 cuda-async 的指定集成测试 | 14 | 回读、空分配、跨流访问、上下文和丢弃等待。含模拟句柄的用例 |
| cute-layout | 64 | 布局计算与失败条件，含两项预期 panic |
| cutile-ir | 80 | IR 表示、字节码等库内断言 |
| cuda-macros | 160 | 参数处理和代码生成相关断言 |
| ptx-parse | 35 | PTX 解析与文本处理 |
| oxide-tile-export | 16 | 导出描述的结构和校验 |
| cuda-intrinsics | 1,066 | 公共名字与编号入口的类型和地址匹配，不执行指令 |
| cuda-intrinsics-gen 的 abi_history 测试 | 5 | 使用构造样本检查追加、墓碑、签名等演化规则 |

额外执行了 `cuda-intrinsics-gen check`，报告生成文件一致。官方 `vecadd` 与 `async_vecadd` 分别回读并核对了 1,024 项。`cuda_module_contract` 的长度不足和乘法溢出由 CPU 拒绝，混合 ABI 启动通过。独立实验在原实验目录和本图谱目录分别运行成功。Compute Sanitizer 的 memcheck 检查过官方 vecadd 和原实验目录的 bounds_lab，两次都是 0 errors。第一章展示的三个文件来自图谱目录的重建。

**未验证的范围**包括全仓所有 feature 和架构组合、完整 cuTile JIT 链路、CuTe 的 CUTLASS 设备编译、跨模型设备库、Lean 证明重跑、差分模糊测试、模型基准与性能优劣。文中对这些路径的理解基于仓库实现、用例与手算。memcheck 的零错误不能推出不存在数据竞争、漏写或数值错误。

## 5　原始日志

[GPU 实验记录与检查器输出](../lab/evidence.md) · [选测用例与测试定义](tests.md)

此处保留选测结果、源码定位和环境摘要。含个人路径的原始构建日志和本地数据库没有提交到公开仓库。

## 6　本地完整图谱的用法

以下说明对应研究时生成的本地离线图谱和 SQLite 数据库。Git 版直接使用 Markdown 的章节、[批注](README.md)和固定源码链接，免去提交整套源码副本与构建缓存。

索引和正文可离线打开。`/` 聚焦搜索框。用 `vecadd` 查函数，`cuda-core` 直接查库，`i0001` 直接查指令。正文源码引用能展开带行号的片段，文件页可查类型、所有候选链接和符号，函数页可查相邻注释、调用点与当前测试记录。过长源码按段加载，单行页面预览最多显示 3,200 个字符。原文仍在 Git 中。

图谱目录的 README.md 记录重建命令。SQLite 数据库可按文件、符号或批注继续提问。以下查询找出有哪些主干包具有函数，哪些有人工精读，以及两者相差多少。

```sql
SELECT p.name,
       count(DISTINCT s.id) AS rust_fn,
       count(DISTINCT n.symbol_id) AS annotated_fn
FROM packages AS p
LEFT JOIN files AS f ON f.pkg_id = p.id
LEFT JOIN symbols AS s ON s.file_id = f.id
  AND s.kind IN ('function_item','function_signature_item')
LEFT JOIN notes AS n ON n.symbol_id = s.id
WHERE p.core = 1
GROUP BY p.id
ORDER BY rust_fn DESC;
```
