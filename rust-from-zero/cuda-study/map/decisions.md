<a id="top"></a>

# 跨层设计、性能优化与编译决策

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#decide) · [完整矢量图](decisions.svg) · [分批计数与复验](../walk/checks.md#decisions)

[独立实验与复验代码](../walk/decision-lab.md) · [基础编译追踪](compiler.md) · [上一轮优化专题](optimization.md)

**从一个问题入手**　先看[线程块形状](#step-01)。每一行是一条独立的阅读路线。彩色节点可查判断依据，文件节点进入带行号的笔记。

[![决策与关键源码](decisions.svg)](decisions.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 线程块形状](#step-01) | 只限制线程总数时可以。指定三轴形状后，即使乘积没有变，驱动也会拒绝。两者同时出现时，导入器先查矛盾，导出器再保留更强的约束。 | [C32](C.md#c32) · [D35](D.md#d35) · [G24](G.md#g24) |

<a id="step-01"></a>

## 01　同为 64 线程，能把 8×8 换成 16×4 吗？

只限制线程总数时可以。指定三轴形状后，即使乘积没有变，驱动也会拒绝。两者同时出现时，导入器先查矛盾，导出器再保留更强的约束。

[生成标记](../walk/packages/cuda-macros/494-launch_attrs.rs.md) → [隔离入口](../walk/packages/cuda-macros/492-scope.rs.md) → [选择表示](../walk/packages/llvm-export/1152-state.rs.md) → [写入 NVVM](../walk/packages/llvm-export/1147-metadata.rs.md) → [对照 MLIR](../walk/packages/cuda-oxide-mlir-export/893-core.rs.md)

**保持一个线程块，只改块的形状。**　两个入口分别声明精确形状 8×8×1 和最多 64 线程。各自附带相同的最少驻留块数提示。这里记录本机驱动返回值，0 表示成功并已同步。

| SM120 空内核 | 结果 | 为什么 |
| --- | --- | --- |
| 8×8×1 | 两个入口都通过 | 三轴全相同，乘积也是 64。重复前面的失败用例后再发这一组，两个入口仍都返回 0。 |
| 16×4×1 | 精确形状返回 1，总数上限返回 0 | 线程总量仍为 64，x 和 y 已改变。按 8 列展平或划分协作单元的代码不能只检查线程总数。 |
| 8×4×1 | 精确形状返回 1，总数上限返回 0 | 减半后的线程数符合上限，但没有补足规定的 y 轴。同一个入口若只给上限，还要自行处理覆盖不足。 |
| 8×8×2 | 两个入口都返回 1 | z 已改变，128 也越过上限。仅用这组反例无法区分两个约束，所以还需要 16×4×1 的对照。 |

<details>
<summary>核查范围与证据</summary>

如果同时写 8×8×1 和上限 32，不能直接让后者消失。[导入时按乘积拒绝矛盾](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L377-L395)，[只在两份信息都可达时做交叉检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2579-L2593)。[原生导出器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L846-L873)遇到不齐的三轴会退回总数上限或没有几何记录，MLIR 路径对残缺形状明确报错。正常宏路径一次给齐三轴，不能由此推断两条后端对任意手工 IR 的行为都相同。

[空内核对照与复验代码](../walk/decision-lab.md#case-01)从手写 PTX 开始。另将两种几何指令写在同一入口，ptxas 报二者冲突。[MLIR 测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_elementwise.rs#L393-L410)和[去掉精确形状后的对照](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_elementwise.rs#L462-L484)检查导出属性，和实际设备实验分开。它们没有测量占用率。

本批新计 14 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-macros --lib -- --test-threads=1 launch_bounds launch_contract_injects_the_block launch_contract_keeps_every_marker generic_kernel_routes_launch_contract`。通过 10 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p llvm-export --lib -- --test-threads=1 exact_block cluster_and_launch_bounds`。通过 3 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-oxide-mlir-export --test cute_elementwise -- --test-threads=1 production_kernel_gets`。通过 1 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-01)

[交互推演](index.html#decide/1) · [架构 S2](system.md#s2) · [架构 S3](system.md#s3) · [架构 U3](system.md#u3) · [架构 S5](system.md#s5) · [C32](C.md#c32) · [D35](D.md#d35) · [G24](G.md#g24) · [回到总图](#top)
