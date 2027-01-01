# CUDA Rust 假期实战 · 3 至 5 周

[15 周原课与时间预算](README.md) · [交互导图](../cuda-study/map/sprint.html) · [系统导图](../cuda-study/map/README.md) · [首次贡献](../contribution/README.md)

**今天只做第 1 天。** 从课程目录运行 `py -3 learn status`，保留已有进度。macOS 或 Linux 用 `python3` 替换 `py -3`。第 3 天自测过关再看 FP4，先独立写出反例，再对照候选补丁。

| 选择 | 读到哪里 | 每周 6 天，每天约 4 小时 |
|---|---|---|
| 3 周 | [基础](#s1) → [运行时](#s2) → [性能](#s3) | 72 小时，覆盖原 15 周重点，精读仍可回原课 |
| 4 周 · 推荐 | 以上加[上游贡献](#s4) | 96 小时，做出一份可复验的材料 |
| 5 周 | 再加[性能专项](#s5) | 120 小时，只选择一个专项，聚焦证据 |

每天 45 分钟阅读、90 分钟实现、75 分钟对照、30 分钟整理。每周第七天留空。第 18 天前遇到难题，先记下反例与缺少的知识。读懂参考实现、复现问题、提交改动和获得合并是四件不同的事。先完成一个小题，再考虑第二个。

<a id="s1"></a>

## 第 1 周 · 写对一个字节

原第 1–4 周 ＋ 第 05、09 课。主攻 #1503，先建立 CPU 参考。 **能独立写测试并解释失败原因。**

| 天 | 原课与问题 | 动手做 | 验收 |
|---|---|---|---|
| 01 | [原 1 周](README.md#week-01) · [#1503](#issue-1503) | **确认环境与现有进度**　从 rust-from-zero 运行 py -3 learn status。运行第 01 课，加一个负数例子。画出 Vec 的所有者和只读借用者。 | 能解释为什么一次正确输出仍不足以证明加法正确。 |
| 02 | [原 2 周](README.md#week-02) · [#1538](#issue-1538) | **让错误提前暴露**　读第 03、04 课，用 Result 返回错误。写出空输入、长度不同、同长度三个测试。 | 错误时输出缓冲区原样保留，能解释先检查再写的理由。 |
| 03 | [原 3 周](README.md#week-03) · [#1503](#issue-1503) | **独立通过切片自测**　完成 roadmap/week03.rs 的 add_into，运行 py -3 learn week03。把输出窗口向右移一个元素。 | 六个测试通过，窗口两侧哨兵值不变。 |
| 04 | [原 3 周](README.md#week-03) · [#1503](#issue-1503) | **拆解 FP4 存储**　加读第 05 课。手拆 0xC3，再用掩码和移位取低、高四位，最后读 dtype.rs。 | 低位是 3，高位是 12。能区分一个存储字节与两个逻辑值。 |
| 05 | [原 4 周](README.md#week-04) · [#1503](#issue-1503) | **设计一条能发现错误的测试**　枚举 0 到 255，用除法和取余独立计算参考。只在练习副本互换高低位，保留失败样例。 | 对称字节 0xAA 会漏检，0xC3 能暴露顺序错误。只测试往返可能漏掉成对错误。 |
| 06 | [原 4 周](README.md#week-04) · [#1503](#issue-1503) | **复盘补丁范围**　读第 09 课和 contribution/1503.patch，运行 py -3 learn upstream。手算 1025 个元素、每块 256 个线程的尾块。 | 留下补丁前后测试记录和一段范围说明。明确摘取测试与完整工作区测试的差别。 |

<a id="s2"></a>

## 第 2 周 · 追踪一次 GPU 提交

原第 5–9 周。复现 #1538，给 #1786、#1811 和 #107 画出调用路径。 **能解释何时可读、何时可回收。**

| 天 | 原课与问题 | 动手做 | 验收 |
|---|---|---|---|
| 07 | [原 5 周](README.md#week-05) · [#1538](#issue-1538) | **跟完向量加法**　标出输入、分配、启动、拷回、等待五个点。切换 255、256、257 个元素，预测启动块数。 | 每块 256 个线程时分别需要 1、1、2 块，能说明越界线程为何不写。 |
| 08 | [原 6 周](README.md#week-06) · [#1538](#issue-1538) | **把零流问题缩小**　读 StreamPoolRoundRobin::new 和 next_stream。列出 0、1、2 条流时的结果，先写期望再打开已有 PR。 | 0 应在构造时返回错误。1 一直取同一条，2 在单线程下交替。记录现有 PR 覆盖了哪种情况。 |
| 09 | [原 7 周](README.md#week-07) · [#1786](#issue-1786) | **画出取消后的时间线**　从提交前丢弃到已提交后取消，逐项跟踪 Future、GPU 工作和缓冲区租约。 | 画出任务 A 写、B 读、A 被取消的时间线，标明何时可安全复用存储。 |
| 10 | [原 7 周](README.md#week-07) · [#1786](#issue-1786) | **手算跟踪成本**　读 Accesses::register 和 AllocationLease 的 Drop。记录连续提交 N 次时活跃项数量，区分同流与跨流。 | 给出全表扫描下 1+…+(N−1) 的假设，列出一个可推翻它的测量。 |
| 11 | [原 8 周](README.md#week-08) · [#107](#issue-107) | **核对调用参数和图重放**　把切片拆成地址和元素数，对照 PTX 的 6 个参数槽。比较捕获后改输入内容与更换地址。 | 分别画出可复用条件和地址变化时的处理，不执行失效地址实验。 |
| 12 | [原 9 周](README.md#week-09) · [#1811](#issue-1811) | **分清两条编译路径**　画出 cuda-oxide 到 PTX 和 cuTile 到 Tile IR 的路线。标出首次编译、进程内命中、跨进程磁盘命中。 | 能解释磁盘已有产物时，前端仍可能做哪些工作。给出必须失效的一项输入。 |

<a id="s3"></a>

## 第 3 周 · 让优化结果可比较

原第 10–15 周。完成七题初筛，选出一项自己能证明的改动。 **能用同一条输入解释正确性和性能。**

| 天 | 原课与问题 | 动手做 | 验收 |
|---|---|---|---|
| 13 | [原 10 周](README.md#week-10) · [#1658](#issue-1658) | **稳定排序与路由**　用键 [2,0,2,1,0] 手算稳定排序，分别写出排序后的原下标和每个原元素的名次。 | 原下标顺序 [1,4,3,0,2]，逆映射 [3,0,4,2,1]。再测所有键相同。 |
| 14 | [原 11 周](README.md#week-11) · [#1517](#issue-1517) | **设计调优记录**　读 autotune.rs。选两种规模，把设备、形状、精度、布局与候选参数分列。画出命中、缺失和不匹配三条路径。 | 给出两条有效记录和一条错误设备记录，解释何时回退。 |
| 15 | [原 12 周](README.md#week-12) · [#1658](#issue-1658) | **从 tile 到多个块**　画 3 个线程块处理 8 块输出的方案。把重复键放在块边界，再做一次局部排序。 | 展示局部有序仍需跨块前缀计数的反例。区分稳定排序和仅分桶。 |
| 16 | [原 13 周](README.md#week-13) · [#107](#issue-107) | **建立浮点参考**　用分数 0、ln 2 和值 2、8 手算两段在线 softmax。写出最大值变化时旧分子和分母的缩放。 | 整体和分段结果都为 6。删掉一次缩放后能解释差异。 |
| 17 | [原 14 周](README.md#week-14) · [#107](#issue-107) | **检查重放前提**　沿第 14 周跟一次异步搬运、补零、寄存器重排。把完成通知、地址和有效长度标到图上。 | 列两项重放必须保持的条件，以及一项可变输入。指出图重放无法修复错误布局。 |
| 18 | [原 15 周](README.md#week-15) · [#107](#issue-107) | **封卷复盘与选题**　独立推演查询行 63、64、130 的可见块。查最新 issue 与关联 PR，选一条尚有价值的验证。 | 交一页笔记，含输入、预期、实际或待测、局限和一段英文问题草稿。3 周版到此结束。 |

<a id="s4"></a>

## 第 4 周 · 做完一次上游贡献练习

复用第 2、3、7、11 周。优先 #1503。已有等价测试时转 #1538 做边界复验。 **产出一份可供维护者判断的材料。**

| 天 | 原课与问题 | 动手做 | 验收 |
|---|---|---|---|
| 19 | [原 3 周](README.md#week-03) · [#1503](#issue-1503) | **核对最新上游**　重看 #1503、#1863 和最新类型定义。查同等测试，记录上游提交和分支。用独立工作目录，保留学习分支。 | 列出已覆盖行为与尚未覆盖行为。已等价覆盖就停止重复改动。 |
| 20 | [原 2 周](README.md#week-02) · [#1503](#issue-1503) | **缩小改动范围**　在独立副本先跑原始测试。将存储单位说明和 FP4 顺序测试作为一项，FP8 的额外断言单列。 | 写出一个原实现可能漏检的回归，注明是否只是防回归。 |
| 21 | [原 3 周](README.md#week-03) · [#1503](#issue-1503) | **完成测试对照**　在新鲜基线上先检查补丁适用性，再测原版、候选和仅练习副本中的故障版。 | 保留三份日志，解释新增测试为何能抓住故障。当前实现正确时不要声称修复了线上错误。 |
| 22 | [原 7 周](README.md#week-07) · [#1538](#issue-1538) | **核对边界与替代题**　主线继续检查 FP4 的全部字节。若主线重复，则在独立副本比较零流构造与正常轮转，核对 #1539。 | 记录最小输入、错误出现位置和未测范围，已有 PR 足够时只写验证结果。 |
| 23 | [原 11 周](README.md#week-11) · [#1503](#issue-1503) | **运行对应工作区检查**　在具备依赖的主机工作区核对 cargo test -p cuda-core --lib dtype:: 的实际测试数，检查格式和 diff。改为流题时使用 cuda-async 对应测试。 | 保存命令、工具链、通过数和阻塞项。若路径已迁移，先更新测试筛选条件。 |
| 24 | [原 11 周](README.md#week-11) · [#1503](#issue-1503) | **写一份可审阅草稿**　用英文写动机、最小例子、当前行为、期望、验证和范围。按最新贡献规则核对签署、签名与人工复核。 | 选一种交付物，补丁草稿、已有 PR 的复验说明或设计提案。能用中文讲清取舍。4 周版到此结束。 |

<a id="s5"></a>

## 第 5 周 · 选做一次性能专项

复用第 7–15 周。默认 #1786，也可选 #107、#1811、#1517 或 #1658。整周只做一个题。 **形成一份有对照、有边界的优化建议。**

| 天 | 原课与问题 | 动手做 | 验收 |
|---|---|---|---|
| 25 | [原 7 周](README.md#week-07) · 自选题 | **明确可证伪的假设**　默认比较同一个缓冲区上的未完成租约数量与提交时间。另选题时沿用对应任务卡。 | 只改变一个变量，先写出什么结果会推翻假设。 |
| 26 | [原 8 周](README.md#week-08) · 自选题 | **写最小复现**　准备 N 为 8、32、128、512 的提交序列，保持缓冲区大小和操作不变。先核对最终输出及完成顺序。 | 有固定输入、参考输出和一项异常场景。设备不可用时标记为 CPU 模拟。 |
| 27 | [原 9 周](README.md#week-09) · 自选题 | **分离准备与执行**　记录工作区提交、编译选项、设备、驱动和空闲显存。分开计首次编译、预热、主机提交与同步。 | 为所选题目定义计时起止点。不同进程的编译缓存实验单列。 |
| 28 | [原 11 周](README.md#week-11) · 自选题 | **成对测量**　同一输入按 AB、BA 交替，预热后先测 10 对。分开记录耗时、输出差异和峰值显存。 | 报告中位数、四分位范围和胜出对数。若波动大，增加样本并检查温度与频率。 |
| 29 | [原 12 周](README.md#week-12) · 自选题 | **挑战自己的结论**　改变一个边界条件。租约题换流或缓冲区，排序题换重复率，图题换有效长度，缓存题换编译选项。 | 给出改善不明显或方案失效的场景，说明是否值得增加复杂度。 |
| 30 | [原 15 周](README.md#week-15) · 自选题 | **写优化建议并做面试复盘**　画原路径与候选路径，报告正确性、收益和代价。用 3 分钟讲给面试官，再写下对 Foundry 的一个待验证假设。 | 交一份复现实验与建议。没有 GPU 结果就交测量设计，标明尚待执行。 |

## 七张上游任务卡

2027-01-01 核对。七个 issue 均处于开放状态，五个已有直接相关的开放 PR。#1503 另有关联重构，#107 的示例讨论也已有后续。源码链接固定到学习仓库的 `7002c6fae`。动手前重新看 issue、关联 PR 与上游主分支。方案已经覆盖时，优先找反例、复测或更换问题。

<a id="issue-1503"></a>

### [#1503 · FP4 打包与存储单位](https://github.com/NVIDIA/cuda-rust/issues/1503)

入门 · 首选补丁　·　相关重构，先确认定义位置 [#1863](https://github.com/NVIDIA/cuda-rust/pull/1863)

[原 1 周](README.md#week-01) · [原 2 周](README.md#week-02) · [原 3 周](README.md#week-03) · [原 4 周](README.md#week-04)　·　[dtype.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-core/src/dtype.rs)

- **先学**　切片、位运算、测试、逻辑值与存储元素。加读第 05、09 课。
- **复现**　读 DTypeId::size_in_bytes 与 packed_f4_pair_nibble_order_is_low_then_high。先算 0xC3，再验证全部 256 种字节的低位、高位和重组。
- **交付**　交一份说明和回归测试。仅覆盖 FP4 的一个子问题，布尔值合法性、外部内存和通用布局仍需另议。
- **留给 Foundry**　量化专家权重。按打包单元核算页大小，区分逻辑元素数与真实字节数。

<a id="issue-1538"></a>

### [#1538 · 零条流应在哪里报错](https://github.com/NVIDIA/cuda-rust/issues/1538)

入门 · 复验　·　已有零流校验 PR [#1539](https://github.com/NVIDIA/cuda-rust/pull/1539)

[原 2 周](README.md#week-02) · [原 5 周](README.md#week-05) · [原 6 周](README.md#week-06)　·　[scheduling_policies.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/scheduling_policies.rs) · [device_context.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/device_context.rs)

- **先学**　Result、构造函数、Arc 与轮转策略。
- **复现**　从 StreamPoolRoundRobin::new 追到 next_stream。比较 0、1、2 条流的构造与首次调用。把错误从取余时的 panic 提前到构造时返回 Err。
- **交付**　核对 PR 是否覆盖合法轮转及错误路径。先查当前分支真实文件布局，不照搬旧问题描述里的路径。
- **留给 Foundry**　异步调度。在请求入队前拒绝无可用执行流的配置，保留正常单流路径。

<a id="issue-1786"></a>

### [#1786 · 缓冲区租约与提交耗时](https://github.com/NVIDIA/cuda-rust/issues/1786)

进阶 · 推荐实验　·　已有索引和访问计数方案 [#1787](https://github.com/NVIDIA/cuda-rust/pull/1787)

[原 6 周](README.md#week-06) · [原 7 周](README.md#week-07) · [原 11 周](README.md#week-11)　·　[allocation.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-core/src/allocation.rs) · [device_operation.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/device_operation.rs)

- **先学**　所有权、Drop、未完成提交和跨流冲突。
- **复现**　比较基线与候选对固定缓冲区连续提交 N 次的主机开销。分开测总耗时、每次提交和最后同步。检查重复访问与提前取消。
- **交付**　画 N 与耗时曲线，验证优化未放过读写冲突。若只有 CPU 模拟，只报告跟踪成本，不推算 GPU 提速。
- **留给 Foundry**　KV Cache 生命周期。长解码反复借用同一页表，记录在途请求和最后读者，完成前禁止回收。

<a id="issue-107"></a>

### [#107 · CUDA Graph 捕获与重放](https://github.com/NVIDIA/cuda-rust/issues/107)

进阶 · 设计验证　·　相关示例 PR 已关闭，参考讨论 [#1731](https://github.com/NVIDIA/cuda-rust/pull/1731)

[原 5 周](README.md#week-05) · [原 6 周](README.md#week-06) · [原 7 周](README.md#week-07) · [原 8 周](README.md#week-08) · [原 13 周](README.md#week-13) · [原 14 周](README.md#week-14) · [原 15 周](README.md#week-15)　·　[cuda_graph.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/cuda_graph.rs) · [cuda_graph.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/tests/cuda_graph.rs)

- **先学**　流顺序、稳定地址、同步边界、静态容量与动态位置。
- **复现**　先读已有 CudaGraph 的 capture、update、launch。在相同流、地址、步数和输入下配对比较逐次提交与重放，另记捕获成本。
- **交付**　输出一致后报告每步开销及回本次数。仅当每次确有节省时，用捕获成本除以单次节省并向上取整。
- **留给 Foundry**　单步解码。按容量和设备复用图，区分固定地址、实时长度和需要回退的形状。

<a id="issue-1811"></a>

### [#1811 · 跨进程 JIT 命中](https://github.com/NVIDIA/cuda-rust/issues/1811)

进阶 · 启动优化　·　已有跳过前端的 PR [#1812](https://github.com/NVIDIA/cuda-rust/pull/1812)

[原 8 周](README.md#week-08) · [原 9 周](README.md#week-09) · [原 11 周](README.md#week-11)　·　[jit_cache.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-compiler/src/jit_cache.rs) · [jit_cache.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-compiler/tests/jit_cache.rs)

- **先学**　编译前端、特化参数、缓存键和失效规则。
- **复现**　分开测空目录冷启动、同进程热调用、新进程读已有缓存。分别改变源码、目标架构或编译选项，确认缓存失效。
- **交付**　记录首次可用时间、前端调用次数和错误命中反例。用独立临时缓存，保留原有缓存。
- **留给 Foundry**　模型冷启动。将进程启动至首次输出与稳定解码分开统计。

<a id="issue-1517"></a>

### [#1517 · 复用自动调优结果](https://github.com/NVIDIA/cuda-rust/issues/1517)

中级 · 示例复验　·　已有记录分派示例 PR [#1740](https://github.com/NVIDIA/cuda-rust/pull/1740)

[原 10 周](README.md#week-10) · [原 11 周](README.md#week-11) · [原 12 周](README.md#week-12)　·　[autotune.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-examples/examples/autotune.rs) · [jit_disk_cache.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-examples/examples/jit_disk_cache.rs)

- **先学**　布局、问题规模、候选配置、计时与错误回退。
- **复现**　对两种形状分别选胜者，在第二次运行读取记录。替换设备或布局，注入缺失与旧记录。验证不会静默套用错误参数。
- **交付**　对比复用和重新调优的准备时间、输出及稳定延迟。区分配置选择与已编译二进制缓存。
- **留给 Foundry**　FlexPrefill 与 TTT。按序列长度、头宽、块大小选择策略，给未知形状保留普通路径。

<a id="issue-1658"></a>

### [#1658 · 稳定排名与按键排序](https://github.com/NVIDIA/cuda-rust/issues/1658)

进阶 · 算子原型　·　已有 tile 级排名与排序 PR [#1814](https://github.com/NVIDIA/cuda-rust/pull/1814)

[原 4 周](README.md#week-04) · [原 10 周](README.md#week-10) · [原 11 周](README.md#week-11) · [原 12 周](README.md#week-12)　·　[reduce_scan_ops.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile/tests/reduce_scan_ops.rs) · [_tileir.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile/src/_tileir.rs)

- **先学**　尾块掩码、扫描、稳定性和逆映射。
- **复现**　先写 CPU 参考，再对照 PR。测试全相同键、逆序、尾块和跨块重复。检查每个输入槽恰好出现一次，同键保持原次序。
- **交付**　分别报告单块耗时与计入分桶、补齐、逆映射的完整路径。单卡结果不能说明多卡通信收益。
- **留给 Foundry**　Triton-distributed 路由。保留 token、专家和 top-k 槽号，稳定排序仅作为对照要求，另查上游实际排序契约。

## 从实验到建议

1. **首选 #1503。** 读[候选补丁](../contribution/1503.patch)和[第 9 课](../days/09/README.md)。在学习副本用 `py -3 learn upstream` 做练习。真要提交时，用最新上游为基线，在自己的 fork 单独开分支。检查改动范围和测试数，不把课程文件带进去。
2. **备选 #1538。** 若 #1503 上游已有同等测试，复验零流路径。对已有人处理的 issue，优先写可复用的验证记录。若想新增 API，先确认问题、使用场景、替代方案和维护成本，再提出 Feature Request。
3. **性能专项。** 固定版本、形状、精度、设备、输入和提交方式。先判结果对错，再看延迟。笔记本先用小缓冲区、单进程串行，观察可用显存并预留桌面余量。缺少 GPU 或工具链时记录待测项，CPU 模拟和设备实测分栏。
4. **提交以前。** 对照 [NVIDIA 贡献指南](https://github.com/NVIDIA/cuda-rust/blob/main/CONTRIBUTING.md) 复核真实改动、适用测试、DCO 与提交签名。先了解并核对所有辅助生成的代码。此计划不自动发帖或开 PR。

### 每次复现填一行

| 提交与环境 | 输入与预期 | 实际行为 | 唯一变量 | 结果与误差 | 尚未验证 |
|---|---|---|---|---|---|
| 版本、GPU、驱动 | 形状、精度、种子 | 日志或最小失败 | A 与 B 的差别 | 样本数、中位数、分位区间、显存 | 设备或规模限制 |

**英文提问示例**　I checked the packed FP4 representation in `DTypeId`. Would a focused test of all 256 byte patterns and a clarification of the storage unit be useful here? I would keep boolean validity and external memory out of scope.

### 完成后再转回 Foundry

- **Triton-distributed**　用 #1658 的稳定性对照验证路由和逆映射，再考虑专家预取与自适应补齐。单卡先量排序和数据移动，多卡单测通信。
- **In-Place-TTT**　把 #1786 的生命周期模型用于状态池与取消恢复。用 #1517 比较分块大小，记录额外显存、更新延迟和最终状态误差。
- **FlexPrefill**　将稀疏选块接入分页 KV。用 #107 验证固定容量与有效长度的重放条件，同时核对跨层前缀依赖和回答质量。
- **共同基准**　冻结原始 Python/Triton，先做算法优化，再比较等价的 cuda-oxide、cuTile 与混合运行时。分开记录首 token、每步解码、吞吐和峰值显存。对照[已有 Foundry 实验](https://github.com/Waye/foundry/blob/a5094dcfd304e4593943418685b079d73d69eabb/docs/research/inference-systems/cuda-rust/qwen.md)。本阶段只记问题，暂不改 Foundry。
