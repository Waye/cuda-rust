# cuda-core · 页锁定主机的对齐、所有权与释放

[逐段目录](../../README.md) · [`cuda-core/src/pinned_host_buffer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs) · 242 行 · 10 段 · 20 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

页锁定内存要同时满足驱动分配约束和 Rust 切片长度、对齐要求。长度为零或元素不占字节时可跳过驱动分配。　[L207–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L207-L221)

<details>
<summary>逐段核对原文（10 段）</summary>

`PinnedHostBuffer<T>` 用 `cuMemAllocHost` 拿页锁定内存，却要向调用者交回普通的 `&[T]` / `&mut [T]`。驱动只认原始分配地址，而 Rust 切片要求 `T` 的对齐和 `isize::MAX` 边界；这个文件的多数细节都在补这两者之间的缝。

## 按源码顺序

**[L1–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L1-L24)**　模块文档：`PinnedHostBuffer<T>` 拥有 `cuMemAllocHost` 分配的页锁定主机内存，可用作更高带宽的传输暂存；拷贝只有配合非阻塞传输 API 并把同步交给调用者时才与 GPU 工作重叠。导入 `fmt`、`PhantomData`、`Deref/DerefMut`、`NonNull`、`slice`、`Arc`，以及 `Context`、`DeviceCopy`、`DriverError`。

**[L25–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L25-L49)**　类型文档承诺缓冲区已初始化、可当普通 Rust 切片，析构用 `cuMemFreeHost`；为超过 CUDA 默认对齐要求的类型预留额外空间。`T: DeviceCopy` 把 `String` 之类只能主机拥有的值挡在门外（文档里有 `compile_fail` 例子）。字段：`ptr: NonNull<T>` 是对齐后的首元素指针；`allocation: Option<NonNull<u8>>` 单独存**驱动返回的原始基址**，因为释放必须给原始地址而不是对齐后的内部指针；另有 `len`、`num_bytes`、`ctx: Arc<Context>`、`PhantomData<T>`。

**[L50–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L50-L56)**　两个 unsafe impl 都带条件：`T: DeviceCopy + Send` 时 `Send`，`T: DeviceCopy + Sync` 时 `Sync`。注释给出理由：内存属于主机，交给别的线程只在 `T` 本身可以跨线程时安全；共享访问只暴露 `&[T]`。

**[L57–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L57-L80)**　`zeroed(ctx, len)` 先 `allocate`，非零字节数时用 `write_bytes` 把 `num_bytes` 个字节清零（注意不是按 `len` 清零）。`from_slice(ctx, data)` 分配 `data.len()` 个元素后 `copy_nonoverlapping` 拷入。两者返回 `Result<Self, DriverError>`。

**[L81–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L81-L128)**　读数与取指针的入口：`len`、`is_empty`、`num_bytes`、`context`、`as_ptr`、`as_mut_ptr` 都是读字段；`as_slice` 用 `slice::from_raw_parts(ptr, len)`，`as_mut_slice` 用 `from_raw_parts_mut`。这些函数把「分配到了合法初始化的 `len` 个 `T`」当作构造时已建立的不变量，不再检查长度与字节数。

**[L129–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157)**　`allocate`：先 `allocation_sizes::<T>(len)?` 得 `(num_bytes, allocation_bytes)`。`num_bytes == 0` 时用 `NonNull::dangling()` 且 `allocation = None`，不调驱动。否则 `ctx.bind_to_thread()?`，`malloc_host(allocation_bytes)`，空指针映射成 `INVALID_VALUE`；然后对原始字节指针算 `align_offset(align_of::<T>())`，在预留的 `align - 1` 余量里取对齐后的内部指针 `ptr`，同时保留 `Some(allocation)`。构造器的注释引用了 `align_offset` 的界与 `num_bytes` 仍可用的理由。

**[L158–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L158-L179)**　`Drop` 只在 `allocation` 为 `Some` 时工作：先 `record_err(self.ctx.bind_to_thread())`，再对**原始分配基址**调用 `free_host`，错误同样交给 `record_err` 而不是传播。这一步不能跳过绑定：`cuMemFreeHost` 属于分配它的上下文。`Debug` 打印 `ptr`、`len`、`num_bytes`、`ctx`，不碰数据。

**[L180–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L180-L205)**　`AsRef<[T]>`、`AsMut<[T]>`、`Deref<Target=[T]>`、`DerefMut` 全部转发到 `as_slice` / `as_mut_slice`。调用者因此能像用 `Vec<T>` 一样下标、迭代，而所有权仍在 `PinnedHostBuffer` 和它的 `Drop` 手里。

**[L206–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L206-L221)**　`allocation_sizes` 是纯算术检查：先 `Layout::array::<T>(len)`，布局溢出（超过 `isize::MAX` 等）就返回 `INVALID_VALUE`；`num_bytes == 0` 直接 `(0, 0)`（零长与零大小类型都不分配）；否则 `allocation_bytes = num_bytes + align - 1`，用 `checked_add` 并要求仍 `<= isize::MAX`。多出的 `align - 1` 正是 [allocate](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157) 对齐内部指针所需的余量。

**[L222–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L222-L242)**　两条单测：`u8` 的 `isize::MAX + 1` 与 `u32` 的 `usize::MAX` 都该被拒，`u8` 的 `isize::MAX` 恰好接受（对齐为 1 没有额外余量）；`u64` 的 0 个元素与 `()` 的 `usize::MAX` 个元素都返回 `(0, 0)`——零大小类型不占空间，也不该调用 `malloc_host(0)`。

</details>
