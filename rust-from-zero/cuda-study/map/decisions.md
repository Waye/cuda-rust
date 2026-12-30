<a id="top"></a>

# 跨层设计、性能优化与编译决策

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#decide) · [完整矢量图](decisions.svg) · [分批计数与复验](../walk/checks.md#decisions) · [第 11 周 · 访存与计时](../../roadmap/README.md#week-11) · [第 14–15 周 · CuTe 注意力](../../roadmap/README.md#week-14)

[独立实验与复验代码](../walk/decision-lab.md) · [基础编译追踪](compiler.md) · [上一轮优化专题](optimization.md)

**先选一个问题，能独立算对就跳过。** 每条路线只读三处。下图的彩色节点进入问题，文件节点进入固定行号笔记。

| 想解决的问题 | 先走这三步 | 合上笔记，自己检验 |
| --- | --- | --- |
| 主机说能启动，为什么设备还拒绝 | [入口参数](#step-03) → [线程块形状](#step-01) → [最终块尺寸](#step-13) | 64 个线程改成另一种形状，哪个约束会失效？ |
| 改完代码，编译器还能保留什么 | [字段重排](#step-04) → [共享指针](#step-05) → [静态指针表](#step-17) | 解释为什么两个零偏移需要指向不同的符号。 |
| 优化真的有效吗 | [配对复测](#step-02) → [访存顺序](#step-09) → [专家分组](#step-18) | 把 8 个专家的 256 条路由重新分配，从 16 组变出 23 组。 |
| 模型输出方向相同，数值却错了 | [乘加舍入](#step-08) → [量化倍率](#step-15) → [点积导出](#step-16) | 余弦为 1，还要看哪两个数才能发现 64 倍差异？ |
| 从一次搬运读懂注意力 | [补零](#step-19) → [片段次序](#step-20) → [等待位置](#step-21) | 画出因果查询第 64 行的两个键块，标出哪一次屏障允许覆盖 K。 |

**复查证据**　[量化倍率](../walk/decision-lab.md#case-15)给出主机对照，并指出还要验证的模型分支。[预填充](../walk/decision-lab.md#case-21)用独立内核核对原参考算法。读到速度数字时，先核实设备、输入和计时区间。

[![决策与关键源码](decisions.svg)](decisions.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 线程块形状](#step-01) | 只限制线程总数时可以。指定三轴形状后，即使乘积没有变，驱动也会拒绝。两者同时出现时，导入器先查矛盾，导出器再保留更强的约束。 | [C32](C.md#c32) · [D35](D.md#d35) · [G24](G.md#g24) |
| [02 · 调优复测](#step-02) | 搜索器决定接下来测谁，初筛决定谁能参加复测，最终替换还要和现用配置成对比较。分开看这三处，才能解释初筛记录与实际选择为何不同。 | [H24](H.md#h24) · [H21](H.md#h21) · [E31](E.md#e31) |
| [03 · 张量与指针](#step-03) | 传张量时，生成器要为视图和分区准备维度与步长。直接传指针时，调用方把三组形状约束收紧成同一个长度、同一条连续步长。运算相同，负责保证条件的人变了。 | [E13](E.md#e13) · [E33](E.md#e33) · [E35](E.md#e35) · [A11](A.md#a11) |
| [04 · 字段与填充](#step-04) | 声明编号用来指明要读哪个字段，LLVM 槽号用来从值里取，字节偏移用来从内存里找。编译器得分别保存这三种信息，才能处理重排、填充和零大小类型。 | [D22](D.md#d22) · [D25](D.md#d25) · [D31](D.md#d31) |
| [05 · 共享指针宽度](#step-05) | 在短共享指针模式下，直接存放共享地址会缩小某些紧凑结构。编译器在允许的位置用通用指针保存字段，在值的边界换回共享地址。是否能改写，还取决于局部地址会被谁使用。 | [D31](D.md#d31) · [D32](D.md#d32) · [D35](D.md#d35) |
| [06 · 局部数组代价](#step-06) | 先看 MIR 能否把读取改为直接取值，再看优化后的 LLVM 是否还留有可识别的栈槽，最后查询已装载内核。数组的源代码大小、寄存器数和每线程局部帧是三个不同的量。 | [D23](D.md#d23) · [D24](D.md#d24) · [H13](H.md#h13) |
| [07 · 增量构建](#step-07) | 先选能与当前依赖一起使用的后端，再区分后端文件是否变过、设备生成选项是否变过。产物旁的来源记录另回答交付的是哪一份文件。几个判断的输入和失效范围不同。 | [D11](D.md#d11) · [G22](G.md#g22) · [H21](H.md#h21) |
| [08 · 乘加舍入](#step-08) | 先问源代码有没有点名这一次乘加只舍入一次，再看普通表达式能否合并。控制融合与清零次正规数是两件事。相同的两个输入即使都接近 1，抵消后也能看出差别。 | [H13](H.md#h13) · [H24](H.md#h24) · [G24](G.md#g24) |
| [09 · 访存顺序](#step-09) | 单线程能否用宽访存看类型、地址与长度。一个 warp 的线程一起触及多少行看各自的地址。用同一内核交换方阵行列的部分位，可以只改变后一个条件。 | [F23](F.md#f23) · [H23](H.md#h23) · [H13](H.md#h13) |
| [10 · 共享内存](#step-10) | 把全局读写保持连续，在共享内存里把行换成列。补列靠步长把各行错开，异或靠地址计算分散各行。进入矩阵指令后，还得让搬运方和使用方描述同一份物理布局。 | [F15](F.md#f15) · [F23](F.md#f23) · [F33](F.md#f33) |
| [11 · 缓存发布](#step-11) | 跟住两个值。一个是设备可能写到的末端，一个是调用者可见的有效长度。预检失败、写入途中失败、已经发布后输出头失败，对下一次调用的含义都不同。 | [H15](H.md#h15) · [H13](H.md#h13) · [F34](F.md#f34) |
| [12 · 注意力合并](#step-12) | 从同一行可见多少个键开始，跟踪每片留下的权重。CuTe 样例保留最大值、分母与加权和，cuTile 预填充保留局部输出和对数权重。两种表示都能把各片还原到同一尺度。 | [H24](H.md#h24) · [E21](E.md#e21) · [F22](F.md#f22) |
| [13 · 工作线程束](#step-13) | 先看提示属于哪个架构，再按目标字节码版本校验，最后读 cubin 对块尺寸的要求。能序列化的值未必通过编译器校验，能汇编的提示也未必决定空内核的尺寸。 | [E33](E.md#e33) · [E31](E.md#e31) · [G14](G.md#g14) |
| [14 · 图重放](#step-14) | 图记录的是一段依赖固定地址的工作。把调用者的新输入移到固定缓冲区，完成后把结果移到独立输出，下一帧才能覆盖内部暂存。另两种复用分别保存启动配置和空闲内存，失效条件也各不相同。 | [H23](H.md#h23) · [H22](H.md#h22) · [F34](F.md#f34) |
| [15 · 量化尺度](#step-15) | 先把量化数值、尺度字节和最后的反缩放放在同一条算式里。两个构造器都返回同一类型，但使用的尺度倍率有差别。余弦只比较方向，不能单独发现统一的幅值偏差。 | [H24](H.md#h24) · [F12](F.md#f12) · [F23](F.md#f23) |
| [16 · 点积导出](#step-16) | 沿 GEMV 的一次 K64 点积看 Rust 类型怎样进入中间表示。编译器知道值和尺度的格式、分组、角色、对齐，却没有收到主机或设备量化倍率字段。复核导出时，要跟每一个乘法的实际输入。 | [G32](G.md#g32) · [F23](F.md#f23) · [H13](H.md#h13) |
| [17 · 指针重定位](#step-17) | 看一张静态指针表从 Rust 走到设备。槽里记录相对目标的字节偏移，目标身份由重定位另行保存。只比较初始字节会让不同权重表读到同一块数据。 | [D34](D.md#d34) · [D31](D.md#d31) · [H13](H.md#h13) |
| [18 · 专家分组](#step-18) | MoE 让一个词元交给多个专家。每个专家的最后一组都要单独补齐。先算真实组数，再看网格分工、组内有效行和还原结果的索引。给模型多分配专家并不保证测试会用到它们。 | [F25](F.md#f25) · [H23](H.md#h23) · [F22](F.md#f22) |
| [19 · 异步补零](#step-19) | 经典 cp.async 把目标写入宽度和有效源字节数分开。沿一条补零操作看生成器如何限定组合，导入器如何区分运行时值和立即数，两条后端又怎样表达相同的地址空间要求。 | [G11](G.md#g11) · [G14](G.md#g14) · [D31](D.md#d31) · [F32](F.md#f32) |
| [20 · 片段顺序](#step-20) | 注意力里，K 和 V 都能从 16×16 窗口装成四个寄存器。关键是每八个线程提供哪个子矩阵的地址、加载时是否转置，以及接下来怎么算一对 B 片段。只数寄存器会漏掉中间两个的次序。 | [F23](F.md#f23) · [F15](F.md#f15) · [G32](G.md#g32) · [H13](H.md#h13) |
| [21 · 预填充时序](#step-21) | 从第 64 行查询开始推演。逆序遍历先遇到因果对角块，只需在第一轮屏蔽未来的键。用当前 K 算分数时可以预取 V，用 V 累加时可以预取下一块 K。能这样安排的前提是明确每份共享存储最后一次被谁读取。 | [F34](F.md#f34) · [F23](F.md#f23) · [H13](H.md#h13) · [H23](H.md#h23) |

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

<a id="step-02"></a>

## 02　初筛最快，为什么没有换掉原配置？

搜索器决定接下来测谁，初筛决定谁能参加复测，最终替换还要和现用配置成对比较。分开看这三处，才能解释初筛记录与实际选择为何不同。

[区分接口](../walk/packages/cutile/5350-tune.rs.md) → [分开准备](../walk/packages/cutile/5351-pipeline.rs.md) → [决定下一项](../walk/packages/cutile/5352-bayesian.rs.md) → [控制误差](../walk/packages/cutile/5354-gp.rs.md) → [确认替换](../walk/packages/cutile/5357-confirmation.rs.md)

**假定门槛为 2%，每轮的数值已按配对改善率计算。**　先检查每轮下四分位是否严格过线，再比较合格者最差一轮的中位改善率。以下只讨论带确认阶段的流水线。

| 多轮复测 | 结果 | 为什么 |
| --- | --- | --- |
| 一次异常快 | A 初筛第一，B 最终入选 | A 四次分别节约 90%、−10%、−10%、−10%，下四分位为 −10%。B 四次都省 20%，三轮稳定通过。 |
| 最好的一轮更快 | 三轮都省 5% 的配置胜出 | 对手三轮分别省 10%、5%、3%。两者都过线，但前者最差一轮有 5%，后者只有 3%。本例每轮各次改善率相同。 |
| 刚好 2% | 保留原配置 | 唯一候选某轮下四分位恰等于门槛，严格大于的条件不成立。这里的等号指程序已经算出的数值。 |
| 只跑完两轮 | 未完成的候选不能胜出 | 要求三轮时，两轮都领先也不够。若另一候选先完成全部轮次并合格，后续取消并不必然清空已有结果。 |

<details>
<summary>核查范围与证据</summary>

参看[初筛失准的复算](../walk/decision-lab.md#case-02)。[默认值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L30-L50)给确认阶段保留四分之一时间，最多四名挑战者，三轮确认，默认每轮至少二十次。单元测试的四次输入用于区分判定规则。它没有在本机跑模型推理或比较 GPU 吞吐。

本批新计 102 项通过。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile --lib --features experimental-tune -- --test-threads=1 tune::`。通过 102 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-02)

[交互推演](index.html#decide/2) · [架构 T2](system.md#t2) · [架构 T4](system.md#t4) · [架构 R4](system.md#r4) · [H24](H.md#h24) · [H21](H.md#h21) · [E31](E.md#e31) · [回到总图](#top)

<a id="step-03"></a>

## 03　同样做加法，入口为什么从 11 项变成 4 项？

传张量时，生成器要为视图和分区准备维度与步长。直接传指针时，调用方把三组形状约束收紧成同一个长度、同一条连续步长。运算相同，负责保证条件的人变了。

[设定问题](../walk/others/5388-add_basic.rs.md) → [找初始化](../walk/packages/cutile/5338-api.rs.md) → [展开形参](../walk/packages/cutile-compiler/5188-kernel_entry_generator.rs.md) → [构建视图](../walk/packages/cutile/5337-_tileir.rs.md) → [选择加法](../walk/packages/cutile-compiler/5164-compile_binary_op.rs.md) → [手动重建](../walk/others/5389-add_ptr.rs.md) → [分开证据](../walk/packages/cutile-compiler/5181-dump.rs.md)

**32 个元素，分成 8 片，每片 4 个。**　分别看生成的入口、解码后的签名和 GPU 输出。输入初始化也会生成内核，先按模块名区分。

| 实机入口对照 | 结果 | 为什么 |
| --- | --- | --- |
| 传入三个张量 | 5 + 3 + 3 = 11 项 | 可写项有地址、维度、步长、分区维度、分区步长。只读项各有前三项。特化时视图步长可成为常数，签名仍保留相应位置。 |
| 借用三个张量 | 仍为 11 项 | 主机调用者保留原来的对象，用同一流连续提交两次并分别核对输出。借用影响主机端复用方式，在这组输入下没改变 Tile IR 形参。 |
| 三个指针加统一长度 | 3 + 1 = 4 项 | 内核内部从同一长度和固定步长 1 重建三个视图。主机必须保证三段存储都有效、布局相符、写入不冲突。这个版本没有展示任意步长的能力。 |
| 初始化时报错 | 先查 full_entry | 第一次失败时，反汇编显示入口是初始化，尚未到目标加法。按模块分开后再检查汇编器与工具目录是否一致，不能先改加法逻辑。 |

<details>
<summary>核查范围与证据</summary>

在[工具目录与结果对照](../walk/decision-lab.md#case-03)所列环境中运行下列命令，主机绑定使用原有头文件，外部汇编单独选择配套工具。[借用用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_refs.rs#L32-L55)的输入相同，另有指针版用 0 到 31 作输入。三者都核对了结果，没有在相同输入分布下比较用时。

早先[第 12 个优化问题](optimization.md#step-12)只核对编码、解码与断言。这里补上三个实际调用的汇编和执行，不能推广成所有 IR 版本和操作都已通过外部工具。

本批新计 20 项通过。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile --test gpu -- --test-threads=1 smoke_add_basic smoke_add_ptr smoke_add_refs`。通过 3 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-compiler --lib -- --test-threads=1 dump::tests:: jit_env::tests::`。通过 12 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile --lib -- --test-threads=1 accepts_valid_shapes_and_i32_boundary rejects_zero_dimensions rejects_usize_product_overflow rejects_flattened_length_above_i32_max invalid_shapes_do_not_panic`。通过 5 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-03)

[交互推演](index.html#decide/3) · [架构 T1](system.md#t1) · [架构 T3](system.md#t3) · [架构 T4](system.md#t4) · [架构 T5](system.md#t5) · [E13](E.md#e13) · [E33](E.md#e33) · [E35](E.md#e35) · [A11](A.md#a11) · [回到总图](#top)

<a id="step-04"></a>

## 04　第二个字段一定能从第 1 号槽取吗？

声明编号用来指明要读哪个字段，LLVM 槽号用来从值里取，字节偏移用来从内存里找。编译器得分别保存这三种信息，才能处理重排、填充和零大小类型。

[求跨度](../walk/packages/mir-lower/1432-layout.rs.md) → [建立槽表](../walk/packages/mir-lower/1436-struct_layout.rs.md) → [按槽构造](../walk/packages/mir-lower/1397-construct.rs.md) → [还原字段](../walk/packages/mir-lower/1400-fields.rs.md) → [计算地址](../walk/packages/mir-lower/1392-addressing.rs.md)

**标签 u8 后面放一个 u32，所有编号从零开始。**　下列前三种布局分别在本机用 Rust 核对。槽位由当前编译器插入显式填充的规则推算，零大小字段另看 IR 测试。

| 主机布局与降低测试 | 结果 | 为什么 |
| --- | --- | --- |
| C 布局 | 偏移 4，步长 8 | 标签后面要留 3 字节。本实现给这段填充单独一个槽，声明编号 1 对应 LLVM 槽 2。 |
| packed | 偏移 1，步长 5 | 没有填充，值的声明编号和槽号恰好都为 1。不能仅凭字段类型是 u32 就让加载指令宣称 4 字节对齐。 |
| packed(2) | 偏移 2，步长 6 | 标签与数值之间保留 1 字节，值在槽 2。数组前四项的这个字段从字节 2、8、14、20 开始。 |
| 夹入零大小字段 | 没有对应的实体槽 | 零大小字段有合法的声明编号，取值时直接构造对应类型的空值表示。字段编号超界则应报错，不能把两种情况一起吞掉。 |

<details>
<summary>核查范围与证据</summary>

见[主机布局示意与复算](../walk/decision-lab.md#case-04)。[取地址和载入的对照](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/alignment.rs#L73-L90)分别验证偏移为零与非零时的对齐。[未知步长用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/alignment.rs#L794-L806)核对不能证明的情况。主机实验没有读取未对齐引用。

本批新计 21 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 struct_layout::tests:: construct_struct_uses_layout_slots_and_skips_zst packed_struct_construction_by_value extract_zst_field sibling_zst_field field_addr_tuple_pointee packed_field_addr packed_two_field_addr packed_trailing_byte_field_addr packed_array_element_addressing convert_load_inherits_overaligned_field_alignment convert_load_narrows_field_alignment convert_load_claims_address_alignment convert_array_element_addr_declines`。通过 21 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-04)

[交互推演](index.html#decide/4) · [架构 S3](system.md#s3) · [架构 S2](system.md#s2) · [D22](D.md#d22) · [D25](D.md#d25) · [D31](D.md#d31) · [回到总图](#top)

<a id="step-05"></a>

## 05　指针占 4 还是 8 字节，谁来保住字段位置？

在短共享指针模式下，直接存放共享地址会缩小某些紧凑结构。编译器在允许的位置用通用指针保存字段，在值的边界换回共享地址。是否能改写，还取决于局部地址会被谁使用。

[限定形状](../walk/packages/mir-lower/1434-packed_shared_shape.rs.md) → [替换存储类型](../walk/packages/mir-lower/1426-target_stable_storage.rs.md) → [追踪局部地址](../walk/packages/mir-lower/1443-packed_shared_local_storage.rs.md) → [定位字段](../walk/packages/mir-lower/1395-carrier_field_addr.rs.md) → [核对数组](../walk/packages/mir-lower/1394-carrier_array_element_addr.rs.md)

**一个字节的标签后面接共享内存指针。**　指定普通指针 64 位、地址空间 3 的指针 32 位。前两项是实际生成的布局结果，后两项由编译器测试覆盖。

| 同一 NVVM 布局 | 结果 | 为什么 |
| --- | --- | --- |
| 直接存共享指针 | 紧凑步长 5 字节 | 标签 1 字节，地址 4 字节。若数组寻址的另一端仍按 9 字节移动，第一项起点相同，第二项就开始错位。 |
| 改用通用指针存放 | 紧凑步长 9 字节 | 标签 1 字节，通用地址 8 字节。持久表示统一后，做共享内存操作前仍要转换回正确的地址空间。 |
| 16 项换成 17 项 | 超过数组展开上限 | 在标签加单个指针数组的测试里，16 个共享指针能走专门的局部存储路径。17 个不再符合条件。这个数限制编译器展开量，与设备上的线程或硬件容量无关。 |
| 把局部地址传给函数 | 停止这条降低路径 | 被跟踪的是保存该结构的局部地址。它跨调用、强制转换或分支参数继续传播时，当前分析无法确保所有读写都采用同一份物理布局。 |

<details>
<summary>核查范围与证据</summary>

见[同一内核读回的两种步长](../walk/decision-lab.md#case-05)。[判定规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L220-L281)先核对形状、按值布局和紧凑表示，再核对数组中的共享指针总数及物理大小。[16 和 17 的边界](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L923-L954)使用标签和一个指针数组。不是所有结构字段加起来只能有 16 个。

注意与[上一题](#step-04)的关系。上一题处理相同类型的槽号与地址，这一题还会改变存储字段的类型。对共享指针的值做地址空间转换，与让装有这些值的局部地址传播出去，是两个独立的决定。

本批新计 28 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 packed_shared_local_storage::tests:: packed_shared_internal_abi packed_shared_pointer_predicate packed_struct_construction_with packed_struct_whole_value_load_with_shared_pointer`。通过 28 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-05)

[交互推演](index.html#decide/5) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [D31](D.md#d31) · [D32](D.md#d32) · [D35](D.md#d35) · [回到总图](#top)

<a id="step-06"></a>

## 06　局部数组一定会占用设备局部内存吗？

先看 MIR 能否把读取改为直接取值，再看优化后的 LLVM 是否还留有可识别的栈槽，最后查询已装载内核。数组的源代码大小、寄存器数和每线程局部帧是三个不同的量。

[识别多返回值](../walk/packages/mir-importer/1225-helpers.rs.md) → [限定候选数](../walk/packages/dialect-mir/949-aggregate.rs.md) → [证明可替换](../walk/packages/mir-transforms/1471-forward_compiler_result_bundles.rs.md) → [在 SSA 中选](../walk/packages/mir-lower/1393-array_extract.rs.md) → [保留来源](../walk/packages/mir-lower/1410-common.rs.md) → [读诊断](../walk/packages/cuda-oxide-codegen/816-local_memory_diagnostic.rs.md)

**从局部数组动态选一项，与直接读原输入作对照。**　每组都核验四个下标。直接读使用 8 个寄存器、0 字节局部帧。下面切换的只有数组长度，给出局部数组动态读取版本的结果。

| SM120 驱动实测 | 结果 | 为什么 |
| --- | --- | --- |
| 32 项 | 38 个寄存器，0 字节 | 32 个 i32 在 IR 中有 128 字节的数组类型，最后没有局部帧。寄存器用量仍高于直接读取。不能从帧为零推断这段逻辑免费。 |
| 64 项 | 38 个寄存器，0 字节 | 数组翻倍，两个资源数字都没变。只凭声明长度乘以元素宽度，无法预测实际占用。 |
| 128 项 | 40 个寄存器，512 字节 | 本机该版本开始观察到局部帧。固定取第 17 项仍只有 8 个寄存器且没有局部帧，改成固定下标会改变程序能回答的问题。 |
| 256 项 | 48 个寄存器，1,024 字节 | 同一个动态下标直接从原输入读取仍得到相同答案。该对照没有测算吞吐，不能据此宣称某个倍数的加速。 |

<details>
<summary>核查范围与证据</summary>

见[设备属性和 48 次结果核对](../walk/decision-lab.md#case-06)。实测从手写 NVVM IR 开始。下面的 MIR 路径采用仓库测试另行核对。[局部变量信息穿过降低](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/debug_provenance.rs#L173-L203)与[提升后仅保留调试值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/debug_provenance.rs#L263-L290)是两种不同结局。

[独立编译器集成测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/tests/compile_to_ptx.rs#L6-L10)受 Unix 条件编译限制，在 Windows 上该筛选实际运行 0 项。下面只计入真正执行的测试。上题的 16 是数组中的共享指针数，本题的 16 是可选择候选数，两个常量彼此独立。

本批新计 40 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-transforms --lib -- --test-threads=1 forward_compiler_result_bundles::tests::`。通过 21 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 debug_provenance::`。通过 5 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-oxide-codegen --lib -- --test-threads=1 local_memory_diagnostic::tests::`。通过 10 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-oxide-codegen --test compile_to_ptx -- --test-threads=1 post_opt_local_memory`。通过 0 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 array_extract::tests::`。通过 4 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-06)

[交互推演](index.html#decide/6) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [架构 R4](system.md#r4) · [D23](D.md#d23) · [D24](D.md#d24) · [H13](H.md#h13) · [回到总图](#top)

<a id="step-07"></a>

## 07　源码没动，为什么还要重编设备代码？

先选能与当前依赖一起使用的后端，再区分后端文件是否变过、设备生成选项是否变过。产物旁的来源记录另回答交付的是哪一份文件。几个判断的输入和失效范围不同。

[确定依赖来源](../walk/packages/cargo-oxide/168-backend_source.rs.md) → [判断可复用](../walk/packages/cargo-oxide/167-backend.rs.md) → [汇总有效配置](../walk/packages/cargo-oxide/176-fingerprint.rs.md) → [区分失效范围](../walk/packages/cargo-oxide/172-codegen_env.rs.md) → [追溯产物](../walk/packages/cargo-oxide/166-artifact_identity.rs.md)

**固定 Rust 内核文本，每次只换一个条件。**　假定命令、清单和其余环境都相同。对照仓库的元数据、命令构造与临时文件测试，不能据此预测每次实际构建会耗时多少。

| Cargo 与设备编译 | 结果 | 为什么 |
| --- | --- | --- |
| 后端同路径替换 | 全局编译参数变化 | 测试替换内容后恢复原来的修改时间，长度也相同。编码后的 rustflags 仍改变，设备配置的环境指纹保持原值。 |
| 只改目标架构 | 设备编译标识变化 | 目标进入设备策略记录。使用相应宏的包将它登记成环境依赖，不需要为每种设备配置重新安装一次后端。 |
| 两套 Git 依赖 | 先停止选择后端 | 元数据出现多个来源时无法选出唯一匹配的后端。不能取遍历到的第一项或假设较新的版本可混用。 |
| 只换特性顺序 | 规范化后的特性列相同 | 比较产物旁的记录时，逗号分隔的特性会去空白、排序和去重。这里仅说该列相同，仍要单独查目标、来源与产物内容。 |

<details>
<summary>核查范围与证据</summary>

[同路径替换测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tests.rs#L3837-L3895)隔离了文件路径、长度与时间戳，检查 rustflags 和设备环境的变化范围。[过程宏记录](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/common.rs#L15-L22)将设备配置、镜像生成模式和工具来源写入使用者的依赖信息。这里沿用现有宏笔记，只补从驱动命令到交付文件的一段。

本批新计 27 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cargo-oxide --bin cargo-oxide -- --test-threads=1 backend_source::tests::git_ backend_source::tests::several_crates backend_source::tests::crates_from_two_commits backend_source::tests::path_dependency backend_source::tests::registry_dependency lock_discipline_flags_are_taken fingerprint_command_resolves stale_when_toolchain fresh_when_toolchain missing_toolchain_fingerprint toolchain_staleness repeated_identical_toolchain stale_when_cache_was_built_from_another fresh_when_cache_matches passthrough_fingerprint_tracks_output passthrough_fingerprint_tracks_the_managed passthrough_fingerprint_tracks_explicit global_backend_identity_tracks passthrough_fingerprint_separates artifact_identity::tests::`。通过 27 项。

</details>

[交互推演](index.html#decide/7) · [架构 S2](system.md#s2) · [架构 S4](system.md#s4) · [架构 R4](system.md#r4) · [D11](D.md#d11) · [G22](G.md#g22) · [H21](H.md#h21) · [回到总图](#top)

<a id="step-08"></a>

## 08　关闭自动融合还能看到乘加指令吗？

先问源代码有没有点名这一次乘加只舍入一次，再看普通表达式能否合并。控制融合与清零次正规数是两件事。相同的两个输入即使都接近 1，抵消后也能看出差别。

[选择编译策略](../walk/packages/cuda-oxide-codegen/724-api.rs.md) → [检查环境开关](../walk/packages/cuda-oxide-codegen/819-options.rs.md) → [恢复显式运算](../walk/packages/mir-importer/1232-float_math.rs.md) → [标记普通乘加](../walk/packages/mir-lower/1403-arithmetic.rs.md) → [区分快速运算](../walk/packages/mir-lower/1408-float_math.rs.md) → [导出显式乘加](../walk/packages/cuda-oxide-mlir-export/901-numeric.rs.md)

**在同一个 GPU 内核中切换普通乘加与显式 FMA。**　前三项取 x、y 为 1 加减 2⁻²³，z 为 −1。最后一项单独考察次正规数。结果来自 SM120 的三输出小程序。

| 一次舍入与两次舍入 | 结果 | 为什么 |
| --- | --- | --- |
| 普通乘加关 | 得到正零 | 先把精确乘积 1 − 2⁻⁴⁶ 舍入到单精度，得到 1。再减去 1 后没有残差。 |
| 普通乘加开 | 得到 −2⁻⁴⁶ | 这一版实际发生了融合，乘法低位一直保留到加法之后。允许融合不保证所有程序都融合。 |
| 显式乘加关 | 仍得到 −2⁻⁴⁶ | 关闭普通乘加的自动合并，输入 IR 中明确写出的融合操作仍然生效。需要分两步验证时，应连同表达式本身一起检查。 |
| 次正规数清零 | 两种策略下都为零 | 取 2⁻¹²⁷ 乘以 2。保留输入能得到正规数 2⁻¹²⁶，而 FTZ 在计算前已清零这个输入。只查最后的舍入解释不了这次差异。 |

<details>
<summary>核查范围与证据</summary>

[普通路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L535-L546)反转后端的禁用位传给 MIR 降低，[llc 命令](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L816-L824)独立控制快速收缩。[固定 CUTLASS 后端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L845-L854)遇到禁用要求会报错。实验采用[另一条 NVVM 路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L111)，用同一策略分别编译和链接，并以位型核对两个阶段共同作用后的结果。

本批新计 11 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 fma_contract only_contract no_fma_policy test_float_math_arg_count test_float_math_placeholder_round_trip`。通过 6 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 libm_inline_asm_templates_map_to_float_math_intrinsics`。通过 1 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-artifact-finalizer --lib -- --test-threads=1 fma_policy_is_explicit option_order_preserves`。通过 2 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cargo-oxide -- --test-threads=1 no_fmad`。通过 2 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-08)

[交互推演](index.html#decide/8) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [架构 U4](system.md#u4) · [H13](H.md#h13) · [H24](H.md#h24) · [G24](G.md#g24) · [回到总图](#top)

<a id="step-09"></a>

## 09　单线程读得宽，整组就读得近吗？

单线程能否用宽访存看类型、地址与长度。一个 warp 的线程一起触及多少行看各自的地址。用同一内核交换方阵行列的部分位，可以只改变后一个条件。

[计算地址跨度](../walk/packages/cuda-device/209-access.rs.md) → [验证向量视图](../walk/packages/cuda-device/281-vector.rs.md) → [核对生成指令](../walk/others/2553-main.rs.md) → [拆解宽加载](../walk/others/1552-main.rs.md) → [核对独占窗口](../walk/others/1556-main.rs.md)

**把同一批 32 位字原样拷贝，只改谁搬哪一个。**　图中每格对应首个 warp 的一个线程，数字是 128 字节行号。时间是 RTX 5070 Laptop GPU 三次独立运行各自的中位数范围。输入输出各 8 MiB。

| 交换方阵的行列位 | 结果 | 为什么 |
| --- | --- | --- |
| 连续 | 1 行，16.6 至 17.4 μs | 32 个线程依次搬 32 个字。假定基址对齐，访问落在同一行内，作为本次的参照。 |
| 交换低两位 | 4 行，17.5 至 17.9 μs | 32 个字分散到 4 行，每行用到 8 个字。72 个配对里有 49 个比连续慢。这个差异比最分散的情况小得多。 |
| 交换低四位 | 16 行，29.0 至 29.5 μs | 每行只有两个字属于当前 warp，其他 warp 可能继续使用余下的字。仅数首个 warp 不足以反推整块的显存流量。 |
| 交换全部五位 | 32 行，66.3 至 66.8 μs | 相邻线程间隔 32 个字。每个线程仍各读写一个字，输出数组逐项相同。行数增至 32 倍，实测时间约为 4 倍。 |

<details>
<summary>核查范围与证据</summary>

[计时事件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L18-L32)默认禁用计时，本例显式用零标志创建。按[同流时间差](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L52-L60)统计 12 次连续启动，把设备回读放在计时区间外。行号依据[128 字节的定义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L238-L250)手算，用来解释地址分布。结果不包含 DRAM 交易数或缓存命中率。

本批新计 25 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-device --lib -- --test-threads=1 access::tests vector::tests`。通过 25 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-09)

[交互推演](index.html#decide/9) · [架构 S1](system.md#s1) · [架构 S4](system.md#s4) · [架构 R4](system.md#r4) · [F23](F.md#f23) · [H23](H.md#h23) · [H13](H.md#h13) · [回到总图](#top)

<a id="step-10"></a>

## 10　共享内存转置该补一列还是换地址？

把全局读写保持连续，在共享内存里把行换成列。补列靠步长把各行错开，异或靠地址计算分散各行。进入矩阵指令后，还得让搬运方和使用方描述同一份物理布局。

[推算冲突](../walk/packages/cuda-device/276-swizzle.rs.md) → [对齐读写布局](../walk/others/2471-main.rs.md) → [读懂描述符](../walk/packages/cuda-device/277-tcgen05.rs.md) → [联查搬运和计算](../walk/others/2031-main.rs.md) → [区分数据和尺度](../walk/packages/mir-importer/1195-mod.rs.md)

**让 32 个线程读同一列的 32 个不同字。**　取第 0 列，每个线程读一个 32 位字。格内为 bank 编号。布局需要的空间按完整行分配，实测内核统一预留 4224 字节，排除分配变化的影响。

| 按 4 字节一格计算 bank | 结果 | 为什么 |
| --- | --- | --- |
| 原布局 | 1 个 bank，最多 32 个请求 | 行步长 32 个字，取模后全部去同一处。32 个不同的字不能当成同地址广播。32 × 32 矩阵用 4096 字节。 |
| 异或三位 | 8 个 bank，各 4 个请求 | 只把行号的低三位混入列号，同一列有八个落点。长窗口共 72 对观测，67 对快于原布局。 |
| 异或五位 | 32 个 bank，各 1 个请求 | 把五个行位混入列号。每行仍有 32 个字，物理空间可保持 4096 字节。长窗口有 68 对快于原布局。 |
| 补一列 | 32 个 bank，各 1 个请求 | 把行步长改成 33，存储开销增加 128 字节。长窗口有 71 对快于原布局，和五位异或之间没有稳定的速度排序。 |

<details>
<summary>核查范围与证据</summary>

注意两套同名参数。[CuTe](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L201-L241)的第三项是移动距离，正移时源位起点为基位加距离。[标量版本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L90-L114)的第三项直接给源位起点。CuTe 的 `(2,3,3)` 对应这里的 `<2,3,6>`，照抄成 `<2,3,3>` 会撞到位段重叠检查。矩阵指令的 128B 模式又是另一个描述符字段。

本批新计 11 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-device --lib -- --test-threads=1 swizzle::tests smem_descriptor`。通过 9 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 canonical_data_placement fixed_scale_placement`。通过 2 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-10)

[交互推演](index.html#decide/10) · [架构 S1](system.md#s1) · [架构 U1](system.md#u1) · [架构 U3](system.md#u3) · [F15](F.md#f15) · [F23](F.md#f23) · [F33](F.md#f33) · [回到总图](#top)

<a id="step-11"></a>

## 11　解码失败后，能接着用旧 KV 缓存吗？

跟住两个值。一个是设备可能写到的末端，一个是调用者可见的有效长度。预检失败、写入途中失败、已经发布后输出头失败，对下一次调用的含义都不同。

[分开容量和长度](../walk/others/3211-operator.rs.md) → [统一各层前缀](../walk/others/3337-model.rs.md) → [更新注意力网格](../walk/others/3330-decoder_execution.rs.md) → [确定提交时机](../walk/others/3348-talker_decode.rs.md) → [比较同步接口](../walk/others/3332-generation.rs.md) → [检查失败路径](../walk/others/3349-talker_decode_validation.rs.md)

**从已发布 64 个 token 的健康缓存出发，追加一个。**　假定容量充足。最后一格表示本次可能写入的槽。前两种失败发生在常驻计划，第三种发生在同步路径。这里推演状态，未下载语音模型或执行完整前向。

| Talker 的两条执行路径 | 结果 | 为什么 |
| --- | --- | --- |
| 输入形状错 | 长度 64，计划可重用 | 校验发现多了一行输入，设备工作还没有开始。上一次的结果和计划仍可用，修正输入再试。 |
| 设备守卫失败 | 长度 64，必须重建计划 | 写入可能已经发生。同步完成后读到非零状态，跳过发布，保留不可用标记。旧前缀未前进不足以证明可以接着跑。 |
| 同步输出头失败 | 长度可到 65，缓存失效 | 同步路径在最后一次归一化成功后已经发布。若投影失败，外层将缓存标为不可用。重置会清空逻辑前缀。 |
| 常驻计划成功 | 长度 65，可接下一步 | 输出头、队列完成和设备状态都通过才发布。此时局部注意力从每头一片变为两片，各层长度一起前进。 |

<details>
<summary>核查范围与证据</summary>

[模型入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/main.rs#L8-L20)复用了 RoPE 示例的模块。这里把[缓存状态检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/model.rs#L1201-L1269)与[注意力网格边界](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs#L779-L804)作为主机测试，另对照常驻计划中的[设备失败夹具](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs#L295-L342)。夹具依赖模型和设备，本批只阅读其断言，未把它列为通过的测试。

本批新计 5 项通过。

在 `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute` 运行 `cargo test --offline --locked -j 1 -p qwen_decoder_cute -- --test-threads=1 cache_step_rejects execution_transfer_requires execution_publication_rejects attention_geometry_`。通过 5 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-11)

[交互推演](index.html#decide/11) · [架构 R2](system.md#r2) · [架构 R3](system.md#r3) · [架构 U2](system.md#u2) · [架构 R4](system.md#r4) · [H15](H.md#h15) · [H13](H.md#h13) · [F34](F.md#f34) · [回到总图](#top)

<a id="step-12"></a>

## 12　分片注意力为什么不能平均局部答案？

从同一行可见多少个键开始，跟踪每片留下的权重。CuTe 样例保留最大值、分母与加权和，cuTile 预填充保留局部输出和对数权重。两种表示都能把各片还原到同一尺度。

[先定可见窗口](../walk/others/3108-attention_metadata.rs.md) → [估算临时区](../walk/others/3205-attention.rs.md) → [保留未归一化量](../walk/others/3206-attention_kernel.rs.md) → [构建独立参照](../walk/others/3207-attention_reference.rs.md) → [保存对数权重](../walk/packages/cutile-kernels/5308-attention_scheduled.rs.md) → [识别步长误读](../walk/others/5302-gpu.rs.md)

**第一片有两个等权的值 1 和 3，第二片只有一个值 10，但它的权重是前两项各自的四倍。**　已把分数转换到以 2 为底的尺度。这里用精确数学推演，具体内核还有中间格式和舍入差别。

| 三键一行的最小例子 | 结果 | 为什么 |
| --- | --- | --- |
| 直接平均 | 得到 6，丢失总权重 | 两个局部答案是 2 和 10。平均等于假设两片总权重相同。真实权重分别为 2 和 4。 |
| 合并分子分母 | 结果为 22/3 | 第一片以 0 为局部最大值，第二片以 2 为最大值。把第一片分子 4 和分母 2 都乘四分之一，再分别加上 10 和 1。 |
| 按对数加权 | 结果也为 22/3 | 两片总权重的以 2 为底对数分别是 1、2。扣去共同最大值再取幂，得到 0.5 和 1。归一化得到三分之一与三分之二。 |
| 再放入空片 | 结果仍为 22/3 | CuTe 跳过分母为零的片，cuTile 预填充给空片极小的对数权重。假定至少有一片有效，不把空片当第三票。 |

<details>
<summary>核查范围与证据</summary>

主机测试沿用[第 11 批环境](../walk/decision-lab.md#case-11)，其中 11 项覆盖注意力参考与网格，另 1 项匹配到声码器的滑动窗口。cuTile 沿用[第 3 批工具链](../walk/decision-lab.md#case-03)。两项 GPU 测试都实际运行通过，包括保留额外前缀容量的分片预填充。两者的头宽、类型和舍入路径不同，核对各自的 CPU 参照，不能要求两套实现按位相同。

本批新计 14 项通过。

在 `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute` 运行 `cargo test --offline --locked -j 1 -p qwen_decoder_cute -- --test-threads=1 attention_reference::tests attention::tests`。通过 12 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-kernels --test gpu -- --test-threads=1 --ignored query_grid_attention_masks_partial_rows_and_keys prefill_matches_cpu_with_reserved_cache_strides_and_empty_splits`。通过 2 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-12)

[交互推演](index.html#decide/12) · [架构 U3](system.md#u3) · [架构 T1](system.md#t1) · [架构 R4](system.md#r4) · [H24](H.md#h24) · [E21](E.md#e21) · [F22](F.md#f22) · [回到总图](#top)

<a id="step-13"></a>

## 13　写进了工作 warp 数，块就有这么大吗？

先看提示属于哪个架构，再按目标字节码版本校验，最后读 cubin 对块尺寸的要求。能序列化的值未必通过编译器校验，能汇编的提示也未必决定空内核的尺寸。

[覆盖入口提示](../walk/packages/cutile-compiler/5185-hints.rs.md) → [区分临时设置](../walk/packages/cutile-compiler/5187-jit_env.rs.md) → [确定属性位置](../walk/packages/cutile-compiler/5175-optimization_hints.rs.md) → [核对覆盖结果](../walk/others/5447-optimization_hints.rs.md) → [查最低版本](../walk/others/5279-bytecode_version.rs.md) → [查版本特例](../walk/others/5274-bytecode_13_4.rs.md) → [对照驻留条件](../walk/others/5468-tile_ir_13_5.rs.md)

**固定 sm_120 与 16 个工作 warp，逐个更换 Tile IR 版本。**　同一套 13.5.79 工具读取不同版本的字节码。尺寸来自产物的 EIATTR_REQNTID。表中未运行相应内核，不推断占用率。

| 空入口与 4096 项写入 | 结果 | 为什么 |
| --- | --- | --- |
| 13.2 | 提示还不能表达 | 校验和独立写入器都拒绝。没有为这组输入调用汇编器。写入入口未另试。 |
| 13.3 | 空入口 32，写入 512 | 两条路均接受。空入口的提示仍可反汇编看到，最终却只要求一组 32 个线程。 |
| 13.4 | 校验拒绝，独立写入成功 | 此版本校验只接受 4 或 8。直接写出的空入口经当前汇编器得到 32 个线程，正常编译写入入口在校验处停止。 |
| 13.5 | 空入口 32，写入 512 | 版本规则重新允许 16。把同一写入内核改成 4 个工作 warp，块就变成 128 个线程。实际工作量是读懂这项提示的必要背景。 |

<details>
<summary>核查范围与证据</summary>

[特性表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L135-L141)分别记录引入版本和特殊限制，[值检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L273-L287)对 13.4 使用相等比较。[写入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L166-L182)独立检查最低版本。仓库测试中按配置启用的参考工具不计作外部实测，下方独立程序另行调用汇编和反汇编工具。

本批新计 13 项通过。另有 8 项复跑，不重复累计。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-compiler --lib -- --test-threads=1 jit_env::tests hints::tests`。通过 12 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-ir --test bytecode_version -- --test-threads=1 worker_warps_`。通过 2 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-ir --test bytecode_13_4 -- --test-threads=1 worker_hint_range arch_and_version`。通过 2 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile --test optimization_hints -- --test-threads=1 entry_level_occupancy compile_options_override_entry worker_warps_values`。通过 3 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile --test tile_ir_13_5 -- --test-threads=1 minimum_residency_hint residency_overrides`。通过 2 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-13)

[交互推演](index.html#decide/13) · [架构 T2](system.md#t2) · [架构 T3](system.md#t3) · [架构 T4](system.md#t4) · [架构 S5](system.md#s5) · [E33](E.md#e33) · [E31](E.md#e31) · [G14](G.md#g14) · [回到总图](#top)

<a id="step-14"></a>

## 14　图能反复重放，为什么还要复制输入输出？

图记录的是一段依赖固定地址的工作。把调用者的新输入移到固定缓冲区，完成后把结果移到独立输出，下一帧才能覆盖内部暂存。另两种复用分别保存启动配置和空闲内存，失效条件也各不相同。

[划出重放范围](../walk/others/3339-predictor_graph.rs.md) → [保留设备错误](../walk/others/3340-predictor_graph_kernel.rs.md) → [反查重放错误](../walk/others/3341-predictor_graph_validation.rs.md) → [限制空闲内存](../walk/others/3334-initialized_pool.rs.md) → [缓存启动配置](../walk/others/3342-prepared_cache.rs.md) → [重放两节点](../walk/others/5407-graph_scope_inputs.rs.md)

**保留同一份设备分配，连续换三次内容。**　每次重放前将 256 个字全部填成选定数字，每个字经过 15 个递增节点。时间是三次独立运行的中位数范围，仅适用于这个小图。

| 固定地址的 15 次加一 | 结果 | 为什么 |
| --- | --- | --- |
| 捕获结束 | 读回 0 | 预热写入先清掉。捕获把 15 次调用记录在图里，结束捕获和创建可执行图都没有执行这次递增。 |
| 第一次填 0 | 读回 15 | 重放使用捕获时的地址。先把结果复制出一份独立快照，便于之后检查。 |
| 第二次填 7 | 读回 22，旧快照仍是 15 | 地址相同，设备里的数已经变化。复用固定地址仍需保证上一帧的读者不会再用到上一次的内容。 |
| 第三次填 0 | 重新得到 15 | 重复首个输入检查有无跨帧残留。小图重放每组 13.5 至 17.4 μs，逐次提交为 129.0 至 168.6 μs，均不含捕获和数据往返。 |

<details>
<summary>核查范围与证据</summary>

[Qwen 缓冲池](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/model.rs#L35-L48)的 64 MiB 总预算、单份 4 MiB 和每规格 16 份上限都只管空闲保留量。图本身持有的工作区不受这个预算约束。主机测试沿用[第 11 批环境](../walk/decision-lab.md#case-11)，另用[第 3 批工具链](../walk/decision-lab.md#case-03)实际重放 cuTile 两节点图。完整语音模型的测试夹具只查源码。

本批新计 11 项通过。

在 `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute` 运行 `cargo test --offline --locked -j 1 -p qwen_decoder_cute -- --test-threads=1 initialized_pool::tests prepared_cache::tests one_frame_predicts`。通过 10 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile --test gpu -- --test-threads=1 pre_allocated_inputs_record_and_replay`。通过 1 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-14)

[交互推演](index.html#decide/14) · [架构 R3](system.md#r3) · [架构 U2](system.md#u2) · [架构 R2](system.md#r2) · [H23](H.md#h23) · [H22](H.md#h22) · [F34](F.md#f34) · [回到总图](#top)

<a id="step-15"></a>

## 15　FP4 方向相同，幅值会差 64 倍吗？

先把量化数值、尺度字节和最后的反缩放放在同一条算式里。两个构造器都返回同一类型，但使用的尺度倍率有差别。余弦只比较方向，不能单独发现统一的幅值偏差。

[追踪量化单位](../walk/others/3293-nvfp4.rs.md) → [追查构造入口](../walk/others/3289-checkpoint.rs.md) → [分开两种布局](../walk/packages/cute-rs/2788-tensor.rs.md) → [算出两路地址](../walk/packages/cute-rs/2783-__compiler.rs.md) → [验证片段边界](../walk/packages/cute-rs/2784-gemv.rs.md) → [审核比较指标](../walk/others/3288-benchmark.rs.md)

**每边各取 64 个数，全部等于 6。**　放大输入复现这组能精确表示的尺度，核对主机函数的打包和解包。点积按源码末端系数手算，未运行整套 GPU 投影。

| 主机编码与投影公式 | 结果 | 为什么 |
| --- | --- | --- |
| 两边都放大 | 点积 2304 | 权重尺度乘 64，激活尺度乘 16。两边相乘多出的 1024 被投影末端的除数抵消，回到 64 × 6 × 6。 |
| 只放大激活 | 点积 36 | 把倍率为 1 的主机权重直接代入相同公式，只剩激活一侧的 16。若仍除以 1024，结果是原来的六十四分之一。 |
| 只比较余弦 | 两组输出的相似度为 1 | 把两个结果各复制八次，仓库的余弦函数得到 1。对照实验还应看范数之比、绝对误差与物理尺度字节。 |
| 只存一行 | 量化后共 544 字节 | 数据占 32 字节，尺度只用 4 字节却要分配 512 字节的完整布局单元。这种小形状下的 BF16 原始行只有 128 字节。 |

<details>
<summary>核查范围与证据</summary>

**审阅结论**　[基准入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L850-L855)明确采用 GPU 权重构造。需要额外核对的是[主机构造](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L445-L459)或外部预打包数据与[矩阵投影末端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L350-L364)的兼容性。[解码分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L412-L427)同样除以 1024。证据支持一个可独立复现的倍率风险，尚未证明基准或真实模型输出有误。

本批新计 10 项通过。

在 `cuda-oxide/cute-rs-preview/models/qwen3_8b_cute` 运行 `cargo test --offline --locked -j 1 -p qwen3_8b_cute --target-dir ../qwen_decoder_cute/target --lib -- --test-threads=1 e4m3_encoder nvfp4_matrix_`。通过 2 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cute-rs --lib -- --test-threads=1 blockscaled::tests numeric::tests`。通过 8 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-15)

[交互推演](index.html#decide/15) · [架构 U1](system.md#u1) · [架构 U2](system.md#u2) · [架构 R2](system.md#r2) · [架构 R4](system.md#r4) · [H24](H.md#h24) · [F12](F.md#f12) · [F23](F.md#f23) · [回到总图](#top)

<a id="step-16"></a>

## 16　编译器能替权重补回缺失的倍率吗？

沿 GEMV 的一次 K64 点积看 Rust 类型怎样进入中间表示。编译器知道值和尺度的格式、分组、角色、对齐，却没有收到主机或设备量化倍率字段。复核导出时，要跟每一个乘法的实际输入。

[识别尺度格式](../walk/packages/mir-importer/1177-mod.rs.md) → [还原视图操作](../walk/packages/mir-importer/1176-emit.rs.md) → [验证局部承诺](../walk/packages/dialect-cute/3025-mod.rs.md) → [跨操作验来源](../walk/packages/dialect-cute/3062-gemv.rs.md) → [核对乘法来源](../walk/packages/cuda-oxide-mlir-export/881-gemv.rs.md) → [复查测试格式](../walk/others/921-cute_gemv.rs.md)

**把 K64 展开为两半数据与四个尺度。**　这里显示每一项如何找到所属尺度，索引从零开始。两套实测导出共核对 128 个标量项。浮点乘加数属于 MLIR 层，不能拿来估算最终 SASS 数量。

| 第 0 至 63 项的对应关系 | 结果 | 为什么 |
| --- | --- | --- |
| 第 15 项 | 前半段第 15 项，尺度 0 | 每 16 项共用一个尺度，矩阵与向量分别取自己的尺度。两边的第一个尺度都用到这里。 |
| 第 16 项 | 前半段第 16 项，尺度 1 | 仍从同一个 32 项数据向量取数，但已经换了尺度。把一次向量加载当成一整组尺度会读错后半段。 |
| 第 32 项 | 后半段第 0 项，尺度 2 | 数据改取第二个向量，尺度索引仍按整块 64 项计算。换向量后不能把尺度编号也从零重算。 |
| 第 63 项 | 后半段第 31 项，尺度 3 | 最后一次加法定义整段结果。所有项直接使用解码后的两侧尺度，导出点积没有自动修正调用者额外的量化倍率。 |

<details>
<summary>核查范围与证据</summary>

[Qwen 解码内核](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs#L399-L427)调用带 E4M3 尺度的路径。[原有断言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L238-L265)检查的是 UE8M0。我们在临时目录增加 E4M3 变体，核对两种格式的加载类型与整条累积链。结论限于 GEMV 导出，分块矩阵乘走另一条路径。

本批新计 9 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 scaled_types_keep_role_and_selection_stage`。通过 1 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 gemv::tests gemv_story`。通过 7 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-oxide-mlir-export --test cute_gemv -- --test-threads=1 production_profile`。通过 1 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-16)

[交互推演](index.html#decide/16) · [架构 S2](system.md#s2) · [架构 S3](system.md#s3) · [架构 U2](system.md#u2) · [架构 U4](system.md#u4) · [G32](G.md#g32) · [F23](F.md#f23) · [H13](H.md#h13) · [回到总图](#top)

<a id="step-17"></a>

## 17　两个全零指针槽为什么不能合并？

看一张静态指针表从 Rust 走到设备。槽里记录相对目标的字节偏移，目标身份由重定位另行保存。只比较初始字节会让不同权重表读到同一块数据。

[定位两个偏移](../walk/others/1816-main.rs.md) → [检查字段来源](../walk/packages/mir-importer/1206-const_alloc.rs.md) → [拆出符号记录](../walk/packages/mir-importer/1221-statics.rs.md) → [登记依赖目标](../walk/packages/mir-importer/1220-static_global.rs.md) → [核定去重条件](../walk/packages/mir-importer/1218-promoted.rs.md) → [还原存储布局](../walk/packages/mir-lower/1412-device_global.rs.md) → [核对导出常量](../walk/others/1160-globals.rs.md)

**把四个八字节指针塞到一个字节的标签之后。**　目标 A 与 B 各有四个 32 位整数。第一个和最后一个字节分别存 7 和 9。下方地址按符号表示，程序只比较读值与地址差。

| 对齐为 1 的 34 字节表 | 结果 | 为什么 |
| --- | --- | --- |
| 偏移 1 | A 加 0，读到 3 | 1 是表内槽位，0 是相对 A 的偏移。槽从奇数字节开始，取出指针时不能承诺八字节对齐。 |
| 偏移 9 | B 加 0，读到 5 | 换成另一个符号，初始偏移仍为零。去重时忽略目标会把这两个值错误地变成相同。 |
| 偏移 17 | A 加 8，读到 23 | 相对目标的偏移量以字节为单位。每项四字节，前进 8 字节得到下标 2，不能再乘元素宽度。 |
| 偏移 25 | A 加 16，只求差值 | 恰好到数组末尾后一位。允许表示这个地址，若再从这里读取一个整数就越过分配范围。 |

<details>
<summary>核查范围与证据</summary>

[重定位解码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs#L483-L559)和[符号导出](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L559-L652)分别检查记录格式和真实目标。用相同的现代 LLVM 常量表达式手写一张表，经 NVVM 和链接器后在 SM120 读回 7、3、5、23、16、9。这个实验从 LLVM 文本开始，前端和降级由分层测试覆盖。

本批新计 28 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 relocation_ promoted_dedup_key unconsumed_relocation`。通过 18 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 relocated_global_`。通过 5 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p llvm-export --test export_test -- --test-threads=1 relocation`。通过 5 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-17)

[交互推演](index.html#decide/17) · [架构 S2](system.md#s2) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [D34](D.md#d34) · [D31](D.md#d31) · [H13](H.md#h13) · [回到总图](#top)

<a id="step-18"></a>

## 18　同样多的路由，为什么要多算几组？

MoE 让一个词元交给多个专家。每个专家的最后一组都要单独补齐。先算真实组数，再看网格分工、组内有效行和还原结果的索引。给模型多分配专家并不保证测试会用到它们。

[推算分组上限](../walk/others/5231-nvfp4_moe.rs.md) → [跟踪路由去向](../walk/packages/cutile-kernels/5321-nvfp4_moe.rs.md) → [拆开编号和地址](../walk/others/4729-moe_192e.rs.md) → [核对固定组宽](../walk/others/3281-moe_192e.rs.md) → [划清测试范围](../walk/others/5303-smoke.rs.md)

**固定 256 个词元，每个选 4 个专家，每组 16 行。**　切换分布，比较实际分组的行容量。有效行占比按 1024 除以实际组数再除以 16 计算，不能当成 GPU 占用率。四种情况都在设备上单独运行过路由内核。

| 192 个可用专家，1024 条路由 | 结果 | 为什么 |
| --- | --- | --- |
| 只选 4 个 | 64 组，100% 有效 | 每个专家正好 256 行。示例按 4 取模，切到大配置仍只选前四个。预分配 244 组，实际只用 64 组。 |
| 轮转 192 个 | 192 组，33.3% 有效 | 其中 64 个专家各 6 行，128 个各 5 行。每个都只需一组，组尾的空位却无法交给另一个专家填。 |
| 固定一位 | 207 组，30.9% 有效 | 所有词元的第一个位置都交给同一专家，占满 16 组。其他三位在余下 191 个专家间轮转，每个占一组。 |
| 刚好越界一行 | 244 组，26.2% 有效 | 让 52 个专家各拿 17 行，另 140 个各拿 1 行。前者每个都要第二组，达到当前预分配上界。每个词元的四个专家仍互不重复。 |

<details>
<summary>核查范围与证据</summary>

用小配置跑原例的批量 4 和 8，直接执行与图重放均通过输出校验。另在 SM120 逐项核对 4148 条路由。固定 64 个词元、8 个活跃专家对照 16 组与 23 组，18 轮中后者有 17 轮更慢。CuTe 与手写 SIMT 路径仅对照源码，计时来自 cuTile。

本批新计 7 项通过。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-kernels --test smoke -- --test-threads=1 smoke_compile_nvfp4_moe`。通过 1 项。

在 `cutile-rs` 运行 `cargo test --offline --locked -j 1 -p cutile-examples --example nvfp4_moe -- --test-threads=1 tests::`。通过 6 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-18)

[交互推演](index.html#decide/18) · [架构 U2](system.md#u2) · [架构 T1](system.md#t1) · [架构 T5](system.md#t5) · [架构 R4](system.md#r4) · [F25](F.md#f25) · [H23](H.md#h23) · [F22](F.md#f22) · [回到总图](#top)

<a id="step-19"></a>

## 19　只剩两个字节，还能发四字节复制吗？

经典 cp.async 把目标写入宽度和有效源字节数分开。沿一条补零操作看生成器如何限定组合，导入器如何区分运行时值和立即数，两条后端又怎样表达相同的地址空间要求。

[拆分复制参数](../walk/packages/cuda-intrinsics-gen/384-memory.rs.md) → [限制合法组合](../walk/packages/cuda-intrinsics-gen/428-cp_async.rs.md) → [生成导入分支](../walk/packages/cuda-intrinsics-gen/411-importer.rs.md) → [生成降级入口](../walk/packages/cuda-intrinsics-gen/412-lowering.rs.md) → [区分两个后端](../walk/packages/mir-lower/1372-cp_async.rs.md) → [核对中间表示](../walk/others/1453-cp_async.rs.md) → [识别旧值残留](../walk/others/1717-main.rs.md)

**假定源从低地址起为 DD CC BB AA，目标预填 CD。**　切换有效源长度。前三项对应四字节 ca 形式。最后一项故意只换缓存策略，检验编译器是否应该接受。地址、对齐与分配长度均满足对应形式的要求。

| 四字节目标，从左到右地址递增 | 结果 | 为什么 |
| --- | --- | --- |
| 源长 4 | DD CC BB AA | 完整覆盖目标。动态形式的源长度正好等于固定宽度，设备结果与完整复制一致。 |
| 源长 2 | DD CC 00 00 | 只保留前两个字节，尾部清零。按小端 u32 回读是 0x0000CCDD。仅跳过尾部写入会留下 CD，结果不同。 |
| 源长 0 | 00 00 00 00 | 不带入任何输入字节，目标仍发生写入。跳过整条指令会留下旧值。实验始终传入有效源地址。 |
| 改成 cg | 四字节形式不被接纳 | 这个生成器的经典 cg 形式只接受 16 字节。改变缓存策略之前，先确认该宽度存在，并重新检查源和目标的对齐条件。 |

<details>
<summary>核查范围与证据</summary>

[组合准入测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/tests/misc_families.rs#L563-L656)与[生成结果检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/tests/warp_memory.rs#L21-L88)覆盖允许的组合与实际输出。独立程序沿用内联汇编模板，在 SM120 对 ca 的 4、8、16 字节和 cg 的 16 字节逐一验证从 0 到完整宽度的源长度。设备结果只覆盖这四种动态形式。

本批新计 15 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-intrinsics-gen --bin cuda-intrinsics-gen -- --test-threads=1 cp_async_`。通过 7 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --test lowering_test -- --test-threads=1 cp_async`。通过 8 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-19)

[交互推演](index.html#decide/19) · [架构 S2](system.md#s2) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [架构 U2](system.md#u2) · [G11](G.md#g11) · [G14](G.md#g14) · [D31](D.md#d31) · [F32](F.md#f32) · [回到总图](#top)

<a id="step-20"></a>

## 20　K 和 V 的四个寄存器能直接互换吗？

注意力里，K 和 V 都能从 16×16 窗口装成四个寄存器。关键是每八个线程提供哪个子矩阵的地址、加载时是否转置，以及接下来怎么算一对 B 片段。只数寄存器会漏掉中间两个的次序。

[理解片段含义](../walk/packages/cute-rs/2778-mod.rs.md) → [标记矩阵角色](../walk/packages/dialect-cute/3004-copy.rs.md) → [审查加载约束](../walk/packages/dialect-cute/3029-ldmatrix.rs.md) → [检查错误输入](../walk/packages/dialect-cute/3050-tests.rs.md) → [核算线程地址](../walk/packages/cuda-oxide-mlir-export/867-ldmatrix.rs.md) → [对照底层接口](../walk/packages/cuda-device/285-wmma.rs.md) → [分辨降低路径](../walk/others/1458-matrix_memory.rs.md)

**用行列编号填满一块 64×64 的共享矩阵。**　每个编号等于行号乘 64 加列号再加 1。实验要得到的顺序是左上、右上、左下、右下。格子显示每个 32 位字中从低到高的两项。后三种正确组合按同一份逻辑矩阵比对。

| 窗口 0，线程 0，各寄存器中的两个编号 | 结果 | 为什么 |
| --- | --- | --- |
| 直接当 B | 第 2、3 个字互换 | 普通 A 加载先取左下，再取右上。把它原样当成一对 B 片段会让相邻的两个字来自不同的输出列组。 |
| 加载后重排 | 先取 1、2，再取 9、10 | 普通 A 加载后按下标 0、2、1、3 重排。第一对字覆盖左上与右上，第二对覆盖左下与右下。 |
| 改供址顺序 | 直接得到相邻的 B 字对 | K 主序路径把提供第二组行地址的线程引向右上。每组仍是八个线程，使用不转置的四矩阵加载。 |
| 转置源再读 | 读回原逻辑矩阵的 B 字对 | 把源数据先按转置坐标存好，交换窗口坐标，再做转置加载。这个对照验证普通 B 对的读法，不要求生产内核额外转置一遍 V。 |

<details>
<summary>核查范围与证据</summary>

[预填充内核](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L243-L261)分别对 K 和 V 选不同入口。[导出测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1067-L1110)验证地址等价。独立 PTX 程序再检查每线程实际得到的四个寄存器。三种正确路线各核对 2048 个字，省略重排时错了 1024 个。这里只验证读数，不推算性能。

`cute-layout` 的 `ldmatrix` 名称过滤没有选中单测。实际跑到的布局对照来自 `cuda-oxide-mlir-export`，经典加载的另一条后端路径由 `mir-lower` 单独验证。

本批新计 20 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 matrix_load k_major_b_pair`。通过 2 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cuda-oxide-mlir-export --lib -- --test-threads=1 attention_matrix_ attention_k_major_b_pair`。通过 8 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cute-layout --lib -- --test-threads=1 ldmatrix`。通过 0 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p mir-lower --test lowering_test -- --test-threads=1 ldmatrix`。通过 10 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-20)

[交互推演](index.html#decide/20) · [架构 U1](system.md#u1) · [架构 U2](system.md#u2) · [架构 U4](system.md#u4) · [架构 S3](system.md#s3) · [F23](F.md#f23) · [F15](F.md#f15) · [G32](G.md#g32) · [H13](H.md#h13) · [回到总图](#top)

<a id="step-21"></a>

## 21　注意力内核为什么先算最后一块？

从第 64 行查询开始推演。逆序遍历先遇到因果对角块，只需在第一轮屏蔽未来的键。用当前 K 算分数时可以预取 V，用 V 累加时可以预取下一块 K。能这样安排的前提是明确每份共享存储最后一次被谁读取。

[确定运行形状](../walk/others/3158-runner.rs.md) → [还原交错时序](../walk/others/3156-kernel.rs.md) → [区分等待范围](../walk/packages/cute-rs/2749-arch.rs.md) → [构造独立参考](../walk/others/3155-fixture.rs.md) → [核对比较入口](../walk/others/3154-comparison.rs.md) → [检查编译平台](../walk/packages/cargo-oxide/193-cutlass_toolchain.rs.md)

**预测各块的有效键数。**　行号从零开始。每块 128 个线程，每行有 64 个通道。切换形状或查询行，观察实际访问的键块、可见键数和当前可以覆盖的缓冲区。下面说的是源码中的依赖顺序，硬件能重叠多少需要单独测。

| 按块倒序遍历 | 结果 | 为什么 |
| --- | --- | --- |
| 因果行 63 | 只读块 0，共 64 个键 | 首块就是对角块。局部行号 63，整行都可见。没有下一个 K，V 的搬运可以和计算分数重叠。 |
| 因果行 64 | 先块 1，再块 0，共 65 个键 | 先只留下块 1 的局部列 0，再加入块 0 的全部 64 列。若每轮都套同一个三角掩码，只能看到两个键。 |
| 因果行 130 | 按 2、1、0 读，共 131 个键 | 第一轮保留局部列 0 至 2，后两轮各有 64 列。新块抬高最大值时，历史分母和历史加权输出要一起缩放。 |
| 单行非因果 | 一行查询读三块，共 192 个键 | 这里选 Sq=1、Sk=192。查询的其余行补零，输出只写有效行。所有线程仍要参加矩阵加载和屏障，不能让其余线程直接退出。 |

<details>
<summary>核查范围与证据</summary>

[复制边界](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L82-L127)与[寄存器次序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L204-L225)接到这条循环。Windows 主机跑了 Rust 参考、参数与比较入口测试。另用 NVRTC 写独立设备实现，十组输入逐项对照原仓库 FP64 参考，两种等待位置逐位一致。原生 CUTLASS 路径受官方安装包平台限制，未把独立实验算成 CuTe 原例实测。

本批新计 15 项通过。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 --manifest-path cute-rs-preview/examples/fmha_prefill_sm120a_cute/Cargo.toml --target-dir target -- --test-threads=1`。通过 14 项。

在 `cuda-oxide` 运行 `cargo test --offline --locked -j 1 -p cargo-oxide --bin cargo-oxide -- --test-threads=1 official_specs_cover_linux_x86_64_and_aarch64_only`。通过 1 项。

</details>

[实测数据和复验程序](../walk/decision-lab.md#case-21)

[交互推演](index.html#decide/21) · [架构 U1](system.md#u1) · [架构 U2](system.md#u2) · [架构 U3](system.md#u3) · [架构 U4](system.md#u4) · [架构 S5](system.md#s5) · [架构 R4](system.md#r4) · [F34](F.md#f34) · [F23](F.md#f23) · [H13](H.md#h13) · [H23](H.md#h23) · [回到总图](#top)
