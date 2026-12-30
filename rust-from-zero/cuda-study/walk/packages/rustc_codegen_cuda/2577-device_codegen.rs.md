# rustc-codegen-cuda · 哪些 rustc 事实必须带到导入器

[逐段目录](../../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs) · 1542 行 · 36 段 · 29 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

rustc 内部实例带有编译器上下文。桥接代码在正确的线程和上下文里把它转换为导入器能够使用的表示。　[L1–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1-L95)

<details>
<summary>逐段核对原文（36 段）</summary>

两份同名 CollectedFunction 是理解这一层的捷径。收集器存 Instance、入口标记、导出名。导入器还需要实例化的控制流、内联意图和调试信息。搜 L1219 可以看到桥接前后到底多了什么。文首图只画主线，真实桥接还处理 extern ABI 与变量身份。

## 按源码顺序

**[L1–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1-L95)**　rustc_middle 的实例带编译器生命周期，导入器用 rustc_public。run 在当前线程建立转换表，stable 在这个窗口内取得导入器认识的身份。注释中的主要动机是复用现有导入器、隔离私有接口变化，仍须匹配 rustc 版本。

**[L96–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L96-L154)**　`DeviceExternTypePosition` 区分参数、返回和所指内存。`rustc_ty_to_device_extern_type` 遇 c_void 只在指针后视为字节，其余位置拒绝。这条规则面向外部设备函数，不是宿主启动 kernel 的打包规则。

**[L155–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L155-L183)**　两个整数闭包保留 8、16 位本体，按有无符号附加 signext 或 zeroext。32、64 位直接通过。指针内的整数描述存储不做这种扩展。128 位按值被拒绝。

**[L184–231](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L184-L231)**　isize 与 usize 都映射 64，f16、f32、f64 直接映射，f128 失败。透明 ADT 交给 rustc 布局引擎剥层，找不到有效字段就停止，避免按源码字段顺序猜。

**[L232–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L232-L276)**　裸指针与引用递归到 pointee，单元指针按字节，数组仅在所指类型中且长度是常量才接受。空元组返回 void。bool 按值是一位加零扩展，背后存储是一字节，char 走 32 位。未知和发散返回明确报错。

**[L277–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L277-L331)**　`DeviceCodegenResult` 中 ptx_path 有时只是预期路径。真正嵌入的内容存于可选 artifact，另存浮点策略、调试级别、逐内核 launch bounds 与提示，后续步骤仍要使用。

**[L332–385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L332-L385)**　`DeviceCodegenArtifactKind` 指明四种格式。`DeviceCodegenArtifact` 保存名字和原始字节。`DeviceCodegenConfig` 是当前 crate 的设备设置，默认使用当前目录、kernel 名、native 与关闭的诊断。

**[L386–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L386-L418)**　`build_debug_source_scope_map` 从 rustc 作用域取父级和内联调用点，用当前实例实参具体化 callee，处理宏展开的来源并保留完整名称。

**[L419–464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L419-L464)**　语句和终结指令都记录位置与 scope id，按文件、行、列、作用域排序去重。`debug_position_from_span` 在没有文件或行列为零时放弃该位置。

**[L465–488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L465-L488)**　`monomorphized_mir_for_statement_debug_info` 在需要时重建经替换与归一化的内部 MIR。按当前 rustc 的 intrinsic 与匿名常量规则处理。这里只读带位置的调试信息。

**[L489–541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L489-L541)**　`collect_statement_debug_info` 将 AssignRef 连同可能含运行期下标的 place 转成公共接口表示，InvalidAssign 单独标出失效。转换依赖 run 内有效的表。每块保留各条语句之前和最后终结指令之前两类事件。

**[L542–590](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L542-L590)**　`OwnedStaticDebugIdentity` 并列保存源身份和实际存储。`shared_static_debug_storage` 对类型别名先归一化，限定 cuda_device 定义，再以规范路径分辨 SharedArray 与 Barrier。两者用共享存储，普通全局量走另一地址空间。

