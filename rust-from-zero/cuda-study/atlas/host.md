# 一次向量加法，为什么要五个主机库

在 [vecadd 的 main](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L110) 里，CPU 第 87 行已经拿到 “Kernel launch failed” 这条错误检查的结果。第 90 行又把输出拷回主机。如果把一个计时器放在第 78 行前、另一个放在第 87 行后，测到的是什么？

**这两个点包住的是主机提交过程。要证明 GPU 算完了，还得找一个能观察完成的地方。** 这里有三个时刻值得分开记。第一，CPU 把命令提交给驱动。第二，GPU 执行到某个流里的指定位置。第三，后台线程处理完成通知，释放最后一份资源引用。三个时刻可能分得很开。这个差别可以解释本仓库里不少看似多余的代码。

以下依据学习分支 `b6464743a` 的源码、测试和本地 Git 提交说明。文中“推断”指根据实现得出的设计判断，本章的数字示例按源码手算。实机回读见第一章，选测清单见第十二章，本次没有测量 GPU 性能。

## 1. 从第 90 行逆着读，找到四次等待

先看 [DeviceBuffer::to_host_vec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L724-L758)。它申请一个有容量、长度暂为零的 `Vec<T>`。驱动拿到的是可写地址，Rust 此时还不会把这块空间当作一组已经构造好的 T。函数登记读取显存的权利，排入设备到主机的复制，等流完成，核对提交结果，最后才调用 `set_len`。

如果流同步失败，函数用 `mem::forget((host, lease))` 保留向量和访问记录。原因直接写在第 749 行。此时驱动可能仍在写这段主机内存，立刻回收会让后续写入落在别人的数据上。这里用潜在泄漏换取错误路径上的内存安全。这个结论仅针对该函数的这个失败分支。

现在回到 [main 第 70–90 行](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L70-L90)。按给定的 `N = 1024` 和正常成功路径逐项数。

| 调用位置 | 实际做的事 | 主机为何等待 |
| --- | --- | --- |
| 71、72 | 两次 [from_host](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L559-L601)，先分配，分别排入上传 | 各同步一次。返回后借来的数组可以被修改或释放 |
| 73 | [zeroed](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L683-L721) 排入清零 | 同步一次。保证构造成功后，其他流也能读到已初始化的值 |
| 76–87 | 载入模块，查找入口，提交 vecadd | 普通启动包装器没有在提交后调用流同步 |
| 90 | [to_host_vec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L728-L757) 排入回传 | 同步一次。同流中排在回传前的计算也已经完成 |

合计 **四次显式的流同步**。这里没有统计内存分配、模块加载、首次驱动初始化可能产生的额外开销。空缓冲也会走另一条提前返回的路径。

**推断。** 如果要优化第 73 行，可以先问能否避免清零。当前内核在合法启动、输入长度足够且所有输出位置都有线程覆盖时确实覆写全部结果。换成 [uninitialized_async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L907-L939) 会把“每个位置首次读取前必定写入”的责任交给调用者，还要处理分配流的先后关系。若后来加入“只写正数”之类的条件，原先成立的覆盖推理就会失效。这个优化是否值得，要看端到端耗时与正确性验证。

## 2. 一行 module.vecadd 跨过哪些边界

[设备函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L36-L48) 收到两个 `&[f32]` 和一个 `DisjointSlice<f32>`。主机却传入三个 DeviceBuffer 的引用。这两组参数在不同端有不同用途。

1. [宏选择启动方式](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L573-L627)。这个例子没有声明 launch contract，生成的主机方法接受原始 LaunchConfig，并标为 unsafe。这里的 unsafe 提醒调用者核对线程布局、资源和内核的前提。
2. [宏逐个处理切片参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1314-L1339)。[cuda-host 的辅助函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L259-L308) 将每个切片拆成一个设备地址和一个 u64 元素数。三个切片对应六个驱动参数位置。参数表里的每一项指向主机上暂存的参数值，那个值本身可能是 GPU 地址。
3. [普通启动分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1626-L1637) 走 [launch_kernel_on_stream](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L21-L58)，先在当前 CPU 线程绑定上下文，再由 [launch_kernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L43-L70) 将三维网格、线程块、动态共享内存字节数和参数表交给 `cuLaunchKernel`。

