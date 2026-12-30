# ptx-schedule · 从控制流还原可扰动位置

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-schedule/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs) · 1031 行 · 32 段 · 30 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

控制流图提供选择插桩位置的依据，编辑脚本负责改写原文。还要检查最终机器码，才能判断扰动有没有真正留下。　[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L1-L35)

**接着读**　[复现与排除](1531-campaign.rs.md) → [实机对照](../../schedule-lab.md)

<details>
<summary>逐段核对原文（32 段）</summary>

先问「哪条指令的先后可被另一个线程观察」，再问「这一轮改在哪里」。前者由词法和 CFG 决定，后者由参数与随机序列决定。把二者保存在同一份报告里，重复实验才有坐标。[同一行里的写回为何会消失](../../schedule-lab.md)

## 按源码顺序

**[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L1-L35)**　`Document` 借 PTX 原文，`ControlFlow` 提供块和后继，`EditScript` 落笔。默认上限 64,000 ns。`ScheduleError` 分开解析、控制流、编辑和强度非法，四者都发生在设备执行前。

**[L36–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L36-L72)**　十种 `SiteKind`。`ScheduleSite` 将位置保存成原始字节区间、所属函数、文本、谓词和可选块编号。分析结果私有持有有序数组，`sites()` 只借用切片。文本拷贝使报告可脱离原始 Document 序列化。

**[L73–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L73-L95)**　每个 `InjectionDecision` 连零延迟也记录。`RewriteReport` 的总和按每个静态位置各算一次。循环次数、分支是否走到和实际耗时未进入这个数。`Rewrite` 把产物与记录配对。

**[L96–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L96-L114)**　种子 0、强度 1、无焦点是默认方案。比较两次结果必须同时固定 PTX 字节、实现版本和全部参数。单有报告里的 seed 与 intensity 无法还原原始 focus 与上限。

**[L115–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L115-L131)**　`analyze_ptx` 先完整建 CFG 才枚举普通候选。某个分支无法恢复时直接返回错误，避免只报原子和栅栏却漏掉循环。

**[L132–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L132-L163)**　第二遍取每块最后一条指令。只要某个后继编号不大于本块，且末尾是 bra 或 brx，就标 Backedge。这能找到自旋，但仅依据源码顺序，未证明有可达环或支配关系。

**[L164–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L164-L170)**　按 span.start 再排一次，重写 ordinal。分析遍历分两趟，随机数消费顺序仍按原文走。

**[L171–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L184)**　`perturb_ptx` 拒绝负数、NaN、无穷大，允许强度大于 1。上限 0 也提升成 1。关掉注入应设强度 0。

**[L185–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L185-L204)**　先抽 placement，再按 opcode 或整段文字的子串匹配 focus。强度 1 时无焦点选择概率 0.75，有焦点时命中 0.95、其余 0.15。强度线性缩放并截到 1。命中焦点没有排除其他位置。

**[L205–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L205-L223)**　回跳优先且仅往前放，确保跳转发生前可达。命中焦点的一般指令只在后面放长延迟。其余按 40%、40%、20% 在前、后、两边抽值。`draw_delay` 会再以 1/4 概率取 0，故无焦点、强度 1 的普通位置真正改动概率为 0.75 × (0.8 × 0.75 + 0.2 × 15/16) ≈ 59.06%。

**[L224–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L224-L238)**　before 拼接行尾换行，after 拼接开头换行并以行注释收尾。若下一条指令和目标同一行，注释会吞掉它。延迟本身也没有复制原谓词。`EditScript` 可以保证字节边界，无法独自保证插完后执行同样的指令。

**[L239–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L239-L249)**　只要两侧之一非零就计一个位置。计时量累加两侧。每个候选都 push 决策，便于定位从哪个 ordinal 开始分叉。

**[L250–271](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L271)**　`apply` 一次构造正文，另加包含统计的首行注释。即使设备指令完全没变，文本哈希也可能变化。

**[L272–295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L272-L295)**　`injection_points` 从当前位置向前找最近的一对 inline asm 标记，处在标记之间则把两侧移到整个块外。优点是保住汇编块的语句结构。标记靠约定，同块多指令可能落到同一个编辑点，触发 [插入冲突](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L296-L303)。

**[L296–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L296-L319)**　`classify_instruction` 先区分 atom. 与 red.，按前缀匹配 barrier、mbarrier、membar、fence。这里比较的是头部，所以参数里含关键字不会抢占分类。

**[L320–340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L320-L340)**　`redux.` 属于 warp 内寄存器归约，和 `red.` 内存更新的可见性不同。点号、前缀与分支顺序都影响统计。activemask、match、vote、elect、shfl 同属 WarpCollective。

**[L341–374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L341-L374)**　`cp.async` 和 `cp.reduce.async` 要分列，后者中间多了 reduce。wgmma、tcgen05、clusterlaunchcontrol 一并放到 AsyncProxy，覆盖发起、提交、等待与查询。名单外的新指令不会自动有调度语义。

**[L375–389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L375-L389)**　griddepcontrol 是网格依赖，tensormap.replace 是描述符修改。与真正发布它的 fence 分开，才能只拉长修改到发布的间隔。

**[L390–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L390-L407)**　ld 和 st 要逐段查顺序限定词，允许限定词出现在 global 后面。排除 ld.global.nc 前缀。未加这些限定词的普通写回不出现在 sites。

**[L408–439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L408-L439)**　`add_site` 用字节起点去重。已有记录遇到 Backedge 时更新种类与块号。文本、谓词随新位置一次存好，避免每次打印都重切。

