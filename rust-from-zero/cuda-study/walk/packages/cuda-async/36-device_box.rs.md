# cuda-async · 从共享缓冲区取出地址，再把所有权交回去

[逐段目录](../../README.md) · [`cuda-async/src/device_box.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs) · 141 行 · 11 段 · 10 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

从 `DeviceBox` 取地址只得到一个数值。转回 `DeviceBuffer` 才会把持有的存储一起移交。　[L114–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L114-L140)

<details>
<summary>逐段核对原文（11 段）</summary>

设 `DeviceBox<[u32]>` 有 8 个元素。交给内核的是地址，访问登记需要知道涉及哪一份存储，释放路径还要知道在哪条流上分配。沿两种构造方法找出这些信息分别来自哪里。

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L1-L18)**　模块重新导出[可复制的地址](37-device_buffer.rs.md)，同时说明裸指针调用方的责任。生成的适配代码可以代为保留资源。手工提交则要在入队前登记 `ExecutionContext::retain_buffer`，或者自己保证所有者活到完成并排除冲突访问。放下外层包装不会自动等待所有工作。

**[L19–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L19-L35)**　`DeviceBox<T: Send + ?Sized>` 支持用 `[T]` 这种动态大小类型标记一整段元素，盒内仍是固定大小的元数据。`storage` 持有共享分配，`cudptr`、`device_id` 和 `len` 便于查询，`shared_access_writes` 区分共享引用是否也可能写。这里的 `len` 是元素数，8 个 `u32` 对应 32 字节。

**[L36–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L36-L47)**　`Send` 和 `Sync` 都只要求标记类型满足 `Send`。安全说明依靠句柄不绑定主机线程，以及共享引用可以读地址而不交出对设备元素的 Rust 引用。这不提供跨流顺序。两条流都拿到同一地址后，能否并发写仍取决于访问协议。

**[L48–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L48-L58)**　`from_raw_parts` 接管一份在指定流上异步分配的内存。调用者保证空间足够、元素在使用前有效、首次使用排在分配之后，且能追踪其余裸访问。把同一地址再交给第二个独立所有者会破坏释放约定。

**[L59–73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L59-L73)**　这里的 `DType` 是局部类型参数，额外界限为 `Copy`。先用 `checked_mul` 将元素数转为字节数，溢出会在 `expect` 处 panic。再从流取设备号，把指针、字节数和流交给 [`RawDeviceBuffer::from_raw_parts_async`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L180-L197)。流会进入所有者，供今后的顺序释放使用。

**[L74–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L74-L82)**　结果同时缓存原地址与元素数，并把 `shared_access_writes` 初始化为 `false`。这条入口没有接收既有访问跟踪器，也没有通过指针反查还有谁在用它。已有类型化缓冲区时应看后面的转移入口。

**[L83–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L83-L92)**　隐藏于文档的 `shared_access_writes()` 让适配层读取保守写入标记。`storage()` 则借出同一份字节视图。把视图的克隆交给[提交登记](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176)能把分配身份带过去，单独传 `cudptr` 没法重建这组信息。

**[L93–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L93-L102)**　`is_empty` 看 `len == 0`，`len()` 原样返回元素数。两者都不根据指针是否为零判断，也不会重复乘以元素大小。若只拿到这两个返回值，仍需知道元素类型才能计算字节范围。

**[L103–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L103-L118)**　`cu_deviceptr` 和 `device_id` 直接读缓存。`device_pointer` 利用当前盒子持有分配这一事实，在内部调用不安全构造器。返回类型里没有借用 `self` 的生命期，离开函数后复制出去的句柄不会替盒子续命。

**[L119–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L119-L133)**　`from_buffer` 要求 `T: DeviceCopy + Send`。先从核心包的类型化缓冲区读出地址、长度、设备和共享访问标记，最后 `into_storage()` 消费原值。移动所有者而不重新按裸地址建表，已有访问跟踪与分配范围都延续下来，也无需发起设备拷贝。

**[L134–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L134-L141)**　`into_buffer(self)` 反向消费盒子，把存储和元素数交给 [`from_storage_copy`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L545-L557)。底层[重查字节数和非空时的对齐](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L212-L240)，再按 `DeviceCopy` 设普通值的共享访问标记。这里用 `expect` 表达内部不变量，意味着构造者要保证长度与存储匹配。原分配身份得以保留，旧的布尔标记却没有逐字段传回。

</details>

<details>
<summary>按函数名查定义（10 项）</summary>

## 直接查定义

[`DeviceBox<[DType]>::from_raw_parts` L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L59-L81) · [`DeviceBox<[DType]>::shared_access_writes` L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L85-L87) · [`DeviceBox<[DType]>::storage` L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L89-L91) · [`DeviceBox<[DType]>::is_empty` L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L94-L96) · [`DeviceBox<[DType]>::len` L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L99-L101) · [`DeviceBox<[DType]>::cu_deviceptr` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L104-L106) · [`DeviceBox<[DType]>::device_id` L109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L109-L111) · [`DeviceBox<[DType]>::device_pointer` L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L114-L117) · [`DeviceBox<[T]>::from_buffer` L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L123-L132) · [`DeviceBox<[T]>::into_buffer` L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L135-L140)

</details>
