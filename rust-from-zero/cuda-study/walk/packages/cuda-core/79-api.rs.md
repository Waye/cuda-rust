# cuda-core · 原始调用能保证到哪一刻

[逐段目录](../../README.md) · [`cuda-core/src/api.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs) · 526 行 · 28 段 · 33 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

驱动启动调用返回时可以结束主机参数表的借用。内核仍可能在运行，指针指向的设备分配必须另行保活。　[L48–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L48-L70)

<details>
<summary>逐段核对原文（28 段）</summary>

建议把这页当成三种单位的对照表。传给驱动的大小是字节还是元素？指针是已经分配还是将按流顺序分配？频率是 kHz 还是 MHz？后两个具体反例见[实测笔记](../../checks.md)中的时钟和随机数部分。

## 按源码顺序

**[L1–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L1-L24)**　`sys` 重导出绑定。这里用 C 整数、`CUdevice`、`*mut c_void` 等类型贴合 ABI。Rust 已经方便了错误传播，仍把句柄有效性、指向范围和执行顺序交给调用者。

**[L25–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L25-L32)**　`init` 把 flags 传给 `cuInit`，用 `result()` 转换返回码。常用零标志，参数的语义检查没有挪到类型层。

**[L33–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L33-L42)**　`api_version` 用本地整数接收上下文的 API 版本。先 `?`，成功才返回输出值。不能据此判断某台设备支持哪些计算指令。

**[L43–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L43-L71)**　`launch_kernel` 展开三维 grid 和 block，传共享内存字节数、流、参数槽数组，extra 留空。槽里放的是参数值所在的地址。举例，传设备指针作为参数时，槽要指向保存该指针值的主机变量。Rust 切片只约束槽数组，无法保证目标内核声明和参数一致。返回成功只表示调用成功提交。

**[L72–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L72-L89)**　`launch_kernel_pdl` 允许程序化管理同流依赖。后继在依赖访问前必须等前驱，等待前的工作不能竞争，正确性也不能依靠二者一定重叠。把这个约束放在 unsafe 边界能保留手写流水线的空间。

**[L90–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L90-L121)**　构造一项属性，连同所有维度放进 `CUlaunchConfig_st` 传给 `cuLaunchKernelEx`。配置和参数值由驱动在返回前复制。设备资源仍需活到最后一次使用。入口缺失的 NOT_FOUND 转为 NOT_SUPPORTED，避免静默改用另一种发射语义。

**[L122–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L122-L142)**　`programmatic_launch_attribute` 对 opaque 存储做大小静态断言，清零后在偏移 0 写属性 ID，在偏移 8 写 int 1。`write_unaligned` 让写入不依赖包装类型对齐。长度检查防止写出存储范围，字段偏移约定仍需跟 CUDA ABI 对照。

**[L143–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L143-L161)**　`programmatic_launch_attribute_has_driver_abi_layout` 核对本机端序、两字段、间隙与尾部零字节。它可以发现偏移写错。它没有执行成对内核，也不能证明驱动实际重叠两个网格。

**[L162–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L162-L177)**　`malloc_async` 先把流的上下文绑定给当前线程，再把分配排入流。使地址可供后续命令引用和显存实际可用发生在两个时刻。错误经 Result 传出。

**[L178–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L178-L192)**　`malloc_from_pool_async` 在同一顺序约定上增加池句柄。两个 Arc 保住了这次调用里的对象，但签名没把任意两份池和流的兼容性编码进去。

**[L193–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L193-L207)**　`memset_d8_async` 重复填一个字节。给四字节整数填 1 得到 `0x01010101`。这说明为什么按字节填零可以特化，高层的任意元素填充值需要另行处理。

**[L208–218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L208-L218)**　`free_async` 排在所有使用之后。跨流使用要由调用方建立依赖，释放后不能再借旧地址提交工作。`Arc<Stream>` 本身不会追踪指针在哪些别的流出现过。

**[L219–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L219-L235)**　`memcpy_htod_async<T>` 用元素数乘 `size_of::<T>()`。源指针没有借用期限，异步读完前不要覆盖或释放。这里直接乘，调用方要确保长度换算有效，别把已经算过的字节数再传一遍。

**[L236–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L236-L252)**　`memcpy_dtoh_async<T>` 换为写主机裸指针。可写容量足够只是第一步，在完成前不能把目标当成已经初始化的 T 使用。

**[L253–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L253-L269)**　`memcpy_dtod_async<T>` 两端都是 `CUdeviceptr`，类型只参与尺寸计算。假设需要拷 4 个 f32，泛型选 u8 就只提交了 4 字节，驱动无法从指针猜出本意。

**[L270–295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L270-L295)**　cuRAND 独立子模块。`get_rng` 通过 MaybeUninit 接收默认伪随机生成器，断言成功后才能 assume_init。与上面的 Result 路径不同，这里的非零状态会触发断言。

**[L296–317](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L296-L317)**　`set_seed` 对现有句柄设置 u64 种子。`generate_normal_f32` 是裸句柄版本，把设备地址和元素数直接交给 C 函数，不替调用者验证目标容量。

**[L318–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L318-L345)**　`RNG::new` 把句柄交给 RAII，允许不给 seed。默认发射在传统默认流。若目标来自另一条非阻塞流上的异步分配，就可能产生“已拿到地址、尚未分配”的写入竞争，后面的消费者也可能先运行。

**[L346–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L346-L366)**　`new_on_stream` 的顺序是创建、绑定流、再设种子。文档说效果等同于后设流，读实现应注意两者对初始化的调用次序不同。构造时还要求正确的当前上下文。

**[L367–379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L367-L379)**　`set_stream` 只把原始句柄交给 cuRAND，RNG 结构体没有保存这份 Arc。绑定完成后仍要由外面安排流的寿命。切流也不能倒推以前的写已经完成。

**[L380–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L380-L418)**　成员函数 `generate_normal_f32` 与 `generate_normal_f64` 选择不同 C 入口，分别转换为 float 和 double 指针，mean、std 也跟着类型变化。长度仍为元素数。

**[L419–437](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L419-L437)**　`generate_uniform_f32`、`generate_uniform_f64` 原样调用底层函数，没有重映射端点。注释写 `[0,1)`，而 [CUDA 13.0 cuRAND Host API](https://docs.nvidia.com/cuda/archive/13.0.0/curand/group__HOST.html) 给的是 `(0,1]`。本机 f32 样本实际命中 1.0。若直接用 `floor(u * N)` 当下标就可能得到 N。

**[L438–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L438-L443)**　`RNG::drop` 负责销毁生成器，销毁失败同样触发断言。RAII 解决谁负责调用销毁函数，没有提供可恢复的清理错误通道。

**[L444–464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L444-L464)**　`RandNormal` 以 Self 约束分布参数类型，f32 与 f64 分别分派到对应成员。泛型上层可以共用一份算法，目标指针仍需调用方保证。

**[L465–486](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L465-L486)**　`RandUniform` 用相同方式选精度，不再传均值与标准差。两份实现均直接转发，trait 注释里的半开区间也受上述端点问题影响。

**[L487–499](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L487-L499)**　`get_device_attribute` 把状态码与 MaybeUninit 组为一对，让 result 在成功后才读取输出。对属性不支持或句柄无效的路径尤其重要。

**[L500–510](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L500-L510)**　`get_device_clock_rate` 返回 kHz 的 i32。跨库调用 [示例峰值函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L101-L141) 时直接转 f64 不会换算单位。

**[L511–526](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L511-L526)**　`get_device_sm_name` 分别取 major、minor，任一次失败都短路。把 12 与 0 拼成 `sm_120`，这是普通目标名。这里没有探测架构专属后缀或每个可选特性。

</details>

<details>
<summary>按函数名查定义（33 项）</summary>

## 直接查定义

[`init` L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L29-L31) · [`api_version` L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L37-L41) · [`launch_kernel` L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L48-L70) · [`launch_kernel_pdl` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L82-L120) · [`programmatic_launch_attribute` L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L122-L141) · [`pdl_attribute_tests::programmatic_launch_attribute_has_driver_abi_layout` L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L146-L159) · [`malloc_async` L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L170-L176) · [`malloc_from_pool_async` L184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L184-L191) · [`memset_d8_async` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L198-L206) · [`free_async` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L214-L217) · [`memcpy_htod_async` L223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L223-L234) · [`memcpy_dtoh_async` L240](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L240-L251) · [`memcpy_dtod_async` L257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L257-L268) · [`curand::get_rng` L289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L289-L294) · [`curand::set_seed` L300](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L300-L302) · [`curand::generate_normal_f32` L308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L308-L316) · [`curand::RNG::new` L338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L338-L344) · [`curand::RNG::new_on_stream` L356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L356-L365) · [`curand::RNG::set_stream` L376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L376-L378) · [`curand::RNG::generate_normal_f32` L384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L384-L395) · [`curand::RNG::generate_normal_f64` L401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L401-L417) · [`curand::RNG::generate_uniform_f32` L423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L423-L425) · [`curand::RNG::generate_uniform_f64` L431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L431-L435) · [`curand::Drop for RNG::drop` L439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L439-L441) · [`curand::RandNormal::generate_normal` L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L450) · [`curand::RandNormal for f32::generate_normal` L454](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L454-L456) · [`curand::RandNormal for f64::generate_normal` L460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L460-L462) · [`curand::RandUniform::generate_uniform` L471](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L471) · [`curand::RandUniform for f32::generate_uniform` L475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L475-L477) · [`curand::RandUniform for f64::generate_uniform` L481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L481-L483) · [`get_device_attribute` L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L487-L498) · [`get_device_clock_rate` L504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L504-L509) · [`get_device_sm_name` L516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L516-L526)

</details>
