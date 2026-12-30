<a id="top"></a>

# CuTe 高级优化与编译器核心

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#opt) · [完整矢量图](optimization.svg) · [分批计数与复验](../walk/checks.md#optimization) · [第 12–13 周 · 调度、布局和在线 softmax](../../roadmap/README.md#week-12)

[按自测选起点](index.html#opt/start) · [只看 CuTe](index.html#opt/cute) · [只看 SIMT](index.html#opt/simt) · [只看 cuTile](index.html#opt/tile)

**从一个问题入手**　看一次注意力计算，可按[分配工作](#step-13) → [读 Q、K、V](#step-14) → [更新 softmax](#step-15)串起三道问题。第 13 题讲通用调度，第 15 题的内核直接写了步进循环。排查编译结果时，从[循环展开](#step-06)、[目标架构](#step-09)或[cuTile 边界检查](#step-10)进入。每一行是一条独立的阅读路线。彩色节点可查判断依据，文件节点进入带行号的笔记。

[![优化条件与关键源码](optimization.svg)](optimization.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 两圈屏障](#step-01) | 生产者承诺这个槽要接收的总字节数。消费者按 warp 归还空槽。两圈屏障各自计数。 | [F32](F.md#f32) · [F31](F.md#f31) · [F34](F.md#f34) · [F35](F.md#f35) |
| [02 · 缩放值配对](#step-02) | 一个 warp 负责 2×8 个输出单元。A 的两组缩放值按行复用，B 的八组按列复用。B 每次只加载相邻两片，直到最后一对用完才能覆盖共享内存。 | [F33](F.md#f33) · [F24](F.md#f24) · [F35](F.md#f35) |
| [03 · 张量内存寿命](#step-03) | 分配许可、累加槽和整块张量内存各有归还时间。SM100 的双 CTA 路径在分配后立即交还许可，读完后才归还累加槽，最终释放列之前还要等两边会合。 | [F34](F.md#f34) · [F33](F.md#f33) · [F35](F.md#f35) |
| [04 · 识别真实定义](#step-04) | 导入器用 rustc 记录的定义路径识别调用。命中表项后还要核对泛型与布局，生成的临时视图只能在允许的 CuTe 操作之间传递。 | [F24](F.md#f24) · [G13](G.md#g13) · [F35](F.md#f35) |
| [05 · 按值传描述符](#step-05) | TMA 描述符在设备函数中按只读引用使用，启动时按值传入。CUTLASS 路径把大小与对齐写进 MLIR，再从 cubin 的参数记录反查实际布局。 | [G25](G.md#g25) · [C21](C.md#c21) · [G24](G.md#g24) |
| [06 · 循环展开](#step-06) | 自动展开优先处理能让小型局部数组下标全部变成常量的循环。循环外的一次动态访问也能让这个收益落空。显式要求展开时，编译器仍要核对回绕和代码增长。 | [D23](D.md#d23) · [D21](D.md#d21) · [D24](D.md#d24) |
| [07 · 异步累加器](#step-07) | 部分等待只给下一次轮转腾出累加槽。原生 BF16 路径把整段异步操作合成一个值操作，最后等到零个未完成组，普通代码才可以读结果。 | [D35](D.md#d35) · [F34](F.md#f34) · [G14](G.md#g14) |
| [08 · 合并原子加](#step-08) | 同一 warp 中更新同一地址的线程可以推选一名代表，但合并会改变舍入和中途可观察的更新次数。这项变换默认关闭，调用方还要确认程序能接受这些差别。 | [H13](H.md#h13) · [H24](H.md#h24) · [G15](G.md#g15) |
| [09 · 目标架构交集](#step-09) | 会。第 8 题引入的 64 位地址匹配要求至少 SM 70 和 PTX 6.0。编译器要把生成指令与模块原有特性一起检查，遇到只支持特定型号的指令还得求共同目标。 | [G15](G.md#g15) · [G11](G.md#g11) · [G14](G.md#g14) |
| [10 · 移动边界检查](#step-10) | 先证明访问合法，再尝试放到启动时检查。仍要在设备执行的检查，只有在不会改变哪些访问受检查时才能移出循环。空循环、条件分支和整数回绕都会影响判断。 | [E25](E.md#e25) · [H12](H.md#h12) · [E24](E.md#e24) |
| [11 · 嵌套分派](#step-11) | cuTile 用源码所在模块解析函数，用表达式编号保存选定的方法。改写嵌套调用时先替换外层，再访问新节点的参数，否则刚改好的内层会被旧副本覆盖。 | [E14](E.md#e14) · [E12](E.md#e12) · [E15](E.md#e15) |
| [12 · 字节码验证](#step-12) | 解码器能显示名称、签名和区段，但没有重建函数体。要验证编译结果，还要分别查值的可见性、目标能力和每个操作的字节布局。 | [E33](E.md#e33) · [E15](E.md#e15) · [G35](G.md#g35) |
| [13 · 常驻调度](#step-13) | 每个物理线程块从自己的编号出发，每次加上网格宽度。输出块的编号除以宽度，余数决定谁来算，商决定第几轮算。 | [F25](F.md#f25) · [F35](F.md#f35) · [F22](F.md#f22) |
| [14 · 注意力布局](#step-14) | TMA 按原矩阵的物理行列搬 V。乘法把同一份共享存储解释为 MN 主序，换坐标就能读到转置视图。概率 P 已经打包在张量内存，寻址时又换了一套单位。 | [F15](F.md#f15) · [F24](F.md#f24) · [F33](F.md#f33) |
| [15 · 在线 softmax](#step-15) | 分两路累加时，每路只继承一半旧分母，最后相加正好计入一次。最大值变大后，旧输出分子也要同比缩小。另一组线程要等旧分数读完，才能在重叠的列里写新概率。 | [F34](F.md#f34) · [F31](F.md#f31) · [F33](F.md#f33) · [H31](H.md#h31) |
| [16 · 枚举判别值](#step-16) | 枚举的声明值、变体序号和物理编码各有用途。借用载荷中原本无效的位模式时，先按物理位宽判断是否命中，再按逻辑位宽算出编号。 | [D31](D.md#d31) · [D32](D.md#d32) · [D35](D.md#d35) |
| [17 · 保留断言](#step-17) | 编译器要把条件与受验证的那次访问配对，才能在证明成功后移除断言。控制流简化可以消去跳转，仍要保留可达的失败行为。 | [H12](H.md#h12) · [D21](D.md#d21) · [H13](H.md#h13) |
| [18 · 跨模块链接](#step-18) | 外部声明让调用方先通过类型检查。PTX 可以留下待解析的函数，直接生成 cubin 时要补上实现。链接后还要查入口表，只有设备函数名不足以证明它能被启动。 | [G21](G.md#g21) · [G24](G.md#g24) · [G25](G.md#g25) |

<a id="step-01"></a>

## 01　同一个 TMA 槽要数几次？

生产者承诺这个槽要接收的总字节数。消费者按 warp 归还空槽。两圈屏障各自计数。

[算字节](../walk/packages/cute-rs/2759-mod.rs.md) → [报总量](../walk/packages/cute-rs/2779-mod.rs.md) → [查来源](../walk/packages/dialect-cute/3071-tma.rs.md) → [核总量](../walk/packages/dialect-cute/3066-pipeline.rs.md) → [分两圈](../walk/packages/cuda-oxide-mlir-export/875-sm120.rs.md) → [发起复制](../walk/packages/cuda-oxide-mlir-export/861-tma.rs.md) → [读反例](../walk/packages/dialect-cute/3070-tests.rs.md)

**复制 16 字节时改一个条件会怎样？**　前两项是验证器的拒绝用例。后两项按导出规则推演，假设 8 个消费者 warp 都执行到释放点。

| 单测与推演 | 结果 | 为什么 |
| --- | --- | --- |
| 承诺 8 B | 验证失败 | 一份 1×16 的 u8 视图就需要 16 字节。少报一半，不能按这份声明等待。 |
| 换同型指针 | 验证失败 | 指针有共享地址空间，但缺少当前作用域内 expect_tx 的直接定义。 |
| 承诺 16 B | 字节检查通过 | 还要证明每一份复制都经过该屏障，且在生产者推进槽号前执行。 |
| 归还空槽 | 共 8 次到达 | 每个消费者 warp 只有 lane 0 发出 arrive。这里的 8 既不随字节数变化，也不乘 32。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 rejects_tma rejects_expect_tx rejects_pipeline_lifecycle`。3 项通过，分别覆盖屏障来源、字节总量和状态角色。没有运行 GPU 内核。

</details>

[交互推演](index.html#opt/1) · [架构 U3](system.md#u3) · [F32](F.md#f32) · [F31](F.md#f31) · [F34](F.md#f34) · [F35](F.md#f35) · [回到总图](#top)

<a id="step-02"></a>

## 02　十个缩放字怎样服务十六个乘加单元？

一个 warp 负责 2×8 个输出单元。A 的两组缩放值按行复用，B 的八组按列复用。B 每次只加载相邻两片，直到最后一对用完才能覆盖共享内存。

[辨布局](../walk/packages/cute-rs/2785-layouts.rs.md) → [取十个字](../walk/packages/cute-rs/2771-__compiler.rs.md) → [延后取 B](../walk/packages/cute-rs/2773-fragments.rs.md) → [查形状](../walk/packages/dialect-cute/3028-gemm.rs.md) → [查同源](../walk/packages/dialect-cute/3064-mma.rs.md) → [展开乘加](../walk/packages/cuda-oxide-mlir-export/871-sm120.rs.md) → [验边界](../walk/packages/cute-rs/2775-tests.rs.md)

**固定一个 K64 步，改变行号或输入来源会怎样？**　前两项是同一个缩放块里的 u32 下标，最后两项分别核对单个操作和跨操作来源。

| 推演与单测 | 结果 | 为什么 |
| --- | --- | --- |
| 逻辑行 64 | 物理字 2 | 行号除以 32 得 2 余 0。余数乘 4 再加商，所以第 64 行紧跟在第 32 行之后。 |
| 逻辑行 8 | 物理字 32 | 行号除以 32 得 0 余 8。把行号直接当物理下标会读错值，仍可能在界内。 |
| 提前展开 B | 局部验证拒绝 | 传入已经取好的寄存器片段会丢失共享视图与后续分对加载所需的信息。 |
| 拼接两个分区 | 跨操作验证拒绝 | 即使标量类型都吻合，B 的地址、容量、warp N 和 K 半段也必须追到同一次分区。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p cute-rs --lib -- --test-threads=1 block_scaled::tests` 和 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 ops::mma::tests verify::tests::rejects_mma_`。共 10 项通过。另用整数算式枚举 128 行核对两种偏移表达式，遍历 32×4×2 种 lane 与 warp 坐标核对取值范围。枚举未计入测试数。未测量最终寄存器占用。

</details>

[交互推演](index.html#opt/2) · [架构 U3](system.md#u3) · [F33](F.md#f33) · [F24](F.md#f24) · [F35](F.md#f35) · [回到总图](#top)

<a id="step-03"></a>

## 03　交还分配许可就能回收 TMEM 吗？

分配许可、累加槽和整块张量内存各有归还时间。SM100 的双 CTA 路径在分配后立即交还许可，读完后才归还累加槽，最终释放列之前还要等两边会合。

[看分配者](../walk/packages/cute-rs/2792-tmem_allocator.rs.md) → [分清单位](../walk/packages/dialect-cute/3045-plans.rs.md) → [核生命周期](../walk/packages/dialect-cute/3047-verify.rs.md) → [拆开许可](../walk/packages/cuda-oxide-mlir-export/879-sm100.rs.md) → [归还累加槽](../walk/packages/cuda-oxide-mlir-export/874-sm100.rs.md) → [改单项](../walk/packages/dialect-cute/3046-tests.rs.md)

**保持双 CTA 的 FP16 乘加计划，只改一项会怎样？**　算例采用 M256、N192+160、K64，计划指定 512 列。前两项是 CTM 生命周期单测，后两项对照导出器和调用约定。

| 单测与推演 | 结果 | 为什么 |
| --- | --- | --- |
| 分配 256 列 | 容量检查失败 | 256 是允许的分配粒度，但这份乘加计划要求 512。已知的字面量会与计划直接比较。 |
| 省略交还许可 | 生命周期检查失败 | 换成 CTM 操作后必须能找到 group 2 的许可交还。补上最终释放仍不够。 |
| 只让代表执行围栏 | 其他 lane 的读取失去排序保证 | 每个 lane 都要先执行 fence，再选一位代表向远端屏障报到。 |
| 两边完成读写 | 会合后可释放 | 两边各自完成异步操作，再由 warp 0 的 32 个 lane 在对端屏障报到，最后归还整块 TMEM。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下执行 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 ops::sm100::tests` 和 `cargo test --offline --locked -j 1 -p cuda-oxide-mlir-export --lib -- --test-threads=1 cute::sm100::tests`。共 16 项通过。后者检查导出的操作顺序。没有在双 CTA 设备上测量运行时同步。

</details>

[交互推演](index.html#opt/3) · [架构 U3](system.md#u3) · [F34](F.md#f34) · [F33](F.md#f33) · [F35](F.md#f35) · [回到总图](#top)

<a id="step-04"></a>

## 04　改了导入名还会认出 CuTe 原语吗？

导入器用 rustc 记录的定义路径识别调用。命中表项后还要核对泛型与布局，生成的临时视图只能在允许的 CuTe 操作之间传递。

[还原定义](../walk/packages/mir-importer/1183-identity.rs.md) → [改别名](../walk/packages/mir-importer/1184-definition_tests.rs.md) → [查注册表](../walk/packages/mir-importer/1189-registry.rs.md) → [决定分派](../walk/packages/mir-importer/1179-dispatch.rs.md) → [解出对齐](../walk/packages/mir-importer/1196-static_config.rs.md) → [建立视图](../walk/packages/mir-importer/1180-emit.rs.md) → [限制去向](../walk/packages/dialect-cute/3063-ghosts.rs.md)

**同名函数和同名类型，在什么情况下能走专门的翻译路径？**　跟踪第 1 题的 copy_tma_2d。先确定定义，再看参数，最后看视图去向。重导出用独立的小型 Rust 库验证。

| 单测与推演 | 结果 | 为什么 |
| --- | --- | --- |
| 改公开别名 | 定义身份不变 | 诊断打印可以显示模块别名，DefPath 仍能还原原始的函数、类型与父模块。 |
| 其他包同名 | 留给普通翻译 | 只有命中 CuTe 所属包的识别条件才继续查表。仅靠末尾的函数名无法触发这条路径。 |
| 未知原语 | 拒绝导入 | 在 CuTe 包内，既未注册又不在批准的源码模块中时，不能把占位函数当普通函数编译。 |
| 视图藏进指针 | 验证拒绝 | 普通操作的指针所指类型也要递归检查。即使模块里没有 CuTe 操作，嵌套的编译期视图仍会被查出。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下用 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1` 分两次加过滤词 `translator::cute::identity:: translator::cute::registry:: translator::cute::static_config::` 和 `tma_boundary_recovers tma_importer_connects`。另运行 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 rejects_a_ghost_`。共 21 项通过，含实际编译重导出样例的测试。

</details>

[交互推演](index.html#opt/4) · [架构 U2](system.md#u2) · [F24](F.md#f24) · [G13](G.md#g13) · [F35](F.md#f35) · [回到总图](#top)

<a id="step-05"></a>

## 05　一个指针参数为什么占 128 字节？

TMA 描述符在设备函数中按只读引用使用，启动时按值传入。CUTLASS 路径把大小与对齐写进 MLIR，再从 cubin 的参数记录反查实际布局。

[限定引用](../walk/packages/cuda-macros/483-common.rs.md) → [对照主机](../walk/packages/cuda-macros/498-cuda_module.rs.md) → [保留布局](../walk/packages/cuda-oxide-mlir-export/885-grid_constant.rs.md) → [封装模块](../walk/packages/cuda-oxide-mlir-export/908-profile.rs.md) → [编译对象](../walk/packages/cuda-oxide-codegen/726-cutlass_compiler.rs.md) → [核对镜像](../walk/packages/cuda-oxide-codegen/725-cutlass_backend.rs.md) → [手算偏移](../walk/packages/cuda-oxide-codegen/835-grid_constant.rs.md)

**把两个 128 字节、64 字节对齐的描述符放在一个 i64 后面会怎样？**　末尾再接一根全局指针和一个 i64。参数的累计大小是 280 字节，首个描述符前还要补 56 字节。

| 参数布局单测 | 结果 | 为什么 |
| --- | --- | --- |
| 正确布局 | 共 336 字节 | 五个参数依次从 0、64、192、320、328 开始。最后一项占 8 字节。 |
| 从偏移 8 开始 | 对齐错误 | 前一项在 8 处结束，但描述符必须从 64 的倍数开始。 |
| 只留 8 字节 | 大小错误 | 设备端可以按指针访问，参数块却要放入完整的 128 字节。 |
| 标成全局指针 | 参数空间错误 | 这份 cubin 约定普通全局指针的空间码是 5，按值参数是 0。即使大小和偏移对也要拒绝。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下用 `cargo test --offline --locked -j 1 -p 包名 --lib -- --test-threads=1 过滤词`。`cuda-macros` 选 `grid_constant`，`cuda-oxide-mlir-export` 选 `profile::tests::`，`cuda-oxide-codegen` 选 `grid_constant parameterless_kernel cutlass_backend::tests::object_symbol cutlass_backend::tests::extract_kernels cutlass_backend::tests::validation_ cutlass_backend::tests::cubin_parameter`。共 24 项通过，另有 2 项依赖外部 CUTLASS 编译器的测试按默认设置跳过。镜像和参数记录来自测试构造，未用正式编译器生成或执行 cubin。

</details>

[交互推演](index.html#opt/5) · [架构 U5](system.md#u5) · [架构 U4](system.md#u4) · [G25](G.md#g25) · [C21](C.md#c21) · [G24](G.md#g24) · [回到总图](#top)

<a id="step-06"></a>

## 06　固定八次的循环为什么还留着？

自动展开优先处理能让小型局部数组下标全部变成常量的循环。循环外的一次动态访问也能让这个收益落空。显式要求展开时，编译器仍要核对回绕和代码增长。

[认回边](../walk/packages/mir-transforms/1467-loop_info.rs.md) → [合并回边](../walk/packages/mir-transforms/1470-canonicalize.rs.md) → [算迭代数](../walk/packages/mir-transforms/1466-induction.rs.md) → [检查全数组](../walk/packages/mir-transforms/1469-auto_unroll.rs.md) → [克隆循环](../walk/packages/mir-transforms/1475-unroll.rs.md) → [传递禁令](../walk/packages/mir-transforms/1473-nounroll.rs.md)

**把同一个八次循环改一处，自动展开还会执行吗？**　以八元素局部数组为例。测试记录剩余循环数和警告数，检查 MIR 变换是否发生。最后能否全部留在寄存器还取决于后端。

| 自动展开单测 | 结果 | 为什么 |
| --- | --- | --- |
| 循环用 a[i] | 展开，零警告 | 计数器可替换为常量，退出后只读取固定位置。整块数组的访问都能通过检查。 |
| 循环外读 a[p] | 保留，零警告 | p 来自运行时。只展开循环内的访问仍不能消除数组的动态寻址。 |
| 循环只用 a[0] | 保留，零警告 | 下标本来就是常量，复制八份循环体不会让它进一步简化。 |
| 加 nounroll | 保留循环 | 自动策略尊重显式禁止标记。后续还要把标记定位到循环的回边。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p mir-transforms --test auto_unroll --test nounroll --test induction --test loop_info --test unroll -- --test-threads=1`。78 项通过。可直接核对[八次循环基线](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/tests/auto_unroll.rs#L227-L277)、[动态下标与逃逸反例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/tests/auto_unroll.rs#L351-L412)和[复制预算及禁止标记](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/tests/auto_unroll.rs#L614-L660)。没有据此推断最终 GPU 的寄存器数或执行时间。

</details>

[交互推演](index.html#opt/6) · [架构 S3](system.md#s3) · [D23](D.md#d23) · [D21](D.md#d21) · [D24](D.md#d24) · [回到总图](#top)

<a id="step-07"></a>

## 07　WGMMA 等到只剩一组就能读结果吗？

部分等待只给下一次轮转腾出累加槽。原生 BF16 路径把整段异步操作合成一个值操作，最后等到零个未完成组，普通代码才可以读结果。

[划时间段](../walk/packages/cuda-device/284-wgmma.rs.md) → [导入指针](../walk/packages/mir-importer/1319-wgmma.rs.md) → [证明轮转](../walk/packages/mir-lower/1446-wgmma_deferred_accumulator.rs.md) → [验值接口](../walk/packages/dialect-nvvm/1022-wgmma.rs.md) → [核指令顺序](../walk/packages/mir-lower/1389-wgmma.rs.md)

**两槽 A、B 依次提交四组，等待深度设为 1，会发出哪些指令？**　这里讨论直线的 m64n64k16 BF16 路径。槽名代表两份独立的累加存储。每组只有一次 MMA。

| 模板与拒绝测试 | 结果 | 为什么 |
| --- | --- | --- |
| A B A B | 三次部分等待，一次排空 | 第 2、3、4 次提交后各等到最多剩一组。最后再等到零组。输出有 64 个 f32，每槽 32 个。 |
| A A | 拒绝重复的槽 | 第一轮必须建立两个独立的存储身份。换一个指向同一对象的引用也无法提供第二个槽。 |
| 漏掉最终等待 | 拒绝发布结果 | 最后一次部分等待后仍允许一组未结束，普通读写还不能观察累加器。 |
| 深度改成 2 | 两槽不足 | 这个实现要求 N+1 个独立槽。改用三个槽后，还要把首次部分等待移到第三次提交之后。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p mir-lower --lib -- --test-threads=1 wgmma` 及 `cargo test --offline --locked -j 1 -p mir-lower --test lowering_test -- --test-threads=1 wgmma_lowering:: wgmma_rejections::`。共 56 项通过。参见[漏等与提前复用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/tests/lowering_test/wgmma_rejections.rs#L452-L505)。单测覆盖 MIR 变换和内联汇编模板，未在 Hopper 上运行。

</details>

[交互推演](index.html#opt/7) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [D35](D.md#d35) · [F34](F.md#f34) · [G14](G.md#g14) · [回到总图](#top)

<a id="step-08"></a>

## 08　没人用返回值，原子加就能合并吗？

同一 warp 中更新同一地址的线程可以推选一名代表，但合并会改变舍入和中途可观察的更新次数。这项变换默认关闭，调用方还要确认程序能接受这些差别。

[读接口](../walk/packages/cuda-device/211-atomic.rs.md) → [恢复操作](../walk/packages/mir-importer/1227-atomic.rs.md) → [验原子语义](../walk/packages/dialect-nvvm/980-atomic.rs.md) → [看开关](../walk/packages/cuda-oxide-codegen/818-mir_pass_registry.rs.md) → [按地址分组](../walk/packages/cuda-oxide-codegen/840-warp_aggregate_constant_fp_atomics.rs.md) → [保留顺序](../walk/packages/mir-lower/1367-atomic.rs.md)

**两个 lane 对同一个 f32 各加 1，会得到相同结果吗？**　初值为 2²⁴，采用通常的最近偶数舍入。前两项只演示浮点运算。后两项核对编译器是否接纳这个候选。

| 主机算例与变换单测 | 结果 | 为什么 |
| --- | --- | --- |
| 分别加 1 | 16,777,216 | 相邻可表示值间距为 2。每次加 1 都落在中点，舍回原值。 |
| 合并加 2 | 16,777,218 | 把人数乘增量后只做一次加法，正好到达下一个可表示值。最终数值也会变化。 |
| 程序读取旧值 | 跳过合并 | 一次原子更新只产生一个旧值，无法为多名参与者恢复逐次更新各自的返回值。 |
| 改成 Release | 跳过合并 | 只匹配设备范围的 Relaxed 浮点加。更强顺序需要保留各线程原来的同步行为。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p cuda-oxide-codegen --lib -- --test-threads=1 warp_aggregate_constant_fp_atomics::tests mir_pass_registry::tests` 及 `cargo test --offline --locked -j 1 -p mir-lower --test lowering_test -- --test-threads=1 atomic`。共 31 项通过。

另在主机用 Rust 的 f32 核对 `x = 16_777_216f32`，`(x + 1.0) + 1.0` 和 `x + (1.0 * 2.0)` 的结果位模式分别为 `0x4b800000` 和 `0x4b800001`。算例未计入 Cargo 测试数。未测 GPU 竞争、吞吐或指令选择。

</details>

[交互推演](index.html#opt/8) · [架构 S3](system.md#s3) · [架构 S4](system.md#s4) · [H13](H.md#h13) · [H24](H.md#h24) · [G15](G.md#g15) · [回到总图](#top)

<a id="step-09"></a>

## 09　优化新增的指令会改变目标架构吗？

会。第 8 题引入的 64 位地址匹配要求至少 SM 70 和 PTX 6.0。编译器要把生成指令与模块原有特性一起检查，遇到只支持特定型号的指令还得求共同目标。

[定指令身份](../walk/packages/cuda-intrinsics-gen/455-warp.rs.md) → [拆开门槛](../walk/packages/cuda-intrinsics-gen/461-targets.rs.md) → [生成表项](../walk/packages/cuda-intrinsics-gen/397-collector_targets.rs.md) → [抽查产物](../walk/packages/cuda-oxide-codegen/810-warp_match.rs.md) → [收集约束](../walk/packages/cuda-oxide-codegen/729-generated.rs.md) → [求交集](../walk/packages/cuda-oxide-codegen/828-select.rs.md) → [换架构](../walk/packages/cuda-oxide-codegen/832-generated_floors.rs.md)

**只提高 SM 数字能解决所有冲突吗？**　前两项只看 match_any 的指令门槛，后两项换成测试中同一个 TCGEN_F16 目标表，观察硬件与 PTX 版本之间的配对。

| 目标选择单测与推演 | 结果 | 为什么 |
| --- | --- | --- |
| SM 61 | 不满足地址匹配要求 | 生成表规定至少 SM 70。提高 PTX 版本也不能替代缺少的硬件条件。 |
| SM 70 | 还要满足 PTX 6.0 | 该指令的两项下限要同时满足。整个模块的其他操作还可能要求更高版本。 |
| sm_103a | 该测试要求 PTX 8.8 | 表项整体下限为 8.6，但选定这个架构后需要按对应分支取 8.8。 |
| sm_120a | 该测试无匹配项 | 测试的 TCGEN_F16 目标表没有这个目标。架构数字比 103 大，仍不在对应的硬件集合内。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p cuda-intrinsics-gen -- --test-threads=1 warp_match target_contracts_keep_selector reviewed_target_floors_equal` 和 `cargo test --offline --locked -j 1 -p cuda-oxide-codegen --lib -- --test-threads=1 generated_intrinsic_targets::tests::warp_match generated_floors:: generated::tests::`。共 54 项通过，包含生成记录与目录一致性、错误标记和架构配对。只抽查一份生成文件，没有重新生成整个目录。

</details>

[交互推演](index.html#opt/9) · [架构 S4](system.md#s4) · [G15](G.md#g15) · [G11](G.md#g11) · [G14](G.md#g14) · [回到总图](#top)

<a id="step-10"></a>

## 10　边界检查能移到循环外吗？

先证明访问合法，再尝试放到启动时检查。仍要在设备执行的检查，只有在不会改变哪些访问受检查时才能移出循环。空循环、条件分支和整数回绕都会影响判断。

[定策略](../walk/packages/cutile-compiler/5152-check_optimizations.rs.md) → [算范围](../walk/packages/cutile-compiler/5151-bounds.rs.md) → [跟踪下标](../walk/packages/cutile-compiler/5207-value_facts.rs.md) → [选择检查时机](../walk/packages/cutile-compiler/5161-mod.rs.md) → [核对外移](../walk/packages/cutile-compiler/5162-placement.rs.md)

**视图只有三个分片，循环变量直接作下标，哪次访问会报错？**　设步长为一，循环范围用 Rust 左闭右开记法。只讨论未被静态消除、仍待检查的普通访问。

| 整数推演 | 结果 | 为什么 |
| --- | --- | --- |
| 0..3 | 全部通过 | 最小下标是 0，最大是 2。没有分支时检查两端就够。 |
| 0..4 | 下标 3 越界 | 循环最后一次确实访问第 4 个分片，而合法下标最大为 2。 |
| 跳过 3 | 不能无条件提前检查 | 在 0..4 中遇到 3 就 continue，实际只访问 0、1、2。提前用 3 判错会误报。 |
| 4..4 | 不执行访问 | 循环上界不大于下界。外移后的检查要允许这一情况，不能单独用起点 4 判越界。 |

<details>
<summary>核查范围与证据</summary>

在 `cutile-rs` 下运行 `cargo test --offline --locked -j 1 -p cutile-compiler --lib -- --test-threads=1 bounds::tests check_optimizations::tests value_facts::tests passes::obligation::tests compiler::launch_checks::tests`。36 项通过，覆盖区间、策略、条件推导与启动检查记录。

另对整数下界、上界各取 −4 到 4，轴长取 0 到 8，分片宽取 1 到 5，枚举 3,645 组。无跳过、单位步长且下标就是计数器时，逐次验证与 `hi <= lo 或 (lo >= 0 且 hi − 1 < 分片数)` 一致。此算例独立核对公式，未运行 GPU 差分测试。

</details>

[交互推演](index.html#opt/10) · [架构 T3](system.md#t3) · [E25](E.md#e25) · [H12](H.md#h12) · [E24](E.md#e24) · [回到总图](#top)

<a id="step-11"></a>

## 11　嵌套两次的方法调用会选错实现吗？

cuTile 用源码所在模块解析函数，用表达式编号保存选定的方法。改写嵌套调用时先替换外层，再访问新节点的参数，否则刚改好的内层会被旧副本覆盖。

[定作用域](../walk/packages/cutile-compiler/5192-name_resolution.rs.md) → [查定义](../walk/packages/cutile-compiler/5157-_module.rs.md) → [编号表达式](../walk/packages/cutile-compiler/5193-node_ids.rs.md) → [记录选择](../walk/packages/cutile-compiler/5196-type_inference.rs.md) → [替换再递归](../walk/packages/cutile-compiler/5197-typed_dispatch_lowering.rs.md) → [发射调用](../walk/packages/cutile-compiler/5167-compile_expression.rs.md) → [复用实现](../walk/packages/cutile-compiler/5170-compile_inline.rs.md)

**把同一个包装函数写成不同调用方式，编译器依据什么重写？**　设 twice(x) 的函数体只调用 x.twice_impl()。同名解析和源位置有单测。嵌套访问的顺序按重写逻辑推演。

| 源码推演与单测 | 结果 | 为什么 |
| --- | --- | --- |
| twice(twice(x)) | 保留两次方法调用 | 先把外层变成以 twice(x) 为接收者的方法，再递归重写接收者，得到 x.twice_impl().twice_impl()。 |
| 两个模块同名 | 按调用者作用域查找 | 本地定义和显式导入可以消歧。没有可用限定而多个模块都定义了该函数时，报告候选模块。 |
| 包装层自带泛型 | 部分调用保留普通内联 | 包装函数声明了泛型，且方法显式写了泛型实参时，直接搬到调用者会改变参数的绑定位置。 |
| 只读接收者 | 不添加可变借用候选 | 探测会检查已有引用和变量的可变性，不能为只读值制造一个可变接收者来匹配方法。 |

<details>
<summary>核查范围与证据</summary>

在 `cutile-rs` 下运行 `cargo test --offline --locked -j 1 -p cutile-compiler --lib -- --test-threads=1 name_resolution::tests node_ids::tests typed_dispatch_lowering::tests type_inference::tests`。35 项通过，覆盖作用域、编号、接收者调整和调用点位置。嵌套泛型示例用于解释改写顺序，未运行设备端程序。

</details>

[交互推演](index.html#opt/11) · [架构 T3](system.md#t3) · [E14](E.md#e14) · [E12](E.md#e12) · [E15](E.md#e15) · [回到总图](#top)

<a id="step-12"></a>

## 12　能解码就能确定 Tile IR 正确吗？

解码器能显示名称、签名和区段，但没有重建函数体。要验证编译结果，还要分别查值的可见性、目标能力和每个操作的字节布局。

[查值编号](../walk/packages/cutile-ir/5264-module.rs.md) → [对照版本](../walk/packages/cutile-ir/5270-requirements.rs.md) → [验操作数](../walk/packages/cutile-ir/5272-verify_target.rs.md) → [辨线格式](../walk/packages/cutile-ir/5255-opcode.rs.md) → [查实际字节](../walk/packages/cutile-ir/5254-op_writer.rs.md) → [识别占位值](../walk/packages/cutile-ir/5250-decoder.rs.md)

**同一个模块通过了哪一层检查？**　空内核和加法内核来自 compiler2_e2e，后两项对照写入器测试。这里的版本号指 Tile IR 字节码格式。

| 解码实测与字节断言 | 结果 | 为什么 |
| --- | --- | --- |
| 空内核 | 3 字节，体内只有一条 return | 输出显示约 3 个操作。当前计数函数直接返回函数体长度，不能拿它做指令统计。 |
| 加法内核 | 87 字节，操作数目未知 | 输出显示约 87 个操作。往返测试只断言内核名和视图类型出现，无法据此判断逐条操作是否等价。 |
| 带令牌的打印 | 参数个数仍为 1 | 一项显示值加一个顺序令牌。写入器设置标志位，将令牌单独写在带长度的实参组之后。 |
| 13.4 写预览调用 | 拒绝写入 | preview$call 从 13.5 才支持。即使操作数全都满足类型要求，旧格式仍无法承载这条指令。 |

<details>
<summary>核查范围与证据</summary>

在 `cutile-rs` 下运行 `cargo test --offline --locked -j 1 -p cutile-ir --test bytecode_13_4 --test bytecode_13_5 --test bytecode_version --test dominance --test requirements --test decode_rejection -- --test-threads=1` 以及 `cargo test --offline --locked -j 1 -p cutile-ir --lib -- --test-threads=1 bytecode::op_writer::tests:: bytecode::decoder::tests::`。

另运行 `cargo test --offline --locked -j 1 -p cutile-compiler --test compiler2_e2e -- --test-threads=1 --nocapture bytecode_roundtrip`。三组共 69 项通过，重复查看输出不重计。对照[空内核构造](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/tests/compiler2_e2e.rs#L19-L40)与[加法内核断言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/tests/compiler2_e2e.rs#L492-L500)。本机 CUDA Toolkit 13.0 没有 tileiras，未验证外部汇编器可接受这些字节。

**后续实测**　[cuTile 加法的三个入口](../walk/decision-lab.md#case-03)另用配套的 tileiras 13.5.79 完成汇编与设备回读。该对照使用实际加法调用生成的字节码，保留上面那组独立单元测试的原始范围。

</details>

[交互推演](index.html#opt/12) · [架构 T4](system.md#t4) · [架构 T3](system.md#t3) · [E33](E.md#e33) · [E15](E.md#e15) · [G35](G.md#g35) · [回到总图](#top)

<a id="step-13"></a>

## 13　170 个线程块怎样算完 256 块输出？

每个物理线程块从自己的编号出发，每次加上网格宽度。输出块的编号除以宽度，余数决定谁来算，商决定第几轮算。

[分配块号](../walk/packages/cute-rs/2791-scheduler.rs.md) → [保留形状](../walk/packages/mir-importer/1191-mod.rs.md) → [拆开状态](../walk/packages/mir-importer/1190-emit.rs.md) → [查类型边界](../walk/packages/dialect-cute/3041-tests.rs.md) → [沿回边检查](../walk/packages/dialect-cute/3068-scheduler.rs.md) → [核实算术](../walk/packages/cuda-oxide-mlir-export/878-sm120.rs.md)

**16×16×1 的网格用 170 个线程块，谁还要跑第二轮？**　物理线程块从 0 编号，逻辑块按 M 最快的顺序排成 0 到 255。将两个网格分开，就可以在不引入全局领号计数器的情况下证明覆盖。

| 单测与推演 | 结果 | 为什么 |
| --- | --- | --- |
| 块 0 到 85 | 各算两块 | 首轮取自身编号，第二轮取 170 到 255。编号 85 最后处理 255，坐标为 (15, 15, 0)。 |
| 块 86 到 169 | 各算一块 | 86 加 170 正好是 256。判断使用严格小于，第二轮直接退出。这 84 个线程块都没有尾部工作。 |
| 换成 8×32×1 | 总数相同，坐标改变 | 编号 16 在两个网格分别是 (0, 1, 0) 和 (0, 2, 0)。只改操作携带的网格而沿用旧工作块类型，验证器会拒绝。 |
| 游标加法溢出 | 维持结束状态 | 按 64 位无符号数计算，最大值减 2 再加 4 会绕回 1。导出器将这种结果改为最大值，避免重新领取编号 1。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下分别执行 `cargo test --offline --locked -j 1 -p cute-rs --lib -- --test-threads=1 scheduler::tests`、`cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 scheduler` 和 `cargo test --offline --locked -j 1 -p mir-importer --lib -- --test-threads=1 cute::scheduler::`。合计 19 项通过，包括尾轮分配、跨块传递和退出边误接循环体。

另用 Python 按导出器的算式独立枚举 M、N 各 1 至 8，批数 1 至 3，物理宽度 1 至 17，共 3,264 组。每组与批次、N、M 三重循环逐项对照，核实无遗漏、无重复、各线程块工作量相差至多一块。另算 256 对 170 和溢出边界。枚举未执行导出的设备代码，不计入 Rust 测试数。

</details>

[交互推演](index.html#opt/13) · [架构 U1](system.md#u1) · [架构 U3](system.md#u3) · [F25](F.md#f25) · [F35](F.md#f35) · [F22](F.md#f22) · [回到总图](#top)

<a id="step-14"></a>

## 14　V 为什么能换个读法，省掉一次转置？

TMA 按原矩阵的物理行列搬 V。乘法把同一份共享存储解释为 MN 主序，换坐标就能读到转置视图。概率 P 已经打包在张量内存，寻址时又换了一套单位。

[拆物理列](../walk/packages/cute-rs/2761-sm100_host.rs.md) → [对齐坐标](../walk/packages/cute-rs/2760-sm100.rs.md) → [保留基址](../walk/packages/cute-rs/2768-shared.rs.md) → [分清输入](../walk/packages/cute-rs/2766-mma.rs.md) → [还原计划](../walk/packages/mir-importer/1193-sm100_attention.rs.md) → [验范围](../walk/packages/dialect-cute/3042-attention.rs.md) → [看信号](../walk/packages/cuda-oxide-mlir-export/860-sm100_attention.rs.md) → [换单位](../walk/packages/cuda-oxide-mlir-export/870-sm100_attention.rs.md)

**同样向前走 16 个 K 元素，指令的地址加多少？**　取单 CTA 的 128×128×128 FP16 计划，连续跨度 64 个元素。只算第一步从 k=0 到 k=16。共享描述符用 16 字节为一格，张量内存以 32 位列计。

| 算例与导出测试 | 结果 | 为什么 |
| --- | --- | --- |
| Q 或 K | 共享描述符加 2 | K 主序的连续方向走 16 个 FP16 元素，共 32 字节。跨越 64 元素的分段边界时还须重算所在段。 |
| V | 共享描述符加 128 | MN 主序先跨过 16 行，每行在当前段占 64 个元素。16 × 64 × 2 字节，换成 16 字节单位得到 128。 |
| P | 张量内存地址加 8 | 每列容纳两个 FP16 概率，16 个概率占 8 列。这里没有共享内存描述符。 |
| 切换整块 V | 共享描述符加 2,048 | 128 × 128 × 2 字节除以 16。整块位移与块内 K 偏移分开计算，前者必须保持重排的相位。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下用 `cargo test --offline --locked -j 1 -p 包名 测试目标 -- --test-threads=1`。`cute-rs` 选 `--test sm100_attention --test sm100_attention_pipeline`，`dialect-cute` 选 `--test sm100_attention`，`cuda-oxide-mlir-export` 选 `--test attention_cute --test attention_descriptor`。合计 20 项通过，内嵌的编译拒绝样例不重复计数。

对照[示例里 Q、K、V 的类型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L45-L56)与[实际发射的两种乘法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L226-L269)。[布局测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/tests/sm100_attention.rs#L67-L85)枚举 32×128 个坐标，交换行列后与 128×32 的 MN 主序地址相同。[导出测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/attention_descriptor.rs#L166-L227)用字节算式对照描述符，覆盖两种主序与不同块号。上表为这些算式在示例形状下的结果，未测量省下的时间。

</details>

[交互推演](index.html#opt/14) · [架构 U1](system.md#u1) · [架构 U3](system.md#u3) · [架构 U4](system.md#u4) · [F15](F.md#f15) · [F24](F.md#f24) · [F33](F.md#f33) · [回到总图](#top)

<a id="step-15"></a>

## 15　在线 softmax 为何把历史分母乘一半？

分两路累加时，每路只继承一半旧分母，最后相加正好计入一次。最大值变大后，旧输出分子也要同比缩小。另一组线程要等旧分数读完，才能在重叠的列里写新概率。

[算一行](../walk/others/3224-kernel.rs.md) → [区分信号](../walk/packages/cute-rs/2780-sm100.rs.md) → [查等待位置](../walk/packages/cute-rs/2765-copy.rs.md) → [查导出结果](../walk/packages/cuda-oxide-mlir-export/905-tcgen05.rs.md) → [辨数值模式](../walk/packages/cuda-oxide-mlir-export/898-attention.rs.md) → [验算再计时](../walk/others/3225-main.rs.md)

**四个分数分两批读，怎样算出与整行相同的结果？**　用已经换到底数 2 的分数 (0,0) 和 (1,1)，对应 V 为 (2,4) 和 (8,10)。第一批的分母是 2，分子是 6。第二批最大值从 0 变成 1，历史权重应乘 1/2。

| 标量推演 | 结果 | 为什么 |
| --- | --- | --- |
| 两边都修正 | 21 ÷ 3 = 7 | 两路各以 2 × 1/2 × 1/2 = 0.5 起步，各加一个新权重 1，合计 3。旧分子 6 减半，再加 8 和 10 得 21。 |
| 删掉额外的 0.5 | 21 ÷ 4 = 5.25 | 两路各继承整份修正后的旧分母 1。合并后历史项被计算了两次。 |
| 只修正分母 | 24 ÷ 3 = 8 | 旧分子仍是 6，没有随最大值变化。归一化无法弥补分子与分母所用尺度不同。 |
| 只放行前两个键 | 6 ÷ 2 = 3 | 后两个分数在归约前就应被屏蔽。若只抹去对应的 V，键仍占据分母，结果会偏小。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p cuda-oxide-mlir-export --test attention_primitives --test nvvm_attention -- --test-threads=1` 和 `cargo test --offline --locked -j 1 -p cuda-oxide-mlir-export --lib -- --test-threads=1 attention_tmem_memory_preserves_width_pack_and_explicit_waits`。导出与指令检查 15 项。在 `cute-rs-preview/examples/sm100_fmha_prefill_cute` 下运行 `python -B -m unittest -v test_compare.py`，另有 8 项 CPU 检查，含[掩码与大分数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/test_compare.py#L43-L52)。合计 23 项通过。

独立以双精度标量核对公式。固定随机种子 123，取 11 个长度（1 至 513，含 127、128、129 和 257），每个长度 16 组分数与 V，各取 4 种有效前缀。按 128 个键分块，用两路分母与一份分子递推。704 次与整行稳定 softmax 比较，绝对误差均不超过 1e-12。此对照不计入测试数，也没有模拟 FP16 舍入、近似指令、并行屏障或设备计时。

</details>

[交互推演](index.html#opt/15) · [架构 U3](system.md#u3) · [架构 U1](system.md#u1) · [架构 U4](system.md#u4) · [F34](F.md#f34) · [F31](F.md#f31) · [F33](F.md#f33) · [H31](H.md#h31) · [回到总图](#top)

<a id="step-16"></a>

## 16　一个字节怎样表示编号 299 的变体？

枚举的声明值、变体序号和物理编码各有用途。借用载荷中原本无效的位模式时，先按物理位宽判断是否命中，再按逻辑位宽算出编号。

[辨三种值](../walk/packages/mir-importer/1321-types.rs.md) → [读常量](../walk/packages/mir-importer/1208-const_enum.rs.md) → [检查类型](../walk/packages/dialect-mir/957-enum_ops.rs.md) → [定位字节](../walk/packages/mir-lower/1429-enum_layout.rs.md) → [编码变体](../walk/packages/mir-lower/1398-enum_layout.rs.md) → [还原编号](../walk/packages/mir-lower/1399-enums.rs.md)

**八位存储从 255 起，给变体 298、299 各留一个编码，会发生什么？**　把两个回归测试的边界合在一起。设只有变体 0、298、299 可构造。变体 0 直接存载荷，另两种占用 255 和 0 两个保留值。逻辑判别值宽 16 位。

| 组合推演 | 结果 | 为什么 |
| --- | --- | --- |
| 读到 255 | 返回 298 | 减去起点 255 后为 0，在保留区间。将 0 扩到 16 位再加 298。 |
| 读到 0 | 返回 299 | 八位无符号减法中，0 减 255 回绕为 1。1 仍在范围内，结果为 298 加 1。 |
| 读到 1 | 返回 0 | 相对值为 2，越过两个保留位置，属于直接存载荷的变体。数字 1 是载荷的一部分。 |
| 用八位做最后加法 | 错误地得到 43 | 当相对值为 1，299 截成低八位等于 43。即使前面的范围判断正确，错误的加法宽度仍破坏结果。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下用 `cargo test --offline --locked -j 1 -p 包名 测试目标 -- --test-threads=1 过滤词`。`mir-importer --lib` 选 `const_enum::`，`dialect-mir --test ops_test` 选 `enums::`，`mir-lower --lib` 选 `::enum_layout::tests:: ::aggregate::enums::tests:: ::memory::tests::enums:: transmute_between_integer_and_niche_enum transmute_between_pointer_and_reference_niche_enum`。合计 73 项通过。

上表联合了[八位回绕](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs#L643-L650)和[逻辑编号达到 299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L1996-L2032)两种情形。另按公式检查 256 个八位起点与两个相对值的 512 次编码与解码，均回到原编号。这里构造的是 IR 布局，不能据此预测某个 Rust 源枚举必定只占一字节。

</details>

[交互推演](index.html#opt/16) · [架构 S2](system.md#s2) · [架构 S3](system.md#s3) · [D31](D.md#d31) · [D32](D.md#d32) · [D35](D.md#d35) · [回到总图](#top)

<a id="step-17"></a>

## 17　同样检查小于 256，哪一条可以删？

编译器要把条件与受验证的那次访问配对，才能在证明成功后移除断言。控制流简化可以消去跳转，仍要保留可达的失败行为。

[界定语义](../walk/packages/dialect-mir/955-control_flow.rs.md) → [配对访问](../walk/packages/lean-exporter/1133-program.rs.md) → [检查证明](../walk/packages/lean-exporter/1128-runner.rs.md) → [拆失败块](../walk/packages/mir-lower/1407-control_flow.rs.md) → [核对导出](../walk/packages/cuda-oxide-mlir-export/894-memory.rs.md) → [传递诊断](../walk/packages/mir-importer/1230-debug.rs.md) → [截断后继](../walk/packages/mir-lower/1373-debug.rs.md)

**两个共享数组各有一次读和一次写，候选数如何变化？**　这组测试只数翻译器选中的操作。即使变量名里写了 proven，候选列表也不能当成 Lean 证明通过的记录。

| 翻译测试 | 结果 | 为什么 |
| --- | --- | --- |
| 验证 A 和 B | 4 个候选 | 对两个数组分别跟踪读和写。每次实际访问都配上对应的下标检查。 |
| 再加同界限断言 | 仍为 4 个 | 即使在同一个基本块里又判断了一次小于 256，多出的检查没有配对访问，必须留下。 |
| 仅验证 A | 减至 2 个 | B 使用相同上界，仍不在指定的验证范围内。不能顺带删除它的两条检查。 |
| 只计算一个额外指针 | 仍为 4 个 | 如果从来没有经这个指针读写，便没有对应的访问证明可用。原来的断言却可能失败。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下使用 `cargo test --offline --locked -j 1 -p 包名 测试目标 -- --test-threads=1 过滤词`。运行 `mir-transforms --test assert_preservation` 全组，`mir-lower --lib` 选 `convert_assert consecutive_asserts cloned_asserts assertfail`，`mir-lower --test lowering_test` 选 `assertfail`，`cuda-oxide-mlir-export --lib` 选 `assertion_remains_an_effectful_check`，`lean-exporter --test export` 选 `elides_only_proven_shared_array_bounds_checks`。共 15 项通过。

对照[计数方法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/tests/export.rs#L1082-L1088)、[共享数组的五个变体](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/tests/export.rs#L1090-L1158)以及[展开四次后的真假序列](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/tests/assert_preservation.rs#L229-L255)。本机未执行 Lean 证明。另有一条不同的路径，[显式选择 unchecked indexing](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L392-L403)会在导入时[直接跳过相应的索引检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L426-L430)，此时越界是未定义行为，其他种类的断言仍在。

</details>

[交互推演](index.html#opt/17) · [架构 S3](system.md#s3) · [架构 S2](system.md#s2) · [架构 U4](system.md#u4) · [H12](H.md#h12) · [D21](D.md#d21) · [H13](H.md#h13) · [回到总图](#top)

<a id="step-18"></a>

## 18　能导出 PTX，外部函数就都找到了吗？

外部声明让调用方先通过类型检查。PTX 可以留下待解析的函数，直接生成 cubin 时要补上实现。链接后还要查入口表，只有设备函数名不足以证明它能被启动。

[标记外部](../walk/packages/cuda-macros/489-device.rs.md) → [先立声明](../walk/packages/cuda-oxide-codegen/817-lower.rs.md) → [解析调用](../walk/packages/mir-lower/1404-call.rs.md) → [保留签名](../walk/packages/llvm-export/1143-externs.rs.md) → [交付中间码](../walk/packages/cargo-oxide/181-ltoir.rs.md) → [核对入口](../walk/packages/cargo-oxide/179-interop.rs.md)

**调用方 A 计算 from_b(25)，另一个模块 B 定义加 17。去掉 B 会怎样？**　两份手写 NVVM IR 各自编译成 LTOIR。预期入口只有 entry_sum。下列字节数是本机 CUDA Toolkit 13.0 的观察值，不是格式约束。

| SM120 实机对照 | 结果 | 为什么 |
| --- | --- | --- |
| 只有 A，输出 PTX | 795 字节，外部引用仍在 | 文本里保留 from_b 的外部函数声明。能得到文本，尚未验证缺少定义的模块能直接运行。 |
| 只有 A，输出 cubin | 链接失败 | 完成链接时 ptxas 报 from_b 未解析。此处要提供实际定义，仅有相符的函数签名仍不够。 |
| 同时提供 A 和 B | 两次都读回 42 | PTX 为 550 字节，cubin 为 5,176 字节。两种镜像分别装载、各启动一个线程，输出都从 −777 变为 42。 |
| 要求启动 from_b | 两种产物都报缺少入口 | 它只是辅助函数。两份入口表都只有 entry_sum，不能把普通设备函数也列为应当保留的内核。 |

<details>
<summary>核查范围与证据</summary>

见[双模块实测和可运行程序](../walk/checks.md#two-modules)。RTX 5070 Laptop GPU 上只测试了这一条加法。另以 sm_86 为目标做编译对照，单独 A 仍可导出带外部引用的 PTX（812 字节），直接生成 cubin 失败。A 与 B 一同链接得到 536 字节的 PTX 和 3,240 字节的 cubin。未启动 sm_86 镜像。

在 `cuda-oxide` 下执行 `cargo test --offline --locked -j 1 -p 包名 测试目标 -- --test-threads=1 过滤词`。`mir-lower --lib` 选 `resolve_device_extern_symbol`，`llvm-export --lib` 选 `externs::tests::`，`llvm-export --test export_test` 选 `device_externs:: --skip small_type_extern_module_parses_with_llvm_as`。未计依赖独立 llvm-as 的解析用例。

`cuda-artifact-finalizer --lib` 先选 `entries::tests:: link::tests:: validation::tests:: nvvm::tests::nvvm_digest options::tests::`，再选 `--ignored live_link_fails_when_nvjitlink_drops_an_expected_kernel live_ptx_pipeline_compiles_acquire_load_to_cubin live_compile_accepts_atomic_load_and_rejects_malformed_ir live_pipeline_accepts_toolkit_cubins_and_emits_ptx_for_both_fma_policies`。这五组与下一组命令合计 42 项通过，含 4 项显式启用的工具链测试。[去掉入口保留标记的反例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L480-L510)在两种输出中都检测到入口数为零。

另用 `cargo-oxide --bin cargo-oxide` 选 `emit_ltoir_paths_use_normalized_crate_stem emit_ltoir_preserves_fma_and_debug_policy_for_libnvvm interop_metadata_declares_cubin_and_source_identity interop_identity_target_is_read_from_the_emitted_artifact`。下游沿用已有的[逐份编译](../walk/packages/cuda-artifact-finalizer/202-nvvm.rs.md)、[链接](../walk/packages/cuda-artifact-finalizer/201-link.rs.md)和[入口清点](../walk/packages/cuda-artifact-finalizer/199-entries.rs.md)笔记。

</details>

[交互推演](index.html#opt/18) · [架构 S4](system.md#s4) · [架构 S3](system.md#s3) · [架构 S5](system.md#s5) · [G21](G.md#g21) · [G24](G.md#g24) · [G25](G.md#g25) · [回到总图](#top)
