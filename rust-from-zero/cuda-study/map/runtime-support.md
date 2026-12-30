# CUDA Rust · 运行时支撑层

[架构全景](system.md#r1) · [主机资源](A.md) · [异步调度](B.md) · [逐段索引](../walk/README.md) · [第 6–7 周 · 提交和回收](../../roadmap/README.md#week-06)

| 需要判断什么 | 先看结论 | 证据 |
| --- | --- | --- |
| 能编译就能运行吗 | 头文件、驱动符号和设备能力分三次确认。 | [多播探测](#host-async) |
| 同一条流总用同一个池吗 | 默认策略回调暂时取走线程本地表，回调内外可能查到不同的结果。 | [三次实测](../walk/checks.md#async-pool) |
| 参数何时可以释放 | 驱动读完主机参数就能撤掉指针表。设备使用的分配还要继续保留。 | [三个参数占四个槽](#host-launch) |
| 缓存命中就能启动吗 | 每次都要核对当前视图大小和实际网格。 | [网格与分片](#host-predicates) |

<details>
<summary>查 cuda-core 的类型、诊断、页锁定内存、VMM、多播与事件</summary>

[第二轮的 9 个 cuda-core 文件](../walk/packages/cuda-core/README.md)对应 R1 和 R2。第三轮从构建探测与调度继续追到 R3 和 R4。

```
cuda-core 运行时支撑面
├─ 错误与诊断 ─ error.rs
│  ├─ DriverError(CUresult)：Display 与 Debug 共用一次格式化
│  ├─ IntoResult：裸返回值、(返回值, T)、(返回值, MaybeUninit<T>) 三种收尾
│  └─ 可操作的消息：加载器缓存失败 + 不支持的 PTX 版本
├─ 类型与表示 ─ dtype.rs
│  ├─ 存储包装：tf32 / f8e4m3fn / f8e5m2 / f8e8m0fnu / f8e5m3fnu / f4e2m1fn / i4
│  ├─ 打包的 f4e2m1fnx2：低半字节在前，高半字节在后
│  ├─ Pod：除 bool 外每一位模式都合法，才能按字节 reinterpret
│  └─ unsafe DType：设备产出的每个字节序列必须是合法 Self
├─ 主机侧内存
│  ├─ memory.rs：11 个 unsafe 裸指针函数，async/sync × htod/dtoh/dtod
│  └─ pinned_host_buffer.rs：切片化页锁定内存
│     ├─ ptr（对齐后的内部指针）与 allocation（驱动原始基址）分开存
│     ├─ 多申请 align-1 字节，使内部指针对齐
│     └─ Drop 绑定上下文后 free_host(原始基址)，错误用 record_err
├─ 虚拟内存三件套 ─ vmm.rs
│  ├─ PhysicalAllocation：cuMemCreate → Drop cuMemRelease
│  ├─ VirtualReservation：cuMemAddressReserve → Drop cuMemAddressFree
│  ├─ Mapping：cuMemMap → Drop cuMemUnmap（映射必须先于预留丢弃）
│  ├─ set_access / allocation_granularity / align_size
│  └─ 多播（NVLS）：MulticastObject → add_device → bind_mem → Mapping::new_multicast
├─ 跨设备 ─ peer.rs
│  ├─ can_access_peer：只查不改
│  └─ enable/disable_peer_access：单向；已启用 / 未启用视作成功
├─ 事件 ─ event.rs
│  ├─ new_event_with_flags：None 默认禁用计时
│  └─ elapsed_ms：两端都 synchronize，且必须创建时启用计时
├─ 嵌入产物 ─ embedded.rs
│  ├─ EmbeddedModule = 保证可加载的 OwnedArtifactBundle
│  ├─ loadable_payload：优先 Cubin，其次 Ptx
│  └─ 从当前可执行文件 / 指定二进制读 artifact bundle
└─ 私有驱动垫片 ─ cudarc_shim.rs
   ├─ pub(crate) 模块：primary_ctx / device / function / ctx / stream / module / event / pool / memory
   ├─ 全部是 cuda_bindings 的薄包装，安全条件写在文档里
   └─ cfg(test) fence_trace：线程局部的 Synchronize / Record / Wait 记录
```

## 分支一：错误是可操作的诊断 · [error.rs 笔记](../walk/packages/cuda-core/86-error.rs.md)

- `DriverError(pub CUresult)` 只存返回码；[L18–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L18-L31) 的 `_fmt` 还会读缓存的 `cuda_driver_load_error()`。`Display` 并不是纯字符串函数：它会调 `error_string()` 向驱动问文案。
- [L32–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L32-L78)：`NOT_INITIALIZED` 与 `SHARED_OBJECT_INIT_FAILED` 在加载失败时把加载器的详情附上——仅看返回码无法区分「驱动未加载」和普通失败；`UNSUPPORTED_PTX_VERSION` 附上升级驱动或换工具包的建议。
- [L94–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L94-L127)：`IntoResult` 把 `(CUresult, MaybeUninit<T>)` 的 `assume_init` 严格放在成功分支。测试用显式 `load_error` 合成环境（[L183–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L183-L222)），不依赖本机驱动状态。

## 分支二：类型承诺的两面 · [dtype.rs 笔记](../walk/packages/cuda-core/84-dtype.rs.md)

- 编译期：`unsafe trait DType` 的关联常量 `DTYPE` 与 `zero()` / `one()`；安全条款是「设备为 `Self::DTYPE` 产出的每个字节序列都是合法的 `Self`」，因为主机读回不做校验（[L223–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L223-L242)）。
- 字节层面：8 个 repr(transparent) 包装实现 `bytemuck::Pod`，所以 `cast_elem` / `cast_chunks` / `Tensor::reinterpret` 能以 `AnyBitPattern` 为界重解释；`bool` **故意不实现**，因为只有 0/1 合法（[L129–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L129-L150)）。
- 运行时：`DTypeId` 19 个变体，没有单独的逻辑 `F4E2M1FN` 或 `I4`，只认打包的 `F4E2M1FNX2`；`size_in_bytes` 把它算作 1 字节。`f4e2m1fnx2` 的低半字节是第一个逻辑值（[L56–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L56-L128)）。

## 分支三：主机侧内存的两套接口 · [memory.rs 笔记](../walk/packages/cuda-core/91-memory.rs.md) · [pinned_host_buffer.rs 笔记](../walk/packages/cuda-core/94-pinned_host_buffer.rs.md)

- [memory.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs) 全是 `unsafe fn`：`malloc_async`/`free_async`（`cuMemAllocAsync` / `cuMemFreeAsync`，按流排序）、`malloc_sync`/`free_sync`（`_v2`，阻塞）、`memcpy_htod_async`/`_sync`、`memcpy_dtoh_async`、`memcpy_dtod_async`、`memset_d8_async`、`malloc_host`/`free_host`。安全条件（指针有效、流来自当前上下文、主机内存在拷贝完成前不能改）只在文档里。
- `PinnedHostBuffer<T: DeviceCopy>` 则把这些流程做成有所有权的对象：`ptr` 对齐后的内部指针 vs `allocation` 原始基址 ([L25–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L25-L49))；`allocation_sizes` 多留 `align - 1` 字节 ([L206–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L206-L221))、零长/零大小类型不分配；`Drop` 先 `bind_to_thread` 再 `free_host` 原始基址，错误记入上下文而不是 panic ([L158–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L158-L179))。

## 分支四：把一层显存拆成三份所有权 · [vmm.rs 笔记](../walk/packages/cuda-core/97-vmm.rs.md)

| 对象 | 建立 | 释放 | 关键前提 |
| --- | --- | --- | --- |
| `PhysicalAllocation` | `cuMemCreate`（PINNED，设备 location） | `cuMemRelease` | 大小是分配粒度整数倍 |
| `VirtualReservation` | `cuMemAddressReserve` | `cuMemAddressFree` | 大小是粒度整数倍；所有映射先丢弃 |
| `Mapping` | `cuMemMap(va, size, offset, handle, 0)` | `cuMemUnmap` | 先 `set_access` 才可访问；映射先于预留析构 |
| `MulticastObject` | `cuMulticastCreate` | `cuMemRelease` | 先 `add_device` ×n 再 `bind_mem`；最后映射 |
| `MulticastBinding` | `cuMulticastBindMem` | `cuMulticastUnbind` | 先于多播对象和物理分配析构 |

- 模块文档给了一条反直觉的事实：映射还在时 CUDA 会让物理内存保持存活，所以 `PhysicalAllocation` 可先释放句柄；但为了确定性、无泄漏的清理，`Mapping` 必须先于 `VirtualReservation` 被丢弃，因为 `Drop` 无法报告 `cuMemAddressFree` 失败（[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L1-L31)）。
- 多播面：`multicast_supported` 把旧驱动对未知属性的 `INVALID_VALUE` 当作 `false`（[L319–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L319-L341)）；`bind_mem` 的设备取自 `phys.device()`；`multimem.*` 的 NVLS 语义由文档解释，本文件的 Drop 只负责逐项还原。

## 分支五：跨设备 P2P 与事件 · [peer.rs 笔记](../walk/packages/cuda-core/93-peer.rs.md) · [event.rs 笔记](../walk/packages/cuda-core/87-event.rs.md)

- P2P 三个函数：[`can_access_peer`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L20-L39) 只调 `cuDeviceCanAccessPeer`；[`enable_peer_access`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L40-L60) 在 `from` 上绑定后调 `cuCtxEnablePeerAccess(to.cu_ctx(), 0)`，`ALREADY_ENABLED` 也算成功；`disable` 把 `NOT_ENABLED` 算成功。启用是**单向**的，互访要交换参数再调一次。
- 事件计时：[`new_event_with_flags`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L12-L34) 的 `None` 默认 `CU_EVENT_DISABLE_TIMING`——想要 `elapsed_ms` 必须显式 `Some(CU_EVENT_DEFAULT)`；[`elapsed_ms`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L44-L62) 先同步两端再 `cu_event_elapsed_time`，参数顺序决定起点与终点。

## 分支六：嵌入产物与私有垫片 · [embedded.rs 笔记](../walk/packages/cuda-core/85-embedded.rs.md) · [cudarc_shim.rs 笔记](../walk/packages/cuda-core/82-cudarc_shim.rs.md)

- `EmbeddedModule` 是一个**构造成功即保证可加载**的 `OwnedArtifactBundle`：`new` 用 `loadable_payload` 过滤，后者先找 `Cubin` 再找 `Ptx`（[L101–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L101-L105)）。读当前可执行文件或指定二进制只做 `std::fs::read` + `oxide_artifacts::read_artifact_bundles_from_object_bytes`，真正的格式解析不在这个 crate；`load` 才调 `Context::load_module_from_image`。测试里用 `rustc -C link-arg=…` 链接带锚点符号的宿主对象，再读回可执行文件验证 whole path（[L215–281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L215-L281)）。
- `cudarc_shim` 是 `pub(crate)` 私有层，9 个模块（`primary_ctx`、`device`、`function`、`ctx`、`stream`、`module`、`event`、`pool`、`memory`）逐一包住 `cuda_bindings` 的调用；所有驱动 flag 用 `as _`；`# Safety` 是真正的契约。它不是资源模型——谁拥有句柄、谁先析构要看 [runtime 笔记](../walk/packages/cuda-core/95-runtime.rs.md)。末尾的 `fence_trace` 仅在 `cfg(test)` 下存在，用线程局部的 `RefCell<Option<Vec<Call>>>` 让测试能证明某次 synchronize / record / wait 发生过（[L830–861](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L830-L861)）。

</details>

<a id="host-async"></a>

## 从构建条件到一次异步提交

`cuda-core/build.rs` 只探测声明。选流时还要看哪个线程持有策略与池。同一条流在回调前、回调中、回调后查到的池分别为 `P → None → P`，详见[对照记录](../walk/checks.md#async-pool)。

<details>
<summary>展开推导与源码</summary>

沿 [R1 驱动与绑定](system.md#r1)、[R2 表示与内存](system.md#r2)、[R3 异步提交](system.md#r3) 读第三轮补充。先看构建时能知道什么，再跟着一次调度查资源。下图的进程、线程和提交三个层次各有自己的存活期。

```text
根工作区的主机实现
├─ 构建时  cuda-core/build.rs
│  ├─ 选 cuda.h → 查找 cuMulticastCreate 文本 → cuda_has_multicast
│  └─ 条件编译 nvlink_multicast 测试 → 运行时另查设备属性
├─ 进程  device_context.rs
│  ├─ 设备序号 → 共享 Arc<Context>
│  └─ CompiledKernel 带模块、函数和校验器，编译缓存由 cuTile 管理
├─ 线程  device_context.rs + scheduling_policies.rs
│  ├─ 默认设备 → 按设备查策略、回收流与可选池
│  ├─ 轮转池的四条流或指定单流 → 选流本身不建立跨流依赖
│  └─ MapLease 暂时取走整张表 → 回调返回时归还
├─ 表示  device_buffer.rs + device_box.rs
│  ├─ DevicePointer<T> 可复制地址
│  └─ DeviceBox<[T]> 持有存储、长度和共享访问标记
├─ cuTile 启动前  predicate.rs
│  ├─ Atom → Term → Predicate → LaunchCheck
│  └─ 根尺寸、视图尺寸和实际网格分开求值
├─ 提交  prelude.rs 导出 DeviceOp，launch.rs 实现启动
│  ├─ ExecutionContext::new 按实际流匹配上下文和池
│  ├─ 主机参数按槽号定位 → 提交时生成指针数组
│  └─ 函数与显存访问先登记 → 再发给驱动
└─ 失败时  error.rs + leak.rs
   ├─ 驱动错误保留返回码，主机校验按失败阶段分类
   └─ 缓存结果记录事件失败 → 报告、放弃析构、通知等待者
```

### 多播要通过哪些检查

[构建脚本笔记](../walk/packages/cuda-core/77-build.rs.md)补足了上面 VMM 分支的前半段。把一个名字从头文件追到设备，会遇到三个不同问题。用[八次临时头文件探测](../walk/checks.md#multicast-probe)可复核前两行中的选择与文本匹配行为。

| 问题 | 快照中的判断 | 边界 |
| --- | --- | --- |
| 绑定和探测选了同一份头吗 | [绑定包](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L223-L242)与[核心包](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L33-L51)分别列出安装根 | 非 Windows 默认路径只有前者包含 `/opt/cuda`。显式根的版本下限由[绑定包校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L249-L277) |
| 见到名字会打开什么 | [文本探测](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L67)输出 `cuda_has_multicast`，实际使用处是 [NVLink 测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/nvlink_multicast.rs#L20-L23) | [`MulticastObject::new`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L392-L409) 直接引用驱动函数，未受该条件保护 |
| 设备能参加多播吗 | [`multicast_supported`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L319-L341) 查询设备属性 | 驱动对该属性返回 `INVALID_VALUE` 时按不支持处理。构建机器上的头文件回答不了这个问题 |

### 在选流回调内查池，还是等回调返回再查

[选流策略](../walk/packages/cuda-async/49-scheduling_policies.rs.md)只交出流。[线程表](../walk/packages/cuda-async/38-device_context.rs.md)管理池注册，建立 [`ExecutionContext`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L135-L148) 时才按实际流取池。假设线程已经为设备 0 注册了 P，比较两种写法。

| 步骤 | 选完流再建上下文 | 在策略回调内调度 |
| --- | --- | --- |
| 进入 [`with_default_device_policy`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L490-L502) | 守卫持有原表 | 守卫持有原表 |
| 构造执行上下文 | [回调已经返回](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1795-L1808)，原表已在 `Cell` 内 | [回调还在运行](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L774-L782)，[嵌套查询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L297-L320)发现 `Cell` 暂时为空 |
| 调度后 | 上下文持有 P | 临时条目得到 `None`，原表随后恢复，已有上下文不会自动补上 P |

[同一条流的实测](../walk/checks.md#async-pool)把选流顺序和执行上下文的构造时机分开。即使两个操作在同一设备、同一线程、同一条流上，构造时读到的注册仍可能不同。拿到的 `Arc` 会随执行上下文移动，之后在哪个线程轮询是另一个问题。

### 失败后还有谁能释放结果

[`DeviceError`](../walk/packages/cuda-async/41-error.rs.md) 决定调用者拿到什么信息。[`report_leak`](../walk/packages/cuda-async/43-leak.rs.md) 只负责写诊断。真正的所有权选择在 [`settle_done`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L755-L778)。缓存结果本应随生产者事件一起发布，事件记录失败后，其他流就没有可靠的等待点。该分支报告错误、对结果执行 `forget`、写入 `Failed` 并唤醒等待者。普通 Future 取消时的[事件托管](B.md#b25)与这条异常路径要分开看。

</details>

<a id="host-launch"></a>

## 三个参数为什么要占四个槽

4、24、8 字节的普通值依次从槽 0、1、3 开始。提交时才按槽号生成指针，扩容后仍能定位到正确的值。[参数区](../walk/packages/cuda-async/42-launch.rs.md)和[在途显存](../walk/packages/cuda-async/51-submission.rs.md)由不同对象管理。

<details>
<summary>展开推导与源码</summary>

从 [`prelude`](../walk/packages/cuda-async/47-prelude.rs.md) 导入 `DeviceOp`，可以调度一份已完成配置的启动。写参数时用的是 [`AsyncKernelLaunchBuilder`](../walk/packages/cuda-async/42-launch.rs.md)，它还不能调度。两者之间的 [`finalize_unchecked`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L502-L549) 要求调用者核对几何、共享内存、参数布局、别名以及流的归属。

假设依次放入一个 `u32`、一个 `[u64; 3]` 和一个设备地址。三项都走普通值区，按 [`push`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L200-L238) 的规则手算。

| 参数 | 主机上保存的内容 | 16 字节槽号 | 提交时对应的数组元素 |
| --- | --- | --- | --- |
| 0 | 4 字节标量 | 0 | 指向槽 0 |
| 1 | 24 字节数组 | 1、2 | 指向槽 1 |
| 2 | 8 字节设备地址 | 3 | 指向槽 3 中保存的地址值 |

`values_len = 4`，`args_len = 3`，偏移表是 `[0, 1, 3]`。若后续压入更多值造成扩容，槽号依然可用。[提交前再取基址](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L261-L320)就能用新地址生成三个指针。32 个内联槽与[最多 32 项的元组编码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L706-L762)是两个限制。17 个各占两槽的值已经要用 34 槽，即便元组长度合法也会转到堆上。

| 要保留什么 | 负责的对象 | 保留到哪一步 |
| --- | --- | --- |
| 地址的数值 | [`DevicePointer<T>`](../walk/packages/cuda-async/37-device_buffer.rs.md) 可复制，参数区另存一份值 | 驱动完成对主机参数的复制，临时指针数组即可失效 |
| 被访问的分配与读写许可 | [`DeviceBox`](../walk/packages/cuda-async/36-device_box.rs.md) 交出共享存储，启动在[入队前登记](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L584-L590) | 正常异步路径由[提交对象](../walk/packages/cuda-async/51-submission.rs.md)保留到设备完成。图捕获保存描述，重放时重新取得访问 |
| 调用者希望拿回的值 | [`OwnedAsyncKernelLaunch<R>`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L661-L675) 的 `R` | 可能被组合器或取消提前丢弃，不能单靠它保活 GPU 资源 |

[实际分派](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658)先拒绝流与函数的上下文不匹配。普通、仅集群、仅协作、集群加协作是四种组合。第五条路径为程序化依赖启动（PDL），要求架构至少为 `sm_90`，并拒绝与集群或协作组合。设备端仍须在依赖访问前等待，详见[底层调用约定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L72-L120)。

</details>

<a id="host-predicates"></a>

## 哪些检查可以提前到启动前

一条长 256 的轴分成 4 个块，当前视图只有 64 个元素。按每片 32 个元素算，视图里只有 2 片。块号 3 在网格内，却不能直接用作这个视图的片号。

对能识别为单个块号的索引，[编译器补上条件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282) `块数 ≤ ceil(目标轴长度 / 每片元素数)`。这个例子用视图作目标，`4 ≤ 2` 不成立，所以不能省去检查。

<details>
<summary>展开推导与源码</summary>

沿 [E 组的 cuTile 路径](E.md#e3) 追一条 [`Predicate`](../walk/packages/cuda-async/46-predicate.rs.md)。编译器负责决定放置阶段，公共包提供表示和求值方法，具体启动器提供本次实参。`cuda-async` 的通用参数打包流程不会自动代替 cuTile 验证张量。

1. [编译器判定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/obligation.rs#L170-L192)先识别恒真或已由前提覆盖的条件。剩余条件若只依赖启动时已知的量，便可生成 `LaunchCheck`。仍依赖设备变量的条件留在设备侧。
2. [按谓词收集来源](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L39-L75)后，`Validator` 携带检查列表。[生成的启动器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1034-L1068)分别准备根尺寸和视图尺寸，推断网格，再让主机执行检查。
3. [主机解析器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1363-L1418)分别处理 `Some(true)`、`Some(false)` 与 `None`。只有第一种放行。无法解析参数或求值时发生溢出都不能默认为通过。

用一条长 256 的轴演算。假定每个线程块处理 64 个元素，视图内按 32 个元素分片。

| 符号或计算 | 问的是什么 | 本例 |
| --- | --- | ---: |
| `Dim` | 整条轴有多少元素 | 256 |
| `ViewExtent` | 当前工作项可见多少元素 | 64 |
| `NumTileBlocks` | 沿该轴发多少个线程块 | 4 |
| `TileCount(tile=32)` | 整条轴上有多少个 32 元素片段 | 8 |
| `ceil(ViewExtent / 32)` | 一个视图内有多少片 | 2 |

因此，块号 3 满足 `3 < 4`，却不能用作当前视图内的片号。快照中的[假设集](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/obligation.rs#L129-L140)特意排除了把网格范围直接当作视图边界的推理。另一个反例见[128、100 与 96 的分块比较](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L597-L643)，它区分「块数足够」与「元素数相同」。

</details>

## 回到主图

- 驱动加载与可用性分层 → [R1 驱动与绑定](system.md#r1)
- 表示、显存与流 → [R2 表示、显存与流](system.md#r2)
- 主机资源、借用与释放 → [A 主机与资源](A.md)
- 异步提交与图重放 → [R3 异步提交与图重放](system.md#r3) · [B 异步与调度](B.md)
- 逐段笔记 → [cuda-core](../walk/packages/cuda-core/README.md) · [cuda-async](../walk/packages/cuda-async/README.md)
