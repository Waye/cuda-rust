# cuda-core · 虚拟内存的三份所有权与多播团队

[逐段目录](../../README.md) · [`cuda-core/src/vmm.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs) · 511 行 · 9 段 · 31 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

虚拟地址、物理分配和映射各有所有者。撤销映射只断开地址与物理页的联系，两端仍需各自管理。　[L152–225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L152-L225)

<details>
<summary>逐段核对原文（9 段）</summary>

这里把 `cuMemAlloc` 一步做完的三件事拆成三个能各自析构的对象：物理分配（`PhysicalAllocation`）、虚拟地址预留（`VirtualReservation`）、映射（`Mapping`）。模块文档先给出一条关于析构顺序的事实：CUDA 在映射仍引用物理分配时会保持它存活，但要在「确定性、无泄漏」的意义上清理，映射仍必须先于它的虚拟预留被丢弃，因为 `Drop` 不能报告 `cuMemAddressFree` 失败。后一半是 CUDA 12.1+ 的多播对象（NVLS / NVLink SHARP）包装。

## 按源码顺序

**[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L1-L31)**　模块文档讲清 VMM 与 `cuMemAlloc` 的差别：物理分配、虚拟地址预留、映射分开，因此一块设备上的物理内存能映射进另一设备的虚拟地址空间（P2P 对称堆的基础）。列出三个 RAII 对象的释放调用：`PhysicalAllocation` → `cuMemRelease`、`VirtualReservation` → `cuMemAddressFree`、`Mapping` → `cuMemUnmap`；再介绍多播对象（`cuMulticast*`）、`multimem.*` 与 NVLS。导入错误转换、`CUdeviceptr`、`MaybeUninit`。

**[L32–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L32-L58)**　`set_mem_location_device` 把 `CUmemLocation_st` 的类型设成 DEVICE，再用 `cuda_bindings::set_mem_location_id` 写设备号——生成绑定的 `id` 布局随 CUDA 版本不同，所以通过这个 helper 而不是手写字段。`PhysicalAllocation` 字段是 `handle`（`CUmemGenericAllocationHandle`）、`size`、`device`；文档说明释放句柄引用后，只要还有映射引用，CUDA 会推迟真正释放物理内存，已有映射仍然有效。

**[L59–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L59-L102)**　`PhysicalAllocation::new(device, size)`：零初始化 `CUmemAllocationProp_st`，设 `type_ = PINNED`、location 为 device，`cuMemCreate` 写句柄，成功后构造。文档要求 `size` 是设备分配粒度的整数倍（用 `allocation_granularity` 查）。三个只读访问器 `handle` / `size` / `device`。`Drop` 调 `cuMemRelease(self.handle).result()` 但用 `let _ =` 丢弃错误。

**[L103–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L103-L151)**　`VirtualReservation` 只有 `base` 与 `size`。`new(size, alignment)` 调 `cuMemAddressReserve(&mut base, size, alignment, 0, 0)`：地址由驱动选，`alignment` 可传 0，大小须为粒度整数倍。`base()` / `size()` 读字段。`Drop` 调 `cuMemAddressFree(self.base, self.size)` 并忽略返回。文档再次提示：其中所有 `Mapping` 必须先被丢弃，否则驱动会拒绝释放而 `Drop` 无法上报。

**[L152–225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L152-L225)**　`Mapping` 记 `va` 与 `size`。`Mapping::new(va, size, phys, offset)` 调 `cuMemMap(va, size, offset, phys.handle(), 0)`，把 `phys` 从 `offset` 起的一段映射到 `va`；文档说映射建立后还要 `set_access` 授权才可访问，并且即使 `phys` 先释放句柄映射仍有效。`new_multicast` 用同一 `cuMemMap`，只是传多播对象的句柄——前面要求团队所有设备已 `add_device`。`va()` / `size()` 读字段，`Drop` 调 `cuMemUnmap(va, size)` 忽略错误。

**[L226–282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L226-L282)**　`set_access(va, size, devices)` 为每个设备构造一个零初始化 `CUmemAccessDesc_st`：location 设 device，`flags = PROT_READWRITE`，收进 `Vec` 后调 `cuMemSetAccess(va, size, descs.as_ptr(), descs.len())`。函数文档强调刚 `cuMemMap` 完还不可访问，通常在预留内的映射都建好之后调一次。`allocation_granularity(device)` 以同样的 PINNED prop 问 `cuMemGetAllocationGranularity` 的 MINIMUM。`align_size(size, granularity)` 断言 granularity 非零，按余数向上取整，`checked_add` 溢出时 `expect` panic——它返回裸 `usize` 而不是 `Result`。

**[L283–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L283-L362)**　多播的查询与准备。`MulticastGranularity` 枚举 `Minimum` / `Recommended`，`to_flag` 映射到对应的 `CU_MULTICAST_GRANULARITY_*`。`multicast_prop(num_devices, size)` 零初始化 `CUmulticastObjectProp_st` 只设设备数与大小；`handleTypes` 保持 0，文档说明对象不能导出到其他进程（多进程团队不在包装范围内）。`multicast_supported(device)` 查 `CU_DEVICE_ATTRIBUTE_MULTICAST_SUPPORTED`，特别处理：旧于 CUDA 12.1 的驱动不认识该属性会返回 `INVALID_VALUE`，这里视为 `Ok(false)` 让调用者能统一 probe-and-skip；其他状态用 `result()?`。`multicast_granularity(num_devices, size, granularity)` 调 `cuMulticastGetGranularity`。

**[L363–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L363-L478)**　`MulticastObject` 的文档把生命周期列成四步：按最终团队大小 `new` → `add_device` 恰好 `num_devices` 次 → 所有设备加完后按设备 `bind_mem` → 每个设备做 `Mapping::new_multicast` + `set_access`；拆除顺序相反：映射 → 绑定（`MulticastBinding`）→ 多播对象 → 物理分配。`new(num_devices, size)` 用 `multicast_prop` 并调 `cuMulticastCreate`；`add_device(device)` 调 `cuMulticastAddDevice(self.handle, device)`；`bind_mem(mc_offset, phys, mem_offset, size)` 调 `cuMulticastBindMem(self.handle, mc_offset, phys.handle(), mem_offset, size, 0)`，返回的 `MulticastBinding` 记住 `mc_handle`、`device: phys.device()`、`mc_offset`、`size`（注释称绑定设备取自物理分配，并要求该设备有当前上下文）。`handle` / `size` / `num_devices` 是访问器；`Drop` 再次用 `cuMemRelease(self.handle)` 并忽略结果（文档说这是多播对象规定的释放路径）。

**[L479–511](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L479-L511)**　`MulticastBinding` 是单台设备绑定进多播对象的那份物理内存，字段如前；只有一个 `device()` 访问器。文档要求它必须在多播对象和它绑定的物理分配**之前**丢弃。`Drop` 调 `cuMulticastUnbind(self.mc_handle, self.device, self.mc_offset, self.size)` 并忽略错误——所以这里的类型顺序只能靠使用者的字段声明/作用域安排，Rust 的类型系统并不会检查这四个对象谁先走。

</details>
