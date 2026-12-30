# cuda-core · 私有驱动垫片与只在测试里记录的栅栏

[逐段目录](../../README.md) · [`cuda-core/src/cudarc_shim.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs) · 861 行 · 17 段 · 67 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

私有封装把裸驱动调用集中起来。测试记录的是成功发出栅栏时的顺序，不能单靠它证明设备已经完成。　[L830–861](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L830-L861)

<details>
<summary>逐段核对原文（17 段）</summary>

`cudarc_shim` 是 `pub(crate)` 的私有模块：把 `cuda_bindings` 的裸调用按 CUDA 对象（context、device、stream、module、event、pool、memory）分门别类包成薄函数，重要的内容几乎都写在每个函数的 `# Safety` 里。它不建立资源模型，公开 API 与句柄生命周期在 `runtime`。结尾的 `fence_trace` 只在 `cfg(test)` 下存在，用来让生命周期测试证明某条同步/记录/等待确实被调用。

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L1-L16)**　文件头是 SPDX 声明、来自 cudarc 的部分版权说明，以及说明「这是 `cuda_bindings` 的薄 `pub(crate)` 包装，公共 API 在 `crate::runtime`；CUDA 驱动 flag 绑定的整数类型随平台变化，所以 FFI 调用里一律 `as _`」的注释。然后 `use crate::error::*;`。

**[L17–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L17-L44)**　`primary_ctx` 模块（`#[allow(dead_code)]`）：`retain(dev)` 调 `cuDevicePrimaryCtxRetain`，`release(dev)` 调 `cuDevicePrimaryCtxRelease_v2`。两者都是 unsafe，安全文档只写「`dev` 必须是有效设备句柄」和「release 必须与先前的 retain 配对」——引用计数本身没有类型承载。

**[L45–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L45-L119)**　`device` 模块：`get(ordinal)` → `cuDeviceGet`；`get_count` → `cuDeviceGetCount`；`total_mem` → `cuDeviceTotalMem_v2`；`get_attribute(dev, attrib)` → `cuDeviceGetAttribute(value, attrib, dev)`；`get_name` 在栈上开 128 字节缓冲、`cuDeviceGetName` 后用 `CStr::from_bytes_until_nul().expect(...)` 找终止零，再 `from_utf8_lossy`（不保证 UTF-8，所以不用 `from_utf8`）；`get_uuid` → `cuDeviceGetUuid_v2`。`get` / `get_count` / `get_name` / `get_uuid` 不需要额外前置条件，其他三个标 unsafe。

**[L120–155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L120-L155)**　`function` 模块：`set_function_attribute(f, attribute, value)` 走 `cuFuncSetAttribute`，`set_function_cache_config(f, attribute)` 走 `cuFuncSetCacheConfig`；两个都 unsafe，前提只有函数句柄有效。

**[L156–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L156-L194)**　`ctx` 模块：`set_current` → `cuCtxSetCurrent`；`get_current` → `cuCtxGetCurrent`，空指针返回 `Ok(None)`、非空 `Ok(Some(ctx))`；`set_flags` 把 `CUctx_flags` 用 `as _` 传给 `cuCtxSetFlags`；`synchronize` → `cuCtxSynchronize`。这里没有保存上下文对象——只处理句柄与返回值。

**[L195–236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L195-L236)**　`stream` 模块开头：`StreamKind::{Default, NonBlocking}`，私有 `flags()` 映射到 `CU_STREAM_DEFAULT` / `CU_STREAM_NON_BLOCKING`（文档注释强调 NonBlocking 不与隐式 NULL 流同步）。`null()` 返回 `std::ptr::null_mut()`；`create(kind)` → `cuStreamCreate(…, kind.flags() as _)`，仍需 `MaybeUninit` + 成功后读取。

**[L237–290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L237-L290)**　`stream::synchronize` 调 `cuStreamSynchronize` 后，在 `#[cfg(test)]` 下 `super::fence_trace::record(Call::Synchronize(stream as usize))`。`query` 用 `match cuStreamQuery`：`SUCCESS` → `Ok(true)`、`CUDA_ERROR_NOT_READY` → `Ok(false)`、其余走 `code.result()?` 后 `unreachable!`（因为非错误码已在前两臂处理）。`destroy` → `cuStreamDestroy_v2`。`wait_event` → `cuStreamWaitEvent(stream, event, flags as _)`，测试下再记一条 `Call::Wait { stream, event }`。

**[L291–368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L291-L368)**　`attach_mem_async` → `cuStreamAttachMemAsync`（托管内存）；`launch_host_function` → `cuLaunchHostFunc(stream, Some(func), arg)`；`launch_host_function_v2` 调 `cu_launch_host_func(…, sync_mode)`，文档给出 `CU_HOST_TASK_BLOCKING` / `CU_HOST_TASK_SPINWAIT` 两个同步模式（后者占一个忙等核换更低回调延迟）。`begin_capture` → `cuStreamBeginCapture_v2`，`end_capture` → `cuStreamEndCapture` 接出 `CUgraph`，`is_capturing` → `cuStreamIsCapturing` 接出状态。全部 unsafe。

