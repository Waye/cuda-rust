# 逐线程程序与启动 ABI · 源码批注

[回到正文](../atlas/simt.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/cargo-oxide/src/backend.rs`

- [`find_or_build_backend_inner` · L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L170-L216)　用户显式路径、工程配置、与命令同目录的打包后端都可能优先于源码。调试编译器改动却看不到效果时，应先核对真正装入的动态库。

- [`backend_build_command_in` · L1229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L1229-L1310)　后端是供宿主 rustc 加载的插件，固定 host-tuple 并隔离目标目录和应用的编译标志。这样切换应用目标或优化参数时不会无故重建整条插件依赖链。

- [`backend_build_profile` · L1314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L1314-L1323)　Windows 强制用 release 编译插件，源码给出的原因是调试构建可能超过 MSVC 或 lld-link 的对象及导出限制。这个选择无关内核本身的调试模式。

## `cuda-oxide/crates/cargo-oxide/src/commands/build_run.rs`

- [`codegen_run` · L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/build_run.rs#L21-L181)　先决定设备目标提示和输出模式，再把参数、编译指纹交给示例目录中的 cargo run --release。实际生成 PTX 的逻辑在子进程载入的后端里。

## `cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs`

- [`build_encoded_rustflags_with_existing` · L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L390-L446)　逐项合成编译标志并用单元分隔符保留带空格的插件路径。末尾显式关闭 JumpThreading 并要求跨 crate 保留 MIR，前者维护屏障语义，后者增加元数据开销。

## `cuda-oxide/crates/cargo-oxide/src/commands/context.rs`

- [`resolve_passive_context` · L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/context.rs#L123-L131)　doctor、list 等查询只定位可能的后端，配置损坏时也能报告问题。诊断路径若先编译出错的组件，用户就拿不到诊断结果。

- [`resolve_context_in` · L155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/context.rs#L155-L189)　先从当前目录向上辨认仓库布局，找到组件工作区时才把示例定位到后端的 examples。配置加载与后端定位由参数注入，诊断命令得以复用发现逻辑而无须触发构建。

## `cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs`

- [`standard_codegen_fingerprint_with_env` · L248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L248-L291)　把运行时探测到的设备架构纳入常规编译指纹。源文件没改但目标 GPU 改变时，沿用旧产物可能出现看似成功的错误复用。

## `cuda-oxide/crates/cuda-device/src/disjoint.rs`

- [`DisjointSlice<'a, T, IndexSpace>::get_mut` · L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500)　同时要求非零大小元素、有效线程索引和切片内下标，成功时才从裸指针构造独占引用。跨线程位置唯一还要依赖索引空间与实际启动形状匹配。

- [`DisjointSlice<'a, T, Runtime2DIndex>::get_mut` · L553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583)　在被访问的切片上重新读取行宽，先检查列号再计算行优先偏移。仅检查最终偏移小于长度会允许越列坐标绕进下一行。

- [`tests::witnesses_from_two_row_widths_cannot_alias_one_element` · L710](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L710-L724)　用两种行宽重演过往的写冲突。宽 5 时第二个坐标被拒绝，宽 100 时两个位置分别为 100 和 5，单测直接覆盖了旧表示丢掉的信息。

## `cuda-oxide/crates/cuda-device/src/thread.rs`

- [`ThreadIndex<'kernel, IndexSpace>::new` · L303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L303-L321)　用单个 usize 保存线程位置，无效时写入保留哨兵值。有效性约束由构造边界承担，类型标记无需在设备参数中另占槽位。

- [`__internal::checked_axis` · L601](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L601-L610)　在乘法之前用除法形式判断溢出，还处理零块宽。不能表示的结果变成无效索引，避免回绕到前面某个线程已经拥有的位置。

- [`__internal::one_dimensional_launch` · L613](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L613-L627)　用作用域已知的最大维度消掉不必要的硬件维度检查。未知启动形状下必须验证网格和块的 Y、Z 维，才能把 X 坐标视为唯一编号。

- [`__internal::index_1d` · L648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L648-L658)　由块号、块宽、线程号求一维全局坐标，把算术有效性和启动几何一起封装进 ThreadIndex。返回值仍未证明目标切片足够长。

- [`__internal::warp_index` · L671](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L671-L689)　仅让每个 warp 的首个 lane 得到可写索引。每块 48 线程时，直接用全局编号除以 32 会让编号 32 和 48 的两个首线程相撞。

- [`__internal::index_2d_runtime` · L737](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769)　动态二维索引保存行列坐标，把最终展平推迟到目标切片。否则按两种宽度生成的索引可能在同一目标上别名。

- [`__internal::index_1d_u32` · L777](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L777-L784)　参数类型要求主机已经验证一维域和 32 位坐标。轴向线程总数不超过 2 的 32 次方时，最大下标仍可放进 u32，允许保留窄乘加。

- [`index_1d` · L841](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L841-L845)　公开函数供导入和名称解析使用，直接在宿主调用会触发 unreachable。阅读内核行为应转向宏改写后的内部同名实现。

- [`sync_threads` · L1146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L1146-L1149)　设备编译将此占位调用替换成块级屏障。正确性依赖线程抵达同一屏障实例，单看函数是否为安全 Rust 不足以判断控制流是否合规。

## `cuda-oxide/crates/cuda-host/src/embedded.rs`

- [`load_embedded_module` · L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L64-L75)　读取当前可执行文件内的包并按名字查找，找不到就返回 ModuleNotFound。出错时应先检查链接后的可执行文件中是否真的保留该包。

- [`load_embedded_module_from_anchor` · L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L89-L101)　用链接锚点定位模块实际所在的映像，解决共享库与宿主可执行文件分离时的查找问题。仓库只在支持的系统上使用这条路径。

- [`merge_ptx_bundles` · L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L160-L255)　合并泛型所需的多个 PTX 包时只保留一组模块头，同时调整辅助函数、调试文件编号和段偏移。简单拼接文本会引入名称或编号冲突。

- [`load_bundle` · L600](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666)　按 cubin、PTX、NVVM IR、LTOIR 顺序分派。前两者直接交驱动，后两者要根据构建目标与当前上下文选择编译或链接方式。

## `cuda-oxide/crates/cuda-host/src/launch.rs`

- [`kernel_slice_device_ptr` · L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L230-L246)　零字节缓冲区的空设备地址不能充当 Rust 切片数据指针，启动包改用非空且已对齐的哨兵。非空缓冲区会按实际元素对齐要求检查地址。

- [`read_only_device_buffer_arg` · L259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L259-L267)　取设备地址和元素个数并把长度转成 u64。向量中有 1024 个 f32 时第二槽应传 1024，传入字节数 4096 会放宽设备侧边界。

- [`writable_device_buffer_arg` · L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L283-L291)　宿主要求独占借用后再返回可写参数对。可写 Rust 切片和 DisjointSlice 共用传输格式，并不意味着优化器能为二者推断相同的引用属性。

- [`push_kernel_device_slice` · L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308)　参数数组的两项分别指向存放设备地址和长度的宿主变量。它们描述设备内存，内核启动动作本身不会把整个向量按值复制进去。

- [`push_kernel_row_width_device_slice` · L434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L434-L443)　把动态行宽 u32 作为第三槽放在指针与 u64 元素数之后。若只改写设备端类型而漏掉这个发送端，后续所有参数都会错位。

## `cuda-oxide/crates/cuda-host/src/ltoir.rs`

- [`execution_route` · L1319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372)　在延迟处理 IR 时判断产物与设备能否兼容。对特定旧架构可经 PTX 桥接到较新设备，对架构专用后缀则拒绝不合规的跨型号转发。

## `cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs`

- [`generate_requires_checks` · L714](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792)　将声明的关系编成宿主判断，失败时带回原关系与左右值，便于区分哪一个尺寸有误。一维写全覆盖要求另走专门检查，普通长度关系不会自动产生它。

## `cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs`

- [`generate_cuda_module_launch_method` · L573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L573-L579)　以是否声明启动契约选择生成路径。普通 vecadd 使用原始 LaunchConfig，带契约的入口则可以用绑定内核身份的 PreparedLaunch。

- [`generate_cuda_module_legacy_launch_method` · L581](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L581-L628)　生成接收流和原始配置的 unsafe 方法，内部收集无类型参数地址。类型系统已经约束部分实参，仍未核验线程几何、共享内存和内核语义的匹配。

- [`generate_cuda_module_prepared_launch_method` · L630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L715)　已准备的配置可复用，流与本次缓冲区仍会变化，因此生成的方法在每次打包前验证流和 requires。另一个 unchecked 入口显式转交这部分责任。

- [`cuda_module_arg_marshalling` · L1303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356)　按参数位置生成独立的指针和长度局部量，再把这些局部量的地址放入参数表。这样各参数能同时存活到驱动读取它们。

- [`cuda_module_function_binding` · L1412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1412-L1462)　普通内核直接引用模块字段，泛型内核按具体 PTX 名在互斥锁保护的表中查找并懒加载。把运行时查符号开销留给真正需要实例化的路径。

- [`cuda_module_launch_call` · L1464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1464-L1639)　按集群、协作和程序化依赖启动等属性选择驱动包装。普通向量加法走 launch_kernel_on_stream，被调方法仍须完成上下文绑定。

## `cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs`

- [`expand_cuda_module_inner` · L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L81-L459)　模块展开器先检验模块和内核名称，再给非泛型入口预留 CudaFunction 字段。把 emit_host 作为参数传入，使一次构建也能测试两种展开结果。

- [`cuda_module_kernel` · L631](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L631-L715)　将源码签名、启动契约、配置条件和参数打包规则汇总为同一描述。即便有启动契约，grid constant 的间接可访问性也未获证明，启动侧仍保留 unsafe。

## `cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs`

- [`cuda_module_param_from_typed` · L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L137-L174)　把每个有名字的参数拆成设备类型、同步及异步宿主类型和打包方式。拒绝复杂绑定模式，避免生成的启动方法找不到用于引用和检查的同名参数。

- [`cuda_module_host_type` · L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L176-L254)　只读切片映射到共享借用的 DeviceBuffer，默认 DisjointSlice 映射到独占借用，带动态行宽时改用 RowWidth。生成的方法可据此把读写意图暴露给宿主类型检查器。

- [`add_cuda_module_disjoint_abi_bounds` · L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L387-L407)　宏只能先按类型拼写预测打包宽度，再用封闭 trait 向 rustc 核对真实类型。否则别名可能把三槽参数伪装成两槽，导致驱动读过参数表末尾。

## `cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs`

- [`generate_simple_kernel` · L323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L323-L363)　对非泛型入口注入线程作用域并添加内部符号前缀，同时保留用户函数名作为 PTX 名。入口识别和驱动查找因此各有明确的名字。

- [`generate_generic_cuda_kernel_impl` · L400](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L400-L462)　生成宿主侧的泛型入口名计算代码，以实例化函数项的类型身份区别类型和常量参数。设备收集器必须按同一约定生成名字，否则两端会分别成功却无法会合。

## `cuda-oxide/crates/cuda-macros/src/kernel/mod.rs`

- [`kernel_entry` · L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/mod.rs#L174-L296)　检查保留名称和上下文参数冲突，把循环属性转为 MIR 能辨认的标记。由此可以在后续阶段读取提示，无须让设备后端重新分析 Rust 源码。

## `cuda-oxide/crates/cuda-macros/src/kernel/scope.rs`

- [`inject_thread_index_scope` · L444](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L444-L448)　只有探测到相应线程索引调用才把作用域绑定插入函数体。这一改写解释了为何公开的无参 index_1d 可以只是占位函数。

- [`inject_device_thread_index_scope` · L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L450-L460)　普通设备辅助函数自己没有主机准备阶段。给它的局部作用域保留未知维度和原生坐标，已有的一维快速索引须由调用者传入。

## `cuda-oxide/crates/cuda-macros/src/lib.rs`

- [`cuda_module` · L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L296-L298)　过程宏入口收到整个内联模块，因而能同时看到内核签名和相邻声明，统一生成装载器与有类型的启动方法。

## `cuda-oxide/crates/cuda-oxide-codegen/src/api.rs`

- [`Compiler::compile` · L611](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L611-L629)　克隆输入模块后再让编译流水线就地改写。适合对同一份 IR 比较多个优化或目标选项，代价是额外复制整个操作树。

- [`Compiler::compile_owned` · L638](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L638-L649)　接管输入模块所有权并直接运行破坏性变换。一用即弃的大模块避免了额外克隆，调用者也不再持有可误读的旧 IR。

## `cuda-oxide/crates/cuda-oxide-codegen/src/export.rs`

- [`export_llvm_ir` · L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L270-L283)　将渲染后的 LLVM 文本写到指定路径，并把导出结果交还后端。预先检查目标特性时可以另走只渲染、不发布文件的路径。

## `cuda-oxide/crates/cuda-oxide-codegen/src/llvm_tools.rs`

- [`LlvmToolchain::resolve` · L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/llvm_tools.rs#L93-L147)　先定 llc，再找同主版本的 opt 和 llvm-link。文本 IR 可能跨版本改变语法，即使三条命令都能单独执行也未必能相互交接。

## `cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs`

- [`MirPassRegistry::select` · L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs#L82-L110)　在实际执行前解析完整变换列表并拒绝重复名称。即使最后一个名称有误，也不会留下只处理了一半的模块。

## `cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs`

- [`compile_translated_module` · L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L816)　统筹模块准备、后端选择、类型降低、验证与导出。这个共享入口的工作对象是翻译后的模块，其他前端不必伪造 rustc Session。

- [`select_pre_lowering_backend` · L1125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1125-L1178)　在操作被降成具体内建调用前区分必须使用 libdevice 与仅部分后端需要它的运算。仅含取整操作的普通 PTX 路径不必为此引入 libNVVM。

## `cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs`

- [`prepare_mir_module` · L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298)　先验证可选变换名单，处理聚合结果与只读投影，再运行 mem2reg 并重新寻找可转发的结果。顺序决定后一个变换能看到哪些数据依赖。

## `cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs`

- [`base_llc_args` · L352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L352-L360)　用同一个指针宽度选择驱动 llc 参数和模块数据布局。若仅在最后一步换成短指针，前面优化看到的字段宽度会与最终生成代码不符。

- [`generate_ptx_impl` · L625](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L625-L861)　在链接和优化前后各扫描一次指令需求，再以两者合并结果校验目标。既保留被优化掉的源约束，也能识别后续引入的新内建操作。

## `cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs`

- [`resolve_ptx_target_with_generated` · L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L197-L254)　显式目标不符合指令要求就报错，探测到的本机 GPU 则只在满足要求时采用。交叉编译成功与当前显卡可执行因此可以是两个结果。

- [`required_ptx_feature` · L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L261-L269)　独立比较 PTX 指令集要求和已选 GPU 目标的默认下限。只在需要时提升指令集版本，避免把新版目标强制降到旧 PTX。

## `cuda-oxide/crates/cuda-oxide-codegen/src/verify.rs`

- [`verify_operation` · L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/verify.rs#L23-L54)　在结构验证之外先查指针种类的来源，再尽可能定位最内层出错操作。报错中保留阶段名，利于找出第一次损坏 IR 的变换。

## `cuda-oxide/crates/dialect-nvvm/src/ops/generated/sreg.rs`

- [`Verify for ReadPtxSregTidXOp::verify` · L965](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/generated/sreg.rs#L965-L967)　线程 X 编号对应的 NVVM 操作必须产生一个 32 位标量。此处保证操作形态，实际线程编号要等硬件执行才知道。

## `cuda-oxide/crates/llvm-export/src/export/module.rs`

- [`export_module_with_externs_impl` · L570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L752)　先建立模块符号和外部声明索引，再写出数据布局、nvptx64 目标及函数。不同导出配置共享遍历逻辑，同时保留各自需要的内核注解。

## `cuda-oxide/crates/mir-importer/src/pipeline.rs`

- [`run_pipeline` · L552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L552-L750)　为每个已收集函数取 MIR 正文、缩小目标相关分支、执行翻译，再按模块调用共享后端。类型化结果还把实际输出路径交还给打包阶段。

- [`Drop for PipelineOutputLock::drop` · L830](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L830-L849)　同一线程多层持有时先减深度，最后一层才解文件锁并唤醒等待者。把释放动作绑定到作用域使错误返回也走清理路径。

- [`lock_pipeline_output` · L855](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L855-L926)　规范化目录后以输出名建立文件锁，并用线程身份及深度允许重入。不同 rustc 进程不会交叉覆盖同名中间文件，嵌套阶段也不会自锁。

## `cuda-oxide/crates/mir-importer/src/translator/block.rs`

- [`translate_block` · L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L57-L131)　常规块按语句再终结指令的顺序翻译。对以不可返回 panic 收尾的特定块只保留陷阱，不把只服务于错误消息的字符串格式化搬上 GPU。

## `cuda-oxide/crates/mir-importer/src/translator/body.rs`

- [`translate_body` · L2201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2201-L2872)　先验证基本块数量与实际可达边，再扫描配置与类型。若把死分支一并分析，连某个指针槽应该属于哪个地址空间都可能被误判。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs`

- [`try_dispatch` · L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L38-L808)　由生成表将规范内建 ID 和兼容路径映射到结构化 NVVM 操作，匹配时先检查实参数。threadIdx_x 的入口 ID 为 v1:i0001。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs`

- [`translate_assert` · L405](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L405-L500)　将可能触发陷阱的断言与成功跳转分开，即使后续合并基本块也必须保留检查。显式 unchecked_indexing 只对这里的边界断言走直接跳转。

## `cuda-oxide/crates/mir-importer/src/translator/types.rs`

- [`translate_pointer_like` · L327](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L327-L405)　区分切片、字符串以及指向共享数组的指针。将字符串误作普通窄指针会丢掉长度，而共享数组还必须保留地址空间信息。

- [`translate_type` · L460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L460-L1466)　从已替换泛型实参的真实字段读取 DisjointSlice 的布局数据，零大小字段省略，ThreadIndex 的保护作用已在 Rust 层发挥，进入 IR 时可表示为 usize。

## `cuda-oxide/crates/mir-lower/src/convert/generated_intrinsics/sreg.rs`

- [`MirToLlvmConversion for ReadPtxSregTidXOp::convert` · L846](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/generated_intrinsics/sreg.rs#L846-L859)　将读取线程 X 编号的零参数操作降成 32 位 LLVM 内建调用。与普通 Rust 外部函数区分后，代码生成器才能选择对应特殊寄存器。

## `cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs`

- [`convert_function_type` · L458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L458-L603)　决定设备函数签名的物理参数序列。切片拆成指针、长度和非空布局字段，普通结构体在内核边界按整体传值，在设备内部允许拆分。

## `cuda-oxide/crates/mir-lower/src/lib.rs`

- [`lower_mir_to_llvm_with_options` · L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457)　在原有指针信息被擦除前复核其来源，沿完整调用图传播共享内存对齐，再转换方言。转换后的无前驱块和聚合块参数还需单独整理。

## `cuda-oxide/crates/mir-lower/src/lowering.rs`

- [`propagate_kernel_dynamic_shared_alignments` · L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L81-L119)　找到有动态共享内存对齐声明的根，收集完整调用图，再把要求传给下游辅助函数。等函数逐个改成 LLVM 表示后，原始调用关系就不完整了。

- [`propagate_alignments_through_call_graph` · L147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L147-L176)　每个根独立维护已访问集合，公共被调函数取所有到达要求的最大值。一个全局去重集合可能令弱要求先占位置，屏蔽后来更强的要求。

- [`kernel_reference_param_validities` · L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L419-L453)　将源参数的引用有效性映射到展平后第一个物理指针。长度和行宽是标量，不能继承指针的非空或对齐保证。

- [`build_entry_prologue` · L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L1015)　入口序言按逻辑形参逐个消耗扁平参数，切片读取两个固定槽及可选布局字段。遇到数量不足会在转换时明确报错。

- [`classify_argument_type` · L1043](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109)　分类时同时看类型与是否为内核入口。被 rustc 证实为透明标量包装的类型可按标量到达，而普通入口结构体保持整体。

- [`reconstruct_slice` · L1122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1122-L1159)　按顺序插入指针、长度和每个空间字段，恢复设备函数体期望的切片值。漏掉第三个字段仍可能编译成功，却让二维行宽没有定义。

## `cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs`

- [`scalarize_aggregate_block_args` · L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L80-L98)　在降到 LLVM 后把聚合块参数拆成标量，避免合流处留下整个结构体的 PHI。此时已经没有普通栈槽可供 LLVM 的 SROA 拆分。

## `cuda-oxide/crates/mir-transforms/src/nounroll.rs`

- [`resolve_nounroll_hints` · L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs#L62-L132)　在控制流变换结束后定位带禁展开提示的循环并整理回边，供降低阶段附上 LLVM 元数据。只在 MIR 层不展开无法约束后续 LLVM 优化。

## `cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs`

- [`canonicalize_read_only_aggregate_arguments` · L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L129-L158)　把可证明只读的聚合参数访问改成值提取，避免一次字段投影阻止整块局部存储提升。若存在未知写入，就不能照此复用初始值。

- [`tests::additional_store_rejects_the_entire_slot` · L1281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L1281-L1289)　故意添加第二次写入，要求优化放弃整个槽位。只验证正例会漏掉优化器把已经变化的字段误当作初值的情况。

## `cuda-oxide/crates/oxide-artifacts/src/lib.rs`

- [`build_artifact_blob` · L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L531)　将载荷和入口目录放在数据前，按记录写入偏移与长度，数据按八字节对齐。读取端据此定位各段，无需依赖编译器内存对象的布局。

- [`parse_artifact_section` · L533](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L533-L545)　一个目标文件节可能由多个 crate 的记录拼接而成。按每个包声明的长度前进，只有剩余区域全为零时才把它当作填充。

- [`parse_artifact_blob` · L547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L547-L647)　先校验魔数、版本和总长，再读各个记录。旧版本用默认编译策略，新版本按位解码选项，使读取端可以区分升级和损坏。

- [`read_artifact_bundles_from_object_bytes` · L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L667-L687)　先用对象文件接口定位 .oxart，再解析节中多个包并取得独立拥有的内容。平台文件格式和 GPU 载荷格式因此可以分别演进。

- [`build_host_object_with_section` · L816](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L816-L880)　依据宿主目标选择对象格式和节属性，将数据与可解析的链接符号放进同一个对象。引用锚符号会连同整段设备数据一起引入最终程序。

## `cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs`

- [`kernels::strided_scale` · L183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L183-L191)　主机按 n 和 stride 检查两个长度关系，设备仍需 i < n 处理尾线程。取 n=256、stride=2 时声明要求 512 个输入，实际最大访问下标为 510，可见声明是作者选定的约束。

## `cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs`

- [`kernels::vecadd` · L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47)　两个只读切片加一个受限写视图。先用线程索引取得输出的可写位置，成功后再读取两个输入，因而多发的线程不会访问输入，但调用者仍要保证输入足够长。

- [`main` · L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L116)　这里同时给出准备输入、申请显存、装载模块、提交和读回校验。把验证循环与内核对读，就能发现写入不冲突和所有元素都被计算是两个独立条件。

## `cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs`

- [`compute_kernel_export_name` · L436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L436-L452)　非泛型函数沿用入口基本名，具体化的函数则加入由函数项类型生成的 _TID_ 后缀。名字要区分相同源码产生的不同机器接口。

- [`collect_device_functions` · L1224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1448)　先从多个代码生成单元收集入口并排序，再加入工作队列。目标目录等元数据引起的遍历顺序变化不应随意改变下游模块次序。

- [`structural_instance_key` · L1486](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1486-L1491)　当闭包的显示路径只给出同一行列时，继续遍历消歧定义路径和父级实参。排序依据由此不再依赖显示文本恰好能区分实例。

- [`DeviceCollector<'tcx>::collect` · L1730](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1838)　逐项取已优化 MIR，核验宿主专属操作，再限制到实例化后可达的基本块。泛型中恒假的分支无需解析其不可能出现的设备符号。

- [`DeviceCollector<'tcx>::should_collect_from_crate` · L2640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2640-L2758)　按定义所属 crate 过滤依赖，通常拒绝真正依赖 std 的项，同时允许可处理的浮点包装。显示为 std 路径的 core 重导出不应被误杀。

- [`DeviceCollector<'tcx>::is_generated_intrinsic_placeholder_or_report_mismatch` · L2917](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2917-L2942)　对生成的内建函数使用底层定义路径核对 ABI 身份，避开公开重导出名称造成的歧义。声明库和后端版本不一致时可在调用点报错。

- [`tests::closure_generic_kernel_roots_ignore_metadata` · L3608](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L3608-L3638)　改变编译元数据并比较闭包泛型入口顺序，用于捕获只按位置字符串或导出哈希排序的回归。这个测试不要求所有泛型符号逐字不变。

## `cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs`

- [`generate_device_code` · L923](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L923-L1365)　把 rustc 的具体函数实例、可达边和可选调试信息转过 rustc_public 接口，再调用导入流水线。这样后续变换不必到处依赖 TyCtxt。

- [`read_compilation_artifact` · L1402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1426)　严格按 CompilationResult 返回的类型与路径读回字节。即使旧 PTX 还在目录里，本轮声明的 NVVM IR 也不会被错认。

## `cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs`

- [`CodegenBackend for CudaCodegenBackend::codegen_crate` · L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963)　检出设备入口后完成函数收集、设备编译和目标文件打包，宿主编译仍交给原 LLVM 后端。两路结果由同一个编译状态返回。

- [`CodegenBackend for CudaCodegenBackend::join_codegen` · L965](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L997)　先等待宿主编译结束，再把保存的设备产物对象追加为普通编译模块。最终链接器由此能按熟悉的对象文件方式接纳 GPU 代码。

- [`write_device_artifact_object` · L1032](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1032-L1149)　将实际设备载荷、目标、内核及辅助函数名连同适用的编译选项打包，再写成宿主对象。额外的锚符号让链接器有理由提取静态库中的设备数据。

- [`__rustc_codegen_backend` · L1474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1474-L1487)　rustc 装入插件时创建 CUDA 后端，同时把 LLVM 宿主后端保存在其中。这个组合允许设备编译与普通可执行文件的链接流程一起工作。

- [`host_target_supported` · L1497](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1497-L1515)　单次 rustc 前端分析沿用宿主指针宽度和字节序。拒绝 32 位或大端宿主，避免类型已完成布局后设备再以另一套规则解释字段。
