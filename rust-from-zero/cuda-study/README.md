# CUDA Rust 源码研读

[假期实战导图](map/sprint.html) · [13 个上游问题与每日验收](../roadmap/sprint.md) · [15 周原课](../roadmap/README.md)

从 `c[i] = a[i] + b[i]` 追一次内核调用。**先看谁生成设备代码，再看谁传参，最后看 GPU 跑完前谁持有显存。**

[零基础 15 周计划](../roadmap/README.md) · [按自测选起点](#learning-path) · [架构全景](map/system.md) · [编译追踪](map/compiler.md) · [优化专题](map/optimization.md) · [决策实验](map/decisions.md) · [按源码查重点](walk/README.md) · [按问题查导图](map/README.md) · [固定快照 b6464743](https://github.com/Waye/cuda-rust/tree/b6464743ab49bf4fc058e22fd180bc52c0556fcd)

| 先弄懂这四件事 | 关键判断 | 看哪里 |
| --- | --- | --- |
| Rust 怎样变成内核 | 主机和设备共用 Rust 前端。后端收集可达的设备函数，导入 MIR，再降低并导出。 | [从 Rust 到设备包](map/D.md#d1) · [导入器](walk/packages/mir-importer/README.md) |
| 三个切片为什么传六项 | 这条 SIMT 路径把每个切片拆成地址和长度，设备入口要按同样的次序还原。 | [切片的调用约定](map/C.md#c22) · [实际 PTX](lab/device.md) |
| 少一个输出为什么没报错 | 1,025 项只发 4 块、每块 256 个线程，最后一项根本没人写。检查越界时也要检查遗漏。 | [末项哨兵实验](map/H.md#h31) |
| 丢掉 Future 后谁负责 | 如果流仍忙，提交对象会把资源交给完成事件托管。取消等待的时刻与显存可以释放的时刻不同。 | [取消路径](map/B.md#b25) · [提交对象](walk/packages/cuda-async/51-submission.rs.md) |

**换一种编程模型**　[cuTile](map/E.md#e35) 按实际形状选择编译结果，命中缓存仍要验参。[CuTe](walk/packages/cute-layout/README.md) 先描述坐标、线程和物理地址的映射。

<a id="learning-path"></a>

## 先做一道题，再选起点

**第一次写 Rust**　先做[前四课和切片自测](../roadmap/README.md#week-01)。从[第 4 周](../roadmap/README.md#week-04)开始跟线程，再按[第 8–9 周](../roadmap/README.md#week-08)追编译，最后用[第 15 周](../roadmap/README.md#week-15)的注意力案例验收。

**已有 Rust 基础**　下表从能独立写出切片加法开始计时，每周按 5 小时估算。每关先自己写出答案，再点链接核对。能解释原因、还能改一个数字重算，就跳到下一关。完整的[十天练习](../README.md)另有约 15 至 25 小时的安排，想先读内核可以选做第 2、3、6、7、8 天。

| 目标 | 先独立回答 | 卡住时看这里 |
| --- | --- | --- |
| 第 2–3 周，跟完一次调用 | 1,025 个元素，每块 256 个线程。只发 4 块会发生什么？发 5 块又要防什么？ | [切片传参](map/compiler.md#step-02) → [线程覆盖](lab/experiment.md) |
| 第 3–4 周，分清异步资源的寿命 | 启动函数返回后，主机上的参数指针表和 GPU 正在读取的分配，哪个可以先回收？丢弃 Future 会怎样？ | [参数与分配](map/runtime-support.md#host-launch) → [取消路径](map/B.md#b25) |
| 第 4–6 周，独立追一次编译 | A 声明外部函数，B 提供实现。去掉 B 后仍能生成 PTX，能否直接交付 cubin？怎样检查真正的内核入口？ | [后端选择](map/compiler.md#step-05) → [双模块实测](walk/checks.md#two-modules) |
| 第 8–12 周，解释并核对一个 CuTe 优化 | 一行分两批计算，第二批最大值升高。旧分母、旧输出和前一批存储分别要怎样处理？ | [常驻调度](map/optimization.md#step-13) → [V 的布局](map/optimization.md#step-14) → [在线 softmax](map/optimization.md#step-15) |

<details>
<summary>展开核对答案和一个变化题</summary>

1. 4 块只覆盖下标 0 至 1,023。第 5 块有 255 个多余线程，应在读写前排除。把长度改成 1,024，重新计算所需块数。
2. 驱动取完参数后，主机指针表可以先释放。设备分配要活到最后一次使用完成。这里的异步提交在等待者消失后仍可由完成事件托管资源。试着画出等待者先消失时的时间线。
3. 本轮实验中，PTX 仍能携带未解析的外部函数，直接生成 cubin 会失败。补上 B 后，核对入口表，再用一次写回确认结果。试着把辅助函数也列为预期内核。
4. 旧分子和分母都要换到新的指数尺度。两路累加时旧分母各占一半。还要确认原分数已读完、旧概率已用完，才能覆盖重叠区域。把第二批分数改成与第一批相同，判断哪一个缩放系数仍要保留。

</details>

**最后一关**　能手算因果查询第 64 行了，就用[异步补零](map/decisions.md#step-19) → [寄存器顺序](map/decisions.md#step-20) → [预填充循环](map/decisions.md#step-21)检查自己的推导。试着说出哪次屏障后可以改写 K，再用[两个错误版本](walk/decision-lab.md#case-21)核对。对其他方向感兴趣，可以[按问题选三篇](map/decisions.md)。

## 系统设计思维导图

[![点击查看三条编译路径如何共享主机运行时](map/system.svg)](map/system.md)

**[下载完整离线包](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust-offline.zip)** · [单文件交互版](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/index.html) · [XMind 可编辑版](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust.xmind) · [全展开大图](map/full.svg) · [架构全景](map/system.md) · [关键类型与关系](map/types.md) · [主要包依赖图](map/dependencies.md) · [在 GitHub 按问题阅读](map/README.md)

离线包解压后打开 `index.html`。想跟一次完整调用，选“跨层路线”。想查某个函数，选“源码树”。

**换个条件，先预测结果**　[决策实验](map/decisions.md)把一条 Rust 声明追到下游产物，配上正反例。打开[独立实验](walk/decision-lab.md)核对哪些行为在设备上复现过。

## 按文件继续读

[重点与完整索引](walk/README.md) 收录 361 份逐段笔记。另有 282 份选读，含[决策实验](map/decisions.md)的 123 份、[编译追踪](map/compiler.md)的 39 份、[优化专题](map/optimization.md)的 115 份及主机与 cuTile 的 5 份。51 个主包入口与篇幅较长的笔记先给结论，展开可查原文与定义。[运行时支撑图](map/runtime-support.md)串起根工作区 5 个包的 45 份实现。

<details>
<summary>更多实验、包依赖与原始讲义</summary>

## 从什么问题开始

| 我想弄清楚 | 从这里读 |
| --- | --- |
| 为什么只少一个线程，memcheck 也会说没问题 | [九节实验讲义](lab/README.md) · [独立实验](lab/experiment.md) · [实机结果](lab/evidence.md) |
| 三个切片怎样变成六个内核参数 | [SIMT 与 ABI](atlas/simt.md) · [从 IR 到 PTX、SASS](lab/device.md) |
| Future 被丢弃以后谁持有显存 | [主机资源](atlas/host.md) · [逐个函数查阅](annotations/host.md) |
| 为什么同时存在 SIMT、cuTile 和 CuTe | [十二章系统设计](atlas/README.md) · [51 个主要包的分工](atlas/packages.md) |
| 哪些结论在 Windows RTX 5070 Laptop GPU 上验证过 | [选测范围和限制](atlas/method.md) · [1,440 项用例](atlas/tests.md) |

在“依赖地图”选定一个起点和终点，比较默认、全特性及开发场景下的路径。可以点开[工作区图](map/workspaces.svg)、[声明矩阵](map/matrix.svg)或[包身份实验](map/cargo-lab.md)，了解为什么相同版本的两个包在编译器里有时不能互换类型。

从[一次跨库调用](walk/tilelib-lab.md)把两条编译链放到一起看。交互版的“跨层路线”下可打开[互调图](map/tilelib.svg)和[换库实验](map/swap.svg)。先预测在 128 个位置上执行组内求和会得到几个不同的和，再从用户函数读到五条机器指令。

在[四元素窗口](map/window.svg)里，输入恰好等于下标。输出位置 37 为什么可能得到 38、45 或 46？用[源码与回读实验](walk/window-lab.md)对照线程内反转、同组交换和两步串联。

</details>

<details>
<summary>覆盖范围与证据的读法</summary>

## 怎样判断一条结论的依据

- [原版研究](atlas/README.md) 包含 903 条人工整理的批注，对应 900 个不同 Rust 函数和一处宏定义。批注链接到相应源码，关注条件落在哪一层、少了它会怎样和这种选择的代价。
- 33,066 是快照中静态提取的 Rust 函数和声明总量。它包括测试、生成代码与无体声明，不能当作逐行精读数量。单个定义的批注也不能证明整个文件都读过。
- 实验是特定版本的样本。例子中看见的零错误不构成完整安全证明。性能方面的设计理由若未经基准验证，按待检验假设阅读。

学习笔记和独立实验属于社区自学材料。Git 版保存可直接核查的正文、批注、实验源码与证据，省去本机缓存和整份源码的重复副本。

</details>

[返回 Rust from Zero](../README.md)
