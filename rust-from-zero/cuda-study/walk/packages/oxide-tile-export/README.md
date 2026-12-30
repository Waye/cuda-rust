# oxide-tile-export · cuTile 要调用 Rust 设备函数，双方怎样对齐

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-export/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs) · 1086 行 · 33 段 · 40 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

宏记录一份导出描述，后端汇总成清单。cuTile 由此确定外部实现的符号、类型与调用约定。　[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L1-L16)

**接着读**　[导出描述](../cuda-macros/505-tile_export.rs.md) → [选择实现](../oxide-tile-provider/1510-payload.rs.md)

<details>
<summary>逐段核对原文（33 段）</summary>

从 `fn relu(x: f32) -> f32` 推一次。声明有一个只读输入、一个只写结果。真正被调用的入口返回 void，接收一个 float 和一个结果指针。`decl` 是调用者写的名字，`symbol` 是链接器找的名字，[主机元数据函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L181-L195)还有第三个名字。

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L1-L16)**　宏生成单条描述，后端从 MIR 提取，再聚合成相邻的 .tileexports.json，命令行继续产生接口与实现。把描述抽成纯数据，三方无需互相依赖对方的编译环境。

**[L17–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L17-L37)**　阅读 ABI 表时先判断值或指针，再判断是否产生结果。引用和数组都经指针传给每次调用负责的片段，可变引用读写同一片段。Rust 返回值改为尾部写回参数。

**[L38–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L38-L47)**　每个参数都必须给同样多的调用分配工作。例子中 128 个元素，若一次吃四个就需要 32 次，标量却要 128 次，不能塞进同一份映射。线程身份取硬件 threadIdx.x。版本 1 没有 scratch 槽。

**[L48–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L48-L63)**　crate 自身禁止 unsafe。CURRENT_VERSION 与 DESCRIPTIONS_SUFFIX 固定数据格式和伴随文件的名字。词表、规则与落盘职责因此可以分开测试。

**[L64–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L64-L103)**　`TileElem` 保留 12 个带 Rust 含义的元素类型。BF16 在描述词表里存在，注释称宏不接受 bf16。实查 [宏分类器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L233-L261) 也用下方的完整表。将 Bf16 起小写别名 bf16 时，本机展开得到 BF16 元数据。此处没有证明任意别名的底层 ABI 都相同。

**[L104–149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L104-L149)**　`ALL` 定义可枚举域，`from_rust_name` 线性查精确小写名称，`rust_name` 保留有符号与无符号差别。usize 和 bool 没有对应项。

**[L150–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L150-L183)**　`tile_ir_name` 把同宽的有符号和无符号整数合并成 iN。`llvm_name` 再处理 half、float、double。这里 bf16 的 by-value 约定传 i16 位型，声明中的 bf16 标识仍保留。

**[L184–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L184-L202)**　`bit_width` 回答元素宽度，`is_float` 回答计算语义。只看 16 位无法区分 F16、BF16 和两种整数。

**[L203–233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L203-L233)**　`TileAccess` 使用 In、Out、InOut，`tile_ir_name` 生成小写词。`is_output` 同时选中 Out 与 InOut，因为声明的结果由所有被写参数按顺序确定。

**[L234–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L234-L255)**　`TileSync` 默认 None，可指定 Warp。`tile_ir_name` 将它交给下游。它表达参与约束，光写这个标记不会保证函数内部真的正确同步。

**[L256–273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L256-L273)**　`TileParamDesc` 给参数命名，保存元素、访问类别、每次覆盖的连续元素数和是否传值。footprint 的单位是元素，by_value 只适用于单元素只读输入。

**[L274–299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L274-L299)**　`TileExportDesc` 还区分版本、声明名、实现名、顺序参数、同步与架构。形状缺省表示由调用方补足，留给 linkage provider。静态长度是正的一维向量。空架构列表表示不限制。

**[L300–347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L300-L347)**　错误值为版本、标识符、形状、空参数、无输出和被只读参数隔开的结果提供定位。其中不连续错误指出首尾和夹在中间的参数，便于回到源码改顺序。

**[L348–397](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L348-L397)**　另分重名、零 footprint、写入却传值、多元素传值和不同 footprint。最后一项保留两方名字和数值，避免报告只说映射失败。

**[L398–422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L398-L422)**　WarpShape 与 WarpFootprintShape 的区别在一条 lane 消费几个元素。后者直接显示 32 × footprint 的实际倍数。空架构名是另一个独立错误。

**[L423–457](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L423-L457)**　`AbiParamKind` 持有标量或指针的元素，`llvm_type` 把所有指针都写成 ptr，`elem` 仍可恢复所指元素。`AbiParam` 关联描述中的名字。这些信息不能只靠 LLVM 形参类型倒推。

**[L458–471](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L458-L471)**　`is_identifier` 先查首字符，再查后续字符。只允许 ASCII 字母、数字与下划线且不能以数字开头，Rust 原始标识符也要先处理。

**[L472–509](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L472-L509)**　`validate` 的实际检查顺序从版本、声明名、实现名开始，静态形状先查维数再取下标。None 跳过本轮形状检查。文档中的概括与实际多错时首先返回的错误要分开看。

**[L510–545](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L510-L545)**　拒绝空参数后逐项检查命名、去重、非零 footprint 和传值条件。先限制 In，后检查 F=1。这里会先于统一 footprint 与是否产生结果返回。

**[L546–564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L546-L564)**　以第一项为基准查找第一处不等，再确认至少一处可写。没有统一 F 就无法共享一次调用序列。

**[L565–586](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L565-L586)**　计算所有可写位置，利用末下标 − 首下标 + 1 必须等于可写项数验连续。可写区间可以在开头、中间或末尾，只要中间没有 In 即可。

