<a id="a"></a>

# A　主机与资源

[导图总览](README.md) · [对应章节](../atlas/host.md) · [逐段研读](../walk/README.md)

从驱动入口走到显存租约。先问谁拥有资源，再问此时谁还在访问。

[A1 有驱动就能运行吗？](#a1) · [A2 谁让显存一直有效？](#a2) · [A3 跨流读写怎样防冲突？](#a3)

<a id="a1"></a>

## A1　有驱动就能运行吗？

构建时拿到声明，进程里拿到动态函数表，执行线程再绑定有效上下文。这三道检查各自回答一个问题。

把一次动态加载成功当作设备就绪，会把后续设备序号、上下文或入口不兼容的报错归错层。

<a id="a11"></a>

### A11　分开检查头文件与设备

cuda-bindings 从选中的 cuda.h 生成类型和入口表。cuda-core 另查 cuMulticastCreate 这个名字，决定是否编译多播集成测试。

**要留意的边界**　编译开关只说明头文件里能找到这个名字。运行时仍须确认驱动提供入口、设备支持多播。　[多播的三个检查](runtime-support.md#host-async)

**查源码**　[`run` build.rs L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133) · [`resolve_cuda_toolkit` build.rs L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L144-L158) · [`generate_type_bindings` build.rs L320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L356) · [`emit_layout_cfgs` build.rs L360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L360-L365) · [`generate_dynamic_api` build.rs L385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L385-L402)

**相关记录**　[build.rs 逐段笔记](../walk/packages/cuda-bindings/64-build.rs.md)

对读 [H35 分别确认库与可执行文件](H.md#h35)。构建时选的声明与运行时找到的库可能来自不同安装。

<a id="a12"></a>

### A12　缓存驱动加载结果

按平台依次尝试动态库。驱动表和校验结果放进进程级 OnceLock，多个调用共享一次初始化。

**要留意的边界**　Result 中的失败也会留下来。现场修好搜索路径后，同一进程未必会重试。

**查源码**　[`load_api` dyn_load.rs L109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L122) · [`cached_api` dyn_load.rs L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L124-L129) · [`load_and_verify_cuda_driver` dyn_load.rs L134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L155) · [`cuda_driver` dyn_load.rs L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L157-L161)

**相关记录**　[dyn_load.rs 逐段笔记](../walk/packages/cuda-bindings/65-dyn_load.rs.md)

对读 [E32 启动点和进程分层查找](E.md#e32)。两种缓存的失败处理恰好不同，观察重试时先问缓存里存的是结果还是成功值。

<a id="a13"></a>

### A13　把可用性分层检查

is_cuda_driver_available 只报告动态表能否取得。Context::new 才校验序号、初始化驱动、持有主上下文并绑定线程。

**要留意的边界**　能拿到函数表时仍可能没有目标 GPU。排障时应当单独记录失败发生在哪一步。

**查源码**　[`is_cuda_driver_available` dyn_load.rs L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169) · [`Context::new` runtime.rs L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L176-L191)

**相关记录**　[dyn_load.rs 逐段笔记](../walk/packages/cuda-bindings/65-dyn_load.rs.md) · [runtime.rs 逐段笔记](../walk/packages/cuda-core/95-runtime.rs.md)

**类型关系**　[`Context`](types.md#t171)

对读 [G23 先定位包再分派格式](G.md#g23)。有了上下文才能讨论向该设备装载哪些镜像。

<a id="a14"></a>

### A14　在线程上重新绑定

流与模块可用 Arc 延长上下文寿命。bind_to_thread 检查当前线程，缺失或不一致时才切换。

**要留意的边界**　执行器可以把任务换到另一线程。共享同一 Arc 不会自动更改 CUDA 的线程局部状态。

**查源码**　[`Context::new` runtime.rs L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L176-L191) · [`Context::bind_to_thread` runtime.rs L290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L290-L299) · [`Drop for Context::drop` runtime.rs L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L133-L151)

**相关记录**　[runtime.rs 逐段笔记](../walk/packages/cuda-core/95-runtime.rs.md)

**类型关系**　[`Context`](types.md#t171)

对读 [B12 按负载特性选策略](B.md#b12)。主机执行线程与设备流是两个维度，切换执行线程仍要处理上下文。

<a id="a15"></a>

### A15　有条件地回退入口

构建时知道 v2 的路径会先试新函数。仅在入口缺失、等待模式又允许时使用旧入口，其他驱动错误原样返回。

**要留意的边界**　任意错误都重试可能掩盖真实故障。没有 v2 声明的构建直接走旧路径，等待模式语义也要分别看。

**查源码**　[`cu_launch_host_func` lib.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L79-L99) · [`host_func_v2_outcome` lib.rs L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L120-L128)

**相关记录**　[lib.rs 逐段笔记](../walk/packages/cuda-bindings/README.md)

对读 [B22 短查询后再注册通知](B.md#b22)。回调入口与等待策略共同决定通知路径。

<a id="a2"></a>

## A2　谁让显存一直有效？

把显存的分配、带类型的视图、一次在途访问分开建模。三者经常在不同时间结束。

如果裸地址就代表所有权，一刀切出的两个视图会像两份分配，外部导入和延迟释放都会失去依据。

<a id="a21"></a>

### A21　所有权落在分配对象

Allocation 按来源决定如何释放。引入外部内存时保留外部 owner，借入的地址不会按自有分配释放。

**要留意的边界**　运行时只能约束登记过的访问。其他库仍可通过裸指针直接读写，互斥须双方配合。

**查源码**　[`Drop for Allocation::drop` allocation.rs L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126) · [`RawDeviceBuffer::foreign` allocation.rs L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L214-L225) · [`RawDeviceBuffer::allocation_id` allocation.rs L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251)

**相关记录**　[allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md)

**类型关系**　[`Allocation`](types.md#t118) · [`DeviceAllocation`](types.md#t114) · [`Owner`](types.md#t117)

对读 [B21 先把资源交给提交对象](B.md#b21)。分配所有权要通过提交对象跨过异步边界。

<a id="a22"></a>

### A22　切片共享分配身份

DeviceBuffer 先查元素区间，再转到字节偏移。RawDeviceBuffer 累计父偏移并共享分配和别名标记。

**要留意的边界**　首地址可以变，底层身份仍相同。把地址当作冲突表的键，会漏掉父视图与子视图的重叠写。

**查源码**　[`DeviceBuffer<T>::slice` device_buffer.rs L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263) · [`RawDeviceBuffer::slice_bytes` allocation.rs L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L254-L266) · [`RawDeviceBuffer::allocation_id` allocation.rs L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251) · [`allocation_size` device_buffer.rs L1078](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1078-L1082)

**相关记录**　[device_buffer.rs 逐段笔记](../walk/packages/cuda-core/83-device_buffer.rs.md) · [allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md)

**类型关系**　[`DeviceBuffer`](types.md#t132) · [`RawDeviceBuffer`](types.md#t119) · [`DeviceBufferView`](types.md#t133) · [`Allocation`](types.md#t118) · [`BufferAccess`](types.md#t27)

对读 [E22 偏移后重新计算对齐](E.md#e22)。两种切片都移动可见起点，一侧关心访问身份，另一侧还要重新评估对齐。

<a id="a23"></a>

### A23　重解释要检查位模式

from_storage 核对字节数和对齐。更强的 cast_elem 还要求源没有未初始化字节、目标能接受所有位模式。

**要留意的边界**　长度相同只能说明装得下。bool 可作为 u8 观察，任意 u8 却可能无法构成合法 bool。

**查源码**　[`DeviceBuffer<T>::from_storage` device_buffer.rs L219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L219-L240) · [`DeviceBuffer<T>::cast_elem` device_buffer.rs L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L371-L380) · [`DeviceBuffer<T>::from_storage_copy` device_buffer.rs L550](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L550-L557) · [`impl_device_copy` device_copy.rs L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L15-L69) · [`check_fields` device_copy.rs L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L107-L115)

**相关记录**　[device_buffer.rs 逐段笔记](../walk/packages/cuda-core/83-device_buffer.rs.md) · [device_copy.rs 逐段笔记](../walk/packages/cuda-core-derive/73-device_copy.rs.md)

**类型关系**　[`DeviceBuffer`](types.md#t132)

对读 [D32 在类型还在时查读写](D.md#d32)。字节层的有效值与 MIR 中的元素类型都是指针无法单独说明的条件。

对读 [H32 反查随机数的端点](H.md#h32)。类型合法的 f32 仍可能违反更强的数值区间说明。

<a id="a24"></a>

### A24　让主机借用覆盖复制

同步 from_host 先让缓冲接管分配，再等待非空传输完成。异步 unchecked 路径把源切片保活责任交给调用者。

**要留意的边界**　函数返回后 DMA 仍可能读主机地址。页锁定解决传输条件，源内存的寿命和防改写仍要另行保证。

**查源码**　[`DeviceBuffer<T>::from_host` device_buffer.rs L577](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L577-L602) · [`DeviceBuffer<T>::from_host_async_unchecked` device_buffer.rs L614](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L614-L639) · [`memcpy_htod_async` memory.rs L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L111-L118) · [`PinnedHostBuffer<T>::allocate` pinned_host_buffer.rs L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157) · [`Drop for PinnedHostBuffer<T>::drop` pinned_host_buffer.rs L161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L161-L167)

**相关记录**　[device_buffer.rs 逐段笔记](../walk/packages/cuda-core/83-device_buffer.rs.md)

**类型关系**　[`DeviceBuffer`](types.md#t132)

对读 [H22 分离提交与等待开销](H.md#h22)。复制是否同步直接改变端到端计时。

<a id="a25"></a>

### A25　释放沿用原来的流

异步分配把流也留下。指定其他流执行 drop_async 时先建立所需顺序，再把存储托付给完成事件。

**要留意的边界**　第三条流若私下取得地址，释放方就看不见那次访问。调用方需要补足依赖。

**查源码**　[`DeviceBuffer<T>::uninitialized_async` device_buffer.rs L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L922-L939) · [`DeviceBuffer<T>::drop_async` device_buffer.rs L1054](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1054-L1065) · [`malloc_async` memory.rs L33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L33-L42) · [`free_async` memory.rs L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L61-L66) · [`Drop for Allocation::drop` allocation.rs L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126) · [`retain_until_complete` completion.rs L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [device_buffer.rs 逐段笔记](../walk/packages/cuda-core/83-device_buffer.rs.md) · [allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md) · [completion.rs 逐段笔记](../walk/packages/cuda-core/80-completion.rs.md)

**类型关系**　[`Owner`](types.md#t117) · [`Stream`](types.md#t174)

对读 [B25 忙时转交完成事件](B.md#b25)。析构和设备完成分离后，释放需要独立的完成证据。

<a id="a3"></a>

## A3　跨流读写怎样防冲突？

用分配身份汇集别名，登记读写意图，完成后才撤销租约。这里的排斥策略独立于 Rust 借用的词法范围。

即使主机上的最后一个可见视图独占，先前提交的 GPU 工作也可能尚未结束。

<a id="a31"></a>

### A31　登记整块分配的读写

访问表先移除已确认完成的项。在普通执行中，检查不同流之间涉及写入的冲突，允许满足条件的读读共享。

**要留意的边界**　整块分配只维护一套冲突状态，两个不重叠的小切片也可能被拒绝。

**查源码**　[`Accesses::register` allocation.rs L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76) · [`RawDeviceBuffer::is_unique` allocation.rs L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L270-L272) · [`RawDeviceBuffer::acquire` allocation.rs L276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288) · [`tests::uniqueness_counts_byte_views_but_not_completion_leases` allocation.rs L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L403-L416) · [`tests::concurrent_lease_retirement_cannot_change_user_uniqueness` allocation.rs L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L419-L435)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md)

**类型关系**　[`DeviceBufferView`](types.md#t133) · [`Allocation`](types.md#t118) · [`Accesses`](types.md#t116) · [`DeviceAllocation`](types.md#t114) · [`Access`](types.md#t115) · [`ReplayResource`](types.md#t26) · [`DisjointSlice`](types.md#t365) · [`StorageHandle`](types.md#t4490)

对读 [B32 保留描述并合并权限](B.md#b32)。按分配合并访问让图重放也能复用跨流保护。

<a id="a32"></a>

### A32　把访问变成一份租约

检查上下文后，在分配内部加锁登记一次访问。租约持有 owner 和编号，析构时精确移除对应记录。

**要留意的边界**　只有流句柄的底层入口不做完整上下文检查。编号也不能替外部系统建立同步。

**查源码**　[`RawDeviceBuffer::acquire` allocation.rs L276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288) · [`RawDeviceBuffer::acquire_on_stream` allocation.rs L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L294-L310) · [`Drop for AllocationLease::drop` allocation.rs L340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L340-L349) · [`Drop for AccessLease::drop` submission.rs L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L40-L42)

**相关记录**　[allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md) · [submission.rs 逐段笔记](../walk/packages/cuda-async/51-submission.rs.md)

**类型关系**　[`RawDeviceBuffer`](types.md#t119) · [`AllocationLease`](types.md#t120) · [`Accesses`](types.md#t116)

对读 [B25 忙时转交完成事件](B.md#b25)。访问记录的寿命跟随提交与完成。

<a id="a33"></a>

### A33　先取得租约再提交

enqueue_access 在真正入队前登记。即便调用返回错误，也会尝试把租约留到完成点。

**要留意的边界**　多步骤提交可能只成功了一半。遇错立即释放会让已经入队的前半段访问失效存储。

**查源码**　[`DeviceBuffer<T>::enqueue_access` device_buffer.rs L182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L182-L193) · [`AllocationLease::retain_until_complete` allocation.rs L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374) · [`AsyncKernelLaunch<'a>::launch` launch.rs L571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658)

**相关记录**　[device_buffer.rs 逐段笔记](../walk/packages/cuda-core/83-device_buffer.rs.md) · [allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md)

**类型关系**　[`AllocationLease`](types.md#t120)

对读 [B21 先把资源交给提交对象](B.md#b21)。部分提交已经产生影响，启动前就要备好资源。

<a id="a34"></a>

### A34　用事件决定回收时间

把流尾事件交给访问表和回收线程。新访问可先发现旧事件完成，无需等待后台线程扫到该项。

**要留意的边界**　事件记录、查询或移交失败时，代码倾向保留资源。它用可能的泄漏换取不提前释放。

**查源码**　[`AllocationLease::retain_until_complete` allocation.rs L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374) · [`enqueue` completion.rs L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L70) · [`retain_until_complete` completion.rs L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100)

**相关记录**　[allocation.rs 逐段笔记](../walk/packages/cuda-core/78-allocation.rs.md) · [completion.rs 逐段笔记](../walk/packages/cuda-core/80-completion.rs.md)

**类型关系**　[`AllocationLease`](types.md#t120) · [`Accesses`](types.md#t116) · [`Access`](types.md#t115) · [`Event`](types.md#t175)

对读 [B24 取消时只丢弃结果](B.md#b24)。取消等待留下的资源仍有回收路径。

<a id="a35"></a>

### A35　跨流依赖显式定向

consumer.join(producer) 在生产流记录事件，让消费流等待这一点。fork 为新流建立与父流既有工作的依赖。

**要留意的边界**　这只约束记录点之前的工作。随后提交到生产流的新写入还需要新的顺序证明。

**查源码**　[`Stream::fork` stream.rs L35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L35-L39) · [`Stream::join` stream.rs L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48) · [`Event::record` runtime.rs L638](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L638-L647) · [`Stream::wait_event` runtime.rs L864](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L864-L879)

**相关记录**　[stream.rs 逐段笔记](../walk/packages/cuda-core/96-stream.rs.md) · [runtime.rs 逐段笔记](../walk/packages/cuda-core/95-runtime.rs.md)

**类型关系**　[`Stream`](types.md#t174) · [`Event`](types.md#t175)

对读 [B34 更新输入也要排队](B.md#b34)。图的更新流与执行流不同，必须明确谁在等谁。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cuda-bindings`**　读 cuda.h 和 curand.h 生成 Rust 声明及动态符号表，把编译时看得见的函数与驱动运行时实际提供的函数区分开。加载库失败和库中缺少个别符号走不同错误码，调用者仍要维护裸指针契约。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs) · [依赖依据](dependencies.md#p2) · [清单研读](../walk/packages/cuda-bindings/Cargo.md) · [入口研读](../walk/packages/cuda-bindings/README.md)

**`cuda-core`**　把上下文、流、显存与模块组织成带所有权的对象。用同一分配身份追踪不同视图，在主机提交点核对跨流冲突。分配级保护会保守拒绝部分不相交的操作。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs) · [依赖依据](dependencies.md#p4) · [清单研读](../walk/packages/cuda-core/Cargo.md) · [入口研读](../walk/packages/cuda-core/README.md)

**`cuda-core-derive`**　让编译器逐字段检查 DeviceCopy 的要求，减少用户重复写不安全标记的机会。它解决跨设备复制资格，不能替代启动时的指针、长度或流检查。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs) · [依赖依据](dependencies.md#p3) · [清单研读](../walk/packages/cuda-core-derive/Cargo.md) · [入口研读](../walk/packages/cuda-core-derive/README.md)

**`cuda-repr`**　把元素表示能否互换独立为 no_std 契约，避免设备代码为了理解表示就引入完整驱动依赖。等宽仍不足以推出有效位模式与析构规则兼容。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs) · [依赖依据](dependencies.md#p356) · [清单研读](../walk/packages/cuda-repr/Cargo.md) · [入口研读](../walk/packages/cuda-repr/README.md)

**`cuda-toolkit-discovery`**　统一查找 CUDA Toolkit 路径。让多个动态加载库共享查找政策，避免分别命中不同安装位置。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs) · [依赖依据](dependencies.md#p17) · [清单研读](../walk/packages/cuda-toolkit-discovery/Cargo.md) · [入口研读](../walk/packages/cuda-toolkit-discovery/README.md)