**这里有两种不同的寿命。** 保存参数数值的主机临时变量要活到提交调用返回。那些数值指向的显存需要活到 GPU 最后一次使用。当前例子把缓冲留到同一流完成回传，满足后一个条件。这条普通启动路径没有进入后文的 DeviceFuture，不能把异步运行时的自动资源保留机制套在它上面。

### 用 1,000 个元素试着找边界

[for_num_elems](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L35-L51) 将每块线程数固定为 256，网格数向上取整。把 N 改为 1,000 仍得到 4 个块。最后一块的局部线程 231，按 [index_1d 的真实实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L641-L658) 得到 `3 × 256 + 231 = 999`。下一线程得到 1,000，[c.get_mut](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) 返回 None，最后 24 个线程跳过加法。读代码时若跳到 [公开的占位函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L834-L845)，还要顺着注释找到宏改写后的入口。

反例是仅把 a 缩短为 999 个元素。此时线程 999 依然能拿到 c 的可写元素，随后 a[999] 已超出输入范围。输出检查不能证明输入也足够长。另一些内核通过 [PreparedLaunch::__prepare](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L885-L944) 核对形状、函数限制和资源，依然需要明确声明要检查的条件。特别看第 914–918 行，若两个线程为同一函数准备不同的共享内存请求，它们按同一个契约上限配置，防止小请求降低大请求已依赖的上限。

## 3. 沿 cuLaunchKernel 往下，为什么找不到手写函数体

`cuda-bindings` 把一部分工作放在构建时。先看 [build.rs 的入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L131)，再看 [类型生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L356) 与 [动态 API 生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L385-L401)。第一条路径排除函数，生成类型、枚举和常量。第二条生成函数表，允许其中某个符号缺失。[generate_field_shims](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L445-L505) 又读取表中函数的签名，生成兼容 C 函数指针的包装器。最后由 [include!](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L157-L183) 引入生成文件。

分析这段代码可以把“机器上 CUDA 能否使用”拆成四个可验证的问题。

| 问题 | 从哪里查 | 能得出的结论 |
| --- | --- | --- |
| 构建究竟用了哪套头文件 | [环境变量顺序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L21-L38)、[目录校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L249-L276) | 该版本主机库要求 CUDA 13.0 及以上的头文件。明确指定的错误路径会报错 |
| 运行时找到驱动了吗 | [动态加载和版本探测](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L169) | Windows 候选见 [nvcuda.dll](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L70-L83)。版本可查时，运行时主版本低于构建主版本会被拒绝。加载结果含失败会缓存 |
| 某个具体入口存在吗 | [驱动的两类错误码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L57-L69) | 整个库未能使用与单个符号缺失分别映射为 NOT_INITIALIZED 和 NOT_FOUND |
| 能否在设备 0 建上下文 | [Context::new](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L163-L191) | 初始化驱动、获取设备、保留主上下文、绑定线程，这些步骤还要逐项成功 |

