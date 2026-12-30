<a id="top"></a>

# 从 Rust 函数追到设备代码

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#trace) · [完整矢量图](compiler.svg)

读每一层时先问，下一步会丢失什么信息，现在需要留下什么证据。图中各行按问题组织，可以跳读。每行从左到右是代码之间的依赖关系。

[![编译器关键判断与源码](compiler.svg)](compiler.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 分支选择](#step-01) | 先按目标缩小候选边，再核对每个实例的控制流。保留所有块号，只填充可达块。 | [D21](D.md#d21) · [D15](D.md#d15) |
| [02 · 切片与别名](#step-02) | 先按 Rust 源参数证明引用属性。切片拆开后，只有数据指针能继承这些保证，长度只是整数。 | [D31](D.md#d31) · [C25](C.md#c25) · [D33](D.md#d33) |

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

<a id="step-02"></a>

## 02　切片拆成两个参数，谁能带上引用保证

先按 Rust 源参数证明引用属性。切片拆开后，只有数据指针能继承这些保证，长度只是整数。

[对齐源参数](../walk/packages/mir-importer/1175-body.rs.md) → [查证引用](../walk/packages/mir-importer/1199-facts.rs.md) → [分开记录](../walk/packages/dialect-mir/945-attributes.rs.md) → [校验标记](../walk/packages/dialect-mir/958-function.rs.md) → [拆分参数](../walk/packages/mir-lower/1430-func_abi.rs.md) → [写出属性](../walk/packages/llvm-export/1144-function.rs.md)

**同样用指针传递，能告诉 LLVM 什么**　对照 [rustc 的优化与未优化用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L1151-L1202)。下表前三行取优化级别 3。字节数为零表示没有可解引用的下限保证。

| 测试 | 结果 | 为什么 |
| --- | --- | --- |
| 共享标量 | 4 字节 | `&f32` 有非空、4 字节对齐、noalias 和 4 字节可解引用保证。共享引用也可能带有 noalias。 |
| 共享切片 | 长度可为零 | `&[f32]` 的数据指针非空、按 4 字节对齐，带 noalias。长度未知，不能据此读第一个元素。 |
| 内部可变 | 只保证非空与对齐 | `&UnsafeCell<f32>` 在这组用例中不带 noalias，也没有可解引用字节数保证。 |
| 关闭优化 | 保留较少属性 | 同一组用例在优化级别 0 有 12 个引用仍保留对齐信息，均未给出 noalias 或正的可解引用字节数。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 执行 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词`。`mir-importer` 用 `reference_param_validity_` 通过 2 项。`mir-lower` 用 `reference_param_validity_maps_only_to_physical_pointer_components grid_constants_share_mapping_with_reference_validity_after_slice_and_zst` 通过 2 项。后者核对切片和零大小参数打乱编号后的映射。

另跑 `cargo test --offline --locked -j 1 -p llvm-export --test export_test -- --test-threads=1 reference_validity`，5 项通过。它们分别验证文本拼写、属性独立性和非法标记，未测设备端的内存访问性能。

</details>

[交互推演](index.html#trace/2) · [所属层次](system.md#s3) · [D31](D.md#d31) · [C25](C.md#c25) · [D33](D.md#d33) · [回到总图](#top)
