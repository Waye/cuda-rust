# cuda-core · 怎样把几何和资源验证摊到多次启动

[逐段目录](../../README.md) · [`cuda-core/src/launch.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs) · 1895 行 · 51 段 · 70 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

`PreparedLaunch` 复用已经验证的函数和启动配置，每次换流仍须检查上下文是否匹配。　[L1046–1072](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1046-L1072)

<details>
<summary>逐段核对原文（51 段）</summary>

读这份文件可以按失败成本排序。纯数值检查走在查询之前，驱动资源准备先于真实执行，每次实际调用只需复查当时才知道的事实。对照 [同一份准备对象喂给四次不同参数的调用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L444-L529)，其中两次不能启动。

## 按源码顺序

**[L1–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1-L34)**　`LaunchConfig` 是三个公开的数值字段，块数、每块线程数和每块动态共享内存字节数。类型本身没有函数身份。合法地构造这个值与合法地把它交给某个内核是两个判断。

**[L35–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L35-L54)**　`for_num_elems` 用 u32 向上除以 256，Y、Z 补 1，动态共享字节为 0。n 为零时得到零块，后续检查才会拒绝。n 为 1 仍发一整块，见 [跨包递归](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/src/main.rs#L30-L42)。

**[L55–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L55-L68)**　`KernelLaunchConfig` 用私有 Sealed 控制实现者范围，只开放既定的保维配置。隐藏的 __raw 把不同维数统一还原到驱动所需的三元组。

**[L69–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L69-L104)**　`LaunchConfig1D::new` 只收 X 和共享字节，__raw 固定另外两轴为 1。构造不急着报零维，准备时可以给出具体内核名。

**[L105–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L105-L137)**　二维版同时保存两轴的 grid 和 block，Z 固定为 1。让不允许的维度根本无法填写，比到最后再反查签名简单。

**[L138–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L138-L168)**　三维版保留整组坐标，同一接口下复用验证逻辑。Copy 在这里复制的是尚未执行的描述。

**[L169–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L169-L187)**　`BlockRequirement` 区分精确形状与线程总量上限。16×16×1 和 256×1×1 的乘积相同，X 轴用于一维索引时意义却完全不同。

**[L188–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L188-L215)**　`DynamicSharedMemoryRequirement` 区分固定字节和闭区间，两者都附最小对齐。准备阶段按区间上界配置函数容量。另一个线程即便选择更小的实际值也不能调低先前准备的容量。

**[L216–245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L216-L245)**　`CoordinateRequirement` 将窄坐标的额外事实单独编码。`LaunchContractSpec` 汇集名字、块限制、共享内存、可选簇、协作启动、架构和坐标要求。它没有本次调用的实参。

**[L246–296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L246-L296)**　`new` 从无簇、无需协作、无最低架构、原生坐标出发。with_cluster、with_cooperative、with_min_compute_capability、with_u32_coordinates 返回更新后的值。must_use 提醒保留结果。能取到 2³² 个零基位置，最大编号仍可放进 u32。

**[L297–332](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L297-L332)**　七个只读查询让生成代码和测试能取出契约，避免直接写入内部字段。

**[L333–342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L333-L342)**　`KernelLaunchContract` 用关联类型 Config 加关联常量 SPEC 将同一标记对应到一种维数和一套规则。名字用于诊断，类型才让两个形状相同的内核也能拥有不同准备对象。

**[L343–374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L343-L374)**　`DeviceLaunchLimits` 保存设备级上限和访问器。函数的资源消耗会进一步收紧上限，需要在拿到实际函数之后再验证。

**[L375–431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L375-L431)**　LaunchDimension 和 LaunchAxis 把坐标上下文放进错误。不可穷举的 LaunchContractError 允许将来扩展。前几项区分缺名、零轴、总乘积溢出和窄坐标过界，最后两类涉及不同数值域。

**[L432–496](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L432-L496)**　契约自身的非法对齐、反向区间要和本次调用传入的错误形状、线程数、共享内存、不可整除的簇分开。修复前者要改声明，后者往往要改调用参数。

**[L497–547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L497-L547)**　具体设备轴上限、设备线程总数、函数线程上限分别携带最大值。共享内存有加法超界和超过容量两种错误，还能看到是否已尝试 opt-in。

**[L548–618](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L548-L618)**　能力、协作和簇有各自失败原因。支持簇不推出这份函数的编译元数据匹配，也不保证这形状可以驻留。协作网格还须检查整体容量。

**[L619–651](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L619-L651)**　跨上下文诊断携带两个设备序号。requires 关系求值为假时保存两侧，算术溢出时只有表达式。驱动状态另包一层。

**[L652–727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L652-L727)**　Display 按错误类型还原约束和实参，包含坐标积、实际字节与允许区间。对照上一组枚举字段可以定位应该调整声明、设备还是调用。

**[L728–830](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L728-L830)**　设备、函数、簇及协作的失败信息继续区分责任对象。上下文错误文本只列出设备序号，同一设备的不同上下文可能出现相同的两个序号。

**[L831–863](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L831-L863)**　大小关系失败打印两边，溢出只报告表达式。驱动错误直接转发 Display，只有 Driver 在 Error::source 中提供下层错误。From 让查询失败经问号自然传播。

**[L864–884](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L884)**　`PreparedLaunch<C>` 持有 Function、已验证的原始配置和不变的标记类型。手写 Clone 只需复制真实字段，不要求 C 本身实现 Clone。通过 PhantomData 保留内核身份，无须分配一份 C。

**[L885–913](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L885-L913)**　隐藏的 unsafe `__prepare` 信任宏提供的 C 与真实函数对应。先还原配置并执行纯静态检查，再查上下文限制、函数最大线程、静态字节和动态上限，随后验证具体形状。

**[L914–932](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L914-L932)**　以契约中允许的最大动态量加静态量。先比常规限制，超过才查 opt-in 上限。本次只用 32 KiB 也可能因为声明承诺 96 KiB 而准备失败。

**[L933–961](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L933-L961)**　按需取计算能力并转换为无符号。声明簇就核对设备支持和函数元数据，要求协作再检查相应能力。无关特性不触发这些额外查询。

**[L962–969](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L962-L969)**　只有要求大于当前函数值时才提升动态内存上限。此后若驻留验证失败，这次提升可能仍然保留。这个过程有持久副作用，不是可以完整回滚的事务。

**[L970–1003](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L970-L1003)**　簇模式先查潜在最大尺寸，再按实际 grid、block、动态字节和簇形状查活跃簇数。INVALID_CLUSTER_SIZE 被提升为更具体的错误，其余驱动错误透传。活跃数非零才有机会执行。

**[L1004–1020](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1004-L1020)**　活跃簇数乘每簇块数就是这种组合下的驻留块容量。两项各已受 u32 限制，但仍用 checked_mul 保留溢出路径，复用簇乘积诊断。

**[L1021–1044](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1021-L1044)**　若同时要求协作，则复用簇容量。无簇时用每 SM 可活跃块数乘 SM 数，与整个网格的块数比较。全部通过才构造准备对象。

**[L1045–1074](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1045-L1074)**　`function` 只借用函数，`__raw_config` 返回副本。`validate_stream` 在调用时只比 cu_ctx 句柄，无需重新查询设备上限。每次变化的参数关系交给外层宏。

**[L1075–1112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1075-L1112)**　`validate_static` 先查非空名、两组维度和可选 u32 坐标。Exact 分支先检声明再比三元组，MaxThreads 分支比乘积。按源码顺序可判断多种异常同时出现时哪个先返回。

**[L1113–1150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1113-L1150)**　动态内存两个分支都先验对齐。Exact 要相等，Range 要区间顺序正确且包含本次字节值。两端均可取。

**[L1151–1167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1151-L1167)**　簇的三轴先验证非零与乘积，才逐轴求余，因而不会对零取模。总块数整除仍可能在某一轴上不整除。

**[L1168–1189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1168-L1189)**　`validate_u32_coordinates` 逐轴把 grid 与 block 先提升成 u64 再乘，只有超过 2³² 个位置才拒绝。这里不证明所有轴展平后的单个偏移适合 u32。

**[L1190–1235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1190-L1235)**　`validate_live_shape` 利用统一的 validate_axes 回调区分 grid 与 block 的错误。随后再比线程总量，先查设备最大值，后查函数最大值。

**[L1236–1275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1236-L1275)**　`shared_memory_total` 在 u32 上 checked_add 成功再扩成 u64。`dynamic_shared_memory_max` 归一固定值和区间。`validate_shared_memory_limit` 记录本次比较用的是哪类上限。

**[L1276–1318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1276-L1318)**　计算能力对按主、次版本顺序比较。簇支持和簇总量检查分别处理能否使用与这次是否太大。

**[L1319–1373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1319-L1373)**　`validate_required_cluster` 区分缺失、相符和冲突。簇普通执行要至少能放一个簇。`validate_cooperative_support` 和 `validate_cooperative_residency` 再区分有此能力与能容纳全部块。

**[L1374–1410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1374-L1410)**　`validate_alignment` 用 is_power_of_two 排除零和非二次幂。`validate_shape` 逐轴排零再调用 shape_product。后者将两个乘法分步检查，三个 u32 乘积并不总能放进 u64。

**[L1411–1431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1411-L1431)**　`axes` 把两组三元组按标签配对。`validate_axes` 只负责比较，错误构造由调用方提供，统一了遍历次序并保留了领域诊断。

**[L1432–1484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1432-L1484)**　测试夹具有不可 Clone 的内核标记、固定块契约、原始配置助手和人工上限。generous_limits 的数据只供纯函数用例使用。

**[L1485–1506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1485-L1506)**　三种保维配置都要恢复正确末轴，另用编译期泛型约束验证准备对象可克隆且不要求标记可克隆。

**[L1507–1544](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1507-L1544)**　零 grid.X 与超大三轴乘积应分别失败。32×4 和 64×2 的总量相同，精确形状检查仍应拒绝。

**[L1545–1600](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1545-L1600)**　线程上限 256 接受 128×1 和 16×16，拒绝 17×16。还有一例在乘积溢出时先拒绝。窄坐标边界例接受 2³² 个位置，拒绝 2³²+2。这里只测静态条件。

**[L1601–1685](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1601-L1685)**　共享内存测试覆盖固定值不匹配、范围两端、低于下界、反向范围与非法对齐 3。簇测试分别核对完整簇、缺一块和零轴。

**[L1686–1732](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1686-L1732)**　构造不同错误来源，分别超过设备 X、总线程数、函数限制和 grid.Y。这能发现把多个上限压成一个后丢失的诊断。

**[L1733–1763](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1733-L1763)**　固定与动态合计 56 KiB，常规 48 KiB 拒绝，opt-in 96 KiB 接受。再验更大请求、加法溢出、取区间上界。后者决定支持整个区间所需的容量。

**[L1764–1790](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1764-L1790)**　当前请求 32 KiB 在区间内，声明上限 96 KiB 却超过 64 KiB opt-in，展示静态检查成功仍不足以准备。

**[L1791–1843](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1791-L1843)**　架构、簇能力、数量、编译元数据、驻留、协作各有独立反例。80 个块容量允许 80，拒绝 81，验证比较含等号。

**[L1844–1880](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1844-L1880)**　四个并发簇、每簇两块给出总容量八。十块虽能分成整簇，仍不能一次协作驻留。组合属性还需遵守网格可分性。

**[L1881–1895](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1881-L1895)**　构造器链最终检查名称、块、簇、协作、最低架构和坐标条件全部保留。

</details>

<details>
<summary>按函数名查定义（70 项）</summary>

## 直接查定义

[`LaunchConfig::for_num_elems` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52) · [`KernelLaunchConfig::__raw` L66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L66) · [`LaunchConfig1D::new` L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L84-L90) · [`KernelLaunchConfig for LaunchConfig1D::__raw` L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L96-L102) · [`LaunchConfig2D::new` L117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L117-L123) · [`KernelLaunchConfig for LaunchConfig2D::__raw` L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L129-L135) · [`LaunchConfig3D::new` L148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L148-L154) · [`KernelLaunchConfig for LaunchConfig3D::__raw` L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L160-L166) · [`LaunchContractSpec::new` L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L249-L263) · [`LaunchContractSpec::with_cluster` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L267-L270) · [`LaunchContractSpec::with_cooperative` L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L274-L277) · [`LaunchContractSpec::with_min_compute_capability` L281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L281-L284) · [`LaunchContractSpec::with_u32_coordinates` L292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L292-L295) · [`LaunchContractSpec::kernel_name` L298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L298-L300) · [`LaunchContractSpec::block` L303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L303-L305) · [`LaunchContractSpec::dynamic_shared_memory` L308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L308-L310) · [`LaunchContractSpec::cluster` L313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L313-L315) · [`LaunchContractSpec::cooperative` L318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L318-L320) · [`LaunchContractSpec::min_compute_capability` L323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L323-L325) · [`LaunchContractSpec::coordinates` L328](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L328-L330) · [`DeviceLaunchLimits::max_threads_per_block` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L354-L356) · [`DeviceLaunchLimits::max_block_dim` L359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L359-L361) · [`DeviceLaunchLimits::max_grid_dim` L364](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L364-L366) · [`DeviceLaunchLimits::max_shared_memory_per_block` L370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L370-L372) · [`Display for LaunchContractError::fmt` L653](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L653-L846) · [`Error for LaunchContractError::source` L850](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L850-L855) · [`From<DriverError> for LaunchContractError::from` L859](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L859-L861) · [`Clone for PreparedLaunch<C>::clone` L876](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L876-L882) · [`PreparedLaunch<C>::__prepare` L899](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L1043) · [`PreparedLaunch<C>::function` L1046](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1046-L1048) · [`PreparedLaunch<C>::__raw_config` L1055](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1055-L1057) · [`PreparedLaunch<C>::validate_stream` L1060](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1060-L1072) · [`validate_static` L1075](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1075-L1166) · [`validate_u32_coordinates` L1168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1168-L1188) · [`validate_live_shape` L1190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1190-L1234) · [`shared_memory_total` L1236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1236-L1249) · [`dynamic_shared_memory_max` L1251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1251-L1256) · [`validate_shared_memory_limit` L1258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1258-L1274) · [`validate_compute_capability` L1276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1276-L1290) · [`validate_cluster_support` L1292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1292-L1301) · [`validate_cluster_size` L1303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1303-L1317) · [`validate_required_cluster` L1319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1319-L1333) · [`validate_cluster_residency` L1335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1335-L1345) · [`validate_cooperative_support` L1347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1347-L1356) · [`validate_cooperative_residency` L1358](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1358-L1372) · [`validate_alignment` L1374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1374-L1380) · [`validate_shape` L1382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1382-L1398) · [`shape_product` L1400](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1400-L1409) · [`axes` L1411](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1411-L1417) · [`validate_axes` L1419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1419-L1430) · [`tests::exact_spec` L1453](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1453-L1462) · [`tests::raw` L1464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1464-L1474) · [`tests::generous_limits` L1476](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1476-L1483) · [`tests::typed_configs_fix_trailing_dimensions` L1486](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1486-L1499) · [`tests::prepared_launch_clone_does_not_require_clone_brand` L1502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1502-L1505) · [`tests::prepared_launch_clone_does_not_require_clone_brand::assert_clone` L1503](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1503) · [`tests::rejects_zero_and_overflowing_shapes` L1508](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1508-L1530) · [`tests::exact_block_requires_the_whole_shape` L1533](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1533-L1543) · [`tests::max_threads_applies_to_the_block_product_and_checks_overflow` L1546](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1546-L1581) · [`tests::u32_coordinate_contract_accepts_exact_range_and_rejects_larger_axis` L1584](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1584-L1599) · [`tests::validates_dynamic_shared_memory_exact_range_and_alignment` L1602](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1602-L1659) · [`tests::cluster_dimensions_must_be_nonzero_and_divide_grid` L1662](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1662-L1684) · [`tests::validates_device_and_function_block_limits` L1687](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1687-L1731) · [`tests::validates_static_plus_dynamic_shared_resources` L1734](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1734-L1762) · [`tests::shared_memory_range_requires_support_for_its_advertised_maximum` L1765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1765-L1789) · [`tests::validates_architecture_and_optional_capabilities` L1792](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1792-L1829) · [`tests::validates_cooperative_residency_capacity` L1832](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1832-L1842) · [`tests::clustered_cooperative_residency_uses_active_cluster_capacity` L1845](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1845-L1862) · [`tests::combined_cluster_cooperative_spec_is_expressible` L1865](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1865-L1879) · [`tests::spec_builders_preserve_diagnostic_metadata` L1882](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1882-L1894)

</details>
