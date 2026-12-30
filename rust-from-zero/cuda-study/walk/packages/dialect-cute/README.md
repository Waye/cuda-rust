# dialect-cute · 从注册清单恢复一条矩阵乘的数据流

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs) · 179 行 · 12 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

方言把布局写进类型与属性，便于在生成机器指令前核对张量、搬运计划和矩阵运算是否兼容。　[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L1-L21)

**接着读**　[复制的输入](3016-mod.rs.md) → [MLIR 导出](../cuda-oxide-mlir-export/README.md)

## 优化专题

[01 · 两圈屏障](../../../map/optimization.md#step-01)　[查来源](3071-tma.rs.md) → [核总量](3066-pipeline.rs.md) → [读反例](3070-tests.rs.md)

[02 · 缩放值配对](../../../map/optimization.md#step-02)　[查形状](3028-gemm.rs.md) → [查同源](3064-mma.rs.md)

[03 · 张量内存寿命](../../../map/optimization.md#step-03)　[分清单位](3045-plans.rs.md) → [核生命周期](3047-verify.rs.md) → [改单项](3046-tests.rs.md)

[04 · 识别真实定义](../../../map/optimization.md#step-04)　[限制去向](3063-ghosts.rs.md)

[13 · 常驻调度](../../../map/optimization.md#step-13)　[查类型边界](3041-tests.rs.md) → [沿回边检查](3068-scheduler.rs.md)

[14 · 注意力布局](../../../map/optimization.md#step-14)　[验范围](3042-attention.rs.md)

## 决策实验

[16 · 点积导出](../../../map/decisions.md#step-16)　[验证局部承诺](3025-mod.rs.md) → [跨操作验来源](3062-gemv.rs.md)

[20 · 片段顺序](../../../map/decisions.md#step-20)　[标记矩阵角色](3004-copy.rs.md) → [审查加载约束](3029-ldmatrix.rs.md) → [检查错误输入](3050-tests.rs.md)

<details>
<summary>文件与研读范围（5 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [ops/gemv/mod.rs](3025-mod.rs.md) | 选读 114 / 818 行 | 4 | 35 |
| [verify/gemv.rs](3062-gemv.rs.md) | 选读 80 / 212 行 | 4 | 5 |
| [attributes/copy.rs](3004-copy.rs.md) | 选读 27 / 45 行 | 2 | 0 |
| [ops/mma/ldmatrix.rs](3029-ldmatrix.rs.md) | 选读 105 / 172 行 | 4 | 3 |
| [ops/tests.rs](3050-tests.rs.md) | 选读 89 / 789 行 | 3 | 22 |

</details>

<details>
<summary>文件与研读范围（12 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [verify/tma.rs](3071-tma.rs.md) | 选读 47 / 137 行 | 2 | 3 |
| [verify/pipeline.rs](3066-pipeline.rs.md) | 选读 67 / 623 行 | 3 | 9 |
| [verify/tests.rs](3070-tests.rs.md) | 选读 96 / 958 行 | 2 | 30 |
| [ops/mma/gemm.rs](3028-gemm.rs.md) | 选读 63 / 246 行 | 3 | 10 |
| [verify/mma.rs](3064-mma.rs.md) | 选读 105 / 803 行 | 3 | 14 |
| [ops/sm100/plans.rs](3045-plans.rs.md) | 选读 68 / 347 行 | 3 | 9 |
| [ops/sm100/verify.rs](3047-verify.rs.md) | 选读 114 / 199 行 | 4 | 3 |
| [ops/sm100/tests.rs](3046-tests.rs.md) | 选读 83 / 395 行 | 3 | 19 |
| [verify/ghosts.rs](3063-ghosts.rs.md) | 选读 107 / 304 行 | 3 | 12 |
| [ops/scheduler/tests.rs](3041-tests.rs.md) | 选读 93 / 133 行 | 3 | 7 |
| [verify/scheduler.rs](3068-scheduler.rs.md) | 选读 159 / 398 行 | 4 | 6 |
| [ops/sm100/attention.rs](3042-attention.rs.md) | 选读 94 / 405 行 | 3 | 8 |

</details>

<details>
<summary>逐段核对原文（12 段）</summary>

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L1-L21)**　布局以共享库支撑的类型属性保存，构造时计算结果类型。验证器能在后端接手前对比 Tensor、搬运、管线与 MMA 假设。注释限定了已实现范围，不能依靠模块名推断覆盖了整个 CuTeDSL。

**[L22–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L22-L51)**　属性、操作、类型、验证分开。旧的 copy_ops、gemv_ops、smem_mma_ops 等只是同一 ops 子模块的别名。统计实现时不要把兼容路径重复计数。

**[L52–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L52-L75)**　直接把 cute-layout 导出为 layout，Pliron 注册表以 cute 为命名空间。`register` 先处理写回属性与两个 SM100 子族。

**[L76–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L76-L83)**　宏可自动登记部分项，仍显式注册保持入口一致。普通 copy、整除假设、全局到共享、ldmatrix、TMA 读写在此有各自语义操作。

**[L84–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L84-L91)**　张量构造、分块、取分片、查尾块完整性、查基址以及读写，与 [10 个值的示例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L6-L17) 对得上。即使还没生成地址指令，也能表达“这是一块不完整的 tile”。

**[L92–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L92-L105)**　数值转换、广播、算术、归约、cast、bitcast、切片和拼接被区分。bitcast 保留位型，数值转换要表达另一种意图。

**[L106–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L106-L114)**　GEMV 按二维张量、带缩放视图、行、K 块、加载和 dot 组织。GEMM 的 TMA 路径分开表示全局视图、共享视图和实际搬运动作。

**[L115–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L115-L123)**　epilogue 从共享覆盖、warp 切片、写片段、同步和分半，到 TMA 写回的获取、提交与收尾。实际线程何时能复用共享区需要整条协议共同决定。

**[L124–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L124-L138)**　调度器单独表达初始化、是否有工作、当前 tile、取坐标和前进。管线又单独表示建立、槽位、推进、生产者申请、预期字节、消费者等待和归还。工作序号与缓冲槽序号可以不同。

**[L139–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L139-L146)**　MMA 操作记录共享张量、线程切片、累加片段、缩放、K 分片、A 加载、B 分区与 GEMM。这样后段可以检查多个操作之间的布局一致性。

**[L147–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L147-L170)**　属性覆盖布局、地址空间、访问、格式、矩阵角色、对齐、管线角色、累加器、原子、写回计划等。验证时看这些结构化字段，不能只检查操作的文本名。

**[L171–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L171-L179)**　独立类型包括张量视图、TMA 视图、缩放视图、片段、工作 tile、加载管线、共享张量和写回 tile。上面的注册顺序只列出词汇，实际执行顺序由具体 IR 的控制流与数据依赖给出。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`register` L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs#L65-L179)

</details>

<details>
<summary>同包文件与测试（2 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs](3007-layout.rs.md)<br>dialect-cute · 布局如何穿过 IR 文本边界 | 124 | 5 | 5 |
| [cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs](3016-mod.rs.md)<br>dialect-cute · 为什么四个 Rust 参数变成九个操作数 | 390 | 12 | 9 |

</details>
