# CUDA Rust · 运行时支撑层补充图

主图的 24 个问题沿编译链与执行链展开。第二轮补读的 9 个 `cuda-core` 文件不改变主图结论，它们补的是资源主链**之外**的支撑面：错误与诊断、设备元素类型、主机页锁定内存、VMM、P2P、事件计时、嵌入产物加载，以及包内私有的驱动垫片。下面把这 9 个文件挂回 [架构全景](system.md) 的 R1（驱动与绑定）、R2（表示、显存与流）和 A 组（主机资源）。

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

## 回到主图

- 驱动加载与可用性分层 → [R1 驱动与绑定](system.md#r1)
- 表示、显存与流 → [R2 表示、显存与流](system.md#r2)
- 主机资源、借用与释放 → [A 主机与资源](A.md)
- 本轮逐段笔记的完整目录 → [walk/packages/cuda-core/README.md](../walk/packages/cuda-core/README.md)
