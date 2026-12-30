# cuda-core · 从 DeviceBuffer 的字段追到拷贝与释放

[逐段目录](../../README.md) · [`cuda-core/src/device_buffer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs) · 1276 行 · 39 段 · 55 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

切片改变起点和长度，仍然共享分配与访问记录。因此切出两个不重叠的视图，也不会自动获得两份独立写权限。　[L244–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263)

<details>
<summary>逐段核对原文（39 段）</summary>

同一份 storage 贯穿建缓冲、借视图、改元素类型、排队与交还所有权。读每个函数时问三件事。元素有效性由谁保证？拷贝结束前谁能使用主机指针？哪一步真正结束显存访问？配合 [字节视图](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L139)与 [完成队列](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L79-L107)阅读。

## 按源码顺序

**[L1–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1-L41)**　模块以 Vec 类比带类型的连续存储。差异来自 GPU 在宿主调用结束后仍会工作。公开传输接口都显式给出流，安全路径把资源保活延伸到执行完成，裸指针路径另有约束。

**[L42–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L42-L70)**　`DeviceCopy` 在 Copy 之外要求逐字节复制安全且全零位型有效。bool 是很好的判别例，0 表示 false，2 无法表示合法 bool。转型需要比普通值复制更强的条件，NonZeroU32 则连全零条件也过不了。

**[L71–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L71-L114)**　宏批量实现整数、浮点与单元类型，另为 bool、数组、裸指针、PhantomData、MaybeUninit 和 Wrapping 逐类写约束。复制指针的位不会把指向的宿主对象搬到设备上。

**[L115–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L115-L146)**　元组宏枚举一到八项，元素都要满足 DeviceCopy。再扩展 f16 与紧凑存储格式。比如打包 FP4 仍复制一个原始字节，目标需要的解包逻辑留在计算层。

**[L147–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L147-L180)**　`DeviceBuffer<T>` 的 storage 负责保活、别名和访问，缓存 ptr、元素数与字节数供提交使用。PhantomData 保留类型约束，显式 Send 和 Sync 分别要求 T 满足相应线程条件。文档反例拒绝直接把 String 当作元素。

**[L181–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L181-L194)**　`enqueue_access` 先取得租约并绑定线程，再调用传入的入队闭包。无论该调用返回什么 Result，仍尝试把租约交到完成点。结果用 and 合并，提交本身失败时优先报告该错误。

**[L195–211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L195-L211)**　`storage` 借出字节视图，`shared_access_writes` 把共享引用是否可能写入告诉后续封送层，`into_storage` 消耗带类型句柄，允许换一层表示而不复制设备内存。

**[L212–241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L212-L241)**　`from_storage` 计算精确总大小并检查非空指针的对齐。它不能从地址得知是否已经初始化、别名写入会否破坏 T 的位型，故由 unsafe 调用侧保证。默认按共享访问也可能写处理。

**[L242–264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L242-L264)**　`slice` 拒绝倒置或越界区间，把起点、跨度分别乘元素大小，再从父 storage 取得共享子视图，沿用访问性质。下标单位在这里由元素变为字节。

**[L265–294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L265-L294)**　`cu_deviceptr`、`len`、`is_empty`、`num_bytes` 和 `context` 是不同层的观察窗口。零大小类型允许元素数非零、字节数为零，不能用地址是否为零推算逻辑长度。

**[L295–338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L295-L338)**　`from_raw_parts` 只按同步分配接管。内部 `from_raw_parts_with_dealloc_stream` 按是否携带流选择对应底层构造。大小溢出在这里 panic。传错分配来源会一直影响最终释放。

**[L339–355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L339-L355)**　`into_raw_parts` 连同长度和上下文交出裸地址。内部 `into_all_raw_parts` 保留来源流信息，公共返回值把这一项丢掉。[拆分配](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L312-L329)还要求没有在途访问，且必须覆盖整个自有分配。

**[L356–381](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L356-L381)**　`cast_elem` 以 NoUninit 排除源中不可观察的字节，以 AnyBitPattern 覆盖目标有效性。等大小等对齐的转型保留长度，成功视为普通共享读。任意 u8 转 bool 无法取得目标约束。

**[L382–406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L382-L406)**　`wrap_elem` 让透明包装采用相同表示。例如给 u64 加设备原子访问语义，保守地把共享访问记成写。消费原值的做法避免从同一份共享引用直接制造原子与普通访问两套入口，已有执行依赖仍需维持。

**[L407–449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L407-L449)**　`peel_elem` 沿 DeviceRepr 的反方向脱去包装，将共享写标记清掉。二者调用 `relabel`，它断言大小与对齐相等，把相同 storage、ptr、len 和 num_bytes 转给新类型，默认共享写为真。

**[L450–494](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L450-L494)**　`cast_chunks` 允许改变大小和对齐。四个 f32 组合成一个 16 字节向量时，原有生产方仍可逐标量初始化，只有边界消费方需要认识向量类型。设计注释给出了若统一改签名会牵涉多个内核的实际动机。

**[L495–535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L495-L535)**　若字节数不能整除或地址不满足新对齐，Err 带回原缓冲以便走标量路径。成功时只重算元素数。`can_cast_chunks` 共用相同布局判据，但实际转换额外要求源类型满足 NoUninit。

**[L536–558](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L536-L558)**　进入 T: DeviceCopy 的实现。`empty_copy` 以空指针代表零字节。`from_storage_copy` 复用字节数与对齐验证，两者都把共享访问按普通读取分类。

**[L559–603](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L559-L603)**　`from_host` 先检查乘法和空数据，绑定线程、申请同步分配后立即交给缓冲持有。再发 HtoD，先拿到入队与同步两个结果，才按先后传播错误。同步给借入的主机切片划出可以重新使用的时点。

**[L604–640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L604-L640)**　`from_host_async_unchecked` 仍同步分配显存，经 enqueue_access 保留设备写租约，省去等待主机源读取结束的步骤。源切片仍属于调用者，因而要求在完成前不释放、不修改并遵守别名条件。

**[L641–682](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L641-L682)**　`from_pinned_host` 比较页锁定来源的上下文与流上下文，再把切片交给前一个异步入口。页锁定有助于异步传输，主机指针的寿命仍需调用者负责。函数名没有 async 后缀，应看签名与实现。

**[L683–723](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L683-L723)**　`zeroed` 取得分配后按字节清零并同步，返回普通共享读语义。零长度或零大小元素绕过驱动分配。等待初始化完成还有助于把跨流读取合法 bool 的条件固定在构造边界。

**[L724–759](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L724-L759)**　`to_host_vec` 先只给 Vec 预留容量。取得来源读租约，提交 DtoH 并同步。无法确认写入停止时主动忘记 Vec 与租约。正常路径确认提交成功后才 set_len，让 Rust 看见初始化完的值。零字节路径单独处理。

**[L760–785](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L760-L785)**　`copy_to_host` 允许更大的目标切片，仅覆盖需要的字节。与返回 Vec 的路径不同，目标是调用者借出的，函数在同步错误分支仅能忘记设备租约。按 submitted.and(completed) 选择返回错误。

**[L786–853](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L786-L853)**　`copy_to_pinned_host` 包住异步操作并等待。`copy_to_pinned_host_async` 检查目标容量和上下文，非空时取得设备读访问。L814 的说明提到 debug 断言，实际 L836 是普通条件返回错误。非空路径还由 acquire 检查流。

**[L854–907](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L854-L907)**　`copy_from_pinned_host_async` 的方向相反，允许短来源，只覆盖目标前缀。核对上下文与零字节，取设备写租约，页锁定源的保活仍在外层。和下面要求等长的普通切片入口分开看。

**[L908–940](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L908-L940)**　`uninitialized_async` 在指定流上申请存储并保留该流以供最终释放，不填任何字节。使用者需确保初始化先于首次读，另起流访问前还要建立分配完成的顺序。

**[L941–981](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L941-L981)**　`copy_from_device_async` 要求等长、非空时三方上下文相同。地址相同可直接成功，部分重叠报错。实际调用嵌在目标写与来源读两次 enqueue_access 中，确保两端都留有在途记录。

**[L982–1030](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L982-L1030)**　`copy_from_host` 调用异步版，非零字节时即使提交层返回错误仍尝试同步。`copy_from_host_async_unchecked` 断言整长复制，经 enqueue_access 排队写入，仅保护设备端。

**[L1031–1053](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1031-L1053)**　`drop_async` 注释描述直接在指定流上 free 的旧式路径。阅读这份快照应跟到下一段代码，区分建立等待顺序、托管 storage 与最终向驱动释放。

**[L1054–1066](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1054-L1066)**　先核对上下文，绑定线程。若有分配流，让调用者给的流 join 它，最后把 storage 交给 [流尾事件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L79-L100)。此处没有直接调用 free_async。最后一份 [Allocation 析构](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L94-L127)才按原来源释放。第三条流的未追踪工作仍需调用者排序。

**[L1067–1083](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1067-L1083)**　`zero_async` 跳过零字节，在已有缓冲上登记写并排队清零。`allocation_size` 用 checked_mul 把字节数溢出转为 INVALID_VALUE，避免按截断长度申请。

**[L1084–1102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1084-L1102)**　`chunk_cast_len` 对目标大小、对齐的非零性、总字节整除性、首地址对齐分别检查，再返回新长度。抽成纯函数让提前检查和实际转换共享规则，也方便无 GPU 回归。

**[L1103–1137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1103-L1137)**　`DeviceBufferView` 一方面持有自己的字节视图，另一方面用 PhantomData 将公开借用约束到父缓冲。cu_deviceptr、num_bytes、context 与 storage 查底层视图，len、is_empty、shared_access_writes 表示当前元素视角。

**[L1138–1165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1138-L1165)**　`borrow_storage` 的 offset 直接作为字节偏移，len 才按元素换算。即使字节范围合法，非空起点仍要满足 T 的对齐。初始化与别名协议由构造者承诺。

**[L1166–1195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1166-L1195)**　第一组纯函数用例从 4096 字节推出 256 个四元、512 个二元或原来的 1024 个标量，另一组用 12、4100、4088 字节验证只差少量也不允许截尾。

**[L1196–1229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1196-L1229)**　地址偏移 4 或 8 字节后，原本可用的 16 字节宽度可能失效，更小对齐仍可通过。随后枚举几个对齐基址，区分拒绝零元素大小、拒绝零对齐和允许空缓冲转空缓冲。

**[L1230–1246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1230-L1246)**　GPU 回归 `zeroed_records_a_completion_fence` 同时查捕获的同步调用、查询流就绪和 4096 字节的实际内容。单看全零结果无法证明是哪一步提供同步。

**[L1247–1276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1247-L1276)**　`drop_async_joins_the_allocation_stream` 在开始记录前先同步分配流保证对照安全。再查该流的 Record 与另一流针对同一事件的后续 Wait。这证明有跨流依赖，不凭此断言最终释放命令具体在哪条流发生。

</details>

<details>
<summary>按函数名查定义（55 项）</summary>

## 直接查定义

[`DeviceBuffer<T>::enqueue_access` L182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L182-L193) · [`DeviceBuffer<T>::storage` L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L196-L198) · [`DeviceBuffer<T>::shared_access_writes` L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L203-L205) · [`DeviceBuffer<T>::into_storage` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L208-L210) · [`DeviceBuffer<T>::from_storage` L219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L219-L240) · [`DeviceBuffer<T>::slice` L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263) · [`DeviceBuffer<T>::cu_deviceptr` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L267-L269) · [`DeviceBuffer<T>::len` L273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L273-L275) · [`DeviceBuffer<T>::is_empty` L279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L279-L281) · [`DeviceBuffer<T>::num_bytes` L285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L285-L287) · [`DeviceBuffer<T>::context` L291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L291-L293) · [`DeviceBuffer<T>::from_raw_parts` L310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L310-L314) · [`DeviceBuffer<T>::from_raw_parts_with_dealloc_stream` L316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L316-L337) · [`DeviceBuffer<T>::into_raw_parts` L345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L345-L348) · [`DeviceBuffer<T>::into_all_raw_parts` L350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L350-L354) · [`DeviceBuffer<T>::cast_elem` L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L371-L380) · [`DeviceBuffer<T>::wrap_elem` L401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L401-L405) · [`DeviceBuffer<T>::peel_elem` L412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L412-L421) · [`DeviceBuffer<T>::relabel` L429](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L429-L448) · [`DeviceBuffer<T>::cast_chunks` L495](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L495-L516) · [`DeviceBuffer<T>::can_cast_chunks` L524](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L524-L533) · [`DeviceBuffer<T>::empty_copy` L537](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L537-L543) · [`DeviceBuffer<T>::from_storage_copy` L550](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L550-L557) · [`DeviceBuffer<T>::from_host` L577](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L577-L602) · [`DeviceBuffer<T>::from_host_async_unchecked` L614](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L614-L639) · [`DeviceBuffer<T>::from_pinned_host` L669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L669-L681) · [`DeviceBuffer<T>::zeroed` L700](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L700-L722) · [`DeviceBuffer<T>::to_host_vec` L728](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L728-L758) · [`DeviceBuffer<T>::copy_to_host` L764](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L764-L784) · [`DeviceBuffer<T>::copy_to_pinned_host` L795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L795-L805) · [`DeviceBuffer<T>::copy_to_pinned_host_async` L827](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L827-L852) · [`DeviceBuffer<T>::copy_from_pinned_host_async` L881](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L881-L906) · [`DeviceBuffer<T>::uninitialized_async` L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L922-L939) · [`DeviceBuffer<T>::copy_from_device_async` L944](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L944-L980) · [`DeviceBuffer<T>::copy_from_host` L988](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L988-L999) · [`DeviceBuffer<T>::copy_from_host_async_unchecked` L1012](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1012-L1029) · [`DeviceBuffer<T>::drop_async` L1054](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1054-L1065) · [`DeviceBuffer<T>::zero_async` L1068](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1068-L1075) · [`allocation_size` L1078](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1078-L1082) · [`chunk_cast_len` L1090](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1090-L1101) · [`DeviceBufferView<'_, T>::cu_deviceptr` L1111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1111-L1113) · [`DeviceBufferView<'_, T>::len` L1114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1114-L1116) · [`DeviceBufferView<'_, T>::is_empty` L1117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1117-L1119) · [`DeviceBufferView<'_, T>::num_bytes` L1120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1120-L1122) · [`DeviceBufferView<'_, T>::context` L1123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1123-L1125) · [`DeviceBufferView<'_, T>::storage` L1126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1126-L1128) · [`DeviceBufferView<'_, T>::shared_access_writes` L1133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1133-L1135) · [`DeviceBufferView<'a, T>::borrow_storage` L1144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1144-L1163) · [`chunk_cast_tests::accepts_an_aligned_allocation_that_divides` L1174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1174-L1181) · [`chunk_cast_tests::refuses_a_byte_extent_that_does_not_divide` L1186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1186-L1194) · [`chunk_cast_tests::refuses_a_misaligned_base` L1199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1199-L1205) · [`chunk_cast_tests::a_cuda_allocation_alignment_satisfies_every_vector_type` L1210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1210-L1219) · [`chunk_cast_tests::rejects_degenerate_parameters` L1222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1222-L1227) · [`gpu_fence_tests::zeroed_records_a_completion_fence` L1237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1237-L1245) · [`gpu_fence_tests::drop_async_joins_the_allocation_stream` L1249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1249-L1275)

</details>
