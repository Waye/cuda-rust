# CUDA Rust · 系统设计思维导图

**[假期实战导图](sprint.html)**　四周 28 天，点日期或 13 个 issue 的编号看先修课、源码和验收条件。[完整笔记](../../roadmap/sprint.md) · [第一个补丁](../../contribution/README.md)　离线包请整包解压，再打开 sprint.html。

[先看架构全景](system.md) · [重点源码](../walk/README.md) · [交互版](index.html) · [主机运行时](runtime-support.md)

**Rust 从零开始**　[15 周学习计划](../../roadmap/README.md)从[第 3 周切片自测](../../roadmap/README.md#week-03)接到 C1、C3 和 H31。[离线周计划](../../index.html#roadmap)可直接进入对应节点。XMind 的「15 周学习计划」工作表和 FreeMind 同名分支也按周列出阅读入口。

**换一个条件**　[决策实验](decisions.md)从一个可复验的问题进入，沿[代码路线](decisions.svg)找出哪个环节改变了结果。[交互版](index.html#decide)可以切换输入条件，[独立实验](../walk/decision-lab.md)列出设备和主机对照。

**核对优化条件**　[优化专题](optimization.md)从 CuTe 的异步搬运出发。在[交互版](index.html#opt)选择 [CuTe](index.html#opt/cute)、[SIMT](index.html#opt/simt) 或 [cuTile](index.html#opt/tile) 筛选问题并切换条件，或用[矢量图](optimization.svg)查找实现。每条路线都标出实测范围。

**追踪编译过程**　打开[编译追踪](compiler.md)，在[交互版](index.html#trace)的“跨层路线”下点“编译追踪”，可切换条件并核对源码。

**第一次读，沿这条路走**　[收集设备函数](D.md#d12) → [降低 MIR](D.md#d35) → [封送参数](C.md#c24) → [提交 GPU 工作](B.md#b13) → [确认可以释放显存](B.md#b25)。

[![从三条编译路径看公共运行时](system.svg)](system.md)

**用三个反例查漏**　[漏写一项也能零报错](H.md#h31) · [同一条流在回调内外查到不同的池](runtime-support.md#host-async) · [命中缓存仍须检查视图边界](runtime-support.md#host-predicates)

**[下载完整离线包](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust-offline.zip)**　·　[单文件交互版](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/index.html)　·　[下载 XMind](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust.xmind)　·　[下载 FreeMind](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust.mm)　·　[看全展开矢量图](full.svg)　·　[全部研读笔记](../README.md)

解压后打开 `index.html`，可以离线检索与阅读。用“架构全景”看三条编译路径，用“源码树”查单个文件的重点和原始分段。

## 选一个问题

[![八个设计分支与二十四个问题](overview.svg)](overview.svg)

| 分支 | 第一问 | 第二问 | 第三问 |
| --- | --- | --- | --- |
| [A 主机与资源](A.md) | [有驱动就能运行吗？](A.md#a1) | [谁让显存一直有效？](A.md#a2) | [跨流读写怎样防冲突？](A.md#a3) |
| [B 异步与调度](B.md) | [计算从哪一刻开始？](B.md#b1) | [丢掉 Future 会怎样？](B.md#b2) | [图重放要留下什么？](B.md#b3) |
| [C SIMT 线程](C.md) | [哪个线程能写第 i 项？](C.md#c1) | [切片怎样跨过 ABI？](C.md#c2) | [网格能覆盖整个输出吗？](C.md#c3) |
| [D 编译器与优化](D.md) | [设备函数从哪里来？](D.md#d1) | [内存何时能变成 SSA？](D.md#d2) | [哪些语义必须提前查？](D.md#d3) |
| [E cuTile 即时编译](E.md) | [一段代码由谁解释？](E.md#e1) | [形状和边界何时确定？](E.md#e2) | [命中缓存还要查什么？](E.md#e3) |
| [F CuTe 布局](F.md) | [坐标怎样变成地址？](F.md#f1) | [哪些线程搬哪些值？](F.md#f2) | [计算与搬运如何交错？](F.md#f3) |
| [G 指令与链接](G.md) | [这条指令在目标上可用吗？](G.md#g1) | [代码怎样进入驱动？](G.md#g2) | [两套编程模型怎样互调？](G.md#g3) |
| [H 验证与性能](H.md) | [怎样证明一个内核正确？](H.md#h1) | [测到的是哪一段时间？](H.md#h2) | [5070 上验证了什么？](H.md#h3) |

<details>
<summary>八条跨层阅读路线</summary>

## 八条跨层阅读路线

按理解问题所需的先后顺序组织。其中有构建阶段、运行阶段和反例之间的对照，箭头只表示建议阅读顺序。

**1025 项向量加法**　少发一块为什么没有报错？

[选择上下文](A.md#a13) → [复制三个数组](A.md#a24) → [准备网格](C.md#c32) → [核对长度](C.md#c33) → [打包六个槽](C.md#c22) → [生成编号](C.md#c12) → [尝试写入](C.md#c13) → [读回与哨兵](H.md#h31)

**取消 GPU 等待**　已入队的资源最后交给谁？

[调度](B.md#b11) → [首次轮询](B.md#b13) → [提交保活](B.md#b21) → [登记访问](A.md#a32) → [等待通知](B.md#b22) → [丢弃结果](B.md#b24) → [转交事件](B.md#b25) → [后台回收](A.md#a34)

**从 Rust 到模块**　一次构建怎样产出可装载的内核？

[展开宏](C.md#c21) → [搜索入口](D.md#d12) → [追踪实例](D.md#d14) → [翻译 MIR](D.md#d21) → [提升局部值](D.md#d23) → [降低与导出](D.md#d35) → [嵌入产物](G.md#g22) → [运行时装载](G.md#g23)

**cuTile 首次启动**　JIT 能复用什么，什么必须重算？

[保存程序](E.md#e11) → [计算对齐](E.md#e22) → [建特化键](E.md#e31) → [查询进程](E.md#e32) → [生成约束](E.md#e24) → [序列化](E.md#e33) → [查持久缓存](E.md#e34) → [装载与复核](E.md#e35)

**CuTe 三槽流水线**　同一块共享内存何时才可覆盖？

[算存储跨度](F.md#f12) → [分配线程](F.md#f21) → [查复制单元](F.md#f23) → [初始相位](F.md#f31) → [生产者搬运](F.md#f32) → [等待与计算](F.md#f33) → [消费者释放](F.md#f34) → [查完整协议](F.md#f35)

**跟踪 thread_idx_x**　如何从可读的 Rust 名字走到线程寄存器？

[对齐目录](G.md#g11) → [固定 ABI](G.md#g12) → [收集调用](D.md#d14) → [认出 i0001](G.md#g13) → [汇总指令](G.md#g15) → [选择目标](G.md#g14) → [拼出全局号](C.md#c12) → [取写权限](C.md#c13)

**Oxide 供 cuTile 调用**　跨模型的一次返回值落在何处？

[导出包装](G.md#g31) → [核对槽位](G.md#g32) → [选择供给方式](G.md#g34) → [恢复模块](E.md#e12) → [补写回槽](G.md#g33) → [解析外部实现](G.md#g35) → [装载与复核](E.md#e35)

**从图捕获到计时**　怎么分开准备时间与设备重放时间？

[捕获操作](B.md#b31) → [合并访问](B.md#b32) → [取输出句柄](B.md#b33) → [更新输入](B.md#b34) → [排好依赖](A.md#a35) → [回放再登记](B.md#b35) → [校验数值](H.md#h24) → [事件计时](H.md#h23)

</details>

<details>
<summary>各分图、实验与下载版本的用法</summary>

## 怎样读

- **本机探索**　离线包解压后用浏览器打开 [index.html](index.html)。如果单文件链接显示源码，请另存为 .html 或直接下载离线包。图、检索和已收录的讲解在本地运行。点固定行号或 GitHub 笔记链接时才需要网络。
- **为什么这两个包要接在一起**　打开[依赖地图](dependencies.md)，先看[四个工作区](workspaces.svg)和[完整关系矩阵](matrix.svg)。交互版可在 255 份解析结果中切换根、配置和查询终点。点任一直接关系可查声明与使用依据。[同名包和特性实验](cargo-lab.md)解释为何单看版本或清单会误判。
- **从字段反推设计**　[类型关系图](types.md)分成 8 组，沿 117 个类型与 183 条附有行号的关系，查明谁持有资源，谁在使用、转换和验证。试试在交互版底部选择“类型关系”，在 A 组点 Accesses 查看 32 种访问登记的实测。在 B 组点 SlotTable，可以切换负载，比较 CPU 注册吞吐的五轮中位数和最大值。
- **用反例检查直觉**　C 组点 BlockRequirement 切换 5 种块形状。D 组点导入器的 CollectedFunction 追踪参数在 LLVM 与 PTX 里的位置。E 组先点 TensorView 看地址偏移，再点 Validator 看 36 组输入为何共用同一缓存键，却有 15 组在提交前被拒绝。F 组点 CooperativeCopyPlan，把存储从 4×4 行主序切到线性，在 144 组实测中观察哪个字节最先不符合要求。
- **从链接结果反查原因**　在 G22 分别选择直链、普通归档和全取，G23 改变同名文件组合，G25 切换是否保留内核，G24 调整乘加开关。另从 G 组的 NvvmCompiler 看验证与编译为何可能给不同答案。[五组实验](../walk/link-lab.md)给出了主机产物、设备入口和实际回读结果。
- **定位一个输出**　打开[四元素窗口图](window.svg)，手算第 37 项来自哪条 lane，再对照[8,192 组布局与实机回读](../walk/window-lab.md)。交互版在“跨层路线”下可以切换 256 个位置。
- **跟踪一条跨库调用**　[互调图](tilelib.svg)对照 Rust 设备实现、静态打包、按需实例化和 cuTile Rust 内核。点 G3 进入交互版，逐轮重放 warp 求和与[同名库替换](swap.svg)，[核对 Windows 实测与代码](../walk/tilelib-lab.md)。
- **从 GPU 哈希表回读算法**　H13 可以重放同一键在 v2、v3 的槽位。将同起点的在先元素从 31 改成 32，试着解释一次删除后旧值为何还在。C34 在相同重复率下切换键的排列，C15 切换查询分工。[逐步回读与基准](../walk/hashmap-lab.md)包括全部复现程序。
- **检查调度实验本身**　打开 H14 或 H 组的 InjectionDecision。切换 32 个种子，在同一行与分行两种写法间来回，比较改写文本、SASS 写回数及实机读到的值。[对照实验和复现代码](../walk/schedule-lab.md)也记录了 11 份项目样例的范围检查。
- **运行时支撑层（第二轮）**　[支撑层补充图](runtime-support.md)把 cuda-core 资源主链之外的 9 个文件挂回 R1/R2 与 A 组：错误诊断、DType、页锁定内存、VMM 与多播、P2P、事件、嵌入产物、私有驱动垫片。
- **主机运行时（第三轮）**　[构建探测与异步调度](runtime-support.md#host-async)追到实际使用多播开关的测试，再用[同一条流的对照](../walk/checks.md#async-pool)解释为什么在选流回调内外查到的内存池可能不同。接着手算[三个参数占几槽](runtime-support.md#host-launch)和[一份视图有几片](runtime-support.md#host-predicates)。
- **比较设计**　[架构全景与阶段说明](system.md) 并排看 SIMT、CuTe 预览和 cuTile JIT。上半部沿一条路径向下，下半部列出按需使用的公共能力。点交互版底部的“架构全景”可以直接定位每层。
- **边读边改**　XMind 文件共 22 张画布，含问题总览、架构全景、八张分图、阅读路线、主要包、类型关系、工作区与包依赖、声明以外的协作、Oxide 与 cuTile 互调、四元素窗口、编译追踪、优化专题、决策实验、15 周学习计划和四周 28 天实战。展开主题的备注可以查看分析与出处。FreeMind 文件将这些内容合成一棵树。
- **直接在 GitHub 读**　下面每个问题都能跳到对应正文，不用运行程序。第一次建议从 C3 进入，再读 A3 和 B2，区分网格是否覆盖、谁还能写、资源何时能释放。

</details>

<details>
<summary>如何核对覆盖范围</summary>

## 如何核对覆盖范围

从一个具体问题走到机制、取舍和源码。八个方向下有 24 个问题、120 个设计决策和 76 条写明理由的横向联系。正文直接引用快照 [`b6464743a`](https://github.com/Waye/cuda-rust/tree/b6464743ab49bf4fc058e22fd180bc52c0556fcd) 中 203 个文件里的 564 个不同定义。

- 源码树保留快照中 5,617 个 Git 文件条目，以及解析得到的 37,151 个定义和声明。Rust 部分为 2,412 个文件、32,740 个函数体、326 个无体函数声明。其他条目包含宏、Lean、C/C++、LLVM 或其他语言。`mod` 路径、同目录约定等是导航线索，不能据此断言函数之间存在调用。
- 另外抽取了 4,713 个 Rust 类型和 trait 条目。方法候选按同包同名类型整理，不能等同于 rustc 的名字解析。10 份 Rust 文件在提取时有语法树警告，文件详情中有标记。
- 51 个主要包各有职责说明与 Cargo 清单。导图按问题分组，源码树同时保留文件路径。源码树的依赖列表按清单的本地路径整理。依赖地图再单列同名注册表包，并按构建入口和特性显示实际解析的图内关系。
- 有明确分析的是上面的设计问题、[此前的 903 条批注](../atlas/README.md)和[本轮逐段笔记](../walk/README.md)。部分定义同时出现在几类材料里，不能相加。未标注项提供位置和签名，不能算作逐行精读。自动生成的指令目录也不等同于设备实测。
- “为何如此”是根据代码约束、注释、负例与实验作出的解释。没有直接材料时，不将解释归于作者。可复查[本机的测试和限制](../walk/checks.md)以及[向量加法对照](../lab/evidence.md)。

</details>

[主机与设备编译边界](../atlas/architecture.md) · [主要包总表](../atlas/packages.md) · [实验入口](../lab/README.md)
