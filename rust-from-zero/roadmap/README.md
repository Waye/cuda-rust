# 15 周学习计划 · 从第一行 Rust 到读懂注意力内核

[课程首页](../README.md) · [第 1 天](../days/01/README.md) · [第 3 周自测](#week-03) · [源码笔记](../cuda-study/walk/README.md) · [系统导图](../cuda-study/map/README.md) · [可跳过的内容](#skip)

完整仓库中打开 [`rust-from-zero/index.html`](../index.html#roadmap)，选择「15 周学习计划」。可以改每周投入、选择目标和勾选已完成的周。GitHub 上直接沿下表和每周链接阅读。所有命令都在 `rust-from-zero` 目录运行，首次使用先按[课程环境说明](../README.md)准备。

先写好 `c[i] = a[i] + b[i]`。从第 1 周到第 9 周，始终追问谁能写第 `i` 项、它会不会漏算、什么时候能读回。到最后，再把一个数换成一块矩阵。

## 假期路线 · 四周 28 天

[打开交互导图](../cuda-study/map/sprint.html) · [逐日安排与 13 张任务卡](sprint.md) · [28 份 Rust 编程练习](practice/README.md)

每天预算 12 小时，含 2 小时休息和缓冲。第 1 周学 Rust 和共享运行时，第 2 周学 cuda-oxide，第 3 周学 CuTe，第 4 周学 cuTile、互调和上游贡献。原 15 周的学习记录继续保留。下表按关联知识点查题，具体先修条件见任务卡。

| 原课 | 四周实战安排 | 可进入的任务卡 |
|---|---|---|
| [第 1 周](#week-01) | [D01](sprint.md#day-01) | [#1503](sprint.md#issue-1503) |
| [第 2 周](#week-02) | [D02](sprint.md#day-02) | [#1503](sprint.md#issue-1503)、[#1538](sprint.md#issue-1538) |
| [第 3 周](#week-03) | [D03](sprint.md#day-03) | [#1503](sprint.md#issue-1503) |
| [第 4 周](#week-04) | [D08](sprint.md#day-08) | [#1503](sprint.md#issue-1503)、[#1658](sprint.md#issue-1658)、[#811](sprint.md#issue-811) |
| [第 5 周](#week-05) | [D08](sprint.md#day-08) | [#1538](sprint.md#issue-1538)、[#107](sprint.md#issue-107) |
| [第 6 周](#week-06) | [D04](sprint.md#day-04) | [#1538](sprint.md#issue-1538)、[#1786](sprint.md#issue-1786)、[#107](sprint.md#issue-107) |
| [第 7 周](#week-07) | [D05](sprint.md#day-05) · [D06](sprint.md#day-06) | [#1786](sprint.md#issue-1786)、[#107](sprint.md#issue-107)、[#2034](sprint.md#issue-2034) |
| [第 8 周](#week-08) | [D07](sprint.md#day-07) · [D09](sprint.md#day-09) | [#107](sprint.md#issue-107)、[#1811](sprint.md#issue-1811)、[#1977](sprint.md#issue-1977) |
| [第 9 周](#week-09) | [D10](sprint.md#day-10) · [D24](sprint.md#day-24) | [#1811](sprint.md#issue-1811)、[#1977](sprint.md#issue-1977)、[#2023](sprint.md#issue-2023) |
| [第 10 周](#week-10) | [D11](sprint.md#day-11) · [D15](sprint.md#day-15) · [D22](sprint.md#day-22) | [#1517](sprint.md#issue-1517)、[#1658](sprint.md#issue-1658)、[#811](sprint.md#issue-811)、[#2034](sprint.md#issue-2034)、[#2023](sprint.md#issue-2023) |
| [第 11 周](#week-11) | [D12](sprint.md#day-12) · [D13](sprint.md#day-13) · [D14](sprint.md#day-14) · [D25](sprint.md#day-25) | [#1786](sprint.md#issue-1786)、[#1811](sprint.md#issue-1811)、[#1517](sprint.md#issue-1517)、[#1658](sprint.md#issue-1658)、[#811](sprint.md#issue-811)、[#2034](sprint.md#issue-2034) |
| [第 12 周](#week-12) | [D16](sprint.md#day-16) · [D19](sprint.md#day-19) · [D23](sprint.md#day-23) | [#1517](sprint.md#issue-1517)、[#1658](sprint.md#issue-1658)、[#2023](sprint.md#issue-2023)、[#1337](sprint.md#issue-1337)、[#1914](sprint.md#issue-1914) |
| [第 13 周](#week-13) | [D20](sprint.md#day-20) · [D26](sprint.md#day-26) | [#107](sprint.md#issue-107)、[#1914](sprint.md#issue-1914) |
| [第 14 周](#week-14) | [D17](sprint.md#day-17) · [D18](sprint.md#day-18) | [#107](sprint.md#issue-107)、[#1337](sprint.md#issue-1337)、[#1914](sprint.md#issue-1914) |
| [第 15 周](#week-15) | [D21](sprint.md#day-21) · [D27](sprint.md#day-27) · [D28](sprint.md#day-28) | [#107](sprint.md#issue-107)、[#2034](sprint.md#issue-2034)、[#1337](sprint.md#issue-1337) |

## 今天先做 45 分钟

1. **10 分钟**　打开[第一课的起始代码](../days/01/starter.rs)。从 `main` 找到 `add`，在纸上写出两次打印的数量。
2. **15 分钟**　Windows 双击 `Start.cmd`，Mac 双击 `Start.command`，直接回车选第 1 天。按 `2` 运行，再按 `4` 测试。检查[三个测试](../days/01/tests.rs)，解释为什么算错了也有一个测试能通过。
3. **15 分钟**　按 `3` 编辑，只动 `TODO` 所在的表达式。保存后回菜单按 `4`，再按 `2`。目标是三个测试通过，依次打印 5 和 6。
4. **5 分钟**　遮住代码，凭记忆写一遍函数签名和函数体。把第二个输入换成负数，先预测再核对。

也可以在终端运行第 1 天的命令。改动 `days/01/starter.rs` 后再执行测试。`check` 只记录当前练习的通过情况，自己能解释结果、能改一个条件重算后再勾选本周。

| 操作 | Windows | macOS / Linux |
| --- | --- | --- |
| 运行 | `py -3 learn 01 demo` | `python3 learn 01 demo` |
| 测试 | `py -3 learn 01 check` | `python3 learn 01 check` |
| 十天进度 | `py -3 learn status` | `python3 learn status` |

## 时间预算

这份计划假设你会写基本循环、认识数组，第一次接触 Rust。每周按 5 小时排成 15 周，预计用 12–18 周完成，包含动手、复盘和出错后重做。这里的周数是学习预算，第一次配置大型 GPU 工具链、训练模型和开发编译器另计。如果编程本身也从零学，前 3 周可以拆成 5–6 周。

| 达到这个目标就可以停 | 累计时间 | 每周 5 小时 | 每周 8 小时 | 每周 10 小时 |
| --- | ---: | ---: | ---: | ---: |
| [能独立写出并测试切片加法](#week-03) | 12–18 小时 | 3–4 周 | 2–3 周 | 2 周 |
| [能从 CPU 跟完整个向量加法调用](#week-05) | 20–30 小时 | 4–6 周 | 3–4 周 | 2–3 周 |
| [能解释提交、等待和显存回收](#week-07) | 28–42 小时 | 6–9 周 | 4–6 周 | 3–5 周 |
| [能从 Rust 签名追到 PTX 入口](#week-09) | 36–54 小时 | 8–11 周 | 5–7 周 | 4–6 周 |
| [能读性能实验并辨别比较条件](#week-11) | 44–66 小时 | 9–14 周 | 6–9 周 | 5–7 周 |
| [能独立推演 CuTe 注意力的跨块计算](#week-15) | 60–90 小时 | 12–18 周 | 8–12 周 | 6–9 周 |

已经能独立写出切片加法，可以直接走[四道自测题](../cuda-study/README.md#learning-path)。[入门十天](../README.md)在这里选做 7 课，分散到相应的主题周。第 6–8 课同时算 GPU 概念练习，时间只计一次。每两周用实际花时修正一次。比如按计划 10 小时的内容实际花了 13 小时，先给接下来两周多留三成时间。

## 15 周安排

第 1–3 周学 Rust，第 4–9 周跟一次调用，第 10–15 周读布局与注意力。每周建议分四次，读课 1 小时、写代码 1.5 小时、改条件做对照 1.5 小时、合上笔记复盘 1 小时。勾选前要能换一个输入自己解释。读图时先回答当周的问题，再点一份源码笔记查证，能解释就停。

### 第 1–3 周　先能独立写一个 Rust 函数

- [ ] <a id="week-01"></a>**第 1 周**　[课 01 函数](../days/01/README.md) → [课 02 向量加法](../days/02/README.md)。理解 `let`、`mut`、返回值、`Vec`、`&[f32]`。把两个只读输入相加，自己补一个含负数的测试。能说出谁拥有新向量。　练习 [#1503](sprint.md#issue-1503)。
- [ ] <a id="week-02"></a>**第 2 周**　[课 03 原地修改](../days/03/README.md) → [课 04 长度错误](../days/04/README.md)。先用只读切片尝试写入，读懂第一条编译错误，再用 `&mut`。用 `match` 接住 `Result`。只交换两组不等长输入，两个方向都该拒绝。　练习 [#1503](sprint.md#issue-1503)、[#1538](sprint.md#issue-1538)。
- [ ] <a id="week-03"></a>**第 3 周**　打开 [week03.rs](week03.rs)。让调用者提供输出切片，长度不匹配时不能写入任何位置。先看函数签名自己写，再看测试。除了通过六项测试，还要解释为什么 `zip` 不能替你报告短输入，以及为什么只能改动借来的窗口。　练习 [#1503](sprint.md#issue-1503)。

**第 3 周自测**　只改 [`roadmap/week03.rs`](week03.rs) 中的 `add_into` 函数体，保留六项测试。在选天菜单输入 `w`，或者在终端运行下表中的命令。初次失败是预期结果。先猜能通过哪几项，最后再看[核对答案](#answers)。`&'static str` 这周只需理解为可以直接返回的固定错误文字。

| Windows | macOS / Linux |
| --- | --- |
| `py -3 learn week03` | `python3 learn week03` |

测试只需 CPU，临时编译产物会自动清理。第 3 周综合练习独立于[第 3 天借用练习](../days/03/README.md)。它不会替你标记十天课程的关卡。

### 第 4–5 周　把循环交给线程

- [ ] <a id="week-04"></a>**第 4 周**　[课 06 线程与边界](../days/06/README.md) → [C1 谁负责写](../cuda-study/map/C.md#c1) → [C3 覆盖](../cuda-study/map/C.md#c3)。先画 5 个元素、每块 4 个线程，再算 1,025 个元素、每块 256 个线程。用 `Option` 表示某个线程是否有任务。　练习 [#1503](sprint.md#issue-1503)、[#1658](sprint.md#issue-1658)、[#811](sprint.md#issue-811)。
- [ ] <a id="week-05"></a>**第 5 周**　[GPU 导读的第一节](../GPU.md) → [实验讲义第 01、04、05 节](../cuda-study/lab/README.md) → [H31 实测](../cuda-study/map/H.md#h31)。在 [vecadd 原例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L36-L90) 标出输入、启动、写回和读回。分两次改条件，第一次只缩短输入 b，第二次只减少一块。解释哪个检查能发现各自的错误。　练习 [#1538](sprint.md#issue-1538)、[#107](sprint.md#issue-107)。

先在 CPU 练习中改数字，接着看[设备返回的结果](../cuda-study/lab/evidence.md#memcheck)。若想实机验证，可按[实验说明](../cuda-study/lab/experiment.md)选 `bounds` 一项。CPU 模拟只核对下标和预期值。

### 第 6–7 周　理解所有权为什么对 GPU 重要

- [ ] <a id="week-06"></a>**第 6 周**　[课 08](../days/08/README.md) → [A2 显存归属](../cuda-study/map/A.md#a2) → [运行时的参数表](../cuda-study/map/runtime-support.md#host-launch)。画出任务 7 收到任务 6 通知时的状态。给主机参数表、输入显存、输出显存各画一条生命线。遇到 `Arc` 看谁共享所有权，遇到 `Drop` 看谁负责收尾。　练习 [#1538](sprint.md#issue-1538)、[#1786](sprint.md#issue-1786)、[#107](sprint.md#issue-107)。
- [ ] <a id="week-07"></a>**第 7 周**　[讲义第 07 节](../cuda-study/lab/README.md) → [B1 何时开始](../cuda-study/map/B.md#b1) → [B2 提交后取消](../cuda-study/map/B.md#b2)。对照[首次轮询](../cuda-study/walk/packages/cuda-async/39-device_future.rs.md)和[提交对象](../cuda-study/walk/packages/cuda-async/51-submission.rs.md)的开头。解释提交前丢弃和已经入队后丢弃的区别。普通 `vecadd` 直接走 `cuda-core`，这里单独比较 `cuda-async`。　练习 [#1786](sprint.md#issue-1786)、[#107](sprint.md#issue-107)、[#2034](sprint.md#issue-2034)。

### 第 8–9 周　从函数签名追到设备入口

- [ ] <a id="week-08"></a>**第 8 周**　[讲义第 03 节](../cuda-study/lab/README.md) → [C2 切片传参](../cuda-study/map/C.md#c2) → 编译追踪 [02 切片拆分](../cuda-study/map/compiler.md#step-02) 和 [07 主机打包](../cuda-study/map/compiler.md#step-07)。并排写下设备函数的 3 个形参、主机方法的 5 个显式实参和[这份 PTX 的 6 个槽](../cuda-study/lab/device.md#ptx)。标出元素个数和字节数。　练习 [#107](sprint.md#issue-107)、[#1811](sprint.md#issue-1811)、[#1977](sprint.md#issue-1977)。
- [ ] <a id="week-09"></a>**第 9 周**　[讲义第 06 节](../cuda-study/lab/README.md) → [全景 S2 到 S5](../cuda-study/map/system.md#s2) → 编译追踪 [01 设备分支](../cuda-study/map/compiler.md#step-01) 和 [05 后端选择](../cuda-study/map/compiler.md#step-05)。从一行加法画到实际 PTX，再画出主机何时装载它。说清宏、[导入器](../cuda-study/walk/packages/mir-importer/README.md)和[降低阶段](../cuda-study/walk/packages/mir-lower/README.md)各知道哪些信息。　练习 [#1811](sprint.md#issue-1811)、[#1977](sprint.md#issue-1977)、[#2023](sprint.md#issue-2023)。

**第一轮够用的 Rust 深度**　会读 `impl<T>`、`trait` 的约束和 `?`，能说清引用至少得活多久。碰到 `unsafe`，找出调用者必须保证的长度、别名或时序条件。会指出宏生成的入口即可。想做框架运行时或编译链导读，学到这里就有一条完整的线。

### 第 10–11 周　区分一块数据怎么切、怎么存、怎么测

- [ ] <a id="week-10"></a>**第 10 周**　回到[课 07 尾块](../days/07/README.md)，再看 [GPU 导读的 SAXPY](../GPU.md) 和 [F1 物理地址](../cuda-study/map/F.md#f1)。用 5 个数、宽度 4 画出两块。对同一张 2 × 3 矩阵分别取步幅 `(3,1)` 和 `(1,2)`，手算坐标 `(1,0)` 的偏移。cuTile 例子看如何切数据，CuTe 看线程和值如何映射。　练习 [#1517](sprint.md#issue-1517)、[#1658](sprint.md#issue-1658)、[#811](sprint.md#issue-811)、[#2034](sprint.md#issue-2034)、[#2023](sprint.md#issue-2023)。
- [ ] <a id="week-11"></a>**第 11 周**　[H2 计时](../cuda-study/map/H.md#h2) → 决策 [09 访存顺序](../cuda-study/map/decisions.md#step-09) → [10 共享内存](../cuda-study/map/decisions.md#step-10) → [02 配对复测](../cuda-study/map/decisions.md#step-02)。画出同一组线程访问的地址，写一个只改变布局的 A/B 计划。列出输入、正确性检查、预热、发射顺序和计时边界。能解释一次最快为什么不够。　练习 [#1786](sprint.md#issue-1786)、[#1811](sprint.md#issue-1811)、[#1517](sprint.md#issue-1517)、[#1658](sprint.md#issue-1658)、[#811](sprint.md#issue-811)、[#2034](sprint.md#issue-2034)。

### 第 12–15 周　用 CuTe 注意力验收

- [ ] <a id="week-12"></a>**第 12 周**　[优化 13 调度](../cuda-study/map/optimization.md#step-13) → [14 读 V 的布局](../cuda-study/map/optimization.md#step-14)。先画 3 个线程块处理 8 块输出的分工。再画同一份数据在两种读法下的坐标，区分改变读法和实际搬运。两篇各讲一种机制，不要求对应同一内核。　练习 [#1517](sprint.md#issue-1517)、[#1658](sprint.md#issue-1658)、[#2023](sprint.md#issue-2023)、[#1337](sprint.md#issue-1337)、[#1914](sprint.md#issue-1914)。
- [ ] <a id="week-13"></a>**第 13 周**　[优化 15 在线 softmax](../cuda-study/map/optimization.md#step-15)。先用纸笔做两个键的例子。分数为 `0` 和 `ln 2`，对应值为 `2` 和 `8`。先算整行结果，再每次只处理一个键。新最大值出现后，旧分母和旧加权和要同时改变。先做单路，再看笔记中双路各继承一半的原因。　练习 [#107](sprint.md#issue-107)、[#1914](sprint.md#issue-1914)。
- [ ] <a id="week-14"></a>**第 14 周**　[F2 线程分工](../cuda-study/map/F.md#f2) → 决策 [19 异步补零](../cuda-study/map/decisions.md#step-19) → [20 寄存器顺序](../cuda-study/map/decisions.md#step-20)。跟一个值从显存走到共享内存，再进入寄存器。预测漏做一次重排会让哪个乘数出错。　练习 [#107](sprint.md#issue-107)、[#1337](sprint.md#issue-1337)、[#1914](sprint.md#issue-1914)。
- [ ] <a id="week-15"></a>**第 15 周**　[F3 协作](../cuda-study/map/F.md#f3) → [决策 21 预填充](../cuda-study/map/decisions.md#step-21) → [独立实验](../cuda-study/walk/decision-lab.md#case-21)。用零起始行号 63、64、130，逐行画出可见的键块。标出哪时能覆盖旧 K 和 V，再看错误版本和 256、512、1024 三组计时。写一页复盘，分清源码时序、独立 GPU 实验和原版模型性能。　练习 [#107](sprint.md#issue-107)、[#2034](sprint.md#issue-2034)、[#1337](sprint.md#issue-1337)。

<a id="answers"></a>

<details>
<summary>做完后再展开，核对几个关键答案</summary>

- 第 3 周　`zip` 在较短的一边耗尽时就结束。先写再报错会留下部分修改。起始程序拒绝一切输入，所以初次运行已有 3 项测试通过。
- 第 5 周　1,025 项用 4 块时缺下标 1,024。用 5 块时有 255 个多余线程。越界检查无法发现无人写入的位置。把总数换成 1,024，4 块就恰好够。
- 第 7 周　任务 6 的通知不能完成任务 7。驱动取完主机参数后，临时指针表可以撤掉。设备分配要一直有效到最后一次使用结束。已提交的任务即使失去等待者，仍可由完成事件保留所需资源。
- 第 8 周　在这条 SIMT 调用路径上，每份切片用地址和元素个数两个槽。流和网格由驱动接口另收。1,024 个 `f32` 占 4,096 字节，长度槽中填 1,024。
- 第 10 周　两种布局的物理偏移分别是 3 和 1。末尾那块只有一个有效值。
- 第 12 周　按网格宽度 3 步进，三组任务依次为 `0,3,6`、`1,4,7`、`2,5`。
- 第 13 周　新分数使旧权重减半。新分母为 1.5，分子为 `2 × 0.5 + 8 = 9`，输出为 6。只缩放分母会得到错误的 `10 / 1.5`。
- 第 15 周　每块 64 个键，因果行 63、64、130 分别可见 64、65、131 个。行 64 先读块 1 的一个，再读块 0 的全部 64 个。若每轮都用对角块的局部掩码，将错误地只留下两个。单线程完成复制等待，还需确认整个线程块都读完将被覆盖的旧数据。

</details>

<a id="skip"></a>

## 这次可以跳过什么

| 先搁置 | 什么时候再打开 |
| --- | --- |
| 课 05 位打包、课 10 自建库项目 | 做低精度量化时回到 [05](../days/05/README.md)，再接[尺度实验 15](../cuda-study/walk/decision-lab.md#case-15)。要独立维护库时补 [10](../days/10/README.md)。Cargo 基本命令随用随学。 |
| 课 09 完整的上游补丁流程 | 准备提交第一个回归测试时读 [09](../days/09/README.md)。现在就保留“改一个输入，写一个能发现错误的测试”的习惯。 |
| 51 个包清单、生成绑定、全量测试、重复示例、几千行的编译器文件 | [逐段索引](../cuda-study/walk/README.md)当词典。只点与当前问题相关的符号，第一次读完开头和对应行段即可。 |
| 手写过程宏、复杂生命周期约束、手写 Future 执行器、虚拟内存和多播 | 真正需要改 API、所有权或分配器时，再按[运行时导图](../cuda-study/map/runtime-support.md)查相应分支。 |
| 编译优化细节、cuTile 缓存、MoE、多架构特化和完整大模型 | 偏编译器可选[局部槽](../cuda-study/map/compiler.md#step-03)与[循环展开](../cuda-study/map/optimization.md#step-06)。偏推理可选[缓存发布 11](../cuda-study/map/decisions.md#step-11)和[专家分组 18](../cuda-study/map/decisions.md#step-18)。先选一个方向。 |

## 读懂一篇，就留三行

- 我能预测的结果是 ______。
- 让这个解释失效的最小改动是 ______。
- 我用来核对的代码行、测试或设备结果是 ______。

[返回课程首页](../README.md) · [根据自测进入导图](../cuda-study/map/index.html#opt/start) · [按问题查笔记](../cuda-study/walk/README.md)

课程里的 `upstream` 是早期教学副本，源码研读以 `b6464743` 为准。第 15 周只要求能推演和判断证据。Windows 上已有的独立实验使用 NVRTC 编译的 CUDA C++ 对照，不能据此宣称实测了原版 CUTLASS 内核或完整模型。
