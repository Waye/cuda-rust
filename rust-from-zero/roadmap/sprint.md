# CUDA Rust 四周实战 · 28 天

[交互日历和分支导图](../cuda-study/map/sprint.html) · [15 周原课](README.md) · [习题与运行方法](practice/README.md) · [上游任务卡](#cards) · [实验记录模板](#report)

**每天 12 小时是可用时间上限。** 每天分配 2 小时读源码、4 小时独立写 Rust、2 小时做对照、1 小时定位错误、1 小时复盘，另留 2 小时吃饭、走动或补进度。四周共 336 小时预算，其中 280 小时计划学习。每周第 7 天以集成、演示和补缺为主。先完成当天的正确性测试，再做设备实验。卡住时把失败输入和已排除的原因记下来。

**第一天从这里开始。** 在仓库的 `rust-from-zero` 目录打开终端，运行 `py -3 roadmap/practice/run.py 01 --check`，打开 [day01.rs](practice/day01.rs)，自己替换 `todo!()`，再去掉 `--check` 运行。下面每个单元都附两项测试，每天至少再写一个。手写小工程与设备扩展占主要编程时间。没有工具链时也能先做纸面推演与源码阅读。

| 周 | 入口 | 本周交付 | 对应问题 |
|---|---|---|---|
| 1 | [Rust 与共享运行时](#s1) | 实现小型缓冲区状态机，能用完成事件解释回收时机。 | [#1503](#issue-1503) · [#1538](#issue-1538) · [#1786](#issue-1786) · [#107](#issue-107) |
| 2 | [cuda-oxide · SIMT](#s2) | 交付一个两阶段归约原型，能从 Rust 签名追到 PTX 和主机参数槽。 | [#811](#issue-811) · [#1977](#issue-1977) · [#2034](#issue-2034) |
| 3 | [CuTe Rust](#s3) | 交付坐标验证器、片段来源图、跨块注意力参考和失败输入。 | [#2023](#issue-2023) · [#1337](#issue-1337) · [#1914](#issue-1914) |
| 4 | [cuTile 与上游贡献](#s4) | 交付一个同条件对照、一个可复现工程和一份待复核的上游草案。 | [#1517](#issue-1517) · [#1658](#issue-1658) · [#1811](#issue-1811) · [#811](#issue-811) · [#107](#issue-107) · [#2034](#issue-2034) |

**四条路线分开学。** 共享运行时管理设备资源。cuda-oxide 直接组织线程和 Warp。CuTe 位于 `cuda-oxide/cute-rs-preview`，重点是布局与矩阵指令。cuTile 位于 `cutile-rs`，把张量分块交给编译器。第 26 天再把 cuda-oxide 与 cuTile 串起来。

## 每天怎样用满编程时段

| 时段 | 任务 | 当天证据 |
|---|---|---|
| 08:30–10:30 | 对着两个文件追一个调用，先预测再读研读笔记 | 入口、形状、谁写、何时释放 |
| 10:30–12:30 | 独立实现当天函数，先跑给定测试 | 一份可执行代码 |
| 12:30–14:00 | 午饭和休息 | 留白 |
| 14:00–16:00 | 扩展到可运行小例子，另写独立参考与反例 | 至少一条新增测试 |
| 16:00–18:00 | 只改一个条件，复用旧实验或做新对照 | 原始日志和版本信息 |
| 18:00–18:30 | 休息 | 留白 |
| 18:30–19:30 | 定位一个失败或解释波动 | 最小反例与排除过程 |
| 19:30–20:30 | 合上笔记讲解，记录明天的第一个问题 | 一页以内的复盘 |

**版本说明**　[研读快照 b6464743](https://github.com/Waye/cuda-rust/tree/b6464743ab49bf4fc058e22fd180bc52c0556fcd)保留原行号。下方文件按当前学习仓库核对，核心源码可在 [7002c6fae](https://github.com/Waye/cuda-rust/tree/7002c6fae2b8aaa910e1cca3a21aa560219d343a) 查看。比较新旧实现前先记版本。旧日志只作复验依据。GPU 命令、串行运行与回退方法见[实验手册](practice/README.md)。

<a id="s1"></a>

## 第 1 周 · Rust 与共享运行时

借用、流与图。实现小型缓冲区状态机，能用完成事件解释回收时机。

[D01](#day-01) · [D02](#day-02) · [D03](#day-03) · [D04](#day-04) · [D05](#day-05) · [D06](#day-06) · [D07](#day-07)

<a id="day-01"></a>

### D01　从 Vec 到设备切片

[原第 1 周](README.md#week-01) · [研读 / 实验](../GPU.md) · [练习 day01.rs](practice/day01.rs) · [任务卡 #1503](#issue-1503)

1. **读代码**　[starter.rs](../days/01/starter.rs) → [device_buffer.rs](../../cuda-core/src/device_buffer.rs)。读 add 和 DeviceBuffer 的 from_host、to_host_vec。画出主机 Vec、借用切片与设备副本的三个存活区间。
2. **动手写**　写 shifted，输入 &[i32] 和偏移量，返回新 Vec。输入与结果都要能在调用后独立使用。 接口为 `shifted(x: &[i32], k: i32) -> Vec<i32>`。
3. **做实验**　先运行 py -3 learn status，再完成第 01 课。分别以空切片、负数和单元素输入调用。改成按值传入 Vec，保留一次编译器报错并说明原因。
4. **验收**　画清谁拥有输出。加一条原输入保持不变的测试。

<a id="day-02"></a>

### D02　先校验再写入

[原第 2 周](README.md#week-02) · [研读 / 实验](../days/04/README.md) · [练习 day02.rs](practice/day02.rs) · [任务卡 #1538](#issue-1538)

1. **读代码**　[week03.rs](../roadmap/week03.rs) → [scheduling_policies.rs](../../cuda-async/src/scheduling_policies.rs)。从 add_into 的错误分支追到 StreamPoolRoundRobin::new 和 next_stream。比较构造时拒绝无效输入与延迟到首次使用的代价。
2. **动手写**　写 fill_ids，只在流数大于零时按轮转顺序写入调用者给出的窗口，失败返回 Err，窗口外保持不变。 接口为 `fill_ids(dst: &mut [usize], streams: usize) -> Result<(), &'static str>`。
3. **做实验**　运行 py -3 learn week03。手工构造 0、1、2 条流的期望序列。对照 #1539，查清零流错误发生在哪一步。
4. **验收**　保存失败前后缓冲区。说明借用、可变借用、Result 三者各自保证什么。

<a id="day-03"></a>

### D03　穷举 FP4 打包顺序

[原第 3 周](README.md#week-03) · [研读 / 实验](../days/09/README.md) · [练习 day03.rs](practice/day03.rs) · [任务卡 #1503](#issue-1503)

1. **读代码**　[dtype.rs](../../cuda-core/src/dtype.rs) → [1503.patch](../contribution/1503.patch)。跟 DTypeId::size_in_bytes、from_nibbles 和 high、low，解释一个物理字节为何能装下两个逻辑值。先遮住补丁。
2. **动手写**　写 unpack，按低位、高位返回两个 4 位整数。用位运算实现，用除法和取余构造独立参考。 接口为 `unpack(b:u8)->(u8,u8)`。
3. **做实验**　在练习副本互换低高位。对照 0xAA 和 0x42，执行 py -3 learn upstream。核对 256 项测试、原 6 个测试与故障版的差异。
4. **验收**　交一个最小反例，说明只验证往返可能遗漏成对错误。区分 FP4 子问题与布尔值策略。

<a id="day-04"></a>

### D04　追踪借用与释放

[原第 6 周](README.md#week-06) · [研读 / 实验](../cuda-study/map/A.md#a2) · [练习 day04.rs](practice/day04.rs) · [任务卡 #1786](#issue-1786)

1. **读代码**　[allocation.rs](../../cuda-core/src/allocation.rs) → [completion.rs](../../cuda-core/src/completion.rs)。阅读 Accesses::register、AllocationLease::drop 和 retain_until_complete，标出最后一个读者及完成事件。
2. **动手写**　写 can_reuse，只有所有待等事件都完成且没有活跃写者才返回 true。空事件表表示无需等待。 接口为 `can_reuse(events:&[bool],writer:bool)->bool`。
3. **做实验**　用纸片模拟 A 写、B 读、C 复用。只移动 B 的完成时间，比较提前归还与延后归还。列出真实驱动仍需检查的错误状态。
4. **验收**　给出一次错误复用时间线，指出简化布尔模型遗漏的跨流顺序。

<a id="day-05"></a>

### D05　取消等待之后谁持有内存

[原第 7 周](README.md#week-07) · [研读 / 实验](../cuda-study/map/B.md#b25) · [练习 day05.rs](practice/day05.rs) · [任务卡 #1786](#issue-1786)

1. **读代码**　[submission.rs](../../cuda-async/src/submission.rs) → [device_future.rs](../../cuda-async/src/device_future.rs)。从 Future 首次 poll 读到 Submission::drop，比较流空闲、忙和出错三条路径。看事件托管保存了哪些对象。
2. **动手写**　写 lease，返回未提交、等待设备、可回收三种状态。前两个布尔量分别表示已提交和已完成。 接口为 `lease(submitted:bool,done:bool)->&'static str`。
3. **做实验**　列出未提交就丢弃、提交后取消、完成后释放三种顺序。扩展枚举加入 Faulted，比较真实 Drop 的处置。
4. **验收**　提交日志与所有权图。解释取消等待与设备完成之间的间隔。

<a id="day-06"></a>

### D06　给租约跟踪做最小基准

[原第 7 周](README.md#week-07) · [研读 / 实验](../cuda-study/map/H.md#h2) · [练习 day06.rs](practice/day06.rs) · [任务卡 #1786](#issue-1786)

1. **读代码**　[allocation.rs](../../cuda-core/src/allocation.rs) → [device_operation.rs](../../cuda-async/src/device_operation.rs)。检查 register 的短路条件与 drop 的查找。先写下何时会扫描所有在途访问，何时会提前退出。
2. **动手写**　用遍历计数模拟同一缓冲区连续注册 N 次、每次完整检查旧条目的最坏情况。返回累计比较次数。 接口为 `comparisons(n:usize)->usize`。
3. **做实验**　对 N=8、32、128、512 比较扫描表与按流计数的实现。另加跨流读写冲突，先核对两版决定一致。记录 CPU 比较次数，设备启动耗时另测。
4. **验收**　验证 512 次完整扫描共 130816 次比较，写出与 #1787 的差异及假设的失效场景。

<a id="day-07"></a>

### D07　第一周验收 · 固定地址重放

[原第 8 周](README.md#week-08) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-14) · [练习 day07.rs](practice/day07.rs) · [任务卡 #107](#issue-107)

1. **读代码**　[cuda_graph.rs](../../cuda-async/src/cuda_graph.rs) → [cuda_graph.rs](../../cuda-async/tests/cuda_graph.rs)。读 CudaGraph::capture、update、launch、take_output，区分地址不变但内容变化与换缓冲区。
2. **动手写**　写 replayable，在不更新图节点的保守模型中，只有地址相同且有效长度不超过容量时允许重放。 接口为 `replayable(old:usize,new:usize,len:usize,cap:usize)->bool`。
3. **做实验**　复盘原图重放实验。在同一缓冲区更新数值，检查重放输出。设备不可用时用地址编号模拟。另算捕获成本 300 μs、每步节约 6 μs 的持平点。
4. **验收**　提交一页说明，画出参数槽、缓冲区、事件的寿命。50 次持平，超过 50 次才有净节省。

<a id="s2"></a>

## 第 2 周 · cuda-oxide · SIMT

线程、Warp 与 PTX。交付一个两阶段归约原型，能从 Rust 签名追到 PTX 和主机参数槽。

[D08](#day-08) · [D09](#day-09) · [D10](#day-10) · [D11](#day-11) · [D12](#day-12) · [D13](#day-13) · [D14](#day-14)

<a id="day-08"></a>

### D08　一个线程负责哪个元素

[原第 4 周](README.md#week-04) · [研读 / 实验](../cuda-study/map/C.md#c1) · [练习 day08.rs](practice/day08.rs) · [任务卡 #811](#issue-811)

1. **读代码**　[main.rs](../../cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs) → [experiment.md](../cuda-study/lab/experiment.md)。配合原第 5 周的设备调用练习。跟 vecadd 的 thread::index_1d、DisjointSlice::get_mut 和 LaunchConfig，找出谁负责保证两个只读输入足够长。
2. **动手写**　写 grid，返回覆盖 n 个元素所需的块数。块宽 0 返回 None。避免上取整时加法溢出。 接口为 `grid(n:usize,b:usize)->Option<usize>`。
3. **做实验**　把 vecadd 改写为带掩码的向量加法，先在 CPU 上模拟 255、256、257、1025 项。用哨兵查漏写。可用 GPU 时按边界讲义只跑合法输入。
4. **验收**　说明为什么 1025 项发 4 块、每块 256 个线程会漏掉最后一项，越界检查却可能通过。

<a id="day-09"></a>

### D09　从三个切片追到六个参数槽

[原第 8 周](README.md#week-08) · [研读 / 实验](../cuda-study/map/compiler.md#step-02) · [练习 day09.rs](practice/day09.rs) · [任务卡 #1977](#issue-1977)

1. **读代码**　[main.rs](../../cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs) → [launch.rs](../../cuda-async/src/launch.rs)。只跟三个切片。比较设备签名、主机传参、PTX 入口，再读编译追踪 07 的参数打包。
2. **动手写**　把三个模拟地址、元素数元组平铺为 6 个槽，顺序为地址、长度。数字只作标记，不解引用。 接口为 `pack(args:[(u64,u64);3])->[u64;6]`。
3. **做实验**　在 device.md 的 PTX 里数参数，对比地址、元素数和字节数。把 1024 项 f32 的长度错写成 4096，在 CPU 断言里拦住。
4. **验收**　交 Rust → 主机打包 → PTX 对照表。标明此布局适用的签名和目标。

<a id="day-10"></a>

### D10　追踪 LLVM 导出和平台差异

[原第 9 周](README.md#week-09) · [研读 / 实验](../cuda-study/map/compiler.md#step-05) · [练习 day10.rs](practice/day10.rs) · [任务卡 #1977](#issue-1977)

1. **读代码**　[debug_info.rs](../../cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs) → [device_externs.rs](../../cuda-oxide/crates/llvm-export/tests/export_test/device_externs.rs)。定位调用 llvm-as 的 Command，检查输出目标和退出码。对照 LLVM、PTX、SASS 各自负责的事。
2. **动手写**　为向外部工具传递的空输出文件名写平台选择函数，分别用 Windows 与 Unix 测试。 接口为 `null_target(windows:bool)->&'static str`。
3. **做实验**　用最小 LLVM 输入单独检查输出路径，再引入一份语法有误的 IR。对照 #1978，确认不会把缺工具或非法 IR 误认为通过。
4. **验收**　记录工具版本、路径、退出码、标准错误。没有 llvm-as 时只提交选择逻辑与待测步骤。

<a id="day-11"></a>

### D11　手写 Warp 蝶形归约

[原第 10 周](README.md#week-10) · [研读 / 实验](../cuda-study/walk/tilelib-lab.md) · [练习 day11.rs](practice/day11.rs) · [任务卡 #811](#issue-811)

1. **读代码**　[cooperative_groups.rs](../../cuda-oxide/crates/cuda-device/src/cooperative_groups.rs) → [main.rs](../../cuda-oxide/examples/safe_warp_reduce/src/main.rs)。读 warp_reduce 和 warp_reduce_sum。逐轮画 lane 5 与哪个 lane 交换，以及本轮读到的值属于哪个快照。
2. **动手写**　模拟非空、长度为 2 的幂且不超过 32 的整数 Warp，对每个 lane 返回归约和。非法长度返回 None。每轮用旧数组读、新数组写。 接口为 `butterfly(x:&[u32])->Option<Vec<u32>>`。
3. **做实验**　从 4 个 lane 扩大到 32 个。与顺序求和对照，刻意原地逐项覆盖制造反例。把输入 0 到 127 分成四个 Warp。
4. **验收**　给出 496、1520、2544、3568 四个期望值，解释全 Warp 与子组路径为何不能无条件共用。

<a id="day-12"></a>

### D12　整数归约的指令选择

[原第 11 周](README.md#week-11) · [研读 / 实验](../cuda-study/map/decisions.md#step-06) · [练习 day12.rs](practice/day12.rs) · [任务卡 #811](#issue-811)

1. **读代码**　[cooperative_groups.rs](../../cuda-oxide/crates/cuda-device/src/cooperative_groups.rs) → [warp.rs](../../cuda-oxide/crates/cuda-device/src/warp.rs)。比较 warp_reduce 的 shuffle 路径与 redux_sync_add 的签名、数据类型和参与掩码。检查目标架构的支持条件。
2. **动手写**　写一个保守的候选选择器。练习里仅当目标已确认支持、32 个 lane 全部有效且是 u32 加法时选专用路径。 接口为 `native(supported:bool,mask:u32,u32_sum:bool)->bool`。
3. **做实验**　写出两版整数归约原型。编译条件具备时检查 PTX 与 SASS，预热后成对计时。记录寄存器与本地内存。保留半 Warp 和 f32 回退。
4. **验收**　给出正确性和计时两张表。不要把 u32 的结果直接套在 Qwen 的浮点注意力上。

<a id="day-13"></a>

### D13　给 f64 设计归约与扫描测试

[原第 11 周](README.md#week-11) · [研读 / 实验](../cuda-study/map/compiler.md#step-01) · [练习 day13.rs](practice/day13.rs) · [任务卡 #2034](#issue-2034)

1. **读代码**　[cooperative_groups.rs](../../cuda-oxide/crates/cuda-device/src/cooperative_groups.rs) → [main.rs](../../cuda-oxide/examples/safe_warp_reduce/src/main.rs)。沿 WarpShuffle、ReduceOp、warp_scan、block_scan 找出类型约束。比较已有 u64 的传递与 f64 的位级往返。
2. **动手写**　写 inclusive，用 f64 累加每一个包含当前项的前缀。另写 to_bits 和 from_bits 的负零往返断言。 接口为 `inclusive(x:&[f64])->Vec<f64>`。
3. **做实验**　给 Sum、Min、Max 分列单位元。设计 1、2、32 项和两个 Warp 的参考，区分 NaN 传播与负零策略。仅在独立分支尝试扩展 trait。
4. **验收**　交 f32 与 f64 的类型检查结果、CPU 参考和待验证的设备用例。位级搬运与数值转换要区分。

<a id="day-14"></a>

### D14　第二周验收 · 归约小工程

[原第 11 周](README.md#week-11) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-10) · [练习 day14.rs](practice/day14.rs) · [任务卡 #2034](#issue-2034)

1. **读代码**　[main.rs](../../cuda-oxide/examples/safe_warp_reduce/src/main.rs) → [warp.rs](../../cuda-oxide/crates/cuda-device/src/warp.rs)。读 block_reduce_sum 如何跨 Warp 合并。检查共享内存、最后一个块的无效项和屏障位置。
2. **动手写**　写分组求和，每 32 项一组，保留最后不足一组的值。空数组不产生组。 接口为 `groups(x:&[i32])->Vec<i32>`。
3. **做实验**　在独立实验目录实现两阶段求和。对照 31、32、33、1025 项，用零填充尾块。跑 CPU 参考，再按已有工具链检查一个小型真实内核或分析已有 PTX。
4. **验收**　交一个 main、正确性报告、设备限制和一张线程分工图。选 #811 或 #2034 写五句技术总结。

<a id="s3"></a>

## 第 3 周 · CuTe Rust

布局、矩阵与流水线。交付坐标验证器、片段来源图、跨块注意力参考和失败输入。

[D15](#day-15) · [D16](#day-16) · [D17](#day-17) · [D18](#day-18) · [D19](#day-19) · [D20](#day-20) · [D21](#day-21)

<a id="day-15"></a>

### D15　CuTe 坐标到物理地址

[原第 10 周](README.md#week-10) · [研读 / 实验](../cuda-study/map/F.md#f1) · [练习 day15.rs](practice/day15.rs) · [任务卡 #2023](#issue-2023)

1. **读代码**　[layout.rs](../../cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs) → [lib.rs](../../cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs)。读 crd2idx、idx2crd_row_major_2d 和列主序的展开。画 2×3 逻辑矩阵与两个底层布局。
2. **动手写**　给行列坐标、二维形状和步幅，返回合法元素偏移，越界或算术溢出返回 None。 接口为 `offset(p:(usize,usize),shape:(usize,usize),s:(usize,usize))->Option<usize>`。
3. **做实验**　枚举全部坐标，在步幅 (3,1)、(1,2)、(0,1) 下比较覆盖和重复。对照 #2023 的结果类型推导为何必须保留布局。
4. **验收**　交地址表和一个别名反例，说明逻辑元素数与需要的存储跨度。

<a id="day-16"></a>

### D16　跟踪 CuTe 翻译器的公共逻辑

[原第 12 周](README.md#week-12) · [研读 / 实验](../cuda-study/map/compiler.md#step-04) · [练习 day16.rs](practice/day16.rs) · [任务卡 #2023](#issue-2023)

1. **读代码**　[emit.rs](../../cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs) → [emit.rs](../../cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs)。比较 insert、finish、finish_value、destination_type 的定义与调用。查 pipeline、tensor、scheduler 分支的复用方式。
2. **动手写**　写兼容性检查，比较两组有序的操作名与结果类型对，返回首处差异下标。一边先结束也算差异。 接口为 `first_diff(a:&[(&str,&str)],b:&[(&str,&str)])->Option<usize>`。
3. **做实验**　选一个重复 helper，把参数、结果类型、源位置和诊断画成表。在独立练习副本里把两个等价函数改为调用同一实现，比较正常和错误输入。
4. **验收**　对照 #2024，列出重构前后必须保持的行为。只有代码复用证据时不报性能提升。

<a id="day-17"></a>

### D17　共享内存与异或重排

[原第 14 周](README.md#week-14) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-10) · [练习 day17.rs](practice/day17.rs) · [任务卡 #1337](#issue-1337)

1. **读代码**　[swizzle.rs](../../cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs) → [epilogue.rs](../../cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/epilogue.rs)。读 apply 和写回布局测试。标出行、列、字节、bank 四种单位，区分逻辑坐标与实际搬运。
2. **动手写**　按 32 个 bank、每个 4 字节的教学模型，返回 32 个 lane 分别读第 lane 行第 0 列时触及的不同 bank 数。参数 stride 按 f32 元素计，限制在 1 到 64。 接口为 `banks(stride:usize)->usize`。
3. **做实验**　比较步幅 32、33，追加一版列号与行号低位异或。逐行验证映射能反解；向量化指令的实际冲突需要额外测量。
4. **验收**　画一张 bank 分布图，标注模型假设。不能只用 bank 数推断内核提速。

<a id="day-18"></a>

### D18　异步复制与 CTA 地址语义

[原第 14 周](README.md#week-14) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-19) · [练习 day18.rs](practice/day18.rs) · [任务卡 #1337](#issue-1337)

1. **读代码**　[tma.rs](../../cuda-oxide/crates/cuda-device/src/generated/tma.rs) → [tma.rs](../../cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs)。对比 cp_async_bulk_tensor_2d_g2s_cta 与普通 G2S 的地址假设。把经典异步复制的补零规则与 TMA 的目标地址语义分开。
2. **动手写**　模拟 16 字节目标槽，只允许拷贝源中有效的前缀，其余填零。长度超过源或槽容量返回 None。 接口为 `copy16(src:&[u8],n:usize)->Option<[u8;16]>`。
3. **做实验**　先做 0、1、15、16、17 字节测试，再对照 #1337 和 #2009。查目标架构、PTX 地址空间与 SASS，确认 CTAs 是否可能访问远端共享内存。
4. **验收**　交前缀测试和一张地址证据表。无法证实 CTA 本地性时不改写指令。禁止直接编辑 generated 文件。

<a id="day-19"></a>

### D19　从 FragmentC 追到写回

[原第 12 周](README.md#week-12) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-20) · [练习 day19.rs](practice/day19.rs) · [任务卡 #1914](#issue-1914)

1. **读代码**　[tiled.rs](../../cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs) → [fragments.rs](../../cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs)。定位 gemm_nvfp4、Nvfp4TiledMma、Mxf4AccumulatorTile2x8。对照 epilogue.rs，找出普通 FragmentC 和有来源信息的累加块在哪里分开。
2. **动手写**　写一个教学用 2×8 槽位覆盖检查，只有 16 个槽各写一次才通过。越界、漏写、重复都要拒绝。 接口为 `covers(slots:&[usize])->bool`。
3. **做实验**　从原 6144 个寄存器字的记录任选一个 lane，追到输入坐标。故意交换两个寄存器，检查仅计数为何不能发现值错位。
4. **验收**　列 NVFP4 与 MXF4 的来源信息、结果类型、写回方式。槽位通过不能证明真实寄存器布局正确。

<a id="day-20"></a>

### D20　把低精度尺度与浮点误差拆开

[原第 13 周](README.md#week-13) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-15) · [练习 day20.rs](practice/day20.rs) · [任务卡 #1914](#issue-1914)

1. **读代码**　[nvfp4.rs](../../cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/nvfp4.rs) → [epilogue.rs](../../cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/epilogue.rs)。沿权重构造、尺度保存、累加、写回追一个值。阅读 NVFP4 旧实验的 64 倍尺度反例。尺度问题和 #1914 的类型问题分开。
2. **动手写**　给等长非空有限 f64 数组，返回最大绝对误差和首个达到该误差的位置。拒绝非有限值、差值溢出、空输入和长度不等。 接口为 `peak(a:&[f64],b:&[f64])->Option<(usize,f64)>`。
3. **做实验**　比较 [1,2] 与 [64,128] 的余弦相似度及最大绝对误差。用独立 FP32 参考构造正常与错尺度两组。
4. **验收**　记录误差坐标与放大倍数。写明完整 Qwen 模型是否验证。不得据此宣称上游存在同一故障。

<a id="day-21"></a>

### D21　第三周验收 · 跨块因果注意力

[原第 15 周](README.md#week-15) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-21) · [练习 day21.rs](practice/day21.rs) · [任务卡 #1337](#issue-1337)

1. **读代码**　[kernel.rs](../../cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs) → [fixture.rs](../../cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs)。读 softmax 与 fmha_prefill。结合原第 13 周推导，列出读取 Q、复制 K/V、等待和覆盖旧槽的次序。
2. **动手写**　按每块 64 项返回因果查询行可见的各块有效长度，输出按键块从早到晚排列。练习行号从零起，范围 0 至 4095。 接口为 `visible(row:usize)->Vec<usize>`。
3. **做实验**　另写分块在线 softmax，对照全行版本。验证 63、64、130 三行。刻意对每块套局部三角掩码，找首个错位。先复算旧记录，再决定是否上机。
4. **验收**　提交最大值、分母、加权和三条轨迹和双缓冲时序图。解释第 64 行为何应看到 65 个位置。

<a id="s4"></a>

## 第 4 周 · cuTile 与上游贡献

分块、编译与性能。交付一个同条件对照、一个可复现工程和一份待复核的上游草案。

[D22](#day-22) · [D23](#day-23) · [D24](#day-24) · [D25](#day-25) · [D26](#day-26) · [D27](#day-27) · [D28](#day-28)

<a id="day-22"></a>

### D22　cuTile 从 SAXPY 读起

[原第 10 周](README.md#week-10) · [研读 / 实验](../GPU.md) · [练习 day22.rs](practice/day22.rs) · [任务卡 #1517](#issue-1517)

1. **读代码**　[saxpy.rs](../../cutile-rs/cutile-examples/examples/saxpy.rs) → [pointwise.rs](../../cutile-rs/cutile-kernels/cutile/pointwise.rs)。对照 main 和 vector_ops::saxpy。逐步解释 broadcast、load_like、load 与 store，和第 8 天的显式线程索引并排画图。
2. **动手写**　实现分块 y = a × x + y。两边等长且块宽非零时返回结果，尾块不得漏项。否则返回 None。 接口为 `saxpy(a:f32,x:&[f32],y:&[f32],tile:usize)->Option<Vec<f32>>`。
3. **做实验**　测 0、1、31、32、33 项。用 a=3 打破两份例子恰巧输出相同的情况。具备 cuTile 工具链时跑官方 SAXPY，另列实际形状约束。
4. **验收**　交逐线程与整块版本对照，解释为什么原例公式不同。

<a id="day-23"></a>

### D23　扫描与稳定排名

[原第 12 周](README.md#week-12) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-18) · [练习 day23.rs](practice/day23.rs) · [任务卡 #1658](#issue-1658)

1. **读代码**　[reduce_scan_ops.rs](../../cutile-rs/cutile/tests/reduce_scan_ops.rs) → [_tileir.rs](../../cutile-rs/cutile/src/_tileir.rs)。从 scan_sum_test_kernel 找到扫描语义。读旧 MoE 分组实验，区分排名、原下标和补齐后的槽号。
2. **动手写**　返回每个原元素的零起始稳定名次。同键按原位置从小到大分配，结果为逆映射。 接口为 `rank(k:&[u32])->Vec<usize>`。
3. **做实验**　用 CPU 排序参考对照分桶计数与前缀和方案。测全热桶、逆序、跨块重复、末尾不足一个块。复盘 256 条路由下 16 与 23 组的差异。
4. **验收**　给出原下标、排序名次、专家槽三张表。另报补齐开销，不能只报排序核心。

<a id="day-24"></a>

### D24　磁盘命中为什么仍会编译

[原第 9 周](README.md#week-09) · [研读 / 实验](../cuda-study/map/compiler.md#step-08) · [练习 day24.rs](practice/day24.rs) · [任务卡 #1811](#issue-1811)

1. **读代码**　[jit_disk_cache.rs](../../cutile-rs/cutile-examples/examples/jit_disk_cache.rs) → [jit_cache.rs](../../cutile-rs/cutile-compiler/src/jit_cache.rs)。找 FileSystemJitStore、JitCacheStats 与 EntryParams。画出特化、前端、汇编、装载的路径。
2. **动手写**　实现教学缓存匹配。元组为源码标识、目标架构、选项、前端版本、形状。仅逐字段相同才命中。 接口为 `hit(a:(&str,u32,&str,u32,usize),b:(&str,u32,&str,u32,usize))->bool`。
3. **做实验**　在独立临时目录分别测首次、进程内热调用、新进程读缓存。只改变形状或架构，检查是否失效。无真实汇编器时只跑键匹配模型。
4. **验收**　交三列启动时间和命中证据。模拟汇编器记录单列，不外推到真实 GPU。

<a id="day-25"></a>

### D25　为不同形状保存调优结果

[原第 11 周](README.md#week-11) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-02) · [练习 day25.rs](practice/day25.rs) · [任务卡 #1517](#issue-1517)

1. **读代码**　[autotune.rs](../../cutile-rs/cutile-examples/examples/autotune.rs) → [batch_matmul.rs](../../cutile-rs/cutile-examples/examples/batch_matmul.rs)。读 rows、generics、launch、check，标出谁筛掉错误输出。把首次编译时间从稳定耗时中拿出来。
2. **动手写**　给出若干配置的奇数个微秒样本，忽略空组、偶数组和含 0 的组。返回最小中位数的原配置下标，平局取首项。 接口为 `winner(samples:&[Vec<u64>])->Option<usize>`。
3. **做实验**　做两档输入，按设备、精度、形状和布局保存胜者。更换布局后验证回退。AB、BA 交替，另取独立复测样本。
4. **验收**　找到一组单次最快却输掉中位数的输入，解释为什么自动调优记录不同于编译缓存。

<a id="day-26"></a>

### D26　Oxide × cuTile 设备互调

[原第 13 周](README.md#week-13) · [研读 / 实验](../cuda-study/walk/tilelib-lab.md) · [练习 day26.rs](practice/day26.rs) · [任务卡 #811](#issue-811)

1. **读代码**　[main.rs](../../cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs) → [static_tilelib.rs](../../cutile-rs/cutile/tests/gpu/static_tilelib.rs)。读 warp_sum 的五轮异或交换和消费者入口。标出 128 项 Tile、每次调用的 footprint 与 Warp 宽度。
2. **动手写**　实现按 32 项分组求和的查询。只处理完整分组，越界或落在不足 32 项的末组时返回 None。 接口为 `at(x:&[u32],p:usize)->Option<u32>`。
3. **做实验**　把第 11 天归约当作提供者，验证 31、32、37、127 这四个位置。打开旧换库记录，区分静态包、装载和命中。
4. **验收**　讲清第 37 项属于第 1 组 lane 5，为什么对输入 0..128 得到 1520。保存一个错组反例。

<a id="day-27"></a>

### D27　结课项目 · 两套写法同一基准

[原第 15 周](README.md#week-15) · [研读 / 实验](../cuda-study/walk/decision-lab.md#case-12) · [练习 day27.rs](practice/day27.rs) · [任务卡 #107](#issue-107)

1. **读代码**　[softmax.rs](../../cutile-rs/cutile-examples/examples/softmax.rs) → [kernel.rs](../../cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs)。并排读归一化与第 21 天分块逻辑。统计输入、输出、同步边界。选一个可在本机跑通的同形状算子做最终对照。
2. **动手写**　写稳定的 softmax 加权和参考，空输入、非有限输入或长度不同返回 None。使用 f64 和最大值平移。 接口为 `weighted(s:&[f64],v:&[f64])->Option<f64>`。
3. **做实验**　优先比较相同输入的分组归约或 SAXPY。固定 dtype、长度、结果容差与启动方式。先预热，再取至少 10 对 AB/BA。无法编译一端就只交 CPU 结果和缺口。
4. **验收**　交原始数据、误差、耗时中位数与四分位、峰值显存、不能比较的部分。不能把不同算子互相算提速。

<a id="day-28"></a>

### D28　提交前复核与面试演示

[原第 15 周](README.md#week-15) · [研读 / 实验](../contribution/README.md) · [练习 day28.rs](practice/day28.rs) · [任务卡 #2034](#issue-2034)

1. **读代码**　[cooperative_groups.rs](../../cuda-oxide/crates/cuda-device/src/cooperative_groups.rs) → [1503.patch](../contribution/1503.patch)。回到 #2034 检查类型覆盖，或复核第 3 天 FP4 候选。核对最新主分支、已有 PR 和实际测试，缩小到一个问题。
2. **动手写**　处理配对时间，返回候选严格更快的对数。空输入、样本数不同或零耗时返回 None。不要将并列计作胜出。 接口为 `wins(base:&[u64],candidate:&[u64])->Option<usize>`。
3. **做实验**　从下方任务卡选一题。把复现、基线、反例、改动、退化与局限写成英文草稿。用三分钟现场解释一次失败，并指出对 Foundry 的启发。
4. **验收**　一个最小可复现工程、一页报告和一份待人工复核的建议。上游已有修复时交补测结论。

<a id="cards"></a>

## 上游任务卡 · 13 个问题

2027-01-01 核对时，以下 13 个 issue 均开放。状态会变，开始前重新查最新主分支和关联 PR。每一天的编号表示与该题有联系，完成前置练习不代表已解决上游问题。#811、#2034 重点看设备端归约，#1977 练工具链复验，#2023、#1914 与 #1337 分别看 CuTe 翻译、写回和 CTA 搬运。

<a id="issue-1503"></a>

### [#1503 · FP4 打包与存储单位](https://github.com/NVIDIA/cuda-rust/issues/1503)

入门 · 首选补丁　·　[D01](#day-01) · [D03](#day-03)　·　相关重构，先确认定义位置 [#1863](https://github.com/NVIDIA/cuda-rust/pull/1863)

[dtype.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-core/src/dtype.rs)

- **先学**　切片、位运算、测试、逻辑值与存储元素。加读第 05、09 课。
- **复现**　读 DTypeId::size_in_bytes 与 packed_f4_pair_nibble_order_is_low_then_high。先算 0xC3，再验证全部 256 种字节的低位、高位和重组。
- **交付**　交一份说明和回归测试。仅覆盖 FP4 的一个子问题，布尔值合法性、外部内存和通用布局仍需另议。
- **留给 Foundry**　量化专家权重。按打包单元核算页大小，区分逻辑元素数与真实字节数。

<a id="issue-1538"></a>

### [#1538 · 零条流应在哪里报错](https://github.com/NVIDIA/cuda-rust/issues/1538)

入门 · 复验　·　[D02](#day-02)　·　已有零流校验 PR [#1539](https://github.com/NVIDIA/cuda-rust/pull/1539)

[scheduling_policies.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/scheduling_policies.rs) · [device_context.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/device_context.rs)

- **先学**　Result、构造函数、Arc 与轮转策略。
- **复现**　从 StreamPoolRoundRobin::new 追到 next_stream。比较 0、1、2 条流的构造与首次调用。把错误从取余时的 panic 提前到构造时返回 Err。
- **交付**　核对 PR 是否覆盖合法轮转及错误路径。先查当前分支真实文件布局，不照搬旧问题描述里的路径。
- **留给 Foundry**　异步调度。在请求入队前拒绝无可用执行流的配置，保留正常单流路径。

<a id="issue-1786"></a>

### [#1786 · 缓冲区租约与提交耗时](https://github.com/NVIDIA/cuda-rust/issues/1786)

进阶 · 推荐实验　·　[D04](#day-04) · [D05](#day-05) · [D06](#day-06)　·　已有索引和访问计数方案 [#1787](https://github.com/NVIDIA/cuda-rust/pull/1787)

[allocation.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-core/src/allocation.rs) · [device_operation.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/device_operation.rs)

- **先学**　所有权、Drop、未完成提交和跨流冲突。
- **复现**　比较基线与候选对固定缓冲区连续提交 N 次的主机开销。分开测总耗时、每次提交和最后同步。检查重复访问与提前取消。
- **交付**　画 N 与耗时曲线，验证优化未放过读写冲突。若只有 CPU 模拟，只报告跟踪成本，不推算 GPU 提速。
- **留给 Foundry**　KV Cache 生命周期。长解码反复借用同一页表，记录在途请求和最后读者，完成前禁止回收。

<a id="issue-107"></a>

### [#107 · CUDA Graph 捕获与重放](https://github.com/NVIDIA/cuda-rust/issues/107)

进阶 · 设计验证　·　[D07](#day-07) · [D27](#day-27)　·　相关示例 PR 已关闭，参考讨论 [#1731](https://github.com/NVIDIA/cuda-rust/pull/1731)

[cuda_graph.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/src/cuda_graph.rs) · [cuda_graph.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-async/tests/cuda_graph.rs)

- **先学**　流顺序、稳定地址、同步边界、静态容量与动态位置。
- **复现**　先读已有 CudaGraph 的 capture、update、launch。在相同流、地址、步数和输入下配对比较逐次提交与重放，另记捕获成本。
- **交付**　输出一致后报告每步开销及回本次数。仅当每次确有节省时，用捕获成本除以单次节省并向上取整。
- **留给 Foundry**　单步解码。按容量和设备复用图，区分固定地址、实时长度和需要回退的形状。

<a id="issue-1811"></a>

### [#1811 · 跨进程 JIT 命中](https://github.com/NVIDIA/cuda-rust/issues/1811)

进阶 · 启动优化　·　[D24](#day-24)　·　已有跳过前端的 PR [#1812](https://github.com/NVIDIA/cuda-rust/pull/1812)

[jit_cache.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-compiler/src/jit_cache.rs) · [jit_cache.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-compiler/tests/jit_cache.rs)

- **先学**　编译前端、特化参数、缓存键和失效规则。
- **复现**　分开测空目录冷启动、同进程热调用、新进程读已有缓存。分别改变源码、目标架构或编译选项，确认缓存失效。
- **交付**　记录首次可用时间、前端调用次数和错误命中反例。用独立临时缓存，保留原有缓存。
- **留给 Foundry**　模型冷启动。将进程启动至首次输出与稳定解码分开统计。

<a id="issue-1517"></a>

### [#1517 · 复用自动调优结果](https://github.com/NVIDIA/cuda-rust/issues/1517)

中级 · 示例复验　·　[D22](#day-22) · [D25](#day-25)　·　已有记录分派示例 PR [#1740](https://github.com/NVIDIA/cuda-rust/pull/1740)

[autotune.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-examples/examples/autotune.rs) · [jit_disk_cache.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile-examples/examples/jit_disk_cache.rs)

- **先学**　布局、问题规模、候选配置、计时与错误回退。
- **复现**　对两种形状分别选胜者，在第二次运行读取记录。替换设备或布局，注入缺失与旧记录。验证不会静默套用错误参数。
- **交付**　对比复用和重新调优的准备时间、输出及稳定延迟。区分配置选择与已编译二进制缓存。
- **留给 Foundry**　FlexPrefill 与 TTT。按序列长度、头宽、块大小选择策略，给未知形状保留普通路径。

<a id="issue-1658"></a>

### [#1658 · 稳定排名与按键排序](https://github.com/NVIDIA/cuda-rust/issues/1658)

进阶 · 算子原型　·　[D23](#day-23)　·　已有 tile 级排名与排序 PR [#1814](https://github.com/NVIDIA/cuda-rust/pull/1814)

[reduce_scan_ops.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile/tests/reduce_scan_ops.rs) · [_tileir.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cutile-rs/cutile/src/_tileir.rs)

- **先学**　尾块掩码、扫描、稳定性和逆映射。
- **复现**　先写 CPU 参考，再对照 PR。测试全相同键、逆序、尾块和跨块重复。检查每个输入槽恰好出现一次，同键保持原次序。
- **交付**　分别报告单块耗时与计入分桶、补齐、逆映射的完整路径。单卡结果不能说明多卡通信收益。
- **留给 Foundry**　Triton-distributed 路由。保留 token、专家和 top-k 槽号，稳定排序仅作为对照要求，另查上游实际排序契约。

<a id="issue-811"></a>

### [#811 · 整数 Warp 归约的专用指令](https://github.com/NVIDIA/cuda-rust/issues/811)

cuda-oxide · 性能　·　[D08](#day-08) · [D11](#day-11) · [D12](#day-12) · [D26](#day-26)　·　旧实现 PR 已关闭，重新核对目标能力检测 [#1305](https://github.com/NVIDIA/cuda-rust/pull/1305)

[cooperative_groups.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/cuda-device/src/cooperative_groups.rs) · [warp.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/cuda-device/src/warp.rs)

- **先学**　蝶形交换、有效掩码、子组和目标架构。
- **复现**　比较同一份 u32 求和的 shuffle 与 redux 路径。查生成指令、输入覆盖和回退。
- **交付**　提交半 Warp、全 Warp、架构不支持三个对照。编译与设备计时分列。
- **留给 Foundry**　整数路由统计。先从分桶计数验证，浮点注意力另设算子对照。

<a id="issue-2034"></a>

### [#2034 · 补齐 f64 归约与扫描](https://github.com/NVIDIA/cuda-rust/issues/2034)

cuda-oxide · 类型扩展　·　[D13](#day-13) · [D14](#day-14) · [D28](#day-28)　·　参考历史整数扩展，不能当作 f64 已实现 [#1576](https://github.com/NVIDIA/cuda-rust/pull/1576)

[cooperative_groups.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/cuda-device/src/cooperative_groups.rs) · [main.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/examples/safe_warp_reduce/src/main.rs)

- **先学**　泛型约束、位模式传递、单位元、前缀和与块间边界。
- **复现**　从 f32 可编译、f64 失败的最小实例开始，分开核对 WarpShuffle、ReduceOp 及上层入口。先查是否已有新 PR。
- **交付**　给出 f64 负零、精度、尾组和多 Warp 复验。检查 Min 与 Max 的 NaN 约定，避免过度宣称。
- **留给 Foundry**　算子参考。用高精度结果做数值基准，设备 f64 性能另测。

<a id="issue-1977"></a>

### [#1977 · Windows 的 LLVM 测试输出](https://github.com/NVIDIA/cuda-rust/issues/1977)

cuda-oxide · 工具链　·　[D09](#day-09) · [D10](#day-10)　·　已有跨平台输出路径 PR [#1978](https://github.com/NVIDIA/cuda-rust/pull/1978)

[debug_info.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs) · [device_externs.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/llvm-export/tests/export_test/device_externs.rs)

- **先学**　LLVM IR、进程退出状态和平台空设备。
- **复现**　对比 Windows 和 Unix 的输出目标，保证合法 IR 通过、语法错误仍报告。
- **交付**　提交工具版本、目标路径及两类日志。已有 PR 覆盖时优先核对复现条件。
- **留给 Foundry**　Windows 验证环境。减少平台误报，保留真实编译错误。

<a id="issue-2023"></a>

### [#2023 · 复用 CuTe 翻译器的公共函数](https://github.com/NVIDIA/cuda-rust/issues/2023)

CuTe · 编译器　·　[D15](#day-15) · [D16](#day-16)　·　已有人提交合并 helper 的重构 [#2024](https://github.com/NVIDIA/cuda-rust/pull/2024)

[emit.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs) · [emit.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs)

- **先学**　操作插入、目标类型、源位置与翻译器分支。
- **复现**　查四个 helper 的不同副本，任选一个成功和一个失败用例，比较输出 IR 与诊断。
- **交付**　复验重构，记录哪些签名可共用、哪些不能。这里主要减少维护成本。
- **留给 Foundry**　算子后端。分别验证布局合法、目标支持、诊断保真。

<a id="issue-1337"></a>

### [#1337 · CTA 局部地址与 TMA 搬运](https://github.com/NVIDIA/cuda-rust/issues/1337)

CuTe / Oxide · SM12x　·　[D17](#day-17) · [D18](#day-18) · [D21](#day-21)　·　已有部分示例迁移，核对范围 [#2009](https://github.com/NVIDIA/cuda-rust/pull/2009)

[tma.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/crates/cuda-device/src/generated/tma.rs) · [tma.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/cute-rs-preview/cutlass-primitives/src/tma.rs)

- **先学**　CTA、cluster、共享内存指针、寄存器配置和异步复制。
- **复现**　对照 G2S 变体，证明目标属于当前 CTA 后才讨论迁移。检查汇编警告、回退调用和实际生成指令。
- **交付**　交符号、目标、指令和等待顺序的证据。不能将其他芯片结果移植为本机结论。
- **留给 Foundry**　预填充流水线。先核对地址与等待，再看重叠和资源占用。

<a id="issue-1914"></a>

### [#1914 · NVFP4 累加结果与 TMA 写回](https://github.com/NVIDIA/cuda-rust/issues/1914)

CuTe · 矩阵写回　·　[D19](#day-19) · [D20](#day-20)　·　相关 PR 解释限制，功能覆盖需另查 [#2005](https://github.com/NVIDIA/cuda-rust/pull/2005)

[tiled.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs) · [epilogue.rs](https://github.com/Waye/cuda-rust/blob/7002c6fae2b8aaa910e1cca3a21aa560219d343a/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/epilogue.rs)

- **先学**　片段、累加来源、尺度布局及共享内存写回。
- **复现**　对照 NVFP4 和 MXF4 的结果类型，找出来源检查失败的位置，设计保留类型信息的 API 或编译用例。
- **交付**　先交最小错误和类型流图。禁止绕开验证器。性能比较要固定规模、精度和写回语义。
- **留给 Foundry**　量化权重。核对写回和尺度，按完整拷贝、计算、写回链路测量。

<a id="report"></a>



## 从实验到建议

1. **小型测试题可选 #1503。** 读[候选补丁](../contribution/1503.patch)和[第 9 课](../days/09/README.md)。在学习副本用 `py -3 learn upstream` 做练习。真要提交时，用最新上游为基线，在自己的 fork 单独开分支。检查改动范围和测试数，不把课程文件带进去。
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