**[L587–607](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L587-L607)**　只有已知静态长度且 Warp 才检查 `N % (32 × F)`。提升为 i64 再乘，F=1 专用错误。架构名只查 trim 后非空。这里没有一般性的 `N % F` 检查，更没有查当前 GPU 能否运行。

**[L608–618](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L608-L618)**　`static_extent` 只试取第一个值，`is_parametric` 只看 shape 是否缺省。非法空列表同样取不到 extent，但不会被当成参数化声明，调用前应先验证。

**[L619–642](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L619-L642)**　`abi_params` 按声明已有顺序输出。In 且 by_value 才变标量，其他变指针。返回槽需要生产者先建好，这个函数没有重新插槽、改顺序或验证。

**[L643–670](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L643-L670)**　`to_json` 便于嵌入，`to_json_pretty` 便于查看，`from_json` 只保证可反序列化。`descriptions_to_json_pretty` 与 `descriptions_from_json` 用数组一次传一个 crate 的多条描述。

**[L671–725](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L671-L725)**　用 `param` 构造 f32 片段，`relu` 使用返回槽，`scale_in_place` 使用可变引用。三个简单正例覆盖默认同步和整 warp。

**[L726–773](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L726-L773)**　版本固定为 1。分别破坏声明、符号、参数名，核对报错字段。下划线开头合法，空名、数字开头和 raw 形式非法，另测名字重复。

**[L774–796](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L774-L796)**　二维、空向量、零和负数逐项拒绝。分别清空参数与删掉尾部输出，确认 NoParams 和 NoOutputs 可区分。

**[L797–831](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L797-L831)**　`[inout, in, out]` 中的只读值把两处写入隔开，交换前两个就能通过。再用两个 InOut 在前、In 在后，排除“所有输出都必须排到末尾”的误读。

**[L832–913](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L832-L913)**　零元素被拒绝，两个同为 4 的指针通过。4 与 1、1 与 2 都失败并按第一项在前报告。随后验证写回值不能按值传，单个 In 也不能按值传多个元素。

**[L914–971](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L914-L971)**　Warp 时 100 个单元素不够整组，32 可以。四元素片段时 64 个元素只有 16 次调用，要求 128 的倍数，256 通过。None 则跳过这条约束。

**[L972–1024](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L972-L1024)**　架构名混入空白就失败。`abi_params_follow_the_table` 逐一核对标量、尾指针、原地更新、窗口指针及 bf16 声明到 i16 ABI 的映射。

**[L1025–1086](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L1025-L1086)**　对 12 种类型逐行断言 Rust、Tile IR、LLVM 拼写、位宽和浮点分类。单描述紧凑 JSON 与整组格式化 JSON 都做往返，同时确认缺省 sync 和 arch。

</details>

<details>
<summary>按函数名查定义（40 项）</summary>

## 直接查定义

[`TileElem::from_rust_name` L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L128-L130) · [`TileElem::rust_name` L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L133-L148) · [`TileElem::tile_ir_name` L151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L151-L162) · [`TileElem::llvm_name` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L171-L182) · [`TileElem::bit_width` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L185-L192) · [`TileElem::is_float` L195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L195-L200) · [`TileAccess::tile_ir_name` L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L220-L226) · [`TileAccess::is_output` L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L229-L231) · [`TileSync::tile_ir_name` L248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L248-L253) · [`AbiParamKind::llvm_type` L434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L434-L439) · [`AbiParamKind::elem` L442](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L442-L446) · [`is_identifier` L463](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L463-L470) · [`TileExportDesc::validate` L488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606) · [`TileExportDesc::static_extent` L609](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L609-L611) · [`TileExportDesc::is_parametric` L615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L615-L617) · [`TileExportDesc::abi_params` L626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641) · [`TileExportDesc::to_json` L644](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L644-L646) · [`TileExportDesc::to_json_pretty` L649](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L649-L651) · [`TileExportDesc::from_json` L655](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L655-L657) · [`descriptions_to_json_pretty` L662](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L662-L664) · [`descriptions_from_json` L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L667-L669) · [`tests::param` L675](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L675-L683) · [`tests::relu` L686](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L686-L699) · [`tests::scale_in_place` L702](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L702-L715) · [`tests::the_examples_validate` L718](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L718-L724) · [`tests::version_is_pinned` L727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L727-L735) · [`tests::names_must_be_identifiers` L738](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L738-L762) · [`tests::duplicate_parameter_names_are_rejected` L765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L765-L772) · [`tests::shape_is_one_positive_extent` L775](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L775-L785) · [`tests::every_export_has_a_parameter_and_an_output` L788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L788-L795) · [`tests::written_parameters_form_one_contiguous_run` L798](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L798-L830) · [`tests::footprints_start_at_one` L833](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L833-L846) · [`tests::footprints_are_the_same_for_every_parameter` L849](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L849-L881) · [`tests::by_value_needs_in_and_footprint_one` L884](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L884-L912) · [`tests::warp_sync_needs_whole_warps` L915](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L915-L929) · [`tests::warp_sync_with_a_footprint_needs_whole_warps_of_footprints` L932](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L932-L970) · [`tests::arch_entries_are_non_empty` L973](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L973-L977) · [`tests::abi_params_follow_the_table` L980](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L980-L1023) · [`tests::element_names_agree_across_rust_tile_ir_and_llvm` L1026](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L1026-L1055) · [`tests::json_round_trips_and_uses_lowercase_vocabulary` L1058](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L1058-L1085)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/oxide-tile-export/README.md](1495-README.md.md)<br>oxide-tile-export · 为什么三方只共用描述 | 21 | 3 | 0 |

</details>
