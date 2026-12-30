# cargo-oxide · 先决定构建模式，再决定设备产物

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/main.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs) · 2041 行 · 42 段 · 39 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

先问下游还要不要改 PTX、链接设备代码或检查中间产物。过早生成最终镜像，会让这些模式失去需要的输入。　[L682–743](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L682-L743)

**接着读**　[编译参数](184-passthrough.rs.md) → [设备产物](190-tilelib.rs.md)

## 优化专题

[18 · 跨模块链接](../../../map/optimization.md#step-18)　[交付中间码](181-ltoir.rs.md) → [核对入口](179-interop.rs.md)

## 决策实验

[07 · 增量构建](../../../map/decisions.md#step-07)　[确定依赖来源](168-backend_source.rs.md) → [判断可复用](167-backend.rs.md) → [汇总有效配置](176-fingerprint.rs.md) → [区分失效范围](172-codegen_env.rs.md) → [追溯产物](166-artifact_identity.rs.md)

[21 · 预填充时序](../../../map/decisions.md#step-21)　[检查编译平台](193-cutlass_toolchain.rs.md)

<details>
<summary>文件与研读范围（6 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [backend_source.rs](168-backend_source.rs.md) | 选读 96 / 781 行 | 4 | 33 |
| [backend.rs](167-backend.rs.md) | 选读 105 / 3,362 行 | 4 | 134 |
| [commands/fingerprint.rs](176-fingerprint.rs.md) | 选读 131 / 473 行 | 4 | 14 |
| [commands/codegen_env.rs](172-codegen_env.rs.md) | 选读 42 / 1,142 行 | 3 | 52 |
| [artifact_identity.rs](166-artifact_identity.rs.md) | 选读 120 / 365 行 | 5 | 16 |
| [cutlass_toolchain.rs](193-cutlass_toolchain.rs.md) | 选读 65 / 1,134 行 | 5 | 50 |

</details>

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [commands/ltoir.rs](181-ltoir.rs.md) | 选读 114 / 221 行 | 4 | 4 |
| [commands/interop.rs](179-interop.rs.md) | 选读 98 / 992 行 | 4 | 28 |

</details>

<details>
<summary>逐段核对原文（42 段）</summary>

读这个入口先找两处。第一处是 [输出组合限制](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L655-L742)，它会告诉你下游要消费哪种表示。第二处是 [上下文选择](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1211-L1271)，它会告诉你执行这条命令前是否值得查找或构建后端。[命令行实测](../../checks.md)

## 按源码顺序

**[L1–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1-L45)**　cargo 子命令取代原先仓库内的任务执行器，让示例、独立工程、检查、诊断、部署共用入口。artifact_identity、backend、backend_source 和平台能力独立于具体命令。

**[L46–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L46-L67)**　`Cli` 用 cargo-oxide 作为程序名、cargo oxide 作为帮助里的用法。全局 materialize_cubin 允许改变设备代码完成的阶段，只有部分命令支持这个请求。

**[L68–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L68-L106)**　两个隐藏入口让子进程在实际启动环境里发现工具身份或解释调试策略。Run 则区分示例、目标、主机特性、设备专属特性和多二进制选择。

**[L107–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L107-L130)**　no_fmad、行号、完整调试、unchecked_indexing 分属数值、可观测性和安全约束。最后一项去掉边界检查，调用方必须另保下标有效。尾部参数通过分隔符原样传给应用。

**[L131–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L131-L175)**　Sanitize 在运行前再加一层工具。工具也接受自己的选项，因此可以有第二个 `--` 划分最终传给应用的内容。

**[L176–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L176-L230)**　Build 有单独的 debug_assertions 控制，与设备调试信息分开。目录、owner、可重复 cfg、额外 Cargo 参数使这条命令还可以操作任意最终目标。

**[L231–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L231-L269)**　FuzzSchedule 默认取半开种子 0..100、强度 1、每变体 10 秒、发现后共跑 3 次。输出差异、疑似设备卡住后是否继续、要不要失败退出都可独立选择。

**[L270–351](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L270-L351)**　Test 走 Cargo 透传，允许空参数。EmitLtoir 要明确 arch，输出仍待链接的 LTOIR 和配套记录，供 Tile 或 C++ 消费。

**[L352–413](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L352-L413)**　Tilelib 需要同样的目标，还要核对实现 ABI、生成声明与实现、选择静态库或 provider。library_optional 处理汇编器能力不足的情形，须核对最后到底生成了什么。

**[L414–504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L414-L504)**　Pipeline 查看中间阶段。Debug 选择程序、调试前端与界面。List 负责发现。Inspect 需要设备代码参数以便查看最终 PTX，不支持提前固定 cubin 的选项。

**[L505–557](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L505-L557)**　LeanExport 接受演示、样例或文件，配函数、特性与架构。Fmt、New、Clean、Doctor、Setup、Update 和 Toolchain 把开发环境管理放到同一命令树。

**[L558–591](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L558-L591)**　工具链安装按具体工具枚举，这里只有固定的 Linux CUTLASS。四种 sanitizer 由 `SanitizerTool::as_str` 转为进程参数。

**[L592–602](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L592-L602)**　`split_sanitizer_and_application_args` 作用于 clap 已经分出的尾段，再找第一个分隔符。`has_passthrough_separator` 检查原参数，因此能看出 `build --` 和 `build` 的区别。

**[L603–654](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L603-L654)**　`use_build_passthrough` 直接复用 `build_passthrough_trigger` 是否返回 Some。显式分隔符和额外参数优先解释，其次 target-dir、crate 过滤和设备 cfg。诊断次序和选择构建模式共用判断，新增触发器必须提供解释。

**[L655–681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L655-L681)**　`validate_materialization_cli` 先处理与 --emit-nvvm-ir 的冲突，再允许 run、sanitize、build、test、pipeline、debug。调用者请求的中间产物会被提前固化消耗，不能同时满足。

**[L682–743](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L682-L743)**　调度需要可改写 PTX，inspect 要显示 PTX，LTOIR 和 tilelib 需要未完成链接的产物。再逐个拒绝无需编译设备代码的命令和内部辅助入口。

**[L744–768](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L744-L768)**　`fuzz_schedule_disposition` 将基线结局、线索总数和命令行策略合并。Declined 仍是正常结束，Broken 不能作对照，只有可用基线且开启严格模式才因线索数失败。

**[L769–790](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L769-L790)**　`main` 只去掉 argv 第二项恰为 oxide 的情况，同时支持 Cargo 子命令和别名路径。先看分隔符，再解析，最后在分派之前检查全局选项冲突。

**[L791–836](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L791-L836)**　两个辅助命令直接打印。Run 先解析工程和示例名，再查输出目标约束，折叠调试策略后把编译参数、bin 和应用参数分开传递。

**[L837–870](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L837-L870)**　Sanitize 强制不用 emit_nvvm_ir，按前面的约定拆两份尾参，分别送给工具与程序。架构校验仍与提前固化模式共用。

**[L871–919](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L871-L919)**　Build 先用五个信号选模式。普通模式解析示例名、检查目标、提示默认架构，交给 codegen_build。设备专属 features 在这里与普通 features 一起传入。

**[L920–963](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L920-L963)**　透传模式拒绝同时带示例名，退出码 2 并明确指出触发项。[透传选项](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L63-L78) 收到 features、过滤器、设备 cfg、目标目录和额外 cargo_args，未传普通分支的 device_features 字段。

**[L964–1010](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L964-L1010)**　FuzzSchedule 解析半开范围，从当前程序路径和 codegen 位置找构建工具与工作区，再组装 [CampaignOptions](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L54-L75)。无法解析范围和无法定位可执行文件的退出码不同。

**[L1011–1040](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1011-L1040)**　先看基线再看首轮线索数量。主动谢绝只在 stderr 留提示。基线损坏、严格模式命中或整个实验报错则以 1 退出。没有额外检查每个种子的确认次数或工具失败数。

**[L1041–1080](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1041-L1080)**　Test 使用同一透传接口，示例专属 features 为空，emit_nvvm_ir 与 debug_assertions 固定 false。Cargo 自己仍能通过尾部参数选择测试 profile。

**[L1081–1136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1081-L1136)**　EmitLtoir 和 Tilelib 均先找工程与样例，arch 在解析时已经必填。只有后者额外收 provider、可选生成库、打印接口和实现等参数。

**[L1137–1210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1137-L1210)**　Pipeline 与 Run、Build 共用输出约束。Inspect 直接转到 PTX 查看入口。Debug 将选定 bin、cgdb、tui 和固化选择一并传入。

**[L1211–1242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1211-L1242)**　List、LeanExport 和 Fmt 取得被动上下文。仅获取仓库结构时可避开不必要的下载与构建。后续命令主体仍可有自己的动作。

**[L1243–1261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1243-L1261)**　New 直接建项目。Clean 与 Doctor 也被动查位置，尤其让环境诊断可以在后端尚未就绪时运行。Setup 专用解析，避免在它构建之前又构建一次。

**[L1262–1285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1262-L1285)**　Update 先被动决定更新方案，避免清理旧缓存前先填一次。Toolchain 安装由专门模块负责，错误指出哪一项安装失败。

**[L1286–1313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1286-L1313)**　`resolve_example_name` 优先显式名字，独立项目可取当前目录名。在工作区不猜例子名，报错列出可查位置和 list 命令。

**[L1314–1343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1314-L1343)**　`validate_output_arch` 只在输出 NVVM IR 或预生成 cubin 时强制有目标来源。可由参数、环境或项目配置提供。普通运行时的本地设备探测不替代这里的要求。

**[L1344–1375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1344-L1375)**　`strings` 为测试转换参数。调度策略用例分别覆盖两种严格度下的主动谢绝、基线损坏、命中数大于零。

**[L1376–1465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1376-L1465)**　Clean 无参解析，Lean 演示、含空格文件路径和按样例输入三种情况分别测试。update force 与固定 CUTLASS 安装只验证解析，未执行这些管理动作。

**[L1466–1533](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1466-L1533)**　嵌套透传用例保留 Cargo 的第二个分隔符及其后面的测试参数。Build 与 Run 的普通调用还要单独接收 --device-features。

**[L1534–1612](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1534-L1612)**　先后两个位置都能接收全局固化开关。专门列出不适用命令，确认先能解析、再语义拒绝。run、build、pipeline 分别验证与显式 IR 的冲突。

**[L1613–1691](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1613-L1691)**　测试空尾部的两个含义，debug_assertions 默认关闭且能主动打开。测试透传还核对 FMA、unchecked_indexing 与 Cargo -p 的分工。

**[L1692–1783](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1692-L1783)**　Run 带分隔符时保留位置参数与开关，不带时是空向量。Sanitize 核对 racecheck、内核名筛选、第二个分隔符和默认 memcheck。

**[L1784–1863](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1784-L1863)**　Debug 能指定 bin、特性和 TUI。再用五种单独信号覆盖透传模式，逐个核对消息会报告触发它的那一个。多个原因齐备优先显示分隔符。

**[L1864–1938](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1864-L1938)**　List 的人读和 JSON 模式分别核查，并拒绝固化。Inspect 核对样例、目标、特性、日志与两个代码生成开关，调试选项仍取默认。

**[L1939–1997](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1939-L1997)**　Tilelib 必须给目标，测试输出路径和 optional、print 的开关值。命令行解析通过仍需真正执行打包和汇编才能保证得到可用库。

**[L1998–2041](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1998-L2041)**　设备调试的解析测试先核对原始布尔量，再穷举两项的四种组合。Full 优先，再是 LineTables，全无时为 Off，以便下游保留外层环境。

</details>

<details>
<summary>按函数名查定义（39 项）</summary>

## 直接查定义

[`SanitizerTool::as_str` L582](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L582-L589) · [`split_sanitizer_and_application_args` L592](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L592-L597) · [`has_passthrough_separator` L599](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L599-L601) · [`use_build_passthrough` L606](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L606-L621) · [`build_passthrough_trigger` L635](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L635-L653) · [`validate_materialization_cli` L655](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L655-L742) · [`fuzz_schedule_disposition` L752](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L752-L767) · [`main` L769](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L769-L1284) · [`resolve_example_name` L1291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1291-L1312) · [`validate_output_arch` L1318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1318-L1342) · [`tests::strings` L1348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1348-L1350) · [`tests::schedule_cli_exit_policy_keeps_declines_distinct_from_findings` L1353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1353-L1374) · [`tests::clean_parser_accepts_command_without_arguments` L1377](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1377-L1382) · [`tests::lean_export_parser_accepts_demo_and_paired_custom_input` L1385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1385-L1433) · [`tests::update_parser_accepts_force_flag` L1436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1436-L1450) · [`tests::toolchain_parser_accepts_pinned_cutlass_install` L1453](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1453-L1464) · [`tests::build_parser_preserves_nested_cargo_and_test_separators` L1467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1467-L1497) · [`tests::interop_commands_accept_device_only_features` L1500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1500-L1532) · [`tests::materialize_cubin_is_a_global_codegen_option` L1535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1535-L1558) · [`tests::materialize_cubin_rejects_non_codegen_subcommands` L1561](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1561-L1592) · [`tests::materialize_cubin_rejects_explicit_nvvm_ir_output` L1595](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1595-L1611) · [`tests::empty_test_and_explicit_empty_build_passthrough_are_distinct` L1614](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1614-L1647) · [`tests::build_parser_accepts_debug_assertions` L1650](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1650-L1660) · [`tests::test_parser_accepts_codegen_flags` L1663](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1663-L1690) · [`tests::run_parser_forwards_trailing_application_args` L1693](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1693-L1712) · [`tests::run_parser_defaults_to_no_application_args` L1715](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1715-L1723) · [`tests::sanitize_parser_accepts_tool_and_trailing_sanitizer_args` L1726](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1726-L1751) · [`tests::sanitize_args_split_at_second_separator_for_application_args` L1754](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1754-L1771) · [`tests::sanitize_parser_defaults_to_memcheck` L1774](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1774-L1782) · [`tests::debug_parser_accepts_bin_and_features` L1785](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1785-L1812) · [`tests::build_mode_uses_only_unambiguous_passthrough_signals` L1815](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1815-L1822) · [`tests::each_passthrough_signal_names_itself_in_the_diagnostic` L1828](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1828-L1862) · [`tests::list_parser_defaults_to_human_output` L1865](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1865-L1873) · [`tests::list_parser_accepts_json_output` L1876](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1876-L1885) · [`tests::materialize_cubin_rejects_list` L1888](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1888-L1897) · [`tests::inspect_parser_accepts_codegen_options` L1900](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1900-L1937) · [`tests::tilelib_parser_requires_arch_and_accepts_its_flags` L1940](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1940-L1996) · [`tests::parser_accepts_device_debug_flags` L1999](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1999-L2026) · [`tests::device_debug_flags_resolve_in_nvcc_order` L2029](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L2029-L2040)

</details>

<details>
<summary>同包文件与测试（4 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cargo-oxide/src/commands/mod.rs](183-mod.rs.md)<br>cargo-oxide · 一个命令入口背后有哪些职责 | 58 | 4 | 0 |
| [cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs](184-passthrough.rs.md)<br>cargo-oxide · 让参数透传也能保留正确的缓存范围 | 391 | 14 | 15 |
| [cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs](190-tilelib.rs.md)<br>cargo-oxide · 两组身份，三种产物与真正的打包边界 | 896 | 23 | 21 |
| [cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs](191-tilelib_provider.rs.md)<br>cargo-oxide · 为何 provider 不在 CLI 的直接依赖里 | 219 | 13 | 5 |

</details>