**两条历史证据。** 提交 `d9430b0a1` 记录了 Windows MSVC 的枚举有符号性差异，[生成器只调整名单内的枚举](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L327-L354)。提交 `2d47e43e7` 处理 libclang 22 下前向声明结构丢字段的问题。[回归测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/forward_declared_struct.rs#L8-L38) 从几行 C 声明生成 Rust，再断言 address、count 两个字段都存在。这个验证把工具问题缩小到具体的声明布局，无需先执行一个 GPU 内核。

## 4. 为什么能复制 bool，却不能把任意字节转成 bool

把字节 2 放在一个 u8 缓冲里。它占一个字节，对齐也与 bool 相同，但 Rust 的 bool 只允许 0 或 1。提交 `dfea11698` 明确记录了旧逻辑仅检查大小和对齐所留下的缺口。修复分成三种语义不同的约束。

| 你需要做什么 | 源码的证明条件 | 反例 |
| --- | --- | --- |
| 复制已经有效的值，或用全零初始化 | [DeviceCopy](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L42-L69) 允许按字节复制，且全零必须有效 | NonZeroU32 无法接受全零 |
| 把已存的字节改作任意另一种元素 | [cast_elem](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L360-L380) 要求来源 NoUninit、目标 AnyBitPattern，再验证布局 | [u8 转 bool 的编译失败样例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/device_buffer_casts/fail_cast_elem_bool.rs#L4-L14) |
| 在透明包装类型和内部类型间转交整块缓冲 | [DeviceRepr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L4-L36) 要求双向有效表示、相同大小和对齐、没有额外析构义务 | 原子包装可借共享引用修改数据，普通整数共享引用没有这种语义 |

`cuda-repr` 的整个库只有 36 行，零依赖、no_std，核心是一个没有方法的 unsafe trait。这里值得读的是第 20–31 行的实现者承诺。它没有提供引用转换与同步。[wrap_elem 与 peel_elem](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L382-L448) 消耗原来的缓冲，搬移同一个存储所有者。换成原子包装后，即使拿到共享引用，运行时也把潜在写入纳入考虑。

`cuda-core-derive` 处理另一件事。看 [派生入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L6-L24) 和 [宏生成代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L15-L68)。宏能看到字段的语法，没有编译器已经解好的类型约束，于是给每个字段生成 [assert_impl 调用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L107-L115)，交给 rustc 检查。若枚举只有 A=1 和 B=2，全零找不到有效分支。[失败样例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/derive_device_copy/fail_enum.rs#L10-L19) 展示了这个问题。派生宏保守地拒绝所有枚举，包括确实含有零值分支的枚举。这项取舍减轻了宏分析判别值和载荷布局的负担。

再看 [cast_chunks](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L450-L516)。如果显存地址满足 16 字节对齐，1,000 个 f32 共 4,000 字节，可以组成 250 个每个 16 字节的向量。1,001 个 f32 多出 4 字节，[chunk_cast_len](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1084-L1100) 会拒绝，原缓冲随 Err 返回。调用者仍有机会走标量计算路径。

## 5. Tensor 变成 Buffer 时，GPU 可以还在写吗

读 [cutile_inter_kernel 的流水线](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cutile_inter_kernel/src/main.rs#L109-L159)。输入为 4 行 8 列，Tile 内核按行计算 softmax，SIMT 内核把每个大于等于 0.08 的值乘 4，其余归零。这里同时用到两种编程模型，是观察共享运行时的好例子。

先只看第 115、116、125–130、141–145 行，两次核对 `allocation_id()` 和 `cu_deviceptr()`。前者来自 [宿主侧所有者的 Arc 地址](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L248-L266)，后者表示 GPU 访问的起始地址。取一个偏移 16 字节的子视图时，设备地址会改变，所属分配保持不变。两种身份分别验证“存储及访问记录沿用原对象”和“读写位置没挪动”。这个例子省去的是两个内核之间搬运中间结果的步骤，开头的输入上传与结尾的结果回传仍然存在。

### 第 125 行为何允许转移所有权

[Tensor::into_buffer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1078-L1107) 要求存储唯一、数据连续、有真实设备内存。假设有另一个张量视图仍把这组值看作 bool，这时若有人把缓冲当 u8 并写入 2，旧视图就失去了类型保证。[StorageHandle::is_unique](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L578-L584) 因而同时检查张量层和底层字节视图两个层次。

但用户手里只剩一个视图时，GPU 仍可能在用原来的显存。这里有两个独立问题。

| 问题 | 具体机制 | 允许做什么 |
| --- | --- | --- |
| 是否还有别的用户视图 | [RawDeviceBuffer 的 views](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L139) 与 [is_unique](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L268-L272) | 满足其他条件后可以转交有类型的所有权 |
| 是否仍有排队或执行中的读写 | [AllocationLease](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L349) 保留分配和访问编号 | 允许同流顺序执行，检查其他流上已登记的冲突 |

读 [一个只有 14 行的单元测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L403-L416)。删除切片和克隆后，`is_unique()` 已为真，另一个流申请读取依旧失败。直到写租约释放，第二条流才能读。**唯一性回答能否转交用户视图，访问记录回答能否开始另一项工作。** 提交 `6a6372e4c` 说明，曾经把后台保活引用也计入用户别名，导致合法的零复制转移偶尔因回收时机而失败。

[访问登记算法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L42-L76) 会先清理已确认完成的记录。正常执行时，若两条流不同且至少一方想写，便拒绝冲突请求。允许读读并发，允许同一流按顺序读写。该表只记录整块分配的身份和访问方式。**推断。** 两个完全不重叠的切片若来自同一块分配，跨流写入也可能遭到保守拒绝。想放宽它，需要证明字节区间不重叠，并且所有别名、视图偏移和图回放都遵守同一规则。

### 第 129 行为何还要手动 retain_buffer

`builder.push_args((N, threshold, scale, address, address))` 只描述内核需要的五个数值。原地操作将同一个地址传入两次，参数表无法告诉运行时这个地址对应哪位所有者。第 129 行用 `retain_buffer(..., true)` 另外登记存储及写意图。[finalize_unchecked](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L505-L548) 把配置和参数冻结为可执行操作。该方法依赖调用者保证五个参数的顺序、大小、对齐及原地写入都是合法的。

真正提交发生在 [AsyncKernelLaunch::launch](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L591)。它先保留函数与缓冲。函数又通过 [Arc 保留所在模块](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L1039-L1056)，缓冲通过 [ExecutionContext::retain_buffer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176) 和 [BufferAccess::retain_for_launch](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L109-L123) 取得访问租约。之后才进入 [驱动派发](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L608-L657)。

再看主机参数本身。[参数存储](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L138-L170) 预留 32 个 16 字节的槽，较大的参数可占多个槽。超过容量时转移到堆上，特殊高对齐值独立装箱。[push 和 with_param_ptrs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L200-L282) 先记偏移，收集完毕后才生成指针表。若每次 push 都立即保存绝对地址，扩容搬家后先前的地址就可能失效。[扩容测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L826-L848) 逐个读回参数，[高对齐测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L941-L960) 还核对了 256 字节对齐及参数顺序。

## 6. then、sync、await 分别改变了什么

前面的问题现在可以回答了。**允许在 GPU 还在写时转移句柄，前提是显存始终有效、后续访问按正确次序执行。** [AndThen::execute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1047-L1054) 的三行实现把同一个 context 传给前后两次 execute，中间在主机上调用闭包。闭包可以转交设备缓冲、组织参数，无权假设 GPU 已经算完。两个内核在同一流排队，后一个内核才是实际读取前一阶段数据的地方。

| 走法 | 流在哪里选 | 主机行为 |
| --- | --- | --- |
| [普通 vecadd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L75-L90) | 调用者传入默认流 | 提交后继续，随后在回传中等待 |
| [async_vecadd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/async_vecadd/src/main.rs#L75-L120) | 操作构造完毕后由 [.sync()](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L547-L554) 选流 | 第 104 行明确阻塞，上传和回传也分别等待 |
| [cutile_inter_kernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cutile_inter_kernel/src/main.rs#L118-L147) | [整条 then 链只选一次流](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1057-L1074) | await 轮询整条链，等待期间可以把控制权交还执行器 |

[轮转策略](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L39-L67) 用递增序号对流池大小取模。若两个独立操作分别调度，可能落在两条流上。需要跨流依赖时，`consumer.join(&producer)` 会在生产流记录事件，令消费流等待该点。[join](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L29-L48) 约束设备， [synchronize](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L840-L845) 阻塞主机。注意这个区别也有边界，访问表不会根据任意事件等待自动推导出完整的依赖图，未解除的跨流访问仍可能被拒绝。

### 等待 GPU 为什么还会用 CPU

[DeviceFuture::poll](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L309-L393) 首次进入 Idle 时才提交操作。它先在当前 CPU 线程用有限预算反复查询流，默认预算为 20 微秒，完成就立即返回。源码注释解释了动机，极短任务再经过通知、调度和重新轮询可能更慢。这是查询预算，实际延迟还受驱动调用及线程调度影响。

默认通知流程由 [register_callback](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L191-L236) 选择。先试 [reactor::register](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L225-L259)，申请一个槽、清零标志、在同一流排入写 1、发布唤醒对象。如果申请失败或无法排入标志写入，会尝试主机回调。看 [SlotTable::publish](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L108-L125) 的顺序，先放唤醒对象，再加计数，最后用 Release 发布活跃位。[扫描器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L193) 通过 Acquire 看见该位时，唤醒对象已就绪。若反过来先公布位，消费者可能抢在生产者之前拿走一个空槽。

若设备出错，流尾写 1 的命令可能永远无法执行。[慢速路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L174-L190) 会唤醒等待者但不标记成功，让 [后续 poll](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L405-L442) 自行观察错误。这里“唤醒”只表示应该再看一眼。

## 7. 用户中途停止等待，资源归谁

想象 GPU 已接收命令，网络请求却超时了，调用者丢弃 Future。[对象的 Drop](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L264-L275) 只主动丢掉尚未交付的主机结果。真正决定资源去向的是 [Submission::drop](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L145-L178)。

- 若所有者已在正常完成路径释放，无须再做事。
- 流空闲时可以放手。流仍在执行时，连同流本身一起交给 [retain_until_complete](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L79-L100)，由 [后台线程](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L69) 轮询事件并执行清理。
- 遇到无法确认完成的故障或捕获状态，这条清理路径会保留所有者和排斥关系。代价是资源可能一直占用，别的流也可能继续拿不到访问权限。

注意另一个容易误读的接口。[unsafe async_on](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L555-L580) 在返回前主动解除登记，调用者明确接手资源寿命和顺序义务。它与普通 Future 的取消语义不同。提交 `2b59e2d81` 解释了这项区别，也记录了 Tile 和 SIMT 合并异步运行时的原因，先前两者的操作类型无法直接组合。

**怎样证伪“丢弃立刻释放”这个假设？** [在途取消测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L196-L229) 先人为关住流，让 poll 落到 Pending，再丢掉 Future，此时析构记录数应保持不变。随后放开流，记录才应增加一次。对照 [未轮询就丢弃](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L233-L248)，执行计数应始终为零。前者已有 GPU 工作，后者没有提交过这项操作。

还有一处真实的测试修订。提交 `03b79fa04` 记录了 GPU 复制已经完成，临时 Event 仍在回收队列，导致 Context 引用计数偶发差一。[修订后的检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/device_buffer.rs#L21-L32) 限时等待精确计数收敛。这正是开头第二个时刻和第三个时刻的差别。

## 8. 用图回放检验这套设计能否扩展

[图捕获代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L189-L235) 即使遇到错误或可展开的 panic，也会尝试结束捕获。第 232 行确实调用了同步，等待的是图上传。[take_output](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L276-L287) 此时能交出带形状、地址的句柄，里面尚无本次回放的计算结果。

图捕获会记住设备地址。因此，[adopt_capture](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L142-L165) 保存存储描述，按身份去重，读写都有时保留写。每次 [GraphLaunch::execute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L432) 在真正执行的流上重新申请访问。若只保留地址，分配可能已释放。若只持有分配却不重新申请访问，另一条流的写入仍可能与回放冲突。提交 `193329eaa` 把这两条规则补进公开文档。

一个容易踩到的顺序问题是先 `graph.update(...)` 再独立调度 `graph.launch().await`。[update 的排序说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L289-L301) 只保证同流后续工作看到新数据。需要明确同流时，示例写法为 `graph.launch().sync_on(graph.stream())`，代价是主机在此等待。

## 9. 从这些函数反推库的边界

[根 Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml#L1-L20) 实际列出五个成员。可以按每一层掌握的证据来理解分工。

| 库 | 它拥有的信息 | 交给下一层的问题 |
| --- | --- | --- |
| cuda-bindings | 头文件布局、动态库、函数指针与错误码 | 哪个上下文拥有这些资源 |
| cuda-repr | 两种元素表示之间的双向承诺 | 何时有权更换整个缓冲的类型 |
| cuda-core-derive | 字段的语法和要生成的 trait 约束 | 由编译器检查字段是否满足 DeviceCopy |
| cuda-core | 上下文、流、事件、分配、类型视图和访问记录 | 多个操作如何共用一次提交，谁负责等待 |
| cuda-async | 调度策略、执行上下文、提交、完成通知及图回放 | 具体内核的签名、张量维度和算法约束由使用方提供 |

最后有一处很能解释依赖方向。[CompiledKernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L120-L130) 可以持有模块、函数和验证器，但它的缓存键引用下游 Tile 编译器类型，所以缓存留在 Tile 层。反过来，编译器和主机都要理解的[条件表达式](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L6-L29) 放在共享层。[Term::stage](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L189-L198) 看表达式依赖的量最晚何时可知，[Tile 启动检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1332-L1368) 再传入真实形状、局部视图和网格。

**我的架构判断。** 两套编程模型最值得共享的是分配身份、执行顺序和对完成的判断。它们需要对同一块显存达成一致，却无需用同一种语言描述计算。回到最初的计时问题，如果想测内核执行区间，应让同一流中允许计时的两个事件夹住启动，等结束事件完成，再读取 [elapsed_time](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L670-L684)。如果关心用户实际等待时间，还要单独测量包含上传、回传和主机等待的完整请求。两组数字回答不同的问题。

---

[对照本章的 148 条源码批注](../annotations/host.md) · [全部章节](README.md)
