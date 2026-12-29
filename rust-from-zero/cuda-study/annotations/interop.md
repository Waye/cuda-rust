# 跨编程模型调用 · 源码批注

[回到正文](../atlas/interop.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs`

- [`tilelib` · L105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L105-L327)　先生成设备产物并核验描述与符号，再构造接口和实现字节码。到此为止即使工具链不能封装最终库，也能检查中间表示。

- [`read_descriptions` · L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L367-L397)　拒绝缺失、空或未通过约束检查的描述，把导出收集失败与后续工具不支持预览功能分开报错。

- [`TileLibrary::from_descriptions` · L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L420-L454)　静态模式筛掉依赖调用点 N 的导出，全部被筛掉时会失败。provider 模式保留参数化描述供按需解析。

- [`list_bytecode_versions` · L481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L481-L501)　向实际选中的 tileiras 查询字节码版本，使本地工具能力参与打包决策。

- [`ll_defines` · L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L549-L591)　从文本 IR 的定义行提取链接属性和签名，避免加载完整 LLVM。相应边界是对输出格式有依赖。

- [`llvm_type_matches` · L666](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L666-L671)　接受 opaque ptr 与旧式带星号的指针写法。匹配通过只能确认指针位置，无法据此验证所指对象的元素类型。

- [`check_implementation_symbols` · L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753)　按导出逐项检查符号可见性、void 返回、参数数量和类型。这样能在打包前拦住尾部输出槽漏传的错误。

- [`no_library_exit_code` · L789](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L789-L791)　默认用非零退出状态区分只产出描述与成功生成库，调用者可以显式接受缺少最终库的结果。

- [`create_tile_lib_command` · L794](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807)　固定版将接口、实现描述和现成 LTOIR 一起交给 tileiras，链接时不需要再生成按请求命名的包装符号。

- [`provider_tile_lib_command` · L812](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L812-L825)　动态版只把接口和 provider 共享库交给封装命令。实现目录与最终代码改由回调在后续编译中提供。

## `cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs`

- [`provider_manifest` · L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L57-L78)　为生成物创建独立 cdylib 工程，由路径依赖引入回调运行库。导出项目本身无须永久改为共享库。

- [`provider_lib_source` · L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L81-L98)　把描述、NVVM 文本、字节码版本和融合乘加选项嵌入生成源码。之后调用者请求目标架构时仍有可编译的原料。

- [`build_provider` · L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L101-L219)　在独立目录构建 provider，清除继承的 Rust 编译标志并查找 Linux .so。设备侧与主机插件侧的构建环境需要分别成立。

## `cuda-oxide/crates/cuda-macros/src/tile_export.rs`

- [`scalar_elem` · L238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L238-L261)　把裸类型及标准库原始类型路径映射为封闭的元素集合，避免依据用户自定义类型的最后一个路径段猜测布局。

- [`classify_param_type` · L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L320)　按值、共享引用、可变引用和固定长度数组被拆成传参方式、方向、单次覆盖元素数。切片还需要动态长度，无法塞进这套固定调用约定。

- [`classify_return_type` · L322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L322-L343)　返回类型限于单个标量或空值，让后续包装最多追加一个隐式结果槽。额外写回可由显式可变引用表达。

- [`expand_tile_export` · L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688)　从同一份签名同时生成设备端包装器和主机可读描述。标量返回值经尾部指针写回，原函数仍能供 Rust 直接复用。

## `cuda-oxide/crates/oxide-tile-export/src/lib.rs`

- [`TileElem::tile_ir_name` · L151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L151-L162)　相同位宽的有符号与无符号整数共用 Tile 类型名，仅凭这个名字无法还原 Rust 的符号语义。

- [`TileElem::llvm_name` · L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L171-L182)　ABI 类型名按后端传参约定给出，bf16 可表现为 i16。比较 LLVM 声明时不能直接套用 Tile 层的显示名称。

- [`TileExportDesc::validate` · L488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606)　检查版本、形状、覆盖范围和写参数连续性。固定形状的 warp 导出还要求整除 32 倍的单次覆盖元素数。

- [`TileExportDesc::static_extent` · L609](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L609-L611)　读取已有形状的首维只适合在约束已被检查后使用。它单独无法证明形状恰好一维且非零。

- [`TileExportDesc::is_parametric` · L615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L615-L617)　以形状字段缺席表示参数化，静态打包工具据此筛选，避免拿某次校验使用的长度固化接口。

- [`TileExportDesc::abi_params` · L626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641)　只有只读且按值的参数进入标量分支，引用和输出槽都成为指针。这里保留声明顺序供包装器与符号检查共用。

- [`TileExportDesc::from_json` · L655](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L655-L657)　反序列化负责还原数据结构，后续 validate 才检查跨字段关系。语法合法的旧描述仍可能无法参与链接。

## `cuda-oxide/crates/oxide-tile-provider-sys/build.rs`

- [`main` · L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L36-L76)　没有显式头文件路径时复制已检入的绑定，提供路径后先检查再重新生成。普通构建与更新绑定走不同分支。

- [`check_pin` · L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L123-L171)　同时比较 ABI 版本宏与头文件摘要，阻止版本号相同但 C 定义已有变化的文件无声替换当前绑定。

## `cuda-oxide/crates/oxide-tile-provider/src/codegen.rs`

- [`with_wrappers` · L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L44-L76)　按请求符号去重并生成转发到原实现的 void 包装。__N128 和 __N256 可有独立名字，生成器本身没有按 N 展开标量计算。

- [`compiler` · L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L106-L115)　优先匹配调用工具所在的 toolkit，再尝试环境中可用的编译器。插件编译成功之后，加载时仍需找到 libNVVM。

- [`compile` · L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L118-L132)　以调用请求的目标和导出时保留的融合乘加选项生成 LTOIR，目标延后决定而算术选项沿用导出设置。

## `cuda-oxide/crates/oxide-tile-provider/src/ffi.rs`

- [`entry` · L67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L152)　先校验 ABI 和输出地址，再集中建立带函数表的实例。构造阶段的 Rust panic 在这里转换为跨语言可处理的失败。

- [`leak_prefixed` · L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L178-L192)　在交给对端的字节前保存长度，释放时能恢复原分配。这要求接收方通过对应回调归还内存。

- [`provide_impls` · L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L202-L306)　按请求的公开声明去重并返回候选目录。没有匹配项时成功返回空结果，调用方仍可考虑别的来源。

- [`filter_and_rank` · L308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368)　核对结果槽后给每个候选相同的零分。接口容纳排名策略，当前实现没有依据 N 或架构做性能排序。

- [`instantiate` · L370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432)　承接一批已选调用，将空请求、有效模块和失败信息转换为不同的 C ABI 结果。

- [`instantiate_calls` · L451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624)　把请求映射回基础符号，拒绝混合架构的批次，并将多个调用汇合到一份 LTOIR，用索引保留调用与符号的对应。

- [`arch_matches` · L627](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L627-L633)　比较预编译代码目标时允许忽略架构末尾的字母后缀。这是本地匹配规则，不能据此推出所有机器码都兼容。

- [`finish` · L639](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L639-L665)　在回调边界把 panic 与普通错误转换成状态码，避免 Rust 展开越过 C 接口。

- [`free_impls` · L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L667-L678)　由数据前缀恢复返回目录的分配尺寸。若改变目录的装箱方式，也要同步修改这一侧的回收逻辑。

## `cuda-oxide/crates/oxide-tile-provider/src/module.rs`

- [`ModuleStorage::build` · L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L45-L120)　把字节、字符串和调用映射连同外层结构保持在同一个所有权体系中，避免返回时内部 C 指针失效。

- [`ModuleStorage::free` · L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L126-L133)　沿构造时保存的嵌套分配回收内存，仅释放最外层模块会遗留符号表与代码字节。

## `cuda-oxide/crates/oxide-tile-provider/src/payload.rs`

- [`Payload::from_parts` · L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L85-L125)　拒绝重复符号与只提供现成 LTOIR 的参数化负载。后者缺少根据实际请求补出新名字的代码生成入口。

- [`Payload::export_for_decl` · L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L128-L130)　按公开声明名找描述，适用于发现阶段。实例化阶段拿到的实现符号属于另一套命名空间。

- [`Payload::export_for_requested` · L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L145-L154)　优先保留最长的匹配实现名前缀，并要求后缀有边界。此处做名字归属判断，未解析 N 是否满足 warp 整除条件。

- [`Payload::catalog` · L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L160-L169)　仅为被选中的描述生成实现目录字节码，发现阶段无需把所有实现代码编译一遍。

## `cuda-oxide/crates/oxide-tilebc/src/describe.rs`

- [`build_library` · L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L44-L59)　一次把每个导出变为成对的声明和实现，再做库级检查。单条描述自身无法发现与相邻条目的命名冲突。

- [`export` · L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L64-L73)　决定用固定长度还是符号 N 构造声明。两条路径最终复用构造逻辑，避免维护两套 ABI 规则。

- [`parametric_export` · L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L81-L92)　用 64 倍单次覆盖量做具体校验，再以符号 N 建模。该探针覆盖完整 warp 的例子，无法替所有调用形状背书。

- [`build` · L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173)　声明描述整块 tile，实施侧按参数逐个构造 fragment。按值只读输入采用零秩内存布局，保留标量调用约定。

- [`fragmap` · L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216)　依据同步范围与每次调用覆盖的元素数选择映射，已知长度在这里可以立即验证整除关系。

## `cuda-oxide/crates/oxide-tilebc/src/model.rs`

- [`Layout::elementwise` · L498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L498-L503)　把 N 个元素分成 N 个独立实例，每个实例只有一个参与者和一个局部元素，后两轴步长为零。

- [`Layout::warp_lanes` · L506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L506-L511)　三个轴取 N 除以 32、32、1。步长 32 和 1 让相邻组覆盖不同 warp，组内 lane 对应连续元素。

- [`Layout::footprint_blocks` · L515](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L515-L524)　每次本地处理 F 个元素时，外层仅需 N 除以 F 个实例。分组粒度在映射里表达，函数签名可以继续接受固定数组引用。

- [`Layout::warp_footprints` · L528](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538)　warp 与局部数组同时存在时，步长变成 32F、F、1。若把 F 遗漏在第二轴，相邻 lane 覆盖的局部片段就会重叠。

- [`Declaration::results` · L692](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L692-L697)　从可写参数推导声明结果列表，复用参数的顺序和类型。它解释了为何底层 void 包装仍能向 Tile 返回值。

## `cuda-oxide/crates/oxide-tilebc/src/verify.rs`

- [`Library::verify` · L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L51-L89)　先查重并构造声明与实现间的对应关系，防止没有声明支撑的符号进入实现目录。

- [`verify_implementation` · L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L187-L225)　按参数位置比较元素、方向、映射与同步约束。实现和声明同名仍不足以说明每个 fragment 能按约定传递。

- [`verify_parameters` · L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L230-L305)　检查常量参数如何转发，并为符号形状选择具体探针。一次成功求值只覆盖这组取值。

- [`verify_fragment` · L311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396)　核对分片形状的元素总数、参与者和局部布局。总数一致本身无法证明任意步长都能无重叠地覆盖整个 tile。

## `cuda-oxide/crates/oxide-tilebc/src/writer.rs`

- [`Tables::ty` · L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L133-L171)　先登记依赖类型再登记父类型，并对重复类型复用索引。编码中的引用关系因此与类型收集顺序有关。

- [`write_type` · L293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L293-L360)　同一静态 fragment 在 13.5 格式仍需完整秩的符号形状元组，13.6 起仅编码动态维。这个分支直接影响解析器能否读懂类型。

- [`declaration_signature` · L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L370)　从声明的写回参数生成 Tile 结果类型，使声明端能以普通返回值消费写槽。

- [`implementation_signature` · L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L372-L380)　实现端使用 fragment 作为参数并留下空返回列表，和包装器通过参数内存写回的约定一致。

- [`write_module` · L506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L506-L530)　组装模块各节之前先判断版本能否表达所需功能，预览标记与二进制格式版本都进入输出。

## `cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs`

- [`relu` · L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L46-L48)　形状 128 约束 Tile 一侧，Rust 函数体只算一个 f32。把 128 个元素分给调用者的职责落在 fragment map。

- [`scale` · L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L56-L58)　可变引用让旧值作为输入、写回值作为结果，factor 保持按值传递。对外声明名和实现符号都可以独立于 Rust 名。

- [`warp_sum` · L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70)　异或交换依次跨 16、8、4、2、1 个 lane 累加，全掩码要求整个 warp 参与。把同一函数当独立标量逐个执行会丢失这个条件。

- [`relu_any` · L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78)　省略 tile_shape 将 N 留给链接时的调用点，Rust 形参依然是 f32，多个 N 可共用同一份标量逻辑。

- [`warp_sum_any` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84)　复用固定版的求和函数体仍需在导出上保留 warp 同步属性。Rust 调用关系本身不携带 Tile 参与者约定。

- [`run` · L138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L138-L199)　这里生成 C++ 模拟调用者，合并两份 LTOIR 再验证数值。它能隔离 C ABI 错配，无法覆盖 tileiras 的 provider 发现与实例化。

## `cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs`

- [`collect_tile_exports` · L1080](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1080-L1169)　遍历代码生成单元，按定义去重，再独立检查声明与底层符号冲突。最终排序让相同导出的清单顺序可重复。

- [`tile_export_meta_text` · L1178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1178-L1203)　直接读取元数据函数 MIR 中写入返回位置的常量，省去执行主机代码。宏若改写为动态拼接，提取逻辑也必须更新。

- [`collect_device_functions` · L1224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1448)　把导出包装器补入设备可达性根集合，即使没有本地 kernel 调它也保留实现，并将其与可启动的入口区分开。

## `cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs`

- [`write_tile_export_descriptions` · L1016](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1016-L1029)　把提取结果另存为 .tileexports.json，让后续打包独立读取。清单和真实 IR 并列存在，也带来交叉核对的需要。

## `cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs`

- [`CUDATileFunctionCompiler<'m>::compile_foreign_call` · L384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L384-L551)　核对调用点形参与声明，为隐式输出补上零值 tile，再生成带常量参数和令牌的 PreviewCall。底层可写槽因此与 Rust 返回表达式接上。

- [`CUDATileFunctionCompiler<'m>::foreign_call_token` · L558](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L558-L579)　合并外部调用相关的令牌依赖，让跨调用副作用具有明确的先后关系。

- [`CUDATileFunctionCompiler<'m>::seed_ffi_token` · L584](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L584-L604)　只在模块存在外部声明时为这条依赖链准备初始令牌，普通模块无需引入对应状态。

## `cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs`

- [`run_tileiras_at_controlled` · L783](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L783-L884)　将预览模式和各个库的 -l 参数传给 tileiras，把前端的外部调用显式接入实际链接过程。

## `cutile-rs/cutile-compiler/src/foreign_decl.rs`

- [`ForeignFnDecl::from_item_fn` · L139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L198)　要求外部声明显式使用 unsafe，并把常量信息和普通参数分开。编译器只能核对已声明的契约，无法从调用处验证外部函数体。

## `cutile-rs/cutile-compiler/src/tile_library.rs`

- [`resolve_tile_libraries` · L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308)　按规范化路径整理候选库并核对内容及已声明依赖，对同一路径的冲突配置报错，避免根据传入顺序静默选一个。

- [`link` · L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347)　先看编译结果是否实际含外部调用，再决定是否链接已配置的库。仅添加配置不会让普通内核无条件依赖预览链接器。