**[L591–614](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L591-L614)**　`static_is_function_local` 逐级追溯 fn、关联函数、闭包。rustc 的 nested 标志指匿名分配，不能用来断定命名静态量是否是函数局部。

**[L615–669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L615-L669)**　`StaticDebugProvenance::new` 将设备实例中的常量作为起点。`record_static` 保存定义并在能求值时纳入初始化器的重定位。`record_const_value` 对标量指针、间接值和切片登记分配 id。

**[L670–712](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L670-L712)**　`drain_allocations` 单独按分配去重，继续跟踪静态项和内存内的来源，跳过函数、虚表和类型身份。`visit_const_operand` 结合当前具体实例求值并继续访问子项。这里在构造调试信息，求值失败不会加入待处理栈。

**[L713–752](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L713-L752)**　`static_debug_namespace` 从静态变量的父级向上找，优先使用 kernel 的导出名，其他条目借助 rustc 的命名方式，最后反转。无法表达的段会让结果缺失。

**[L753–786](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L753-L786)**　`collect_static_debug_identities` 扫描已选设备实例的函数体并追踪常量引用，能覆盖上游静态项。按路径排序，先排除匿名嵌套分配再问类型，避免把纯宿主 CGU 所有静态量都搬过来。

**[L787–818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L787-L818)**　把源名、命名空间、定义位置、单元可见性组合到身份中。缺失命名空间或定义 span 报转换错误。只有共享类存储才额外计算函数局部标记。

**[L819–862](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L819-L862)**　`DeviceCodegenError` 区分空集合、桥接环境、前端转换、流水线、外部签名和 IO。Display 为每类加上下文，From 将文件错误保留为 IO。PtxGeneration 也被复用于其他产物路径。

**[L863–885](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L863-L885)**　`is_generic_device_collector_boundary` 认出需要自身单态化且有保留设备符号的函数。宏强制 never 是为了让宿主收集器看见边界。若照搬到设备端，会阻断常量折叠。此判据依赖宏当前属性顺序。

**[L886–958](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L886-L958)**　`generate_device_code` 接受三组输入，外加 tcx。空函数列表才返回 NoKernels，并没有在这里要求必有 is_kernel。详细模式列出设备函数和外部声明的效果属性。

**[L959–993](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L959-L993)**　预先保存导出名和作用域，仍能访问 TyCtxt 时核对设备 extern 的完整签名，限定无 unwind 的 C ABI 和固定参数个数。

**[L994–1031](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L994-L1031)**　逐个转换参数、返回值。错误带符号和出错的具体位置，成功的声明携带 convergent、pure、readonly 标记。收集任何一项失败就整体退出。

**[L1032–1094](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1032-L1094)**　复制当前编译设置，按调试级别决定是否遍历静态量。开启原始 MIR 输出时列局部、变量调试信息、块、语句和终结指令，使用完整路径打印。

**[L1095–1128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1095-L1128)**　进入 run 前从 rustc 读取内联意图，保留 hint、always 和用户 never，跳过宏为泛型设备函数制造的收集边界。另算出每个实例允许经过哪些控制流边。

**[L1129–1177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1129-L1177)**　保护同名输出直至读回。run 内把静态定义转到公共表示，SharedArray 走专门的变量描述。无法准确描述的类型可省略单条调试记录，若同一全局键的身份互相矛盾则中止。

**[L1178–1218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1178-L1218)**　将几个按同一函数顺序产生的表 zip 在一起。逐个 stable(instance)，按需取语句级记录。无实际工作的 drop shim 会降成直接分支，桥接时复用同一判据，避免翻译永不会调用的 shim。

**[L1219–1232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1219-L1232)**　第二种 `CollectedFunction` 包含块数与具体后继、入口身份、导出名、源码作用域、语句记录和内联意图。上游若改变任一列表顺序，zip 本身不会校对对应关系。

**[L1233–1266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1233-L1266)**　分别读取 NVVM IR 开关、强制目标、设备提示和禁用 FMA 的请求。局部全局符号还使用 stable_crate_id 作为区分字段，同一依赖在两个使用者内生成的模块可能会在加载时合并。