**[L369–433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L369-L433)**　`module` 模块：`load(filename)` 先 `CString::new(filename).unwrap()`（内部零字节会 panic）再 `cuModuleLoad`；`load_ptx_str` 同样 unwrap `CString`，`cuModuleLoadData` 后用 `(module_res, module).result()` —— 利用 `IntoResult` 的元组实现只在成功后 `assume_init`；`load_data(image)` 直接接收图像指针；`get_function(module, name)` 同样 `CString` + `cuModuleGetFunction`，返回 `(res, func).result()`；`unload` → `cuModuleUnload`。

**[L434–509](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L434-L509)**　`event` 模块：`create(flags)` → `cuEventCreate(…, flags as _)`；`record(event, stream)` → `cuEventRecord`，测试下记 `Call::Record { stream, event }`；`elapsed` → `cuEventElapsedTime_v2` 写 `f32`；`query` → `cuEventQuery`；`synchronize` → `cuEventSynchronize`；`destroy` → `cuEventDestroy_v2`。六个都是对同一个 `CUevent` 句柄的 `Result` 化。

**[L510–608](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L510-L608)**　`pool` 模块：`create` → `cuMemPoolCreate(pool, props as *const _ as *mut _)`；`destroy` → `cuMemPoolDestroy`；`get_default(device)` → `cuDeviceGetDefaultMemPool`；`set_release_threshold` 把 `u64` 阈值取地址后用 `SetAttribute(CU_MEMPOOL_ATTR_RELEASE_THRESHOLD, …)`；`get_attribute_u64` 只对值类型为 `cuuint64_t` 的属性（四个 CURRENT/HIGH 计数与 RELEASE_THRESHOLD）有效，注释列了范围；`reset_high_watermark` 写一个零值 `u64`（驱动只接受 0）；`malloc_from_pool_async` → `cuMemAllocFromPoolAsync(…, num_bytes, pool, stream)`。

**[L609–664](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L609-L664)**　`memory` 模块开始：使用 `crate::sys`（驱动绑定的再导出）。`malloc_async` → `cuMemAllocAsync`；`malloc_sync` → `cuMemAlloc_v2`；`malloc_managed` → `cuMemAllocManaged(num_bytes, flags as _)`（主机与设备都可访问的统一内存）；`malloc_host(num_bytes, flags: c_uint)` → `cuMemHostAlloc`（注意这个用的不是 `cuMemAllocHost_v2`，多一个 flags 参数）；随后是 `free_host` 的文档开头（函数体在下一段）。

**[L665–698](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L665-L698)**　`free_host` → `cuMemFreeHost`；`mem_advise` → `cuMemAdvise_v2(dptr, num_bytes, advice, location)`；`mem_prefetch_async` → `cuMemPrefetchAsync_v2(dptr, num_bytes, location, 0, stream)`——注意这里多了 `0` 这个 flags 槽；`free_async` → `cuMemFreeAsync`；`free_sync` → `cuMemFree_v2`。

**[L699–750](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L699-L750)**　`free_async`、`free_sync` 的文档与实现；`memory_free(device_ptr)` 是 `free_sync` 的同义实现（都调 `cuMemFree_v2`）；`memset_d8_async` → `cuMemsetD8Async`，`memset_d8_sync` → `cuMemsetD8_v2`。同一段把「异步按流、同步阻塞」的两种字节填充并列。

**[L751–795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L751-L795)**　三组拷贝：`memcpy_htod_async<T>(dst, src: *const T, num_bytes, stream)` → `cuMemcpyHtoDAsync_v2`；`memcpy_htod_sync<T>(dst, src: &[T])` 与异步版不同，**接收切片**并用 `size_of_val(src)` 推字节数（省掉手填长度）；`memcpy_dtoh_async<T>(dst: *mut T, src, num_bytes, stream)` → `cuMemcpyDtoHAsync_v2`；`memcpy_dtoh_sync<T>(dst: &mut [T], src)` 用 `size_of_val(dst)`。切片签名把主机侧范围交给 Rust 类型系统，但校验一侧仍只靠 unsafe 前提。

**[L796–829](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L796-L829)**　`memcpy_dtod_async` → `cuMemcpyDtoDAsync_v2`；`memcpy_dtod_sync` → `cuMemcpyDtoD_v2`；`mem_get_info()` 通过两个 `&mut` 输出接 `cuMemGetInfo_v2`，返回 `(free, total)`。前两个没有切片的长度推导——设备指针的长度仍要调用者报。

**[L830–861](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/cudarc_shim.rs#L830-L861)**　`#[cfg(test)] mod fence_trace`：注释说它记录成功发出的驱动栅栏，让生命周期测试能**证明**某条 fence 被发出，而不是靠猜「静默 worker 被卡住了」；生产构建里没有观察者也没有这个分支。`Call` 枚举三态：`Synchronize(usize)`、`Record { event, stream }`、`Wait { stream, event }`。`thread_local! static CALLS: RefCell<Option<Vec<Call>>>` 线程局部；`start()` 置 `Some(Vec::new())`，`record()` 仅在 `Some` 时 push（未开启记录就无操作），`finish()` 用 `take().unwrap()` 交还列表。前面 stream / event 里那几处 `#[cfg(test)]` 的 `record(...)` 正是这里的调用点。

</details>
