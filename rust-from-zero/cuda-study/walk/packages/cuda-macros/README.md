# cuda-macros · 内核、模块与三类检查的入口

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs) · 1386 行 · 38 段 · 18 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

内核宏同时连接设备入口和主机启动器。`host` 特性若在依赖图中合并，纯设备包也可能意外引用主机库。　[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1-L31)

**接着读**　[启动契约](485-contract.rs.md) → [参数展开](488-model.rs.md)

## 优化专题

[05 · 按值传描述符](../../../map/optimization.md#step-05)　[限定引用](483-common.rs.md) → [对照主机](498-cuda_module.rs.md)

[18 · 跨模块链接](../../../map/optimization.md#step-18)　[标记外部](489-device.rs.md)

<details>
<summary>文件与研读范围（3 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [common.rs](483-common.rs.md) | 选读 51 / 207 行 | 2 | 12 |
| [tests/cuda_module.rs](498-cuda_module.rs.md) | 选读 30 / 1,721 行 | 2 | 68 |
| [device.rs](489-device.rs.md) | 选读 91 / 442 行 | 4 | 6 |

</details>

## 决策实验

[01 · 线程块形状](../../../map/decisions.md#step-01)　[生成标记](494-launch_attrs.rs.md) → [隔离入口](492-scope.rs.md)

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [launch_attrs.rs](494-launch_attrs.rs.md) | 选读 66 / 714 行 | 4 | 24 |
| [kernel/scope.rs](492-scope.rs.md) | 选读 72 / 764 行 | 3 | 31 |

</details>

## 编译追踪

[06 · 泛型入口](../../../map/compiler.md#step-06)　[判定特化](491-mod.rs.md) → [保留函数项](490-codegen.rs.md)

[07 · 主机传参](../../../map/compiler.md#step-07)　[选择设备包](487-mod.rs.md) → [绑定入口](486-launchers.rs.md) → [对照启动宏](493-launch.rs.md)

<details>
<summary>文件与研读范围（5 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [kernel/mod.rs](491-mod.rs.md) | 选读 57 / 296 行 | 2 | 6 |
| [kernel/codegen.rs](490-codegen.rs.md) | 选读 135 / 718 行 | 4 | 11 |
| [cuda_module/mod.rs](487-mod.rs.md) | 选读 148 / 1,097 行 | 3 | 20 |
| [cuda_module/launchers.rs](486-launchers.rs.md) | 选读 158 / 1,741 行 | 3 | 39 |
| [launch.rs](493-launch.rs.md) | 选读 147 / 746 行 | 3 | 11 |

</details>

<details>
<summary>逐段核对原文（38 段）</summary>

这个文件大部分是接口约定和示例。对每个宏分开看两件事。它向用户索要什么事实，它把这些事实交给宏展开、设备编译还是运行时。下面先解释约定，具体能拒绝哪些程序还要追回相应模块和测试。

## 按源码顺序

**[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1-L31)**　默认 `host` 让展开结果包含主机加载器、启动器和标记实现。过程宏 feature 可能在同一构建图内合并。纯设备包单独编译正常，接入主机应用后可能多出对 cuda_host 的引用。转发 feature 让依赖的可见性与生成代码同步。

**[L32–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L32-L55)**　启用定义点卫生与可跟踪环境依赖的编译器特性。common、cuda_module、device、kernel、launch、launch_attrs、printf、ptx_asm、tile_export 和 verify 分工。公共入口只接收和返回 TokenStream，内部可用普通 Rust 类型做单测。

**[L56–93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L56-L93)**　`gpu_printf!` 暴露 Rust 风格的占位符，最终对接 CUDA vprintf。有显式类型字符时选 C 转换并转换参数类型，宽度、精度也遵从 C 一侧的约定。

**[L94–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L94-L130)**　缺省转换由 GpuPrintfArg 选择，不同数宽、符号和指针对应不同转换。无符号或指针和加号等标记的组合受限，动态宽度和动态精度的支持也不同。返回值为参数计数或负数。入口交给 GpuPrintfInput 解析，再调 gpu_printf_impl。

**[L131–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L131-L168)**　`ptx_asm!` 区分显式输入、输出和原位读写。`%0` 引用操作数，字面寄存器写双百分号。输出要放在显式输入前，普通输出与 inout 的前缀不同。

**[L169–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L169-L204)**　文档给出 64 项输出、16 项显式输入的上限。多输出由元组按声明顺序写回。默认保留副作用和控制流位置。允许优化器把片段看成只读写寄存器，或改变参与线程，均需要额外事实。依赖参与线程集合的同步操作必须保留约束。入口转交 ptx_asm_impl。

**[L205–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L205-L220)**　`cuda_module` 把设备端的一份签名翻译到主机。普通切片按可变性映成 DeviceBuffer 借用，DisjointSlice 对主机要求可变访问。grid constant 把值复制进启动参数，可复制标量走 KernelScalar。

**[L221–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L221-L252)**　嵌套内联模块各自生成 LoadedModule 视图以保留作用域，共享同一个驱动模块与泛型缓存。宏看不穿外置模块和 include。Rust 以命名空间区分的函数可能映成相同裸 PTX 入口，所以树内重名需要提前拒绝。

**[L253–299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L253-L299)**　例子把同步调用、异步借用与异步转移所有权并列。普通 LaunchConfig 没绑定内核。安全的准备路径还要考虑源函数自身的安全标记和 grid_constant 限制。实际入口调 cuda_module_entry。

**[L300–342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L300-L342)**　`kernel` 给设备后端标记入口。grid_constant 要求外围是此次启动内的只读借用，大小、非零与内部可变性在特化后检查。内部指针指向的对象有独立的生命期，复制包含指针的结构并不能保活目标，因此相关主机启动器仍要求 unsafe。

**[L343–379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L343-L379)**　泛型实例可以分别形成命名的 PTX 入口。快速坐标 API 用显式命名的 launch_context，本地注入的能力不会在主机实参表中额外占一个槽。

**[L380–412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L380-L412)**　`unchecked_indexing` 使程序员承担普通索引的边界证明。例子里通过 c 的范围检查只保证输出槽存在，两个输入还各自需要长度保证。裸标识符作为选项保留，若同名类型需要通过路径消歧。

**[L413–432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L413-L432)**　该选项限定在翻译的 MIR 体及其内联内容。范围切片、显式 panic、除零等有各自的错误路径。文档描述泛型入口的单独实现，以免共享函数经别的调用链也失去检查。全构建开关的范围更大。

**[L433–479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L433-L479)**　循环展开可请求全展开或给部分因子，支持特化后的 u32 常量与特定计数循环。部分展开要能处理尾段，因此对退出、界限和增量要求更严。额外 break 与循环体内普通 match 要区分。因子、克隆块数和操作数都有预算，避免代码规模失控。

**[L480–504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L480-L504)**　`nounroll` 的意图是控制后续编译环节的主动展开和寄存器压力。和 unroll 互斥，只针对所标循环。前面这些声明由 kernel_entry 接收，不能从入口三行就认定某一循环实际被展开。

**[L505–560](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L505-L560)**　`constant` 给模块内静态量稳定的导出名。ConstantMemory 使用内部可变语义，保留主机后续改写的可见性。cuda_module 同时生成按流写和阻塞写接口。零初始化约束、命名空间及 setter 可达性要一起考虑，入口转交 device::constant_entry。

**[L561–596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L561-L596)**　`launch_bounds` 的最高线程数限制的是块内线程总量。16×16 与 256×1 都可能满足 256。要求每一轴相同要看固定 block 对应的 reqntid。两个指令互斥，最低块数提示可独立保留。

**[L597–633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L597-L633)**　最大值能由泛型策略给出，特化时求值。主机准备还需检查实际形状。性能目标是让编译器依据资源预算安排寄存器和驻留，速度需另测。入口调 launch_bounds_entry。

**[L634–676](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L634-L676)**　`launch_contract` 让模块生成与特定内核绑定的准备对象，复用能力和资源查询。domain 是作者给出的假设，宏可查显式索引空间与簇维度中的矛盾。窄坐标按每轴 grid×block ≤ 2³² 检查，等号仍可表达末项 2³²−1。

**[L677–691](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L677-L691)**　动态共享内存可指定固定值或范围。非零上限对应的对齐标记交给编译阶段。声明的字节数仍需覆盖用户实际寻址。泛型策略的最大线程数必须容得下固定块，每个特化独立核对。

**[L692–718](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L692-L718)**　`requires` 将长度关系与参数名放在签名附近。小语法只支持指定的无符号量、长度、常量、算术和比较。名字拼错可在展开期定位，运行期按受检 u64 运算，防止回绕缩小所需容量。

**[L719–750](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L719-L750)**　比较不成立和算术超界有不同错误。检查在每次受检启动打包之前执行。仅附着属性的独立内核仍可检查语法，却没有生成的主机方法代为求值。固定 block 还会传入设备入口指令。入口调用 launch_contract_entry。

**[L751–793](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L751-L793)**　`verify` 把预览版证明义务交给 verify_entry。索引不越界、不同线程写入互斥和每个元素都有写者是三件事。只启动四块写 1025 项就能让最后一条失败而不影响前两条。支持范围取决于提升局部变量后的 MIR 子集。

**[L794–855](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L794-L855)**　`cluster_launch` 以一至三维参数表达固定簇。文档描述常量泛型标记到 NVVM 注解再到 PTX 的路径。固定簇能跟内核一起交付，运行期可变的簇需要另一种启动控制。实际支持尺寸要按目标查询。

**[L856–904](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L856-L904)**　`cooperative_launch` 由模块侧记录并选择带属性的扩展启动。网格同步要求所有参与块满足协作执行的驻留条件，单看 PTX 中的屏障不足以判断本次启动是否合法。文档还列出与簇组合的形式。

**[L905–918](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L905-L918)**　`programmatic_dependent_launch` 把“允许后继开始”和“后继可以消费前驱写入”分开。前者依赖前驱触发，后者仍有显式等待责任。三个启动属性入口都在 launch_attrs 中分派。

**[L919–972](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L919-L972)**　`device` 描述设备内部可调用函数，允许返回值和泛型。命名协议让后端能辨认标记。循环注解与 kernel 一样面临克隆预算和退出形态约束。

**[L973–1015](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L973-L1015)**　外部声明可携带调用属性。存在 kernel 根时，一般 helper 从可达调用收集，外部链接者需要且内部没人调用的函数须显式导出。device_entry 还要区分声明、实现和导出请求。

**[L1016–1034](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1016-L1034)**　`tile_export` 保留原函数，新增设备 C ABI 包装和主机元数据函数。后者为编译器提供 JSON 描述。前者把指针还原成源引用，把标量返回值写入最后一个输出槽，供 Tile IR 通过名字解析。

**[L1035–1056](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1035-L1056)**　固定 tile_shape 导出与参数化提供者的交付方式不同。sync 为 warp 时足迹和块大小必须允许整 warp 参与。架构名匹配规则关系到同一实现可以服务哪些目标。

**[L1057–1121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1057-L1121)**　参数要有稳定标识符和受支持的元素类型。引用数组的长度决定一次调用接管的元素数，同一份描述共享调用次数。标量返回改成 out，没有返回值时至少应有一个可变参数。示例分别给出返回值、原位更新和整 warp 参与的包装。

**[L1122–1160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1122-L1160)**　`convergent` 入口直接返回原 item。标记要由外层收集和后端读取，约束可能改变参与线程集合的优化。标记本身没有插入让线程到齐的屏障。

**[L1161–1192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1161-L1192)**　`pure` 同样透传。把只依赖显式输入、无内存效应的前提传给优化器，消除冗余调用才有依据。外部函数实现违反承诺可能改变程序结果。

**[L1193–1224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1193-L1224)**　`readonly` 可以依赖内存内容，要求没有写效应。查表与纯算术函数在优化器眼中应保留不同的信息。三种属性要对照实际 FFI 收集路径检查。

**[L1225–1260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1225-L1260)**　`cuda_launch!` 用标记找到入口名，构建裸参数指针数组。参数数量、顺序、大小、对齐与设备可达性均由调用者保证。动态装载外部模块时编译器往往没有完整签名。

**[L1261–1312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1261-L1312)**　字段包含指定流、模块、配置和可选扩展属性。切片各拆成地址与长度，闭包具体打包规则要回看实现。这里的同步入口调用返回只表明成功提交，等待设备完成还需要流同步。宏先登记影响代码生成的环境再解析并展开。

**[L1313–1354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1313-L1354)**　`cuda_launch_async!` 暂时不选流，得到惰性启动操作。设备资源要活到实际工作完成，选流还要匹配函数所属上下文。两种原始接口都将 ABI 与几何验证责任留给调用者。

**[L1355–1386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1355-L1386)**　示例说明同步等待和异步等待是使用同一类延迟操作的两种方式。最后调用 track_codegen_environment、解析 CudaLaunchAsyncInput 并交给 expand_cuda_launch_async。

</details>

<details>
<summary>按函数名查定义（18 项）</summary>

## 直接查定义

[`gpu_printf` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L126-L129) · [`ptx_asm` L200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L200-L203) · [`cuda_module` L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L296-L298) · [`kernel` L501](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L501-L503) · [`constant` L557](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L557-L559) · [`launch_bounds` L630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L630-L632) · [`launch_contract` L747](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L747-L749) · [`verify` L790](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L790-L792) · [`cluster_launch` L852](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L852-L854) · [`cooperative_launch` L901](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L901-L903) · [`programmatic_dependent_launch` L915](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L915-L917) · [`device` L1012](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1012-L1014) · [`tile_export` L1119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1119-L1121) · [`convergent` L1155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1155-L1159) · [`pure` L1188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1188-L1191) · [`readonly` L1220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1220-L1223) · [`cuda_launch` L1307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1307-L1311) · [`cuda_launch_async` L1382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L1382-L1386)

</details>

<details>
<summary>同包文件与测试（22 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs](485-contract.rs.md)<br>cuda-macros · 把启动契约编译为可拒绝的主机检查 | 915 | 22 | 21 |
| [cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs](488-model.rs.md)<br>cuda-macros · 一份参数列表如何支持两种主机借用方式 | 467 | 18 | 13 |
| [cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs](504-tile_export.rs.md)<br>cuda-macros · 如何测试一次展开产生的两份输出 | 390 | 15 | 19 |
| [cuda-oxide/crates/cuda-macros/src/tile_export.rs](505-tile_export.rs.md)<br>cuda-macros · 从一个签名同时推出 C 包装与 Tile 描述 | 688 | 27 | 16 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_generic.rs](664-tile_export_generic.rs.md)<br>tile_export 负例 · 类型泛型不能唯一确定实现 | 11 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_generic.stderr](665-tile_export_generic.stderr.md)<br>tile_export 诊断 · 下划线指向泛型列表 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_mixed_footprints.rs](666-tile_export_mixed_footprints.rs.md)<br>tile_export 负例 · 两个指针需要不同调用次数 | 13 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_mixed_footprints.stderr](667-tile_export_mixed_footprints.stderr.md)<br>tile_export 诊断 · 第一处不同的 footprint | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_no_outputs.rs](668-tile_export_no_outputs.rs.md)<br>tile_export 负例 · 两个输入，没有可写值 | 11 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_no_outputs.stderr](669-tile_export_no_outputs.stderr.md)<br>tile_export 诊断 · 整个函数都无法给出结果 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.rs](670-tile_export_outputs_split.rs.md)<br>tile_export 负例 · 原地修改与返回槽被隔开 | 13 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.stderr](671-tile_export_outputs_split.stderr.md)<br>tile_export 诊断 · 合法的 Rust 函数有不连续的结果 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unknown_argument.rs](672-tile_export_unknown_argument.rs.md)<br>tile_export 负例 · 已有正确属性还带一个拼错的键 | 11 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unknown_argument.stderr](673-tile_export_unknown_argument.stderr.md)<br>tile_export 诊断 · 报具体键并给可选项 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unsupported_param.rs](674-tile_export_unsupported_param.rs.md)<br>tile_export 负例 · 动态切片缺少固定窗口 | 11 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_unsupported_param.stderr](675-tile_export_unsupported_param.stderr.md)<br>tile_export 诊断 · 给出五种合法入参 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.rs](676-tile_export_warp_footprint.rs.md)<br>tile_export 负例 · 64 个元素只填半个 warp | 13 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.stderr](677-tile_export_warp_footprint.stderr.md)<br>tile_export 诊断 · 报实际整组大小 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_shape.rs](678-tile_export_warp_shape.rs.md)<br>tile_export 负例 · 单元素也需要整组参与者 | 11 | 1 | 2 |
| [cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_shape.stderr](679-tile_export_warp_shape.stderr.md)<br>tile_export 诊断 · 宏前置检查的整除规则 | 5 | 1 | 0 |
| [cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs](714-tile_export_forms.rs.md)<br>cuda-macros · 让真实的 device 属性检查所有常见包装 | 82 | 6 | 11 |
| [cuda-oxide/crates/cuda-macros/tests/tile_export_guard.rs](721-tile_export_guard.rs.md)<br>cuda-macros · 把宏的报错位置纳入回归 | 20 | 2 | 1 |

</details>
