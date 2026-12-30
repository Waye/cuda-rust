# rustc-codegen-cuda · 一次类型检查，两条生成路径，最后一次链接

[逐段目录](../../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs) · 1747 行 · 48 段 · 46 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

rustc 完成前端分析后，设备函数交给 GPU 编译链，主机代码仍由 LLVM 后端处理。设备包随后随主机产物一起链接。　[L629–963](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963)

**接着读**　[rustc 桥接](2577-device_codegen.rs.md) → [MIR 导入](../mir-importer/README.md) → [设备包](../oxide-artifacts/README.md)

## 编译追踪

[06 · 泛型入口](../../../map/compiler.md#step-06)　[收集设备实例](2576-collector.rs.md) → [核对合并要求](2580-materialize.rs.md)

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [collector.rs](2576-collector.rs.md) | 选读 473 / 4,262 行 | 8 | 93 |
| [materialize.rs](2580-materialize.rs.md) | 选读 84 / 425 行 | 3 | 19 |

</details>

<details>
<summary>逐段核对原文（48 段）</summary>

先找 629、955 和 983。第一处在宿主目标已确定时截取设备可达实例，第二处照常请求 LLVM 生成宿主代码，第三处才把设备包的宿主对象追加到链接列表。读完再倒回 1474 找动态加载的入口。两条路径有先后关系，不能从开头的并排示意图推断它们同时执行。

## 按源码顺序

**[L1–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1-L87)**　文件开头的分层图介绍 rustc 前端、设备收集器、导入器与 LLVM 后端。图中经 llc 到 PTX 是一条路径，实际还有 NVVM IR、LTOIR 与成品 cubin，见 L1063。

**[L88–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L88-L141)**　后端拿到优化过的 MIR。在此之前两端已经共享部分优化选择。跨 crate 非泛型函数需要能读到 MIR，`always-encode-mir` 解决仅有调用没有定义的情况。这里把 unwind 边视为不可达，注释并未要求用户一律设置 panic=abort。

**[L142–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L142-L168)**　为什么禁用 JumpThreading？图例将两条分支共享的一个屏障复制成两个站点。单个线程看见的动作可以相同，线程间的汇合关系却可能改变。这个理由与后面能否优化算术是两件事。

**[L169–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L169-L235)**　设备侧过滤关心定义所属的 crate。显示为 std 的 Option 可能定义在 core。还要区分禁止项与跳过的格式化或 panic 路径。文件中的 no_std 说明应结合实际收集器和单源示例阅读。

**[L236–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L236-L306)**　单源 vecadd 示例给出标记、编译参数和环境开关。图中的 .so 路径仅是例子。私有模块各自负责搜集、跨接口传递、生成 intrinsic 表与提前编译设备产物。

**[L307–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L307-L350)**　rustc_private 引入编译器内部接口，rustc_public 与 bridge 过渡到导入器可见的表示。保留标准 LLVM 后端来处理宿主目标、工作产物和链接。

**[L351–377](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L351-L377)**　`CudaCodegenBackend` 持有设置与 trait 对象。`CudaOngoingCodegen` 把 LLVM 未完成的任务和额外宿主对象路径一起带过 dyn Any 边界。进程内计数器另作文件去重。

**[L378–404](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L378-L404)**　`CudaCodegenConfig` 把设备后端选项保存成 Result，允许加载插件时读环境，在 rustc 已能生成诊断时报告配置错误。输出目录、MLIR 路径和筛选器彼此独立。

**[L405–465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L405-L465)**　`from_env` 多个开关依据变量能否读取，写成字符串 0 也可能开启。MLIR 路径用 var_os，profile 去掉两端空格并过滤空值。`allows_device_codegen_for` 在无过滤器时放行，Default 独立选择原生路径并关闭 dump。

**[L466–530](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L466-L530)**　`device_backend_from_env` 区分缺失和不可解码，只有 CUTLASS 分支解析 2 或 3 两个优化级。`parse_device_backend` 默认 native，另一路要非空库路径并保留 profile。错误提示要求绝对路径，当前函数只验非空。BACKEND 和 DEVICE_BACKEND 指向不同层。

**[L531–552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L531-L552)**　`device_backend_conflicts_with_materialization` 阻止两处同时生产最终 cubin。`normalize_device_crate_name` 和 `parse_device_codegen_crates` 修剪、横线转下划线、去重，空集合视为未设。

**[L553–567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L553-L567)**　`should_codegen_device_crate` 同时要求有设备代码且命中 owner。`reject_unsupported_codegen_protocol` 使用指纹存在和老入口同时出现这一条件，独立于 owner。

**[L568–601](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L568-L601)**　`name` 标识 cuda。`init` 不为每个依赖打印消息，`print_version` 报两层版本。`target_cpu`、`target_config`、`provide` 都委托宿主 LLVM。

**[L602–643](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L602-L643)**　`codegen_crate` 的流程草图和入口。with_no_trimmed_paths 避免打印路径时触发额外诊断状态，先检查设备后端配置再查 mono 分区，分别数 kernel 与 device fn。

**[L644–656](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L644-L656)**　旧宏展开缺少作用域缓存协议时，在 owner 过滤前失败。否则这次跳过的 crate 下次被选中时可能沿用过期输出。

**[L657–674](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L657-L674)**　用本地 crate 名判断 owner。只要存在设备根就先检查宿主的指针宽度和端序。纯宿主依赖不受此数据模型约束，未命中 owner 的设备 crate 仍会被检查。

**[L675–712](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L675-L712)**　筛选后决定是否真正编译。被排除而含 kernel 的 crate 仍为老宏补一个弱锚点对象，不携带设备包，避免旧宿主引用导致链接失败。

**[L713–743](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L713-L743)**　只为命中的设备 crate 报数量。解析提前生成 cubin 的请求，阻止与 CUTLASS 路径冲突。失败从 rustc 返回，不能任意退回另一种产物。

**[L744–772](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L744-L772)**　收集所有设备可达函数与设备 extern，再据外部引用和是否需要合并 PTX 检查提前编译是否成立。verbose 可另列 MIR 信息。

**[L773–805](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L773-L805)**　设备配置按本地 crate 命名，未设目录时退至当前路径。持有跨进程输出锁覆盖生成、嵌入与 tile 描述写入。同一目录下并行的 lib 与 test 可能共用文件基名。

**[L806–847](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L806-L847)**　仅在调用 generate_device_code 周围替换全局 panic hook，并在栈尚存在时按配置捕捉 backtrace。catch_unwind 之后恢复。此设计依赖入口处近似单线程的假设，不能把这个窗口随意扩大。

**[L848–872](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L848-L872)**　对捕获的 panic 区分字符串和不透明载荷，尝试显示调用栈，将错误归因到 cuda-oxide。设备后端内部断言与用户的普通编译错误分开处理。

**[L873–914](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L873-L914)**　成功分支发出提示警告。存在产物才尝试构造对象，写入成功追加路径。没有可嵌入产物、构造失败都立即终止，杜绝只编译宿主造成成功假象。

**[L915–952](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L915-L952)**　非空 tile_exports 才写额外 JSON。桥接调用普通 Err 也 fatal，避免运行时悄悄加载旧 PTX。没有命中设备路径时整段直接得到 None。

**[L953–964](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L964)**　LLVM 接手整个宿主 crate，返回值与嵌入对象一起装箱。只分流设备可达部分并未从 rustc 的宿主输入中删除源码。

**[L965–1011](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L1011)**　`join_codegen` 取回具体状态，先让 LLVM 完成原来的工作，再为每个额外对象追加一个 Regular 模块，其他中间输出留空，保留原工作产物。`link` 直接传给 LLVM。

**[L1012–1030](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1012-L1030)**　`write_tile_export_descriptions` 生成同名 .tileexports.json，可供 tilelib 单独消费。设备包本身无需理解 Tile 接口的描述语法。

**[L1031–1062](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1031-L1062)**　`write_device_artifact_object` 用包名标识 bundle，只把 kernel 列入预期入口。提前生成 cubin 后才拿资源报告做溢出诊断，后续使用替换过的产物。

**[L1063–1088](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1063-L1088)**　区分四种载荷。NVVM IR、LTOIR 与本次提前编译生成的 cubin 保留 FMA 和调试策略。普通 PTX 及已是 cubin 的输入走兼容头部，这会影响如何解释读回的默认值。

**[L1089–1119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1089-L1119)**　对每一个收集函数写出导出名与 Kernel 或 DeviceFunction 身份。生成 blob 后在 .oxart 起点定义锚点。rlib 的成员要有外部引用才能被链接器抽出，只有设备字节可能在链接时被丢掉。

**[L1120–1150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1120-L1150)**　按包名与版本生成旧符号，按目标再区分 crate 和 binary 名字生成 v2。筛选模式保留旧版弱别名，避免一个被过滤的目标遮蔽真正出包的目标。

**[L1151–1173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1151-L1173)**　`local_foreign_fn_link_symbols` 从 HIR 的外部函数取实际链接名，只保留指定 ASCII 字符并排序去重，为 Windows COFF 的备用符号准备输入。遍历本身没有仅限某个属性。

**[L1174–1197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1174-L1197)**　`embedded_compile_options` 将三种调试等级映射到包策略。未携带策略时统一返回默认值以维持旧包字节兼容。

**[L1198–1222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1198-L1222)**　`MaterializedDeviceArtifact` 除字节还带逐内核资源用量。选择部署前编译能减少首次加载工作，代价是绑定目标架构。`materialize_artifact_for_embedding` 无请求时返回 None。

**[L1223–1265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1223-L1265)**　按调试策略把 NVVM IR 或 LTOIR 分给不同编译入口，传入预期 kernel。PTX 和已有 cubin 明确返回错误，随后把成功结果改名并标记为 Cubin。

**[L1266–1320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1266-L1320)**　`emit_launch_bounds_spill_warnings` 只在资源报告有 spill、存在 bounds、找到相应内核时定位源码。实际判断禁用变量是否存在。区分最小驻留块数与普通线程上限给建议，报告存取字节数与可选寄存器数。

**[L1321–1346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1321-L1346)**　`emit_hint_warnings` 将未采纳的循环提示纳入 rustc 诊断。能定位时附 span，不能时退回纯警告并尽力保留位置，Cargo 的 JSON 输出也能看见。

**[L1347–1382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1347-L1382)**　`annotation_span` 用同名源文件与一基行、字符列查找起点。按 char_indices 转字节偏移，尝试覆盖到第一个右中括号。它按单行构造提示范围，不解析完整嵌套属性。

**[L1383–1414](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1383-L1414)**　`write_filtered_artifact_anchor_object` 单独生成兼容锚点。`write_artifact_object` 在输出目录下按 crate 和宿主 target 分类，进程号、Relaxed 计数器和用途区别不同临时文件。这里只需要序号唯一性。

**[L1415–1446](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1415-L1446)**　对 OSABI 为 0 的 ELF 字节副本填入 GNU 标记，目的是让 AArch64 的 GNU ld 保留 .oxart。条件本身不检查具体机器。`embedded_object_extension` 对 Windows 用 obj。`sanitize_path_component` 仅保留简单字符。

**[L1447–1488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1447-L1488)**　`__rustc_codegen_backend` 由固定未改名符号提供。rustc 动态加载后读取环境、构造原生 LLVM 后端并装箱。没有设备代码的依赖也要经过此入口，故避免启动时打印。

**[L1489–1516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1489-L1516)**　`host_target_supported` 先检查 64 位，再查小端。宿主 MIR 已携带 usize 等布局信息，这两个条件是入口筛查，不能据此推导所有自定义类型 ABI 相同。

**[L1517–1538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1517-L1538)**　两个目标测试覆盖 64 位小端成功、32 位或大端失败与双错时先报位宽。

**[L1539–1590](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1539-L1590)**　四个选择器测试覆盖默认与显式 native、缺库路径、未知选择器的诊断和显式 profile。检查配置结构无需加载外部编译器。

**[L1591–1646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1591-L1646)**　冲突测试固定三个组合。owner 测试分别验证归一化、重复、未命中、无设备代码、未设置与全空列表。

**[L1647–1663](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1647-L1663)**　旧协议测试在 owner 未命中时也要求拒绝。它钉住了缓存正确性检查与产物筛选的先后关系。

**[L1664–1716](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1664-L1716)**　构造假 cubin 并解析包，核对架构、两类入口、禁止 FMA 和行表。仅验证序列化策略，假载荷没有交给驱动。

**[L1717–1747](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1717-L1747)**　普通 PTX 测试确认魔数、版本 1、默认允许 FMA、关闭调试与字节原样返回。这个对照解释了为何不能用包头反推该 PTX 所有上游编译开关。

</details>

<details>
<summary>按函数名查定义（46 项）</summary>

## 直接查定义

[`CudaCodegenConfig::from_env` L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L420-L441) · [`CudaCodegenConfig::allows_device_codegen_for` L443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L443-L447) · [`Default for CudaCodegenConfig::default` L451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L451-L463) · [`device_backend_from_env` L466](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L466-L503) · [`parse_device_backend` L505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L505-L529) · [`device_backend_conflicts_with_materialization` L531](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L531-L536) · [`normalize_device_crate_name` L538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L538-L540) · [`parse_device_codegen_crates` L542](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L542-L551) · [`should_codegen_device_crate` L553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L553-L559) · [`reject_unsupported_codegen_protocol` L561](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L561-L566) · [`CodegenBackend for CudaCodegenBackend::name` L569](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L569-L571) · [`CodegenBackend for CudaCodegenBackend::init` L573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L573-L579) · [`CodegenBackend for CudaCodegenBackend::print_version` L581](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L581-L587) · [`CodegenBackend for CudaCodegenBackend::target_cpu` L589](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L589-L591) · [`CodegenBackend for CudaCodegenBackend::target_config` L593](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L593-L595) · [`CodegenBackend for CudaCodegenBackend::provide` L597](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L597-L600) · [`CodegenBackend for CudaCodegenBackend::codegen_crate` L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963) · [`CodegenBackend for CudaCodegenBackend::join_codegen` L965](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L997) · [`CodegenBackend for CudaCodegenBackend::link` L999](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L999-L1009) · [`write_tile_export_descriptions` L1016](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1016-L1029) · [`write_device_artifact_object` L1032](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1032-L1149) · [`local_foreign_fn_link_symbols` L1155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1155-L1172) · [`embedded_compile_options` L1174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1174-L1196) · [`materialize_artifact_for_embedding` L1213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264) · [`emit_launch_bounds_spill_warnings` L1272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1272-L1319) · [`emit_hint_warnings` L1325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1325-L1345) · [`annotation_span` L1349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1349-L1381) · [`write_filtered_artifact_anchor_object` L1383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1383-L1394) · [`write_artifact_object` L1396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1396-L1426) · [`embedded_object_extension` L1430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1430-L1436) · [`sanitize_path_component` L1438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1438-L1445) · [`__rustc_codegen_backend` L1474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1474-L1487) · [`host_target_supported` L1497](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1497-L1515) · [`tests::host_targets_that_match_the_ptx_data_model_are_accepted` L1522](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1522-L1525) · [`tests::hosts_with_a_different_pointer_width_or_byte_order_are_refused` L1528](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1528-L1537) · [`tests::device_backend_selector_keeps_native_as_the_explicit_default` L1540](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1540-L1549) · [`tests::cutlass_selector_requires_the_official_compiler_library` L1552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1552-L1568) · [`tests::device_backend_selector_rejects_unknown_values` L1571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1571-L1575) · [`tests::device_backend_preserves_explicit_primitives_profile` L1578](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1578-L1589) · [`tests::cutlass_backend_conflicts_with_a_second_cubin_producer` L1592](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1592-L1607) · [`tests::device_codegen_owner_filter_normalizes_and_matches_crate_names` L1610](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1610-L1629) · [`tests::absent_owner_filter_allows_device_codegen_for_every_crate` L1632](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1632-L1636) · [`tests::empty_owner_filter_is_treated_as_unset` L1639](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1639-L1645) · [`tests::scoped_cache_protocol_rejects_old_roots_even_when_codegen_would_be_filtered` L1648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1648-L1662) · [`tests::materialized_cubin_keeps_target_entries_and_no_fmad_policy` L1665](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1665-L1715) · [`tests::ordinary_ptx_keeps_legacy_default_bundle_header` L1718](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1718-L1746)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs](2577-device_codegen.rs.md)<br>rustc-codegen-cuda · 哪些 rustc 事实必须带到导入器 | 1542 | 36 | 29 |

</details>