**[L440–464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L440-L464)**　`callable_name` 扫可执行定义的 body 半开区间，找不到退为模块。`line_indent` 只取行首空格和制表符，限制在插入点之内。

**[L465–485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L485)**　`draw_delay` 抽零，再二选一短段和长段，`draw_long` 只抽后者。`scaled_max` 以 1 为最小值，强度超过 1 不再延长。上限 512 时长段两个端点都是 512，直接返回固定值。

**[L486–513](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L486-L513)**　`SplitMix64` 的 new 保存种子，next 用显式 wrapping 算术推进，unit 取高 53 位产生 [0,1) 浮点数，range 对闭区间取模，退化区间不推进。跨调用插一个新位置会改变随后多个抽签，不能按行独立重放。

**[L514–562](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L514-L562)**　第一份夹具把回跳、内存序、bar、shfl 挤在一个函数。测试核对 8 个位置、两个顺序读写和所属函数。这里看结构即可，夹具无需作为合法可执行 kernel。

**[L563–586](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L563-L586)**　同一 seed 42 的两次输出相等，核对报告长度、非零数量和注释。它验证改写确定性，未运行改写后的指令。

**[L587–642](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L587-L642)**　12 条 warp 夹具里放一条 red 作邻居。`every_warp_collective_is_a_site` 同时查数量和每个 head，减少分类器漏项静默通过的机会。

**[L643–713](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L643-L713)**　单查 red 与五种 redux，再以 seed 7 聚焦 redux.sync 看是否实际产生延迟。零强度用例只要求零注入和无 nanosleep。

**[L714–779](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L714-L779)**　异步族夹具有 15 条目标加 mbarrier、fence 两个对照。数量检查再遍历五个前缀，避免一族掩盖另一族。

**[L780–841](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L780-L841)**　`wgmma.fence` 含关键词但不以 fence 开头。测试故意限制实现不可使用任意子串。改写后重新分析至少保留 15 条异步位置，这种计数可能看不见普通存储丢失。

**[L842–916](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L842-L916)**　用 griddepcontrol.launch_dependents、wait 邻接 fence 检验两类，再固定 seed 和焦点确认新类别确实能被扰动。

**[L917–993](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L917-L993)**　三种 tensormap.replace 分别使用寄存器、带序号的寄存器和立即数。分类与发布 fence 分别核对，限定这条边上的两个端点。

**[L994–1031](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L994-L1031)**　以 global_dim 为焦点，先查报告的 after，再切出原 mutation 与 fence 间的文本查 nanosleep。有了这两项才能说明延迟在需要的那一侧。

</details>

<details>
<summary>按函数名查定义（30 项）</summary>

## 直接查定义

[`ScheduleAnalysis::sites` L68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L68-L70) · [`Default for InjectionOptions::default` L105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L105-L112) · [`analyze_ptx` L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L169) · [`perturb_ptx` L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L172-L270) · [`injection_points` L279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L279-L294) · [`classify_instruction` L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L296-L406) · [`add_site` L408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L408-L438) · [`callable_name` L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L440-L453) · [`line_indent` L455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L455-L463) · [`draw_delay` L465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L475) · [`draw_long` L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L477-L480) · [`scaled_max` L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L482-L484) · [`SplitMix64::new` L490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L490-L492) · [`SplitMix64::next` L494](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L494-L500) · [`SplitMix64::unit` L502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L502-L504) · [`SplitMix64::range` L506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L506-L511) · [`tests::discovers_structural_sites_and_extra_ordered_memory_forms` L542](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L542-L561) · [`tests::rewrite_is_deterministic_and_preserves_site_report` L564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L564-L585) · [`tests::every_warp_collective_is_a_site` L620](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L620-L641) · [`tests::redux_is_a_warp_collective_and_red_is_still_a_reduction` L648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L648-L673) · [`tests::a_redux_site_can_be_perturbed` L678](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L678-L698) · [`tests::zero_intensity_is_a_valid_noop` L701](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L701-L712) · [`tests::async_proxy_pipeline_instructions_are_sites` L755](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L755-L778) · [`tests::async_proxy_classification_leaves_mbarrier_and_fence_alone` L793](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L793-L805) · [`tests::an_async_proxy_site_can_be_perturbed` L810](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L810-L840) · [`tests::grid_dependency_instructions_are_sites` L864](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L864-L892) · [`tests::a_grid_dependency_site_can_be_perturbed` L895](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L895-L915) · [`tests::tensormap_replace_instructions_are_sites` L942](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L942-L966) · [`tests::tensormap_mutation_classification_leaves_proxy_fence_alone` L969](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L969-L992) · [`tests::a_tensormap_mutation_can_be_delayed_before_its_publish_fence` L997](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L997-L1030)

</details>

<details>
<summary>同包文件与测试（4 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/ptx-schedule/README.md](1530-README.md.md)<br>ptx-schedule · 把随机试验拆成可复查阶段 | 112 | 6 | 0 |
| [cuda-oxide/crates/ptx-schedule/src/campaign.rs](1531-campaign.rs.md)<br>ptx-schedule · 一个变体失败怎样成为待查线索 | 1160 | 36 | 37 |
| [cuda-oxide/crates/ptx-schedule/src/main.rs](1533-main.rs.md)<br>ptx-schedule · 确认输出目的地再写报告 | 224 | 8 | 5 |
| [cuda-oxide/crates/ptx-schedule/tests/cli.rs](1534-cli.rs.md)<br>ptx-schedule · 把命令行的失败也当成接口 | 393 | 10 | 25 |

</details>