**[L1267–1310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1267-L1310)**　`PipelineConfig` 汇总参数。仍在当前转换表内解析 FnOnce::Output、Index 和 IndexMut 的既知定义，再带实例、外部签名和设置调用 run_pipeline。文字路径不能替代这些定义身份。

**[L1311–1342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1311-L1342)**　外层 Result 属于 rustc_internal::run，内层属于流水线。先按声明读回选中的产物，仅 PTX 解码成 UTF-8。其他格式按字节传递。

**[L1343–1366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1343-L1366)**　把路径、目标、产物、策略、启动上限和警告返回后端。流水线报错和上下文报错各自转换。即便读回返回 None，[上层嵌入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L914) 仍会终止含设备代码的构建。

**[L1367–1401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1367-L1401)**　`device_debug_kind` 读取覆盖值，`device_debug_kind_with_override` 共用 finalizer 的别名解析。无有效覆盖时即使 rustc 选择 Full，设备这边也只生成行表。完整变量调试需独立选择。

**[L1402–1427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1427)**　`read_compilation_artifact` 用 artifact_kind 定格式，用 artifact_path 读字节。缺文件为 None，其他 IO 失败直接返回。文件名不可用才回退到通用名字，不根据旁边旧文件择新。

**[L1428–1478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1428-L1478)**　默认设置测试确认 native。调试测试分别固定 rustc 到设备级别的映射以及 off、混合大小写行表、full、2 的覆盖。

**[L1479–1542](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1479-L1542)**　两个临时目录测试分别在旁边放 stale PTX 和只放 cubin，验证实际读取声明指定的文件。unique_temp_dir 用进程号和纳秒时间区分测例。

</details>

<details>
<summary>按函数名查定义（29 项）</summary>

## 直接查定义

[`rustc_ty_to_device_extern_type` L139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L139-L275) · [`Default for DeviceCodegenConfig::default` L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L371-L383) · [`build_debug_source_scope_map` L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L386-L449) · [`debug_position_from_span` L451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L451-L463) · [`monomorphized_mir_for_statement_debug_info` L469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L469-L487) · [`collect_statement_debug_info` L498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L498-L540) · [`collect_statement_debug_info::convert` L505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L505-L519) · [`shared_static_debug_storage` L559](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L559-L589) · [`static_is_function_local` L596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L596-L613) · [`StaticDebugProvenance<'tcx>::new` L633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L633-L641) · [`StaticDebugProvenance<'tcx>::record_static` L643](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L643-L657) · [`StaticDebugProvenance<'tcx>::record_const_value` L659](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L659-L668) · [`StaticDebugProvenance<'tcx>::drain_allocations` L670](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L670-L691) · [`Visitor<'tcx> for StaticDebugProvenance<'tcx>::visit_const_operand` L695](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L695-L710) · [`static_debug_namespace` L713](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L713-L751) · [`collect_static_debug_identities` L753](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L753-L817) · [`std::fmt::Display for DeviceCodegenError::fmt` L841](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L841-L852) · [`From<std::io::Error> for DeviceCodegenError::from` L858](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L858-L860) · [`is_generic_device_collector_boundary` L878](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L878-L884) · [`generate_device_code` L923](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L923-L1365) · [`device_debug_kind` L1367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1367-L1372) · [`device_debug_kind_with_override` L1374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1374-L1400) · [`read_compilation_artifact` L1402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1426) · [`tests::test_config_default` L1433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1433-L1439) · [`tests::device_debug_kind_follows_rustc_debuginfo` L1442](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1442-L1455) · [`tests::device_debug_kind_env_override_wins` L1458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1458-L1477) · [`tests::read_compilation_artifact_uses_declared_nvvm_ir_path` L1480](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1480-L1505) · [`tests::read_compilation_artifact_reads_declared_cubin_path` L1508](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1508-L1533) · [`tests::unique_temp_dir` L1535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1535-L1541)

</details>
