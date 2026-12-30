# cuda-core · 从导出面还原资源模型

[逐段目录](../../README.md) · [`cuda-core/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs) · 56 行 · 6 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

读这个入口时，先把公开模块、私有模块和重新导出分开。直接搜 `pub mod` 会漏掉最常用的 Context 和底层启动操作。

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L1-L9)**　库提供驱动接口和较高层包装。`cfg_attr` 只在 f16 特性开启时请求原生语言功能。常用半精度包装的依赖另见清单。

**[L10–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L10-L16)**　allocation 及其 Lease、DeviceAllocation、RawDeviceBuffer 同时出现在导出面。completion、context 和 device_buffer 可按模块访问。`cudarc_shim` 只对本 crate 开放。外部用户可直接讨论分配身份和借用期，内部适配细节仍可演进。

**[L17–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L17-L30)**　dtype、error、launch_raw、runtime 四个模块名隐藏。event、launch、module、stream 与虚拟内存等模块公开。因此“模块路径是否可见”和“其中的 API 是否可用”要分别检查。

**[L31–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L31-L41)**　私有 api、dtype、error、runtime 重新导出公共项。还将 bytemuck 原样导出，方便下游用同一份 trait 身份。`sys` 指向驱动级绑定，DeviceRepr 独立处理元素表示。

**[L42–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L42-L51)**　一个 `DeviceCopy` 来自宏包，另一个来自 device_buffer。launch 与 launch_raw 都在根导出，调用者仍需核对各函数自己的安全边界。ConstantHandle、PinnedHostBuffer 与 artifacts 说明主机 API 还处理模块常量、页锁定内存和嵌入产物。

**[L52–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L52-L56)**　`Context as CudaContext` 等五个兼容拼法只改变名称。不会创建另一份上下文、另一个设备句柄类型或单独的析构流程。

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-core/src/allocation.rs](78-allocation.rs.md)<br>cuda-core · 谁持有显存，谁有权访问 | 436 | 21 | 30 |
| [cuda-core/src/api.rs](79-api.rs.md)<br>cuda-core · 原始调用能保证到哪一刻 | 526 | 28 | 33 |
| [cuda-core/src/completion.rs](80-completion.rs.md)<br>cuda-core · 让事件决定何时析构 | 107 | 9 | 4 |
| [cuda-core/src/context.rs](81-context.rs.md)<br>cuda-core · 查询硬件能力与调整上下文状态 | 548 | 19 | 28 |
| [cuda-core/src/device_buffer.rs](83-device_buffer.rs.md)<br>cuda-core · 从 DeviceBuffer 的字段追到拷贝与释放 | 1276 | 39 | 55 |
| [cuda-core/src/launch.rs](88-launch.rs.md)<br>cuda-core · 怎样把几何和资源验证摊到多次启动 | 1895 | 51 | 70 |
| [cuda-core/src/launch_raw.rs](89-launch_raw.rs.md)<br>cuda-core · 给一次提交补上流、集群与协作约定 | 407 | 14 | 7 |
| [cuda-core/src/module.rs](92-module.rs.md)<br>cuda-core · 模块归属、常量更新与函数资源 | 501 | 21 | 23 |
| [cuda-core/src/runtime.rs](95-runtime.rs.md)<br>cuda-core · 句柄的关系如何决定回收次序 | 1296 | 37 | 80 |
| [cuda-core/src/stream.rs](96-stream.rs.md)<br>cuda-core · 读懂 fork 和 join 的方向 | 70 | 5 | 5 |
| [cuda-core/tests/derive_device_copy/fail_enum.rs](101-fail_enum.rs.md)<br>枚举判别值的最小反例 | 19 | 2 | 1 |
| [cuda-core/tests/derive_device_copy/fail_enum.stderr](102-fail_enum.stderr.md)<br>枚举负例诊断落在什么地方 | 5 | 1 | 0 |
| [cuda-core/tests/derive_device_copy/fail_non_device_copy_field.rs](103-fail_non_device_copy_field.rs.md)<br>为什么静态引用仍不能随结构体搬上 GPU | 11 | 1 | 1 |
| [cuda-core/tests/derive_device_copy/fail_non_device_copy_field.stderr](104-fail_non_device_copy_field.stderr.md)<br>字段负例为何来自 rustc | 17 | 2 | 0 |
| [cuda-core/tests/derive_device_copy/pass_structs.rs](105-pass_structs.rs.md)<br>结构体派生的三个正例 | 26 | 2 | 2 |
| [cuda-core/tests/derive_device_copy/pass_union.rs](106-pass_union.rs.md)<br>union 的字段检查能证明什么 | 18 | 2 | 2 |
| [cuda-core/tests/device_copy_derive.rs](125-device_copy_derive.rs.md)<br>trybuild 如何验证应当失败的程序 | 11 | 1 | 1 |
