# cuda-oxide-codegen · 公共编译入口与内部钩子的区别

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs) · 175 行 · 11 段 · 3 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

独立前端可以把带上下文的 IR 模块交给代码生成器。要产出可启动内核，还须在顶层函数上标记设备入口。　[L48–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L48-L65)

**接着读**　[MIR 来源](../mir-importer/README.md) → [降低](../mir-lower/README.md) → [导出](../llvm-export/README.md)

## 优化专题

[05 · 按值传描述符](../../../map/optimization.md#step-05)　[编译对象](726-cutlass_compiler.rs.md) → [核对镜像](725-cutlass_backend.rs.md) → [手算偏移](835-grid_constant.rs.md)

[08 · 合并原子加](../../../map/optimization.md#step-08)　[看开关](818-mir_pass_registry.rs.md) → [按地址分组](840-warp_aggregate_constant_fp_atomics.rs.md)

[09 · 目标架构交集](../../../map/optimization.md#step-09)　[抽查产物](810-warp_match.rs.md) → [收集约束](729-generated.rs.md) → [求交集](828-select.rs.md) → [换架构](832-generated_floors.rs.md)

[18 · 跨模块链接](../../../map/optimization.md#step-18)　[先立声明](817-lower.rs.md)

<details>
<summary>文件与研读范围（10 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [cutlass_compiler.rs](726-cutlass_compiler.rs.md) | 选读 50 / 895 行 | 2 | 35 |
| [cutlass_backend.rs](725-cutlass_backend.rs.md) | 选读 231 / 1,681 行 | 6 | 50 |
| [tests/cutlass/grid_constant.rs](835-grid_constant.rs.md) | 选读 81 / 190 行 | 3 | 8 |
| [mir_pass_registry.rs](818-mir_pass_registry.rs.md) | 选读 43 / 340 行 | 2 | 22 |
| [warp_aggregate_constant_fp_atomics.rs](840-warp_aggregate_constant_fp_atomics.rs.md) | 选读 231 / 583 行 | 7 | 18 |
| [generated_intrinsic_targets/warp_match.rs](810-warp_match.rs.md) | 选读 62 / 311 行 | 2 | 0 |
| [generated.rs](729-generated.rs.md) | 选读 125 / 2,378 行 | 3 | 53 |
| [target/select.rs](828-select.rs.md) | 选读 115 / 325 行 | 4 | 9 |
| [target/tests/generated_floors.rs](832-generated_floors.rs.md) | 选读 65 / 989 行 | 2 | 20 |
| [lower.rs](817-lower.rs.md) | 选读 67 / 198 行 | 3 | 4 |

</details>

## 决策实验

[06 · 局部数组代价](../../../map/decisions.md#step-06)　[读诊断](816-local_memory_diagnostic.rs.md)

[08 · 乘加舍入](../../../map/decisions.md#step-08)　[选择编译策略](724-api.rs.md) → [检查环境开关](819-options.rs.md)

<details>
<summary>文件与研读范围（3 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [local_memory_diagnostic.rs](816-local_memory_diagnostic.rs.md) | 选读 99 / 538 行 | 4 | 29 |
| [api.rs](724-api.rs.md) | 选读 65 / 1,113 行 | 3 | 58 |
| [options.rs](819-options.rs.md) | 选读 47 / 291 行 | 3 | 10 |

</details>

## 编译追踪

[03 · 消除局部槽](../../../map/compiler.md#step-03)　[选择优化时机](821-prep.rs.md)

[05 · 后端选择](../../../map/compiler.md#step-05)　[决定产物](820-pipeline.rs.md) → [选目标方言](728-export.rs.md) → [链接并复核](822-ptx.rs.md)

<details>
<summary>文件与研读范围（4 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [prep.rs](821-prep.rs.md) | 选读 99 / 1,039 行 | 3 | 22 |
| [pipeline.rs](820-pipeline.rs.md) | 选读 316 / 2,234 行 | 7 | 62 |
| [export.rs](728-export.rs.md) | 选读 90 / 998 行 | 2 | 44 |
| [ptx.rs](822-ptx.rs.md) | 选读 190 / 2,114 行 | 4 | 50 |

</details>

<details>
<summary>逐段核对原文（11 段）</summary>

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L1-L15)**　支持的独立入口在 experimental。输入是 Pliron 操作与其上下文，输出 PTX，可以绕过 rustc 前端复用后段。这里首先划清了工具链耦合的位置。

**[L16–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L16-L38)**　私有模块包括 api、CUTLASS、生成目标、IKET、LLVM 工具、局部内存诊断、降低、pass 表、流水线、验证和 warp 原子优化。列在同一文件表里不表示每条路径都会运行。

**[L39–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L39-L47)**　v1 要求前端与方言、Pliron 固定同一修订。内存对象携带上下文关系，跨版本无法靠同名字段保证兼容。

**[L48–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L48-L65)**　`CodegenModule` 持有所属 context。顶层函数还要标记成 kernel entry。默认拒绝未解析调用，显式 Libdevice 只解析特定 __nv_ 符号，外部普通函数依旧报错，工具不齐又是另一种错误。

**[L66–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L66-L87)**　no_run 例子给出 new、edit、discover、parse、compile、into_ptx 的调用形状，edit 内实际没有构造内核。别把它当成已编译运行一段非空程序的证据。

**[L88–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L88-L95)**　文档说明 llc 与 O2 所需 opt 的查找，以及一般 LLVM 下限与需要 PTX 9.0 的目标之间的区别。这些条件针对独立 PTX 路线。

**[L96–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L96-L104)**　同步 API 在破坏性 pass 前克隆模块，便于按不同配置复用原 IR。独立模块可分线程工作，同一模块无跨线程传递保证。这里的“无链接步骤”要结合上面的可选 libdevice IR 解析来读。

**[L105–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L105-L138)**　重导可交给独立前端的模块、编译器、目标、选项、产物、阶段、工具和诊断类型。`__private` 另外暴露给内部 importer 的 CUTLASS 配置、外部声明、模块组装、编译和验证等。

**[L139–149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L139-L149)**　`target_has_integer_redux_sync` 从可解析的提示取设备架构，再走统一 SM 下限解析。最终解析必须成功且至少 80。无效提示先退为 None，显式目标仍可能给出答案。

**[L150–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L150-L162)**　常量转发生成标记属性名。`generated_intrinsic_marker_by_op_name` 从 op 名查表再取 marker，找不到保留 None。这条边连接方言 op 与生成 ABI。

**[L163–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L163-L175)**　`codegen_module_registers_dialects` 建模块并在 edit 中调用两种方言的注册。没有真实发射，也没有检查生成指令文本。

</details>

<details>
<summary>按函数名查定义（3 项）</summary>

## 直接查定义

[`__private::target_has_integer_redux_sync` L141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L141-L148) · [`__private::generated_intrinsic_marker_by_op_name` L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L157-L160) · [`tests::codegen_module_registers_dialects` L168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L168-L174)

</details>
