# cuda-async · 一个带类型的设备地址能保活显存吗

[逐段目录](../../README.md) · [`cuda-async/src/device_buffer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs) · 46 行 · 5 段 · 3 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

`DevicePointer<T>` 复制的是带类型的地址。即使还有一份副本，原分配也可能已经释放。　[L20–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L20-L45)

<details>
<summary>逐段核对原文（5 段）</summary>

把 `DevicePointer<f32>` 复制给另一个任务，再放下原缓冲区。第二个任务还握着同一个数值，谁能保证这个地址上的分配还在？先对照本文件里的两个名字。

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L1-L11)**　`DeviceAllocation` 沿用核心包的[外部所有者接口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L6-L25)。这里将 `RawDeviceBuffer` 重新导出为 `DeviceBuffer`，它按字节保存视图和[共享的分配身份](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L139)。名字相近的 `cuda_core::DeviceBuffer<T>` 才按元素类型组织数据。异步包不另造一套分配器。

**[L12–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L12-L19)**　`#[repr(transparent)]` 让 `DevicePointer<T>` 的布局跟随唯一有实际存储的 `CUdeviceptr`。`PhantomData<fn() -> T>` 给编译器留下类型信息，不在值内放一个 `T`。它也没有记录地址范围、所属设备、持有者或借用期限。

**[L20–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L20-L29)**　手写 `Copy` 和返回 `*self` 的 `Clone`，复制句柄无需 `T: Copy`。`unsafe impl DeviceCopy` 的依据是所有地址位形都能装进这个整数包装，包括零，且复制它没有析构义务。对照[核心包的零值约束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L42-L69)，零句柄能被复制不代表地址零可供内核访问。

**[L30–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L30-L35)**　`cu_deviceptr()` 从共享引用读出原始值，公开字段 `dptr` 也能直接读。原始值交给驱动时，类型参数提供的区分就消失了。两次取值相等也不能说明两次使用之间内存没有被释放和复用。

**[L36–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L36-L46)**　`from_cu_deviceptr` 只填写标记和地址，要求调用者保证地址适用于 `T`。构造过程不查长度、对齐或流顺序。若这个地址来自 [`DeviceBox`](36-device_box.rs.md)，入队前仍要通过[提交上下文保留存储](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176)并安排访问，单独复制句柄没有这种效果。

</details>

<details>
<summary>按函数名查定义（3 项）</summary>

## 直接查定义

[`Clone for DevicePointer<T>::clone` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L22-L24) · [`DevicePointer<T>::cu_deviceptr` L32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L32-L34) · [`DevicePointer<T>::from_cu_deviceptr` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_buffer.rs#L40-L45)

</details>
