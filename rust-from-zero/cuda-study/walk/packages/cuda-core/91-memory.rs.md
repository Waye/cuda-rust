# cuda-core · 裸指针显存操作的同步与顺序

[逐段目录](../../README.md) · [`cuda-core/src/memory.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs) · 225 行 · 10 段 · 11 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

裸拷贝的元素个数与字节数容易混淆。检查调用时要同时核对两端容量、单位和内存存活时间。　[L119–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L119-L136)

<details>
<summary>逐段核对原文（10 段）</summary>

这里把 `cuMem*` 家族直接摊平成自由函数：按 `_async` / `_sync`、主机到设备 / 设备到主机 / 设备到设备成对出现。每个函数都不能校验传入的指针，因此全部是 `unsafe`，安全条件只写在文档里。它不建立所有权，只是驱动调用的薄封装。

## 按源码顺序

**[L1–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L1-L20)**　模块文档先区分两条轴：`*_async` 把操作排进流并立刻返回，完成顺序由流保证；`*_sync` 阻塞调用线程直到结束。接着声明「全部 unsafe」的理由——裸设备指针的有效性无法在编译期检查。导入 `DriverError`、`IntoResult`、`CUdeviceptr`、`c_void`、`MaybeUninit`。

**[L21–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L21-L42)**　`malloc_async(stream, num_bytes)` 调 `cuMemAllocAsync`，成功后才从 `MaybeUninit` 取出 `CUdeviceptr`。文档要求：返回的指针在之后排到同一流的 kernel / memcpy 中可用；要用排在该流之后的 `free_async` 配对；调用线程已有上下文、流来自当前上下文、大小不超过内存池限制。

**[L43–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L43-L66)**　`free_async(dptr, stream)` 直接把 `cuMemFreeAsync` 的返回值转成结果。顺序契约比函数体长：释放按流序完成；排在此调用之后的流上工作不得再访问该指针；其他流上的分配和使用都必须排在这次释放之前；分配来自 `malloc_async` 时，这个流还要排在分配流之后。

**[L67–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L67-L96)**　同步一対：`malloc_sync` → `cuMemAlloc_v2`，`free_sync` → `cuMemFree_v2`，都阻塞。`malloc_sync` 要求当前线程有上下文且大小不超可用显存；`free_sync` 要求所有还在引用该指针的 GPU 工作已经结束，所以它不能凭一个 `DeviceBuffer` 的 Rust 生命周期自动证明。

**[L97–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L97-L118)**　`memcpy_htod_async<T>(dst, src: *const T, num_bytes, stream)` 调 `cuMemcpyHtoDAsync_v2`。`T` 只决定 `src` 的指针类型，实际字节数由调用者另给，二者不一致不会在类型上被拦住。文档：主机内存在拷贝完成（流上的同步点）前必须保持有效且不被修改；要真正异步，`src` 应指向页锁定内存。安全条件另列设备容量、主机可读范围与流的有效性。

**[L119–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L119-L136)**　`memcpy_htod_sync<T>(dst, src, num_bytes)` 调 `cuMemcpyHtoD_v2`，阻塞到复制完成。前两条安全检查与上面相同；这一版特别指出「当前上下文必须拥有 `dst`」，并把这句放进 `unsafe` 说明——调用者负责绑定，函数体不绑定任何上下文。

**[L137–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L137-L157)**　`memcpy_dtoh_async<T>(dst: *mut T, src, num_bytes, stream)` 调 `cuMemcpyDtoHAsync_v2`。方向反过来了：`dst` 是主机目标；在拷贝完成前不得读取它；要异步同样建议页锁定主机内存。安全条件列出设备源可访问、主机目标可写、流有效。

**[L158–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L158-L177)**　`memcpy_dtod_async(dst, src, num_bytes, stream)` 调 `cuMemcpyDtoDAsync_v2`。文档提到 `src` 与 `dst` 可以在不同设备上，前提是启用了 peer access；重叠只有完全相同才允许，否则结果没有定义。两端的可访问范围与流仍要调用者保证。

**[L178–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L178-L195)**　`memset_d8_async(dptr, value: u8, num_bytes, stream)` 调 `cuMemsetD8Async`，把 `[dptr, dptr + num_bytes)` 的**每个字节**设成 `value`。它只做 byte 填充，不解释元素类型，因此与其他函数一样只要求设备范围与流。

**[L196–225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L196-L225)**　页锁定主机的一对：`malloc_host(num_bytes)` 调 `cuMemAllocHost_v2` 得 `*mut c_void`，`free_host(ptr)` 调 `cuMemFreeHost`。文档说这种内存可提高传输带宽、也是主机设备拷贝与 GPU 工作重叠的必要条件；零字节会被驱动当错误。安全前提是上下文已绑定、大小不超页锁定内存额度，释放时已无在途拷贝或 kernel 引用该指针。

</details>
