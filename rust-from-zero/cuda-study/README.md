# CUDA Rust 源码研读

沿一行 `c[i] = a[i] + b[i]`，从 Rust 的类型、借用和宏读到编译器、GPU 与异步运行时。笔记依据 [学习分支快照 b6464743](https://github.com/Waye/cuda-rust/tree/b6464743ab49bf4fc058e22fd180bc52c0556fcd)。引用固定到具体文件和行号，后续提交不改变这里解释的源码版本。

## 系统设计思维导图

**[下载完整离线包](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust-offline.zip)** · [单文件交互版](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/index.html) · [XMind 可编辑版](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/map/cuda-rust.xmind) · [全展开大图](map/full.svg) · [架构全景](map/system.md) · [关键类型与关系](map/types.md) · [主要包依赖图](map/dependencies.md) · [在 GitHub 按问题阅读](map/README.md)

[![CUDA Rust 的八个设计分支](map/overview.png)](map/README.md)

离线包解压后用浏览器打开 `index.html`。从一个问题下钻到设计取舍、反例和固定行号，或从“源码树”查包、目录和函数。要比较 SIMT、CuTe、cuTile 各自由谁编译、怎样装载，先点底部的“架构全景”。

在“依赖地图”选定一个起点和终点，比较默认、全特性及开发场景下的路径。可以点开[工作区图](map/workspaces.svg)、[声明矩阵](map/matrix.svg)或[包身份实验](map/cargo-lab.md)，了解为什么相同版本的两个包在编译器里有时不能互换类型。

从[一次跨库调用](walk/tilelib-lab.md)把两条编译链放到一起看。交互版的“跨层路线”下可打开[互调图](map/tilelib.svg)和[换库实验](map/swap.svg)。先预测在 128 个位置上执行组内求和会得到几个不同的和，再从用户函数读到五条机器指令。

在[四元素窗口](map/window.svg)里，输入恰好等于下标。输出位置 37 为什么可能得到 38、45 或 46？用[源码与回读实验](walk/window-lab.md)对照线程内反转、同组交换和两步串联。

第二轮的 9 个运行时支撑文件见[支撑层补充图](map/runtime-support.md)：错误与诊断、元素类型、页锁定主机内存、VMM 与多播、P2P、事件、嵌入产物和私有驱动垫片。

根工作区 5 个包的 45 个 Rust 实现文件现已读完，含构建脚本与辅助模块。第三轮从[多播探测与内存池](map/runtime-support.md#host-async)读到[启动参数的寿命](map/runtime-support.md#host-launch)和[主机能提前判断的条件](map/runtime-support.md#host-predicates)。用[同一条流的三次查询](walk/checks.md#async-pool)检查调度时机如何影响池选择。

## 按文件继续读

[逐段研读目录](walk/README.md) 以连续行号标出已读内容。当前收录 359 份文件，含 69 份 `lib.rs`。每个包入口还会链接到同包已研读的实现和测试。点击行号可以核查原文。

## 从什么问题开始

| 我想弄清楚 | 从这里读 |
| --- | --- |
| 为什么只少一个线程，memcheck 也会说没问题 | [九节实验讲义](lab/README.md) · [独立实验](lab/experiment.md) · [实机结果](lab/evidence.md) |
| 三个切片怎样变成六个内核参数 | [SIMT 与 ABI](atlas/simt.md) · [从 IR 到 PTX、SASS](lab/device.md) |
| Future 被丢弃以后谁持有显存 | [主机资源](atlas/host.md) · [逐个函数查阅](annotations/host.md) |
| 为什么同时存在 SIMT、cuTile 和 CuTe | [十二章系统设计](atlas/README.md) · [51 个主要包的分工](atlas/packages.md) |
| 哪些结论在 Windows RTX 5070 Laptop GPU 上验证过 | [选测范围和限制](atlas/method.md) · [1,440 项用例](atlas/tests.md) |

## 怎样判断一条结论的依据

- [原版研究](atlas/README.md) 包含 903 条人工整理的批注，对应 900 个不同 Rust 函数和一处宏定义。批注链接到相应源码，关注条件落在哪一层、少了它会怎样和这种选择的代价。
- 33,066 是快照中静态提取的 Rust 函数和声明总量。它包括测试、生成代码与无体声明，不能当作逐行精读数量。单个定义的批注也不能证明整个文件都读过。
- 实验是特定版本的样本。例子中看见的零错误不构成完整安全证明。性能方面的设计理由若未经基准验证，按待检验假设阅读。

学习笔记和独立实验属于社区自学材料。Git 版保存可直接核查的正文、批注、实验源码与证据，省去本机缓存和整份源码的重复副本。

[返回 Rust from Zero](../README.md)
