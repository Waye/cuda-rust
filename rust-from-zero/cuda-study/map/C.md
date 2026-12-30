<a id="c"></a>

# C　SIMT 线程

[导图总览](README.md) · [对应章节](../atlas/simt.md) · [逐段研读](../walk/README.md)

从一行 c[i] = a[i] + b[i] 展开。调用约定传递事实，线程索引限制写入，启动配置决定是否覆盖全部输出。

[C1 哪个线程能写第 i 项？](#c1) · [C2 切片怎样跨过 ABI？](#c2) · [C3 网格能覆盖整个输出吗？](#c3)

<a id="c1"></a>

## C1　哪个线程能写第 i 项？

设备端先构造带作用域和索引空间的 ThreadIndex，再由被访问的切片决定能否构造这一项的独占引用。

把任意 usize 都当成写许可，两个线程就可以选择同一个下标。仅检查下标小于长度挡不住这样的别名。

<a id="c11"></a>

### C11　让宏注入线程作用域

公开 index_1d 给名称解析一个入口。宏识别并改写相应调用，设备端内部实现拿到当前作用域允许的几何信息。

**要留意的边界**　普通设备辅助函数未必知道外部启动契约。未知维度要保守处理，快速索引可由上游传入。

**查源码**　[`index_1d` thread.rs L841](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L841-L845) · [`inject_thread_index_scope` scope.rs L444](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L444-L448) · [`inject_device_thread_index_scope` scope.rs L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L450-L460)

**相关记录**　[thread.rs 逐段笔记](../walk/packages/cuda-device/278-thread.rs.md)

**类型关系**　[`IndexFormula`](types.md#t404) · [`LaunchContext`](types.md#t406) · [`ThreadIndex`](types.md#t408)

对读 [G13 沿定义识别 thread_idx_x](G.md#g13)。高层线程编号最终依赖对硬件寄存器的读取。

<a id="c12"></a>

### C12　先证明一维编号唯一

blockIdx.x × blockDim.x + threadIdx.x 计算前检查能否表示。未知形状时还要检查 Y、Z 轴是否都退化为一维。

**要留意的边界**　多个 Y 行可能有相同的 X。算术回绕也会把两个线程映到一个位置，两者都会破坏独占写入。

**查源码**　[`__internal::checked_axis` thread.rs L601](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L601-L610) · [`__internal::one_dimensional_launch` thread.rs L613](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L613-L627) · [`__internal::index_1d` thread.rs L648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L648-L658) · [`ThreadIndex<'kernel, IndexSpace>::new` thread.rs L303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L303-L321)

**相关记录**　[thread.rs 逐段笔记](../walk/packages/cuda-device/278-thread.rs.md)

**类型关系**　[`BlockRequirement`](types.md#t155) · [`CoordinateRequirement`](types.md#t157) · [`LaunchContext`](types.md#t406) · [`ThreadIndex32`](types.md#t409) · [`ThreadIndex`](types.md#t408)

对读 [G13 沿定义识别 thread_idx_x](G.md#g13)。块内寄存器还需要块号与块宽才能推出全局位置。

<a id="c13"></a>

### C13　把独占引用推迟到取值时

get_mut 同时看元素大小、索引有效性和切片长度，满足条件才从裸指针形成独占引用。vecadd 也在成功分支里读取输入。

**要留意的边界**　线程身份只能解决位置冲突，无法证明另一块输入同样长。仍要用长度关系约束输入。

**查源码**　[`DisjointSlice<'a, T, IndexSpace>::get_mut` disjoint.rs L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) · [`kernels::vecadd` main.rs L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47)

**相关记录**　[disjoint.rs 逐段笔记](../walk/packages/cuda-device/223-disjoint.rs.md)

**类型关系**　[`IndexFormula`](types.md#t404) · [`ThreadIndex32`](types.md#t409) · [`ThreadIndex`](types.md#t408) · [`DisjointSlice`](types.md#t365)

对读 [H11 区分索引、互斥和覆盖](H.md#h11)。拿到一次合法写入资格，仍未证明所有输出都有人写。

<a id="c14"></a>

### C14　二维坐标到目标再展平

动态二维索引携带行和列，访问时用目标自己的行宽先检查列，再折成线性地址。

**要留意的边界**　若只检查最终偏移，宽 5 的第 0 行第 5 列会撞到第 1 行第 0 列。仓库用两种行宽回归这个场景。

**查源码**　[`__internal::index_2d_runtime` thread.rs L737](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769) · [`DisjointSlice<'a, T, Runtime2DIndex>::get_mut` disjoint.rs L553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583) · [`tests::witnesses_from_two_row_widths_cannot_alias_one_element` disjoint.rs L710](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L710-L724)

**相关记录**　[thread.rs 逐段笔记](../walk/packages/cuda-device/278-thread.rs.md) · [disjoint.rs 逐段笔记](../walk/packages/cuda-device/223-disjoint.rs.md)

**类型关系**　[`CoordinateRequirement`](types.md#t157) · [`IndexFormula`](types.md#t404) · [`Runtime2DIndex`](types.md#t405) · [`ThreadIndex`](types.md#t408) · [`DisjointSlice`](types.md#t365)

对读 [E21 从步长算可达跨度](E.md#e21)。最终线性偏移合法，无法替代对原始各维坐标的检查。

<a id="c15"></a>

### C15　为不完整的 warp 留位置

warp_index 只给每个 warp 的首个 lane 写入资格。编号还要容纳每块末尾未满的 warp。

**要留意的边界**　每块 48 线程时，首线程 32 和下一块的 48 若都按全局编号除以 32，会同时得到 1。

**查源码**　[`__internal::warp_index` thread.rs L671](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L671-L689) · [`kernels::find_kernel_warp` lib.rs L765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L765-L844) · [`kernels::find_kernel_warp_typed` lib.rs L867](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L867-L939) · [`kernels::find_tile_impl` lib.rs L532](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L532-L609)

**相关记录**　[哈希表的键唯一性与线程分组实验](../walk/hashmap-lab.md) · [thread.rs 逐段笔记](../walk/packages/cuda-device/278-thread.rs.md) · [lib.rs 逐段笔记](../walk/others/hashmap_v2-2058.md) · [lib.rs 逐段笔记](../walk/others/hashmap_v3-2065.md)

**类型关系**　[`ThreadIndex`](types.md#t408)

对读 [F22 逐单元核验完整覆盖](F.md#f22)。线程分组既可能重叠也可能漏项，需要按单元验证。

<a id="c2"></a>

## C2　切片怎样跨过 ABI？

宏从一份签名生成主机借用与打包逻辑，驱动只接收参数表。设备入口序言再按相同次序恢复逻辑参数。

两端能各自编译通过，仍可能在参数个数、长度单位或别名属性上不一致。检查时要同时打开发送端和接收端。

<a id="c21"></a>

### C21　从同一签名生成两端

cuda_module 看到整个内联模块。解析器生成包含设备类型、主机借用、打包方式和启动契约的描述。

**要留意的边界**　复杂绑定没有稳定的同名变量可供检查。限制参数写法能让生成的检查指向真实参数。

**查源码**　[`cuda_module` lib.rs L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L296-L298) · [`expand_cuda_module_inner` mod.rs L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L81-L459) · [`cuda_module_kernel` mod.rs L631](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L631-L715) · [`cuda_module_param_from_typed` model.rs L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L137-L174) · [`cuda_module_host_type` model.rs L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L176-L254) · [`scale_bare` lib.rs L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L21-L27) · [`kernels::scale_in_module` lib.rs L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L36-L42)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [lib.rs 逐段笔记](../walk/packages/cuda-macros/README.md) · [model.rs 逐段笔记](../walk/packages/cuda-macros/488-model.rs.md) · [lib.rs 逐段笔记](../walk/others/device-only-kernels-686.md)

**类型关系**　[`CudaModuleParam`](types.md#t938) · [`CudaModuleKernel`](types.md#t937) · [`CudaModuleLaunchContract`](types.md#t931) · [`KernelLaunchContract`](types.md#t159)

对读 [D12 从符号建立可达根](D.md#d12)。过程宏生成的入口身份供后端收集器识别。

<a id="c22"></a>

### C22　每片传地址和元素数

[编译追踪 07 · 模块已经装载，切片还要做什么才能交给内核](compiler.md#step-07)

普通切片传设备地址、u64 元素数。两个输入和一个普通 DisjointSlice 共六个槽，零长度仍要给 Rust 一个对齐的非空哨兵。

**要留意的边界**　1024 个 f32 占 4096 字节。把 4096 放进长度槽会让设备端边界检查错误地放行。

**查源码**　[`kernel_slice_device_ptr` launch.rs L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L230-L246) · [`read_only_device_buffer_arg` launch.rs L259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L259-L267) · [`writable_device_buffer_arg` launch.rs L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L283-L291) · [`push_kernel_device_slice` launch.rs L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308) · [`kernels::mixed_grid_constants` main.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L145-L168)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [main.rs 逐段笔记](../walk/others/1754-main.rs.md)

**类型关系**　[`CudaModuleParam`](types.md#t938)

对读 [G32 对照声明和写回参数](G.md#g32)。ABI 适配必须在两端分别清点槽位和方向。

<a id="c23"></a>

### C23　动态行宽多占一槽

动态二维切片在地址、长度之后还有 u32 行宽。宏先按拼写选择打包方式，再用封闭 trait 让 rustc 核实真实类型。

**要留意的边界**　类型别名可能藏住第三槽。错一次会使后面所有参数错位，甚至读到参数表之外。

**查源码**　[`push_kernel_row_width_device_slice` launch.rs L434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L434-L443) · [`add_cuda_module_disjoint_abi_bounds` model.rs L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L387-L407) · [`translate_type` types.rs L460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L460-L1466) · [`DisjointSlice<'a, T, Runtime2DIndex>::get_mut` disjoint.rs L553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583)

**相关记录**　[model.rs 逐段笔记](../walk/packages/cuda-macros/488-model.rs.md) · [disjoint.rs 逐段笔记](../walk/packages/cuda-device/223-disjoint.rs.md)

**类型关系**　[`CudaModuleParam`](types.md#t938) · [`Runtime2DIndex`](types.md#t405) · [`DisjointSlice`](types.md#t365)

对读 [D31 分清胖指针与地址空间](D.md#d31)。动态行宽从宏生成的槽进入实例化后的视图布局。

<a id="c24"></a>

### C24　先记槽号，提交前再取地址

同步宏用局部变量保存实参。异步构造器先存值和槽号，提交时再从最终基址生成指针表，扩容也不会让已记下的槽号失效。

**要留意的边界**　三个普通值可以占四槽，驱动仍只收三个指针。主机参数表只需撑到驱动读取，设备分配要撑到计算结束。　[三个参数为什么占四个槽](runtime-support.md#host-launch)

**查源码**　[`cuda_module_arg_marshalling` launchers.rs L1303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356) · [`push_kernel_device_slice` launch.rs L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308) · [`KernelArgStorage::push` launch.rs L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L203-L259) · [`KernelArgStorage::with_param_ptrs` launch.rs L265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L265-L320) · [`AsyncKernelLaunchBuilder<'a>::retain_buffer` launch.rs L430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L430-L432)

**类型关系**　[`CudaModuleParam`](types.md#t938)

对读 [B13 首轮只消费一次操作](B.md#b13)。入队过程中先稳定主机参数，再把设备资源留到真正完成。

对读 [B21 先把资源交给提交对象](B.md#b21)。驱动读取主机参数和设备使用显存有两个不同的结束点。

<a id="c25"></a>

### C25　设备序言还原切片

降低阶段按入口身份和类型分类形参，依次消费扁平槽，把指针、长度和附加字段插回设备函数体期望的结构。

**要留意的边界**　传输形状相同不保证语义相同。可写切片和受限写视图对优化器可承诺的引用性质仍需分别判断。

**查源码**　[`classify_argument_type` lowering.rs L1043](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109) · [`build_entry_prologue` lowering.rs L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L1015) · [`reconstruct_slice` lowering.rs L1122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1122-L1159) · [`kernel_reference_param_validities` lowering.rs L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L419-L453)

**相关记录**　[lowering.rs 逐段笔记](../walk/packages/mir-lower/1442-lowering.rs.md)

对读 [D32 在类型还在时查读写](D.md#d32)。恢复逻辑结构后仍要保证元素与指针含义一致。

对读 [D25 合流后再拆聚合参数](D.md#d25)。ABI 入口重建与控制流合流拆分处在不同阶段，聚合值在两处承担的角色也不同。

<a id="c3"></a>

## C3　网格能覆盖整个输出吗？

完整性、边界和独占性需要不同证据。先看主机配置有没有派足线程，再看设备端如何拒绝多出来的线程。

网格少一块时，所有实际发生的访存都可能合法。没有线程负责的元素会一直保留初值。

<a id="c31"></a>

### C31　先算足够的线程块

for_num_elems 取每块 256 线程，块数向上取整。1025 项需要 5 块，共 1280 个候选位置。

**要留意的边界**　这个辅助函数不知道内核如何分工。一个线程若处理多项或一个 warp 只写一项，公式都要重推。

**查源码**　[`LaunchConfig::for_num_elems` launch.rs L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52) · [`main` main.rs L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L116) · [`kernels::recurse_sum` main.rs L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/src/main.rs#L21-L27) · [`main` main.rs L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/src/main.rs#L30-L51)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [launch.rs 逐段笔记](../walk/packages/cuda-core/88-launch.rs.md) · [main.rs 逐段笔记](../walk/others/1747-main.rs.md)

**类型关系**　[`LaunchConfig`](types.md#t149)

对读 [E23 给分区规定覆盖权限](E.md#e23)。存在尾块时，覆盖要求决定网格应向上取整还是只处理前缀。

对读 [F25 驻留线程块轮转领取工作](F.md#f25)。一个驻留线程块可承担多项工作，此时不能照搬一维网格公式。

<a id="c32"></a>

### C32　把不变条件放进准备阶段

[决策实验 01 · 同为 64 线程，能把 8×8 换成 16×4 吗？](decisions.md#step-01)

声明启动契约后可准备绑定内核身份的配置。静态限制先检查，再核对设备、函数和动态共享内存限制。

**要留意的边界**　准备阶段能复用几何检查，无法预先知道下一次调用用的是哪条流、哪组切片。

**查源码**　[`generate_cuda_module_launch_method` launchers.rs L573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L573-L579) · [`PreparedLaunch<C>::__prepare` launch.rs L899](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L1043) · [`generate_cuda_module_prepared_launch_method` launchers.rs L630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L715) · [`generate_cuda_module_launch_contract_impl` launchers.rs L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L189-L286) · [`verify_entry_geometry` main.rs L696](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L696-L729)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [launch.rs 逐段笔记](../walk/packages/cuda-core/88-launch.rs.md) · [main.rs 逐段笔记](../walk/others/1754-main.rs.md)

**类型关系**　[`CudaModuleKernel`](types.md#t937) · [`CudaModuleLaunchContract`](types.md#t931) · [`LaunchConfig`](types.md#t149) · [`PreparedLaunch`](types.md#t164) · [`KernelLaunchContract`](types.md#t159) · [`BlockRequirement`](types.md#t155) · [`LaunchContractSpec`](types.md#t158) · [`CoordinateRequirement`](types.md#t157) · [`LaunchContext`](types.md#t406) · [`ThreadIndex32`](types.md#t409)

对读 [E35 装载成功仍要校验实参](E.md#e35)。复用准备结果以后，本次实参仍要重新校验。

<a id="c33"></a>

### C33　每次再验证输入关系

生成的 requires 在打包前判断实际参数关系。独立 sum_pairs 实验对两个输入都要求长度至少等于输出。

**要留意的边界**　长度足够不推出线程数足够。写全覆盖有专门检查，普通长度条件不会隐式生成它。

**查源码**　[`generate_requires_checks` contract.rs L714](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792) · [`generate_cuda_module_prepared_launch_method` launchers.rs L630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L715) · [`kernels::strided_scale` main.rs L183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L183-L191) · [`verify_launch_contract_ptx` main.rs L534](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L671)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [复现实验代码](../lab/experiment.md) · [contract.rs 逐段笔记](../walk/packages/cuda-macros/485-contract.rs.md) · [main.rs 逐段笔记](../walk/others/1754-main.rs.md)

**类型关系**　[`CudaModuleKernel`](types.md#t937) · [`CudaModuleLaunchContract`](types.md#t931) · [`PreparedLaunch`](types.md#t164) · [`LaunchContractSpec`](types.md#t158)

对读 [H11 区分索引、互斥和覆盖](H.md#h11)。主机的大小关系是设备证明可以使用的一部分前提。

<a id="c34"></a>

### C34　让尾部线程安全退出

vecadd 在 get_mut 成功后才读 a[i] 和 b[i]。按一维一线程一项计算，1280 个线程里有 255 个落在输出之外。

**要留意的边界**　若把输入读取提到判断前面，输出写保护仍在，多发的线程却可能越界读输入。带块屏障的算法还需另查控制流。

**查源码**　[`kernels::vecadd` main.rs L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47) · [`DisjointSlice<'a, T, IndexSpace>::get_mut` disjoint.rs L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) · [`sync_threads` thread.rs L1146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L1146-L1149) · [`kernels::insert_kernel_dedup` lib.rs L298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L298-L336) · [`GpuSwissMap::insert_bulk_dedup` lib.rs L1162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L1162-L1188) · [`main` bench.rs L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L263-L614)

**相关记录**　[哈希表的键唯一性与线程分组实验](../walk/hashmap-lab.md) · [disjoint.rs 逐段笔记](../walk/packages/cuda-device/223-disjoint.rs.md) · [thread.rs 逐段笔记](../walk/packages/cuda-device/278-thread.rs.md) · [lib.rs 逐段笔记](../walk/others/hashmap_v3-2065.md) · [bench.rs 逐段笔记](../walk/others/2064-bench.rs.md)

**类型关系**　[`DisjointSlice`](types.md#t365)

对读 [F14 分块只改变坐标层次](F.md#f14)。完整块和短尾分别处理是跨模型的共同问题。

<a id="c35"></a>

### C35　用哨兵检查没有发生的写

在 5070 Laptop 上把输出预填为 −1。独立 sum_pairs 实验用 4 × 256 线程计算 1025 项，末项仍为 −1，5 块时变为 3072。

**要留意的边界**　两种执行都可以没有 memcheck 报错。验证输出要检查期望值，不能只看驱动提交和内存检查结果。

**查源码**　[`main` main.rs L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L116)

**相关记录**　[5070 实机结果](../lab/evidence.md) · [复现实验代码](../lab/experiment.md)

**类型关系**　[`LaunchConfig`](types.md#t149)

对读 [H31 漏一个位置也能零报错](H.md#h31)。同一实验从算法覆盖和设备观测两个角度阅读。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cuda-device`**　将线程标识、独占写入、共享内存、线程束操作和设备指令暴露给内核。限制索引构造能把写入纪律放进类型，但仍需可信的启动几何。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs) · [依赖依据](dependencies.md#p8) · [清单研读](../walk/packages/cuda-device/Cargo.md) · [入口研读](../walk/packages/cuda-device/README.md)

**`cuda-host`**　将宏推导的参数类型映射到驱动需要的指针、长度和标量，查找二进制内嵌的设备程序。负责衔接两侧表示，不判断算子数学结果。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs) · [依赖依据](dependencies.md#p9) · [清单研读](../walk/packages/cuda-host/Cargo.md) · [入口研读](../walk/packages/cuda-host/README.md)

**`cuda-macros`**　从一次 kernel 声明同时生成设备标记和主机接口，避免手工维护两份签名。宏只看到语法，还要靠编译期 trait 与运行时检查核实真实类型和值。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs) · [依赖依据](dependencies.md#p12) · [清单研读](../walk/packages/cuda-macros/Cargo.md) · [入口研读](../walk/packages/cuda-macros/README.md)

**`reserved-oxide-symbols`**　集中维护编译器、宏与构建工具约定的保留符号。重命名一端会使入口发现或产物关联失败，因此把这项协议与实际编译逻辑分开。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs) · [依赖依据](dependencies.md#p46) · [清单研读](../walk/packages/reserved-oxide-symbols/Cargo.md) · [入口研读](../walk/packages/reserved-oxide-symbols/README.md)
