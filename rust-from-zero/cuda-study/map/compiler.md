<a id="top"></a>

# 从 Rust 函数追到设备代码

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#trace) · [完整矢量图](compiler.svg)

读每一层时先问，下一步会丢失什么信息，现在需要留下什么证据。图中各行按问题组织，可以跳读。每行从左到右是代码之间的依赖关系。

[![编译器关键判断与源码](compiler.svg)](compiler.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 分支选择](#step-01) | 先按目标缩小候选边，再核对每个实例的控制流。保留所有块号，只填充可达块。 | [D21](D.md#d21) · [D15](D.md#d15) |

<a id="step-01"></a>

## 01　谁决定设备端走哪条分支

先按目标缩小候选边，再核对每个实例的控制流。保留所有块号，只填充可达块。

[收下实例](../walk/packages/mir-importer/1172-pipeline.rs.md) → [核对身份](../walk/packages/mir-importer/1199-facts.rs.md) → [筛选可达块](../walk/packages/mir-importer/1175-body.rs.md) → [填充基本块](../walk/packages/mir-importer/1174-block.rs.md) → [生成跳转或陷阱](../walk/packages/mir-importer/1320-mod.rs.md)

**整数归约走哪一边**　假定完整 warp 走 [redux_full_warp](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/cooperative_groups.rs#L927-L950)，且原始后继同时包含快慢两条边。这里比较的是导入条件，未测指令速度。

| 推演 | 结果 | 为什么 |
| --- | --- | --- |
| sm_75 | 保留慢路 | 显式下限 75，选择假分支。例子以异或洗牌逐级合并，距离依次为 16、8、4、2、1。 |
| sm_80 | 保留快路 | 显式下限 80，选中真分支。后继只剩一个时直接跳转，不再用临时布尔值判一次。 |
| 被改写 | 保留原边 | 若下一块对同一局部变量再次赋值，导入器不做这次缩减。仍有多条边时按原判别式翻译。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 用固定工具链 1.99.1 运行 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 collector_reachability_requires_the_same_public_mir_cfg emitted_function_set_is_replaced_per_run dropped_panic_block_lowers_to_marked_trap_then_unreachable panic_entry_paths_agree_with_the_collector_predicate switch_arm_constants_are_built_at_the_discriminant_width`，5 项通过。测试核对边表形状、实例集合替换、panic 名字、陷阱标记和分支常量位宽。两种架构的整数归约是源码推演，未运行真实内核。

</details>

[交互推演](index.html#trace/1) · [所属层次](system.md#s2) · [D21](D.md#d21) · [D15](D.md#d15) · [回到总图](#top)
