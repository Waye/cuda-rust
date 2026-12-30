# 从 Rust 类型反推系统设计

[系统导图](README.md) · [三条编译路径](system.md) · [逐段笔记](../walk/README.md) · [实验](../walk/checks.md)

共 8 组、117 个关键类型、183 条关系。每条关系都给出可核对的行号。实线表示字段中保存的对象、句柄、集合或可选值。虚线表示申请、转换或其他使用。图中绘出 136 条主要关系，其余列在相应类型下。图是精选关系，未画出的边不能推断为不存在。

先挑一张图。看字段时问它把哪项约束留到了下一层，再看共享、失效或失败时由谁负责。读原文时使用固定快照。图中涉及的性能取舍按设计动机理解，具体速度要看对应的实测。

| 组 | 问题 | 类型 | 关系 |
| --- | --- | ---: | ---: |
| [A 显存的身份与访问权](#a) | 为什么只剩一个视图，仍然不能写？ | 12 | 20 |
| [B 任务、通知与图重放](#b) | 放下 Future 之后，设备为何还能继续？ | 15 | 25 |
| [C 从内核签名到一次安全写入](#c) | 谁证明线程足够，谁证明它可以写？ | 15 | 23 |
| [D 编译器怎样交接一份内核](#d) | 两个 CollectedFunction 同名，跨过接口时多带了什么？ | 15 | 20 |
| [E 张量、特化与启动检查](#e) | 同样大小的输入会编译三次，大小不同的输入却能共用一个键？ | 15 | 26 |
| [F 线程分工与真实访存](#f) | 线程拿到的四个格子都不相邻，为什么仍能一次搬完？ | 15 | 24 |
| [G 设备包、编译器与链接器](#g) | 同一个 kernel 名字，从主机文件到 GPU 要过哪些检查？ | 15 | 23 |
| [H PTX 改写与调度实验](#h) | 改写后写回消失，怎样区分时序问题和改写器的问题？ | 15 | 22 |

<a id="a"></a>

## A　显存的身份与访问权

**为什么只剩一个视图，仍然不能写？**　看清物理分配、用户视图、在途租约各自的寿命，再追到流尾事件。

[![显存的身份与访问权](types-A.svg)](types-A.svg)

[`DeviceBuffer`](types.md#t132) · [`RawDeviceBuffer`](types.md#t119) · [`AllocationLease`](types.md#t120) · [`DeviceBufferView`](types.md#t133) · [`Allocation`](types.md#t118) · [`Accesses`](types.md#t116) · [`DeviceAllocation`](types.md#t114) · [`Owner`](types.md#t117) · [`Access`](types.md#t115) · [`Context`](types.md#t171) · [`Stream`](types.md#t174) · [`Event`](types.md#t175)

<a id="t132"></a>

### `DeviceBuffer`　按元素解释显存

`cuda-core` · [device_buffer.rs L165–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L165-L172) · [文件研读](../walk/packages/cuda-core/83-device_buffer.rs.md) · [回到本图](#a)

DeviceBuffer 把 T、元素数和字节数绑定在一起，storage 留住分配。共享引用也可能对应原子写入，shared_access_writes 把这项事实传给提交层。

**取舍**　如果所有共享引用都登记成读，内部可变的元素会绕过跨流排斥。拿到裸指针还会失去这些信息。

- 字段 · 存储 → [`RawDeviceBuffer`](types.md#t119)。storage 持有字节视图，T 只存在于带类型的外层。 [device_buffer.rs L165–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L165-L172)
- 使用 · 切片 → [`DeviceBufferView`](types.md#t133)。验证元素区间后构造共享同一分配的子视图。 [device_buffer.rs L242–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L242-L263)

**设计决策**　[A22 切片共享分配身份](A.md#a22) · [A23 重解释要检查位模式](A.md#a23) · [A24 让主机借用覆盖复制](A.md#a24)

<a id="t119"></a>

### `RawDeviceBuffer`　字节范围与别名计数

`cuda-core` · [allocation.rs L132–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L132-L139) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

起点是分配基址加累计偏移。两个 Arc 各管一件事，allocation 留住底层存储，views 专数可见视图。

**取舍**　若改数 allocation 的强引用，后台租约会让唯一视图偶尔看起来不唯一。反过来，唯一视图也不能证明 GPU 空闲。

- 使用 · 申请 → [`AllocationLease`](types.md#t120)。acquire 核对上下文，登记成功返回带独立编号的租约。 [allocation.rs L274–310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L274-L310)
- 字段 · 共享 → [`Allocation`](types.md#t118)。allocation 是 Arc，视图另有一套 views 计数。 [allocation.rs L129–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L139)

**从这里可以追过来**　[`DeviceBuffer`](types.md#t132) · [`DeviceBufferView`](types.md#t133)

**设计决策**　[A22 切片共享分配身份](A.md#a22) · [A32 把访问变成一份租约](A.md#a32)

<a id="t120"></a>

### `AllocationLease`　一次在途使用的凭据

`cuda-core` · [allocation.rs L334–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L334-L337) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

分配强引用保证存储仍活着，id 使 Drop 能撤掉自己的那一项。提交后可把租约交给完成队列。

**取舍**　在 enqueue 返回时就撤销，后续流可能在 GPU 真正写完之前读到这块内存。记录事件失败时实现宁可保留租约。

- 使用 · 撤销登记 → [`Accesses`](types.md#t116)。按 ID 删除记录。若完成已被其他请求观察，表内也可能已无此项。 [allocation.rs L339–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L339-L350)
- 字段 · 独立保活 → [`Allocation`](types.md#t118)（补充）。租约直接持有分配，不持有用户别名计数 views。计数唯一和允许访问因此可以给出不同答案。 [allocation.rs L332–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L337)
- 使用 · 托付完成 → [`Event`](types.md#t175)（补充）。记录流尾事件，把租约连同该事件交给独立的后台线程。 [allocation.rs L352–375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L375) · [completion.rs L102–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L102-L107)

**从这里可以追过来**　[`RawDeviceBuffer`](types.md#t119)

**设计决策**　[A32 把访问变成一份租约](A.md#a32) · [A33 先取得租约再提交](A.md#a33) · [A34 用事件决定回收时间](A.md#a34) · [B25 忙时转交完成事件](B.md#b25)

<a id="t133"></a>

### `DeviceBufferView`　约束借来的子区间

`cuda-core` · [device_buffer.rs L1104–1109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1104-L1109) · [文件研读](../walk/packages/cuda-core/83-device_buffer.rs.md) · [回到本图](#a)

内部持有共享字节视图，同时以 PhantomData 约束父缓冲借用寿命。slice 的起点按元素算，borrow_storage 的 offset 已经是字节。

**取舍**　偏移换算两次会定位错误。即使两段完全不重叠，登记冲突的粒度仍然是整份分配。

- 使用 · 共享身份 → [`Allocation`](types.md#t118)。子视图经 RawDeviceBuffer 共享同一份 Allocation。 [allocation.rs L253–266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L253-L266)
- 字段 · 字节视图 → [`RawDeviceBuffer`](types.md#t119)（补充）。借用期在类型参数里，实际的偏移与分配身份留在该字段。 [device_buffer.rs L1103–1109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1103-L1109)

**从这里可以追过来**　[`DeviceBuffer`](types.md#t132)

**设计决策**　[A22 切片共享分配身份](A.md#a22) · [A31 登记整块分配的读写](A.md#a31)

<a id="t118"></a>

### `Allocation`　底层分配的共同身份

`cuda-core` · [allocation.rs L86–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

基址、容量、上下文、释放方式、访问表放在一份共享记录中。allocation_id 取活着的宿主分配对象的地址。

**取舍**　按视图首地址建表会漏掉同一分配中起点不同的重叠窗口。两次独立导入同一裸地址也不会自动合并身份。

- 字段 · 保护 → [`Accesses`](types.md#t116)。每份分配有一个 Mutex 包住的活动访问表。 [allocation.rs L86–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92)
- 字段 · 记录来源 → [`Owner`](types.md#t117)。释放策略是分配对象的字段，派生视图沿用这一策略。 [allocation.rs L79–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L92)
- 字段 · 保留上下文 → [`Context`](types.md#t171)（补充）。延迟释放时仍需绑定最初的上下文。 [allocation.rs L86–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92)

**从这里可以追过来**　[`RawDeviceBuffer`](types.md#t119) · [`DeviceBufferView`](types.md#t133) · [`AllocationLease`](types.md#t120)

**设计决策**　[A21 所有权落在分配对象](A.md#a21) · [A22 切片共享分配身份](A.md#a22) · [A31 登记整块分配的读写](A.md#a31)

<a id="t116"></a>

### `Accesses`　全分配的活动访问表

`cuda-core` · [allocation.rs L37–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L37-L40) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

在互斥锁里先删掉已经确认完成的访问，再判断当前申请与每条旧记录。新编号使用 checked_add，避免回卷后误删。

**取舍**　用细区间可以放宽部分并发，但要处理所有偏移、重叠及间接别名。当前算法保守，逐项检查的工作量随活跃数增加。

- 字段 · 收录 → [`Access`](types.md#t115)。活动向量只按分配分组，没有表示子区间的字段。 [allocation.rs L28–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L28-L40)

**从这里可以追过来**　[`Allocation`](types.md#t118) · [`AllocationLease`](types.md#t120)

**设计决策**　[A31 登记整块分配的读写](A.md#a31) · [A32 把访问变成一份租约](A.md#a32) · [A34 用事件决定回收时间](A.md#a34)

<a id="t114"></a>

### `DeviceAllocation`　外部存储的稳定约定

`cuda-core` · [allocation.rs L19–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L19-L26) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

该 unsafe trait 向外部实现者索取指针、有效字节范围和上下文的稳定性。保留拥有者后可以在不发起 CUDA 调用的情况下核对长度。

**取舍**　只保留数字地址，外部框架可能已经回收或重用它。就算保留了对象，外部裸访问仍要遵守双方的排斥协议。

- 使用 · 提供 → [`Context`](types.md#t171)。context 方法给出由外部拥有者保证有效的上下文。 [allocation.rs L19–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L19-L26)

**从这里可以追过来**　[`Owner`](types.md#t117)

**设计决策**　[A21 所有权落在分配对象](A.md#a21) · [A31 登记整块分配的读写](A.md#a31)

<a id="t117"></a>

### `Owner`　记录该由谁释放

`cuda-core` · [allocation.rs L79–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L84) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

四种变体分别记同步分配、流序分配、借入和外部保活。最后一份分配析构时按来源选清理路径。

**取舍**　误把借入当成自有会两次释放。若只存一个 owned 位，还得从别处补回异步分配的原流。

- 字段 · 外部对象 → [`DeviceAllocation`](types.md#t114)。Foreign 变体持有实现该 trait 的动态对象。 [allocation.rs L79–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L84)
- 字段 · 分配流 → [`Stream`](types.md#t174)。StreamOrdered 保留原分配流，最后使用它排队释放。 [allocation.rs L94–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L94-L126)

**从这里可以追过来**　[`Allocation`](types.md#t118)

**设计决策**　[A21 所有权落在分配对象](A.md#a21) · [A25 释放沿用原来的流](A.md#a25)

<a id="t115"></a>

### `Access`　流、写意图与完成点

`cuda-core` · [allocation.rs L28–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L28-L34) · [文件研读](../walk/packages/cuda-core/78-allocation.rs.md) · [回到本图](#a)

一条记录有独立 ID、流、是否写、是否录图、可选完成事件。刚登记时还没有流尾事件，后续才可能填入。

**取舍**　没有事件的记录不能直接当作已结束。若把捕获期等同于实际执行，重放时的真实冲突会被漏检。

- 字段 · 可选事件 → [`Event`](types.md#t175)。租约为提交记录事件后，把同一个 Arc 放入访问记录及后台队列。 [allocation.rs L352–373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L373)

**从这里可以追过来**　[`Accesses`](types.md#t116)

**设计决策**　[A31 登记整块分配的读写](A.md#a31) · [A34 用事件决定回收时间](A.md#a34) · [B32 保留描述并合并权限](B.md#b32) · [B35 回放时重新获取访问](B.md#b35)

<a id="t171"></a>

### `Context`　区分设备与执行上下文

`cuda-core` · [runtime.rs L120–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L120-L127) · [文件研读](../walk/packages/cuda-core/95-runtime.rs.md) · [回到本图](#a)

Context 携带原始上下文、设备与序号。Arc 维持寿命，bind_to_thread 在发驱动调用前检查并切换当前线程上的绑定。

**取舍**　设备序号相同未必拥有相同上下文。线程池移动任务后，原线程的绑定也不会自动迁移。

**从这里可以追过来**　[`DeviceAllocation`](types.md#t114) · [`Stream`](types.md#t174) · [`Allocation`](types.md#t118) · [`Event`](types.md#t175)

**设计决策**　[A13 把可用性分层检查](A.md#a13) · [A14 在线程上重新绑定](A.md#a14)

<a id="t174"></a>

### `Stream`　排队、等待与回收

`cuda-core` · [runtime.rs L580–585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L580-L585) · [文件研读](../walk/packages/cuda-core/95-runtime.rs.md) · [回到本图](#a)

Stream 通过 Arc 持有上下文。join 在另一流记录事件，在本流等待。析构时，繁忙句柄连同上下文和外部令牌一起延后处理。

**取舍**　若把忙流立即放回池中，使用者会接到带有旧依赖的句柄。复用还要满足所有权和实际优先级要求。

- 字段 · 保活 → [`Context`](types.md#t171)。流持有上下文，最后一份流句柄释放之前上下文仍可用。 [runtime.rs L580–585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L580-L585)
- 使用 · 记录并等 → [`Event`](types.md#t175)。consumer.join(producer) 在 producer 记录，再由 consumer 等待。 [stream.rs L40–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L40-L69)

**从这里可以追过来**　[`Owner`](types.md#t117)

**设计决策**　[A25 释放沿用原来的流](A.md#a25) · [A35 跨流依赖显式定向](A.md#a35) · [B12 按负载特性选策略](B.md#b12)

<a id="t175"></a>

### `Event`　标记一段已排队工作

`cuda-core` · [runtime.rs L625–628](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L625-L628) · [文件研读](../walk/packages/cuda-core/95-runtime.rs.md) · [回到本图](#a)

Event 记录流上的一个位置，query 区分完成、仍忙和故障。测时还要求事件启用计时，流间顺序只需完成信号。

**取舍**　驱动出错时没有完成证据。新建还未记录的事件也不能替未来的提交证明完成。

- 字段 · 保留上下文 → [`Context`](types.md#t171)（补充）。record 检查流的上下文与事件持有的上下文是否相同。 [runtime.rs L625–646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L625-L646)

**从这里可以追过来**　[`Access`](types.md#t115) · [`Stream`](types.md#t174) · [`AllocationLease`](types.md#t120)

**设计决策**　[A34 用事件决定回收时间](A.md#a34) · [A35 跨流依赖显式定向](A.md#a35) · [B25 忙时转交完成事件](B.md#b25)

<a id="b"></a>

## B　任务、通知与图重放

**放下 Future 之后，设备为何还能继续？**　从 DeviceFuture 向上找通知，向下找资源。最后两行说明如何把相同的协议复用到每一轮图重放。

[![任务、通知与图重放](types-B.svg)](types-B.svg)

[`SlotTable`](types.md#t86) · [`Reactor`](types.md#t79) · [`Registration`](types.md#t78) · [`DeviceFutureState`](types.md#t17) · [`DeviceFuture`](types.md#t20) · [`StreamCallbackState`](types.md#t18) · [`DeviceOp`](types.md#t29) · [`ExecutionContext`](types.md#t28) · [`Submission`](types.md#t96) · [`GraphLaunch`](types.md#t2) · [`GraphExecHandle`](types.md#t1) · [`ReplayResource`](types.md#t26) · [`CudaGraph`](types.md#t0) · [`Scope`](types.md#t3) · [`BufferAccess`](types.md#t27)

<a id="t86"></a>

### `SlotTable`　发布载荷并回收槽位

`cuda-async` · [slot_table.rs L45–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L45-L60) · [文件研读](../walk/packages/cuda-async/50-slot_table.rs.md) · [回到本图](#b)

active 表示已有可见载荷，flags 表示设备已完成，n_armed 决定扫描线程能否休眠。先写载荷、加计数，最后以 Release 发布活跃位。

**取舍**　如果先公布活跃位，扫描者可能拿到未完成的载荷，甚至在登记加一以前减计数。空闲槽的分配和回收仍需互斥。

- 字段 · 收下载荷 → [`Registration`](types.md#t78)（补充）。在 Reactor 这一实例中，泛型 P 是 Registration，成员存进独占槽格。 [reactor.rs L82–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87) · [slot_table.rs L45–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L45-L60)

**从这里可以追过来**　[`Reactor`](types.md#t79)

**设计决策**　[B22 短查询后再注册通知](B.md#b22) · [B23 唤醒与完成分开发布](B.md#b23) · [H22 分离提交与等待开销](H.md#h22)

<a id="t79"></a>

### `Reactor`　集中接收设备完成标志

`cuda-async` · [reactor.rs L82–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87) · [文件研读](../walk/packages/cuda-async/48-reactor.rs.md) · [回到本图](#b)

进程共享一份页锁定标志区和一个扫描者。正常路径读本地映射，停滞后才按不同流去重并探测故障。

**取舍**　每次注册都唤醒线程可能让多个 CPU 核竞争同一处状态。永不休眠也有成本，不能只比较吞吐峰值。

- 字段 · 持有表 → [`SlotTable`](types.md#t86)。table 的具体载荷是 Registration，完成标志后端是映射内存 CudaFlags。 [reactor.rs L82–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87)
- 使用 · 建登记项 → [`Registration`](types.md#t78)。登记函数领槽，排入设备写，再将唤醒状态与流封装交给表。 [reactor.rs L225–258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L225-L258)

**从这里可以追过来**　[`DeviceFuture`](types.md#t20)

**设计决策**　[B22 短查询后再注册通知](B.md#b22) · [B23 唤醒与完成分开发布](B.md#b23)

<a id="t78"></a>

### `Registration`　一份未完成的通知

`cuda-async` · [reactor.rs L77–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L77-L80) · [文件研读](../walk/packages/cuda-async/48-reactor.rs.md) · [回到本图](#b)

一份载荷同时保留最新唤醒状态的共享入口与实际流。即使主机 Future 提前消失，扫描者仍可识别当时的流。

**取舍**　只记完成位会丢掉应该叫醒谁。只留任务地址又难以辨别流是否已出错、标志是否永远不会到达。

- 字段 · 保留通知 → [`StreamCallbackState`](types.md#t18)。即使等待者发生变化，扫描线程访问的还是同一份共享回调状态。 [reactor.rs L75–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L75-L80)

**从这里可以追过来**　[`Reactor`](types.md#t79) · [`SlotTable`](types.md#t86)

**设计决策**　[B23 唤醒与完成分开发布](B.md#b23) · [B24 取消时只丢弃结果](B.md#b24)

<a id="t17"></a>

### `DeviceFutureState`　轮询的四种状态

`cuda-async` · [device_future.rs L38–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L38-L52) · [文件研读](../walk/packages/cuda-async/39-device_future.rs.md) · [回到本图](#b)

Failed 保存初始错误，Idle 尚可取走操作，Executing 等待通知，Complete 不允许再次交付。内联探测可能从 Idle 直接到终态。

**取舍**　Complete 同样用于返回错误之后。把状态名解释为设备工作成功，会在故障路径上提前释放资源。

**从这里可以追过来**　[`DeviceFuture`](types.md#t20)

**设计决策**　[B13 首轮只消费一次操作](B.md#b13) · [B22 短查询后再注册通知](B.md#b22) · [B24 取消时只丢弃结果](B.md#b24)

<a id="t20"></a>

### `DeviceFuture`　一次执行与结果交付

`cuda-async` · [device_future.rs L140–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147) · [文件研读](../walk/packages/cuda-async/39-device_future.rs.md) · [回到本图](#b)

操作、执行上下文、输出与错误分别用 Option 保存。首次轮询取走操作，后续检查完成。丢弃时输出可以消失，资源另由提交对象保活。

**取舍**　如果资源只能通过输出保活，组合器投影、取消或忘记 Future 都会使资源安全依赖调用者是否记得等待。

- 使用 · 尝试注册 → [`Reactor`](types.md#t79)。运行时未显式指定主机通知方式，且短查询未完成，才可能走这条路径。 [device_future.rs L201–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L201-L237)
- 字段 · 跟踪 → [`DeviceFutureState`](types.md#t17)。state 决定是否还能消费操作、是否应当重新检查完成。 [device_future.rs L140–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147)
- 字段 · 共享 → [`StreamCallbackState`](types.md#t18)。首次需要时建立 Arc，等待者和通知方都持有它。 [device_future.rs L140–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147) · [device_future.rs L304–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L304-L309)
- 字段 · 保留环境 → [`ExecutionContext`](types.md#t28)。scheduled 接收既有的执行环境时，为自身建立独立提交。 [device_future.rs L155–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L155-L169)
- 字段 · 消费操作 → [`DeviceOp`](types.md#t29)（补充）。Option 中的具体 DO 必须实现 DeviceOp，take 阻止第二次执行。 [device_future.rs L140–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147) · [device_future.rs L238–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L238-L252)

**从这里可以追过来**　[`DeviceOp`](types.md#t29)

**设计决策**　[B11 区分选流、查池与提交](B.md#b11) · [B13 首轮只消费一次操作](B.md#b13) · [B24 取消时只丢弃结果](B.md#b24) · [B25 忙时转交完成事件](B.md#b25)

<a id="t18"></a>

### `StreamCallbackState`　区分唤醒与完成

`cuda-async` · [device_future.rs L56–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L56-L59) · [文件研读](../walk/packages/cuda-async/39-device_future.rs.md) · [回到本图](#b)

signal 先以 Release 置完成位，再 wake。纯 wake 允许轮询者去读故障。新 waker 注册后再用 Acquire 查一次，覆盖旧 waker 刚被唤醒的窗口。

**取舍**　漏掉复查可能失去唯一的通知。若把任何唤醒都当成成功，错误也会冒充完成。

**从这里可以追过来**　[`Registration`](types.md#t78) · [`DeviceFuture`](types.md#t20)

**设计决策**　[B22 短查询后再注册通知](B.md#b22) · [B23 唤醒与完成分开发布](B.md#b23)

<a id="t29"></a>

### `DeviceOp`　可组合的待执行工作

`cuda-async` · [device_operation.rs L337–596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L337-L596) · [文件研读](../walk/packages/cuda-async/40-device_operation.rs.md) · [回到本图](#b)

execute 消费一次操作，承诺输出立刻可以正常析构，同时要求入队前独立登记资源。then 和 zip 在相同上下文内串接各项。

**取舍**　能拿到结果句柄只说明主机已构建它。组合器里的闭包在提交阶段执行，读取 GPU 尚未写完的内容需要另一份顺序证明。

- 使用 · 借用 → [`ExecutionContext`](types.md#t28)。execute 得到上下文的共享借用，在排队以前登记所有者。 [device_operation.rs L337–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L337-L365)
- 使用 · 选择流 → [`DeviceFuture`](types.md#t20)（补充）。schedule 把操作和选好的流放入 Future。操作执行要等首次轮询。 [device_operation.rs L366–376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L366-L376)

**从这里可以追过来**　[`GraphLaunch`](types.md#t2) · [`DeviceFuture`](types.md#t20)

**设计决策**　[B11 区分选流、查池与提交](B.md#b11) · [B13 首轮只消费一次操作](B.md#b13) · [B14 组合器在同流串接](B.md#b14) · [B15 同步接口也要收尾](B.md#b15)

<a id="t28"></a>

### `ExecutionContext`　一次执行使用的环境

`cuda-async` · [device_operation.rs L126–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L126-L133) · [文件研读](../walk/packages/cuda-async/40-device_operation.rs.md) · [回到本图](#b)

把设备、流、可选池、录图标志和 Submission 集合在一起。复制上下文可共享一次提交，fresh_submission 则保留运行资源并重开登记。

**取舍**　若两个独立任务共享同一个可结束的提交，其中一个提前完成会撤销另一个仍需要的保活。

- 字段 · 共同保活 → [`Submission`](types.md#t96)。普通 Clone 保留 Arc，fresh_submission 会新建提交对象。 [device_operation.rs L125–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L125-L147) · [device_operation.rs L206–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L206-L212)
- 使用 · 构造描述 → [`BufferAccess`](types.md#t27)（补充）。retain_buffer 先申请，再按录图标记决定是否还需保存描述。 [device_operation.rs L163–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176)

**从这里可以追过来**　[`DeviceFuture`](types.md#t20) · [`DeviceOp`](types.md#t29) · [`GraphExecHandle`](types.md#t1) · [`Scope`](types.md#t3)

**设计决策**　[B11 区分选流、查池与提交](B.md#b11) · [B21 先把资源交给提交对象](B.md#b21) · [B25 忙时转交完成事件](B.md#b25) · [B32 保留描述并合并权限](B.md#b32)

<a id="t96"></a>

### `Submission`　保留登记直到能回收

`cuda-async` · [submission.rs L84–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L84-L88) · [文件研读](../walk/packages/cuda-async/51-submission.rs.md) · [回到本图](#b)

把普通所有者和专用租约与输出分开。最后一个引用消失时，忙流经完成事件退休，空闲流直接释放，无法确认时保留资源。

**取舍**　事件记录失败时不能用“调用失败”推定此前什么都没入队。保留可能占住内存，过早释放却会失去访问保障。

- 字段 · 录图记录 → [`ReplayResource`](types.md#t26)。录图期间收集各个重放描述，之后整组交给图实例。 [submission.rs L84–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L84-L88) · [submission.rs L119–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L119-L130)

**从这里可以追过来**　[`ExecutionContext`](types.md#t28)

**设计决策**　[B21 先把资源交给提交对象](B.md#b21) · [B24 取消时只丢弃结果](B.md#b24) · [B25 忙时转交完成事件](B.md#b25)

<a id="t2"></a>

### `GraphLaunch`　延迟到真正选择的流

`cuda-async` · [cuda_graph.rs L396–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L396-L398) · [文件研读](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [回到本图](#b)

每次 launch 得到一个可单独调度的对象。执行时先查上下文，保留图和访问，再把图交给当前流。

**取舍**　捕获流和回放流不一定相同。若只按调用 update 与 launch 的宿主先后顺序推断结果，可能漏掉不同流的依赖。

- 使用 · 实现 → [`DeviceOp`](types.md#t29)。GraphLaunch 是 DeviceOp，用户可以复用常规调度、组合和等待路径。 [cuda_graph.rs L396–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L396-L417)
- 字段 · 共享实例 → [`GraphExecHandle`](types.md#t1)。待执行启动只需持有执行句柄的 Arc，实际流到执行时才能确定。 [cuda_graph.rs L390–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L390-L398)
- 使用 · 重新申请 → [`ReplayResource`](types.md#t26)（补充）。逐个重取访问后才发 cuGraphLaunch。 [cuda_graph.rs L403–431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L431)

**从这里可以追过来**　[`CudaGraph`](types.md#t0)

**设计决策**　[B34 更新输入也要排队](B.md#b34) · [B35 回放时重新获取访问](B.md#b35)

<a id="t1"></a>

### `GraphExecHandle`　共享实例与捕获资源

`cuda-async` · [cuda_graph.rs L85–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98) · [文件研读](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [回到本图](#b)

图实例和原始图一起保留。只写一次的捕获上下文和去重资源说明对应整张图，pending 则收集此轮未接走的更新上下文。

**取舍**　若只把裸执行句柄复制进延迟任务，先放下原图就可能让随后启动引用已经销毁的实例。

- 字段 · 保存环境 → [`ExecutionContext`](types.md#t28)。capture_ctx 保存捕获上下文，pending 暂存更新操作的上下文。 [cuda_graph.rs L85–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98)
- 字段 · 去重保存 → [`ReplayResource`](types.md#t26)。捕获结束后按存储身份保留描述，写覆盖读。后续启动不再重建整份记录表。 [cuda_graph.rs L85–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98) · [cuda_graph.rs L142–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L142-L165)

**从这里可以追过来**　[`GraphLaunch`](types.md#t2) · [`Scope`](types.md#t3) · [`CudaGraph`](types.md#t0)

**设计决策**　[B31 结束捕获也处理失败](B.md#b31) · [B32 保留描述并合并权限](B.md#b32) · [B35 回放时重新获取访问](B.md#b35)

<a id="t26"></a>

### `ReplayResource`　每轮重新申请访问

`cuda-async` · [device_operation.rs L102–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L102-L107) · [文件研读](../walk/packages/cuda-async/40-device_operation.rs.md) · [回到本图](#b)

replay_identity 给出存储身份和写意图，retain_for_launch 按本次执行上下文获得实际访问。对同一身份有一次写就按写合并。

**取舍**　存储在图寿命内仍有效，并不代表将来每次回放都有权写它。不同流上可能已经有新的使用者。

**从这里可以追过来**　[`Submission`](types.md#t96) · [`GraphExecHandle`](types.md#t1) · [`BufferAccess`](types.md#t27) · [`GraphLaunch`](types.md#t2)

**设计决策**　[B32 保留描述并合并权限](B.md#b32) · [B35 回放时重新获取访问](B.md#b35) · [A31 登记整块分配的读写](A.md#a31)

<a id="t0"></a>

### `CudaGraph`　记录完成之后持有什么

`cuda-async` · [cuda_graph.rs L71–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L71-L75) · [文件研读](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [回到本图](#b)

CudaGraph 持有捕获流、共享执行句柄和一次可取的输出。上传完成后可以取形状和地址，再把输入更新与重放安排在同一流。

**取舍**　主机拿到输出结构时，设备还没执行记录下来的计算。对同一张图重复 take_output 也不会重新生成输出。

- 使用 · 产生 → [`GraphLaunch`](types.md#t2)。得到待重放操作时只克隆句柄。此刻不会去驱动提交图。 [cuda_graph.rs L356–382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L356-L382)
- 使用 · 创建作用域 → [`Scope`](types.md#t3)。CudaGraph::scope 在调用线程内建 Scope，调用者在闭包里逐个 record。 [cuda_graph.rs L624–642](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L624-L642)
- 字段 · 共享实例 → [`GraphExecHandle`](types.md#t1)（补充）。图和延迟启动都可以持有同一份执行句柄。 [cuda_graph.rs L71–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L71-L75)

**设计决策**　[B31 结束捕获也处理失败](B.md#b31) · [B33 句柄与计算结果分开](B.md#b33) · [B34 更新输入也要排队](B.md#b34)

<a id="t3"></a>

### `Scope`　只在本线程内录制

`cuda-async` · [cuda_graph.rs L564–567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L564-L567) · [文件研读](../walk/packages/cuda-async/35-cuda_graph.rs.md) · [回到本图](#b)

Scope 持有标为录图的上下文，用 PhantomData<*const ()> 约束跨线程移动。record 每次消费一个 GraphNode，下一次可以重新借用缓冲。

**取舍**　普通 Rust 借用在每个节点结束后就能释放，录图结束之后的地址有效性仍依赖图保留登记和每次回放重新申请。

- 使用 · 移交录制 → [`GraphExecHandle`](types.md#t1)。发生在 scope 的收尾。录制上下文由实例接管，跨过录制闭包的词法作用域。 [cuda_graph.rs L630–637](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L630-L637)
- 字段 · 录制环境 → [`ExecutionContext`](types.md#t28)（补充）。record 要求 GraphNode，实际调用同一上下文的 execute。 [cuda_graph.rs L564–592](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L564-L592)

**从这里可以追过来**　[`CudaGraph`](types.md#t0)

**设计决策**　[B31 结束捕获也处理失败](B.md#b31) · [B32 保留描述并合并权限](B.md#b32)

<a id="t27"></a>

### `BufferAccess`　把字节范围变成访问描述

`cuda-async` · [device_operation.rs L109–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L109-L112) · [文件研读](../walk/packages/cuda-async/40-device_operation.rs.md) · [回到本图](#b)

保存原始视图与写意图。每次申请用执行流取得 allocation 的访问租约，去重时取同一分配的身份。

**取舍**　只保留某个切片起点，两个别名就可能被当成两项互不相干的资源。

- 使用 · 实现 → [`ReplayResource`](types.md#t26)。以分配 ID 描述身份，按写意图重新获得本次需要的租约。 [device_operation.rs L109–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L109-L123)

**从这里可以追过来**　[`ExecutionContext`](types.md#t28)

**设计决策**　[A22 切片共享分配身份](A.md#a22) · [B21 先把资源交给提交对象](B.md#b21) · [B32 保留描述并合并权限](B.md#b32)

<a id="c"></a>

## C　从内核签名到一次安全写入

**谁证明线程足够，谁证明它可以写？**　上面三行读宏与主机，下面两行读设备。跨过边界的是同一份契约表达的事实，作用域不会占用参数槽。

[![从内核签名到一次安全写入](types-C.svg)](types-C.svg)

[`CudaModuleParam`](types.md#t938) · [`CudaModuleKernel`](types.md#t937) · [`CudaModuleLaunchContract`](types.md#t931) · [`LaunchConfig`](types.md#t149) · [`PreparedLaunch`](types.md#t164) · [`KernelLaunchContract`](types.md#t159) · [`BlockRequirement`](types.md#t155) · [`LaunchContractSpec`](types.md#t158) · [`CoordinateRequirement`](types.md#t157) · [`IndexFormula`](types.md#t404) · [`LaunchContext`](types.md#t406) · [`ThreadIndex32`](types.md#t409) · [`Runtime2DIndex`](types.md#t405) · [`ThreadIndex`](types.md#t408) · [`DisjointSlice`](types.md#t365)

<a id="t938"></a>

### `CudaModuleParam`　一个实参的多种表示

`cuda-macros` · [model.rs L44–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L44-L66) · [文件研读](../walk/packages/cuda-macros/488-model.rs.md) · [回到本图](#c)

保存设备原类型、同步借用、异步借用与打包分类。每个参数既要能生成主机接口，也得能在后续检查中找到原始名字与元素类型。

**取舍**　过程宏凭语法会遇到别名。需要把真实类型再放到封闭 trait 的约束里，才能让 rustc 抓到藏起来的行宽。

- 使用 · 核对布局 → [`DisjointSlice`](types.md#t365)（补充）。宏利用拼写选择是否有宽度槽，封闭 trait 再核对声明的实际设备类型与启动域。 [model.rs L349–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L349-L407) · [disjoint.rs L273–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L273-L306)

**从这里可以追过来**　[`CudaModuleKernel`](types.md#t937)

**设计决策**　[C21 从同一签名生成两端](C.md#c21) · [C22 每片传地址和元素数](C.md#c22) · [C23 动态行宽多占一槽](C.md#c23) · [C24 先记槽号，提交前再取地址](C.md#c24)

<a id="t937"></a>

### `CudaModuleKernel`　一份内核的展开模型

`cuda-macros` · [model.rs L16–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L16-L42) · [文件研读](../walk/packages/cuda-macros/488-model.rs.md) · [回到本图](#c)

收拢参数、作用域、特化、可见性和启动方式。内核自己的 cfg 留给同级方法，祖先的 cfg 也要带进根模块中生成的产物引用。

**取舍**　设备函数可安全调用，无法单独推出生成的主机接口也安全。按值传入的描述符还可能指向别处。

- 字段 · 按序保存 → [`CudaModuleParam`](types.md#t938)。params 逐项对应签名，生成实参表和检查表达式都从这里取名字及类型。 [model.rs L16–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L16-L45) · [model.rs L122–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L122-L174)
- 字段 · 可选契约 → [`CudaModuleLaunchContract`](types.md#t931)。无契约时生成旧的原始启动方法，存在声明才有准备路径。 [model.rs L31–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L31-L42) · [contract.rs L314–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L314-L333)
- 使用 · 生成方法 → [`PreparedLaunch`](types.md#t164)。受检同步方法的参数是特定标记的 PreparedLaunch。先检查流与关系，再按原始顺序打包。 [launchers.rs L630–691](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L691)

**设计决策**　[C21 从同一签名生成两端](C.md#c21) · [C32 把不变条件放进准备阶段](C.md#c32) · [C33 每次再验证输入关系](C.md#c33)

<a id="t931"></a>

### `CudaModuleLaunchContract`　合并几处属性声明

`cuda-macros` · [contract.rs L30–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L30-L42) · [文件研读](../walk/packages/cuda-macros/485-contract.rs.md) · [回到本图](#c)

把固定形状与最大线程数、动态内存区间、对齐、维数、窄坐标和大小关系放在一起。某些信息要等泛型特化才能求值。

**取舍**　只看 launch_contract 会漏掉 launch_bounds 的上限。只看线程上限又不能推出块的每一轴。

- 使用 · 生成实现 → [`KernelLaunchContract`](types.md#t159)。domain 决定关联类型，固定块、架构和坐标等条件被写入实现的 SPEC。 [launchers.rs L189–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L189-L220) · [launchers.rs L259–286](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L259-L286)
- 使用 · 同源生成 → [`LaunchContext`](types.md#t406)（补充）。模块宏汇总主机侧契约。内核宏独立读取相同属性或展开后的标记，选出设备侧作用域类型，二者没有运行时传参。 [contract.rs L30–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L30-L42) · [scope.rs L462–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L462-L490)

**从这里可以追过来**　[`CudaModuleKernel`](types.md#t937)

**设计决策**　[C21 从同一签名生成两端](C.md#c21) · [C32 把不变条件放进准备阶段](C.md#c32) · [C33 每次再验证输入关系](C.md#c33)

<a id="t149"></a>

### `LaunchConfig`　待核对的三轴数值

`cuda-core` · [launch.rs L26–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L26-L33) · [文件研读](../walk/packages/cuda-core/88-launch.rs.md) · [回到本图](#c)

grid 按块计，block 按线程计，shared_mem_bytes 按每块字节计。for_num_elems 将一维元素数向上取整为若干个 256 线程块。

**取舍**　即使只有一个输出，也会生成一整块。这个助手不知道算法是每线程、每 warp 还是每 tile 写一个值。

**从这里可以追过来**　[`PreparedLaunch`](types.md#t164) · [`BlockRequirement`](types.md#t155)

**设计决策**　[C31 先算足够的线程块](C.md#c31) · [C32 把不变条件放进准备阶段](C.md#c32) · [C35 用哨兵检查没有发生的写](C.md#c35)

<a id="t164"></a>

### `PreparedLaunch`　保存已验证的函数与配置

`cuda-core` · [launch.rs L869–873](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L869-L873) · [文件研读](../walk/packages/cuda-core/88-launch.rs.md) · [回到本图](#c)

持有编译后的 Function、校验过的原始配置和内核标记。将设备与函数上限、共享内存和驻留查询放进准备阶段以便复用。

**取舍**　调用时先复核流上下文，再检查当次长度。即使准备对象完全没变，也可以让三次调用分别成功、关系失败、算术溢出。

- 字段 · 保留副本 → [`LaunchConfig`](types.md#t149)。内部存的是校验后的三维数值。__raw_config 取出副本，无法借此变更已准备的对象。 [launch.rs L864–882](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L882) · [launch.rs L1038–1057](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1038-L1057)
- 使用 · 受约束 → [`KernelLaunchContract`](types.md#t159)。C 指定哪份契约有效。准备入口只接受 C::Config，转换后与 C::SPEC 配对检查。 [launch.rs L864–873](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L873) · [launch.rs L885–905](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L885-L905)
- 使用 · 按表校验 → [`LaunchContractSpec`](types.md#t158)。先确认声明与形状，再核对设备和函数。准备对象通过类型关联访问 SPEC，无需拷贝一份完整契约。 [launch.rs L899–930](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L930) · [launch.rs L1075–1098](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1075-L1098)

**从这里可以追过来**　[`CudaModuleKernel`](types.md#t937)

**设计决策**　[C32 把不变条件放进准备阶段](C.md#c32) · [C33 每次再验证输入关系](C.md#c33) · [H11 区分索引、互斥和覆盖](H.md#h11)

<a id="t159"></a>

### `KernelLaunchContract`　内核身份对应一种配置

`cuda-core` · [launch.rs L335–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L335-L341) · [文件研读](../walk/packages/cuda-core/88-launch.rs.md) · [回到本图](#c)

通过 Config 把 1D、2D 或 3D 配置绑到具体内核标记，通过 SPEC 提供这一实例的限制。类型相同才能交给对应的受检方法。

**取舍**　这个 trait 有公开接口，真实函数和描述的对应仍由宏与隐藏的 unsafe 准备入口负责。不能靠拼出一个相同名字获得保证。

- 使用 · 生成条件 → [`CoordinateRequirement`](types.md#t157)。生成的实现选择是否调用 with_u32_coordinates，给对应的主机检查附加逐轴范围条件。 [launchers.rs L266–285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L266-L285) · [launch.rs L286–295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L286-L295)
- 使用 · 关联常量 → [`LaunchContractSpec`](types.md#t158)（补充）。SPEC 的类型是 LaunchContractSpec。它没有以一个实例字段的形式塞进所有准备对象。 [launch.rs L333–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L333-L341) · [launchers.rs L270–286](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L270-L286)

**从这里可以追过来**　[`CudaModuleLaunchContract`](types.md#t931) · [`PreparedLaunch`](types.md#t164)

**设计决策**　[C21 从同一签名生成两端](C.md#c21) · [C32 把不变条件放进准备阶段](C.md#c32)

<a id="t155"></a>

### `BlockRequirement`　固定形状或总数上限

`cuda-core` · [launch.rs L171–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L171-L186) · [文件研读](../walk/packages/cuda-core/88-launch.rs.md) · [回到本图](#c)

Exact 比较三元组，MaxThreads 比较乘积。相同的 256 个线程可以排成一行、十六行或者八乘八的四层。

**取舍**　只用 X 轴编号会忽略 Y 和 Z。相同线程总数的程序可以具备完全不同的写入冲突性质。

- 使用 · 检查实值 → [`LaunchConfig`](types.md#t149)（补充）。验证器把声明中的条件作用于配置的 block_dim，原始配置本身没有指定内核。 [launch.rs L1090–1111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1090-L1111) · [launch.rs L1532–1564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1532-L1564)

**从这里可以追过来**　[`LaunchContractSpec`](types.md#t158)

**设计决策**　[C12 先证明一维编号唯一](C.md#c12) · [C32 把不变条件放进准备阶段](C.md#c32)

<a id="t158"></a>

### `LaunchContractSpec`　可重用的启动前提

`cuda-core` · [launch.rs L236–244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244) · [文件研读](../walk/packages/cuda-core/88-launch.rs.md) · [回到本图](#c)

主机按内核名、块、动态共享要求、簇、协作、架构与坐标范围核对一次。共享区间按承诺上界核对容量，具体占用用实际请求求值。

**取舍**　静态检查通过，设备仍可能放不下这个函数。缓冲区长度也不会保存在这份常量里，实际参数只能在每次调用时检查。

- 字段 · 块要求 → [`BlockRequirement`](types.md#t155)。block 是枚举值。固定形状逐轴相等和限制乘积走两个不同分支。 [launch.rs L236–244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244) · [launch.rs L1090–1111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1090-L1111)
- 字段 · 坐标要求 → [`CoordinateRequirement`](types.md#t157)。coordinates 决定是否额外执行 validate_u32_coordinates。 [launch.rs L236–244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244) · [launch.rs L1086–1088](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1086-L1088)

**从这里可以追过来**　[`PreparedLaunch`](types.md#t164) · [`KernelLaunchContract`](types.md#t159)

**设计决策**　[C32 把不变条件放进准备阶段](C.md#c32) · [C33 每次再验证输入关系](C.md#c33)

<a id="t157"></a>

### `CoordinateRequirement`　允许 32 位坐标运算

`cuda-core` · [launch.rs L222–228](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L222-L228) · [文件研读](../walk/packages/cuda-core/88-launch.rs.md) · [回到本图](#c)

U32 模式要求针对每一轴，网格数乘块宽不大于 2³²。位置从零起算，最后一项最多是 u32 的最大值。

**取舍**　两个坐标分别可表示，不保证它们的展平地址、还要乘元素字节数的偏移也适合 u32。

- 使用 · 提供前提 → [`ThreadIndex32`](types.md#t409)。主机完成逐轴核对，设备另一条展开路径要求窄坐标作用域。两边共享条件，没有传递这个枚举对象。 [launch.rs L1168–1188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1168-L1188) · [thread.rs L771–784](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L771-L784)

**从这里可以追过来**　[`KernelLaunchContract`](types.md#t159) · [`LaunchContractSpec`](types.md#t158)

**设计决策**　[C12 先证明一维编号唯一](C.md#c12) · [C14 二维坐标到目标再展平](C.md#c14) · [C32 把不变条件放进准备阶段](C.md#c32)

<a id="t404"></a>

### `IndexFormula`　按作用域生成索引

`cuda-device` · [thread.rs L112–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L112-L119) · [文件研读](../walk/packages/cuda-device/278-thread.rs.md) · [回到本图](#c)

只有固定一维和常量行宽二维实现了这条一步访问路径。from_scope 先生成本线程的候选索引，在没有位置时返回 None。

**取舍**　运行期行宽存在切片里，单凭作用域没有这份值。warp 槽虽是线性下标，也不能仅凭是否线性就推断实现了本 trait。

- 使用 · 借用 → [`LaunchContext`](types.md#t406)。两个 from_scope 实现接收相同形态的作用域引用，按索引空间进入相应的内部函数。 [thread.rs L103–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L103-L144)
- 使用 · 可选返回 → [`ThreadIndex`](types.md#t408)（补充）。一步访问先调用 from_scope 取得本线程位置，在有效时返回引用和同一份索引。 [thread.rs L112–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L112-L144) · [disjoint.rs L636–655](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L636-L655)

**设计决策**　[C11 让宏注入线程作用域](C.md#c11) · [C13 把独占引用推迟到取值时](C.md#c13) · [C14 二维坐标到目标再展平](C.md#c14)

<a id="t406"></a>

### `LaunchContext`　内核局部的启动事实

`cuda-device` · [thread.rs L175–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L175-L184) · [文件研读](../walk/packages/cuda-device/278-thread.rs.md) · [回到本图](#c)

宏按启动属性生成 Domain 和 Coordinates，生命期绑定到函数内局部值。设备 helper 的新作用域会回到未知维数和普通坐标。

**取舍**　给没有主机准备边界的函数凭空构造窄坐标，会绕过保证乘加可表示的前提。可由调用者传入已经检查的索引。

**从这里可以追过来**　[`IndexFormula`](types.md#t404) · [`ThreadIndex32`](types.md#t409) · [`ThreadIndex`](types.md#t408) · [`CudaModuleLaunchContract`](types.md#t931)

**设计决策**　[C11 让宏注入线程作用域](C.md#c11) · [C12 先证明一维编号唯一](C.md#c12) · [C32 把不变条件放进准备阶段](C.md#c32)

<a id="t409"></a>

### `ThreadIndex32`　把乘加留在 32 位

`cuda-device` · [thread.rs L422–426](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L422-L426) · [文件研读](../walk/packages/cuda-device/278-thread.rs.md) · [回到本图](#c)

一维窄坐标 API 要求 Domain1 和 U32Coordinates。最坏情况已经由主机检查，设备可用 32 位乘加计算完整的数学结果。

**取舍**　索引不溢出与它小于某个数组长度仍是两件事。申请元素时还要看目标。

- 使用 · 要求一维 → [`LaunchContext`](types.md#t406)。ThreadIndex32 的私有构造函数只接受携带特定域与位宽的局部上下文引用。 [thread.rs L428–439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L428-L439) · [thread.rs L847–869](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L847-L869)

**从这里可以追过来**　[`CoordinateRequirement`](types.md#t157) · [`DisjointSlice`](types.md#t365)

**设计决策**　[C12 先证明一维编号唯一](C.md#c12) · [C13 把独占引用推迟到取值时](C.md#c13) · [C32 把不变条件放进准备阶段](C.md#c32)

<a id="t405"></a>

### `Runtime2DIndex`　保存行列，延后展平

`cuda-device` · [thread.rs L165–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L165) · [文件研读](../walk/packages/cuda-device/278-thread.rs.md) · [回到本图](#c)

行列各占 32 位。生成时先检查来源切片的行宽，实际取值时再按目标切片的行宽计算。这个空间没有暴露普通扁平 get。

**取舍**　生成时若直接展平，行宽 5 的第 1 行第 0 列和行宽 100 的第 0 行第 5 列都会得到 5。两份凭据交给同一目标就会相撞。

**从这里可以追过来**　[`ThreadIndex`](types.md#t408) · [`DisjointSlice`](types.md#t365)

**设计决策**　[C14 二维坐标到目标再展平](C.md#c14) · [C23 动态行宽多占一槽](C.md#c23)

<a id="t408"></a>

### `ThreadIndex`　带来源的线程位置

`cuda-device` · [thread.rs L294–299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L299) · [文件研读](../walk/packages/cuda-device/278-thread.rs.md) · [回到本图](#c)

只有 raw 携带运行值。另用索引空间、作用域和线程限制约束它的使用。普通路径用 usize 最大值标记无效。一部分空间存坐标，一部分空间存线性下标。

**取舍**　get 可以拿到裸整数，包含无效哨兵。对另一个输入做下标访问时仍需证明长度。warp 只允许每组 lane 0 取得写位置。

- 使用 · 借用期限 → [`LaunchContext`](types.md#t406)。new 的签名令凭据无法活过局部作用域。结构中存的是标记，并没有保存指向作用域的运行期地址。 [thread.rs L294–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L321) · [scope.rs L394–429](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L394-L429)
- 使用 · 特化解包 → [`Runtime2DIndex`](types.md#t405)。当 IndexSpace 是 Runtime2DIndex 时，提供 row 和 col 来解释压在同一字里的坐标。 [thread.rs L371–402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L371-L402) · [thread.rs L737–769](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769)

**从这里可以追过来**　[`DisjointSlice`](types.md#t365) · [`IndexFormula`](types.md#t404)

**设计决策**　[C11 让宏注入线程作用域](C.md#c11) · [C12 先证明一维编号唯一](C.md#c12) · [C13 把独占引用推迟到取值时](C.md#c13) · [C14 二维坐标到目标再展平](C.md#c14) · [C15 为不完整的 warp 留位置](C.md#c15)

<a id="t365"></a>

### `DisjointSlice`　真正构造独占引用的地方

`cuda-device` · [disjoint.rs L179–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L179-L188) · [文件研读](../walk/packages/cuda-device/223-disjoint.rs.md) · [回到本图](#c)

保留底层指针、元素数、可选布局信息与可变借用。只有元素非零大小、凭据有效且位置落在范围内才形成引用。动态二维还要先检查列界。

**取舍**　索引唯一只保障这一份视图内的分工。重叠视图、释放过早和跨流写冲突还需分别由构造端和运行时处理。

- 使用 · 消费索引 → [`ThreadIndex`](types.md#t408)。必须先有与空间匹配的凭据，再由当前视图检查，成功才得到临时独占引用。 [disjoint.rs L487–500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) · [disjoint.rs L553–583](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583)
- 使用 · 申请元素 → [`ThreadIndex32`](types.md#t409)。一维视图另有 element_thread32，核对目标范围之后返回和父借用绑定的 InBoundsMut32。 [view.rs L1131–1149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/view.rs#L1131-L1149)
- 使用 · 按目标宽 → [`Runtime2DIndex`](types.md#t405)（补充）。只有列在行内时才按目标自己的宽度计算偏移，最后还要查元素总数。 [disjoint.rs L517–571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L517-L571) · [disjoint.rs L709–724](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L709-L724)

**从这里可以追过来**　[`CudaModuleParam`](types.md#t938)

**设计决策**　[C13 把独占引用推迟到取值时](C.md#c13) · [C14 二维坐标到目标再展平](C.md#c14) · [C23 动态行宽多占一槽](C.md#c23) · [C34 让尾部线程安全退出](C.md#c34) · [A31 登记整块分配的读写](A.md#a31)

<a id="d"></a>

## D　编译器怎样交接一份内核

**两个 CollectedFunction 同名，跨过接口时多带了什么？**　从最上排分出主机与设备。中间两项同名，分别属于 rustc 后端和导入器。最后一排把磁盘上的产物变成待嵌入的字节。

[![编译器怎样交接一份内核](types-D.svg)](types-D.svg)

[`CudaCodegenConfig`](types.md#t3134) · [`CudaCodegenBackend`](types.md#t3132) · [`CudaOngoingCodegen`](types.md#t3133) · [`DeviceCodegenConfig`](types.md#t3127) · [`DeviceCollector`](types.md#t3121) · [`CollectionResult`](types.md#t3116) · [`PipelineConfig`](types.md#t2446) · [`CollectedFunction`](types.md#t3113) · [`DeviceExternDecl`](types.md#t3114) · [`CompilationResult`](types.md#t2445) · [`CollectedFunction`](types.md#t2439) · [`DeviceMonoReachability`](types.md#t3110) · [`DeviceCodegenResult`](types.md#t3124) · [`DeviceCodegenArtifact`](types.md#t3126) · [`DeviceCodegenArtifactKind`](types.md#t3125)

<a id="t3134"></a>

### `CudaCodegenConfig`　整次编译的入口设置

`rustc_codegen_cuda` · [lib.rs L383–403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L383-L403) · [文件研读](../walk/packages/rustc_codegen_cuda/README.md) · [回到本图](#d)

从环境读取后端选择、输出目录、调试开关和负责产出设备包的 crate 名单。把选择器错误也保留，等到 rustc 能报告诊断时再取出。

**取舍**　作用域缓存协议和目标的指针宽度检查要在过滤前完成。否则一个暂时跳过的 crate 可能在下次构建中被错误复用。

- 使用 · 具体化 → [`DeviceCodegenConfig`](types.md#t3127)。重用开关和后端选择，加入本 crate 的输出名字和具体目录。owner 筛选已经完成。 [lib.rs L776–790](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L776-L790) · [device_codegen.rs L349–368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L349-L368)

**从这里可以追过来**　[`CudaCodegenBackend`](types.md#t3132)

**设计决策**　[D11 让宿主与设备共用前端](D.md#d11) · [D12 从符号建立可达根](D.md#d12)

<a id="t3132"></a>

### `CudaCodegenBackend`　拦截后再交回宿主

`rustc_codegen_cuda` · [lib.rs L365–369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L365-L369) · [文件研读](../walk/packages/rustc_codegen_cuda/README.md) · [回到本图](#d)

编译器插件持有原生 LLVM 后端。共用宿主的类型检查和优化 MIR，先处理设备路径，再委托宿主。最终由 join_codegen 追加用于嵌入的对象。

**取舍**　宿主目标的布局和部分 MIR 优化已生效。设备编译失败必须传给 rustc，否则宿主链接可能成功而设备代码已过期。

- 字段 · 读取配置 → [`CudaCodegenConfig`](types.md#t3134)。插件初始化时一同保存编译设置与宿主 LLVM 后端。后续按当前 crate 选择是否出设备包。 [lib.rs L365–369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L365-L369) · [lib.rs L1473–1487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1473-L1487)
- 使用 · 装箱返回 → [`CudaOngoingCodegen`](types.md#t3133)。codegen_crate 保存 LLVM 的进行中任务与对象列表。join_codegen 取回原类型，先等 LLVM，后追加普通对象模块。 [lib.rs L953–996](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L996)
- 使用 · 发现根 → [`DeviceCollector`](types.md#t3121)。先统计 CGU 中的设备符号，再通过 collect_device_functions 新建工作队列。后端本身不长期持有收集器。 [lib.rs L639–659](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L639-L659) · [lib.rs L744–749](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L744-L749) · [collector.rs L1224–1252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1252)

**设计决策**　[D11 让宿主与设备共用前端](D.md#d11) · [D12 从符号建立可达根](D.md#d12) · [D15 跨过 rustc 依赖边界](D.md#d15)

<a id="t3133"></a>

### `CudaOngoingCodegen`　两条路径在链接前汇合

`rustc_codegen_cuda` · [lib.rs L371–374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L371-L374) · [文件研读](../walk/packages/rustc_codegen_cuda/README.md) · [回到本图](#d)

一个类型擦除的宿主任务，外加一组需要链接的对象路径。等标准后端生成完原有模块，再把额外对象作为普通模块追加进去。

**取舍**　拿到对象路径还要解决库归档成员会不会被抽取的问题。锚点要在写对象时就和生成的加载入口配对。

**从这里可以追过来**　[`CudaCodegenBackend`](types.md#t3132) · [`DeviceCodegenResult`](types.md#t3124)

**设计决策**　[D11 让宿主与设备共用前端](D.md#d11) · [D35 跨函数传播后再导出](D.md#d35) · [G11 把声明、策略与证据对齐](G.md#g11)

<a id="t3127"></a>

### `DeviceCodegenConfig`　本 crate 的设备输出

`rustc_codegen_cuda` · [device_codegen.rs L349–368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L349-L368) · [文件研读](../walk/packages/rustc_codegen_cuda/2577-device_codegen.rs.md) · [回到本图](#d)

输出名、目录和几个观察点都已具体化。桥接代码再从 rustc 会话补上调试策略，读取浮点和目标选项，交给导入器。

**取舍**　两个 rustc 进程可能共用一个输出名。输出锁要跨过写出到读回的整个区间，单独保护一次 write 无法防止中途覆盖。

- 使用 · 补充策略 → [`PipelineConfig`](types.md#t2446)。从当前编译会话和环境补上设备架构、调试和数值语义。加入本次 crate 的全局命名区分值。 [device_codegen.rs L1032–1046](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1032-L1046) · [device_codegen.rs L1246–1285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1246-L1285)

**从这里可以追过来**　[`CudaCodegenConfig`](types.md#t3134)

**设计决策**　[D11 让宿主与设备共用前端](D.md#d11) · [D15 跨过 rustc 依赖边界](D.md#d15)

<a id="t3121"></a>

### `DeviceCollector`　追踪被设备调用的实例

`rustc_codegen_cuda` · [collector.rs L1629–1657](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1629-L1657) · [回到本图](#d)

用待办队列和已见符号处理重复及递归。另存已用导出名和首次发现位置，让重复实例判断、外部命名和错误归属各有依据。

**取舍**　泛型函数的同一个 DefId 能有多个具体实例。用 DefId 去重会漏掉实际需要的代码。没有调用边的显式导出还要另外加根。

- 使用 · 完成收集 → [`CollectionResult`](types.md#t3116)。collect 消费收集器并移出结果。外围再补跨包合并标志与 Tile 描述。 [collector.rs L1730–1746](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1746) · [collector.rs L1816–1838](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1816-L1838) · [collector.rs L1443–1447](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1443-L1447)
- 字段 · 排队处理 → [`CollectedFunction`](types.md#t3113)。worklist 和 result 都存收集器版本的函数。诊断来源使用与去重相同的符号身份。 [collector.rs L1629–1645](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1629-L1645) · [collector.rs L1730–1745](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1745)
- 字段 · 另行去重 → [`DeviceExternDecl`](types.md#t3114)（补充）。收集的 extern 以 DefId 去重，再用定义查不可展开栈的 C 调用约定、参数和返回类型。 [collector.rs L1644–1649](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1644-L1649) · [device_codegen.rs L970–1007](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L970-L1007)

**从这里可以追过来**　[`CudaCodegenBackend`](types.md#t3132)

**设计决策**　[D12 从符号建立可达根](D.md#d12) · [D13 按具体实例稳定排序](D.md#d13) · [D14 只遍历可达的设备分支](D.md#d14)

<a id="t3116"></a>

### `CollectionResult`　要生成哪些定义与声明

`rustc_codegen_cuda` · [collector.rs L528–548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548) · [回到本图](#d)

除了可达函数与外部声明，还保存延迟合并需求和 Tile 导出描述。它们决定能否提前变成最终二进制，哪些数据另写给 tilelib。

**取舍**　局部实例已经齐备，仍可能依赖其他包。太早把它们各自封成最终 cubin，就失去了后续合并和解析符号的机会。

- 字段 · 外部声明 → [`DeviceExternDecl`](types.md#t3114)。设备外部定义可能还在别处。只要这组声明非空就要传给提前编译的条件检查。 [collector.rs L486–495](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L486-L495) · [collector.rs L528–548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548) · [lib.rs L751–760](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L751-L760)
- 字段 · 可达定义 → [`CollectedFunction`](types.md#t3113)（补充）。functions 持有全部已收集实例。标记为 kernel 的那部分还将成为预期可加载的入口。 [collector.rs L528–548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548) · [lib.rs L773–778](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L773-L778)

**从这里可以追过来**　[`DeviceCollector`](types.md#t3121)

**设计决策**　[D12 从符号建立可达根](D.md#d12) · [D14 只遍历可达的设备分支](D.md#d14) · [D15 跨过 rustc 依赖边界](D.md#d15)

<a id="t2446"></a>

### `PipelineConfig`　导入器接收的完整策略

`mir-importer` · [pipeline.rs L190–271](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L190-L271) · [回到本图](#d)

以本次生成的设置为基础，加入架构及来源、FMA 策略、调试静态量和模块区分值。决定应该输出哪种产物，也决定哪些信息还能留给下一步。

**取舍**　只靠函数名给全局量命名不够。共享依赖在不同 crate 中各生成一份时，加载器可能要把两份 PTX 拼在一起。

- 使用 · 决定输出 → [`CompilationResult`](types.md#t2445)。同一组输出候选路径会随编译策略选中不同产物。返回时路径与类别成对出现。 [pipeline.rs L677–719](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L677-L719) · [pipeline.rs L729–749](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L729-L749)

**从这里可以追过来**　[`DeviceCodegenConfig`](types.md#t3127)

**设计决策**　[D15 跨过 rustc 依赖边界](D.md#d15) · [D21 先还原可达控制流](D.md#d21) · [D35 跨函数传播后再导出](D.md#d35)

<a id="t3113"></a>

### `CollectedFunction`　收集器中的具体函数

`rustc_codegen_cuda` · [collector.rs L461–479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L461-L479) · [回到本图](#d)

第一份同名类型仍握着带编译上下文生命期的 rustc_middle 实例、是否是 kernel 和导出名。后两项分别控制入口类别和外部身份。

**取舍**　宿主为了让收集器看见泛型实例而设置的禁止内联，若原样带到设备端，会限制设备优化。桥接层要分辨属性的意图。

- 使用 · 换实例 → [`CollectedFunction`](types.md#t2439)。rustc_internal::stable 转换实例。连同导出名和 kernel 标记加入作用域、语句、后继和内联意图。无实际作用的析构 shim 在这里还有一道过滤。 [device_codegen.rs L1178–1231](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1178-L1231) · [pipeline.rs L73–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L73-L105)
- 使用 · 按实例算 → [`DeviceMonoReachability`](types.md#t3110)（补充）。转换之前仍能取得每个实例的 rustc MIR，据此计算分支。不同泛型特化的后继可以不同。 [collector.rs L201–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L201-L219) · [device_codegen.rs L1124–1127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127)

**从这里可以追过来**　[`DeviceCollector`](types.md#t3121) · [`CollectionResult`](types.md#t3116)

**设计决策**　[D12 从符号建立可达根](D.md#d12) · [D13 按具体实例稳定排序](D.md#d13) · [D15 跨过 rustc 依赖边界](D.md#d15)

<a id="t3114"></a>

### `DeviceExternDecl`　外部设备函数的承诺

`rustc_codegen_cuda` · [collector.rs L486–495](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L486-L495) · [回到本图](#d)

声明只记录 DefId、导出名和效果。桥接时仍有 TyCtxt，可以检查调用约定、递归剥离透明类型，并按参数、返回和所指内存区分表示。

**取舍**　同为布尔值，按值时在此路径用带零扩展的 i1，作为内存里的值则用 i8。这里讨论的是外部设备调用，启动入口另有打包规则。

**从这里可以追过来**　[`CollectionResult`](types.md#t3116) · [`DeviceCollector`](types.md#t3121)

**设计决策**　[D15 跨过 rustc 依赖边界](D.md#d15) · [D31 分清胖指针与地址空间](D.md#d31) · [D32 在类型还在时查读写](D.md#d32)

<a id="t2445"></a>

### `CompilationResult`　明确写出要消费的文件

`mir-importer` · [pipeline.rs L168–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L168-L187) · [回到本图](#d)

导入器交还的关键是一对产物类别和确切路径。另有目标、启动上限、警告及浮点策略。展开下方的混合参数例子，可以对照两种实际入口。

**取舍**　.ptx 路径字段可能仍有值而文件并不存在。按候选文件名猜测会误拿旧 PTX。IR 模式先发选项与预期内核，最后发布目标记录。

- 使用 · 返回结果 → [`DeviceCodegenResult`](types.md#t3124)。内层成功后从确切路径读取字节，保留策略和警告，只有 PTX 另行尝试 UTF-8 解码。 [device_codegen.rs L1311–1326](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1311-L1326) · [device_codegen.rs L1343–1353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1343-L1353)
- 使用 · 按路径读 → [`DeviceCodegenArtifact`](types.md#t3126)（补充）。先映射格式再读 artifact_path。回归测试在同一目录保留旧 PTX，确认实际选中声明的 NVVM IR。 [device_codegen.rs L1402–1425](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1425) · [device_codegen.rs L1479–1505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1479-L1505)

**从这里可以追过来**　[`PipelineConfig`](types.md#t2446) · [`CollectedFunction`](types.md#t2439)

**设计决策**　[D15 跨过 rustc 依赖边界](D.md#d15) · [D31 分清胖指针与地址空间](D.md#d31) · [D35 跨函数传播后再导出](D.md#d35)

<a id="t2439"></a>

### `CollectedFunction`　导入器中的具体函数

`mir-importer` · [pipeline.rs L73–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L73-L105) · [回到本图](#d)

第二份同名类型拥有 rustc_public 实例。另有块数、实际后继边、内联意图、作用域和语句调试记录。这样导入器无需重新执行 rustc 的全部判断。

**取舍**　桥接两边的块和语句编号必须对应。参数进入 LLVM 前又要换一次编号。下面选一个 Rust 参数，追踪它占据的物理位置。

- 使用 · 逐一翻译 → [`CompilationResult`](types.md#t2445)。输入函数依次被翻译、验证、收拢到模块。输出按入口名保留源 launch bounds，用于稍后的资源报告。 [pipeline.rs L594–635](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L594-L635) · [pipeline.rs L653–666](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L653-L666) · [pipeline.rs L706–727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L706-L727)

**从这里可以追过来**　[`CollectedFunction`](types.md#t3113) · [`DeviceMonoReachability`](types.md#t3110)

**设计决策**　[D15 跨过 rustc 依赖边界](D.md#d15) · [D21 先还原可达控制流](D.md#d21) · [D22 证明只读再提取字段](D.md#d22) · [D31 分清胖指针与地址空间](D.md#d31)

<a id="t3110"></a>

### `DeviceMonoReachability`　带上允许通过的边

`rustc_codegen_cuda` · [collector.rs L176–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L176-L179) · [回到本图](#d)

记录原始块数和每个块在本次特化下的后继。对运行期检查按设备策略另选目标。导入器可以交叉核对，再按具体设备能力收窄。

**取舍**　只看通用函数体的所有分支，会把明知不可达的调用当成设备依赖。只带可达块集合又会丢掉哪个前驱能走到哪个后继。

- 使用 · 复制后继 → [`CollectedFunction`](types.md#t2439)。导入器取得块数和各块后继列表的副本。原始结构本身没有作为字段嵌进去。 [collector.rs L181–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L181-L219) · [device_codegen.rs L1124–1127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127) · [device_codegen.rs L1219–1228](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1219-L1228)

**从这里可以追过来**　[`CollectedFunction`](types.md#t3113)

**设计决策**　[D14 只遍历可达的设备分支](D.md#d14) · [D15 跨过 rustc 依赖边界](D.md#d15) · [D21 先还原可达控制流](D.md#d21)

<a id="t3124"></a>

### `DeviceCodegenResult`　将代码与诊断交还插件

`rustc_codegen_cuda` · [device_codegen.rs L289–330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L289-L330) · [文件研读](../walk/packages/rustc_codegen_cuda/2577-device_codegen.rs.md) · [回到本图](#d)

除了可选载荷，还要保存导出的调试级别、FMA 策略、上限和循环注解警告。提前编译时资源用量能够重新关联到源码里的内核。

**取舍**　路径只是记录。若文件不存在，读回阶段可以返回空载荷，但必须出包的外层会在宿主编译前拒绝它。

- 字段 · 可选载荷 → [`DeviceCodegenArtifact`](types.md#t3126)。文件不存在时内部结果可以没有 artifact。这个可选性到要求设备包的外层就结束了。 [device_codegen.rs L309–329](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L309-L329) · [lib.rs L883–914](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L914)
- 使用 · 嵌入对象 → [`CudaOngoingCodegen`](types.md#t3133)（补充）。载荷经设备包序列化后写成宿主可链接对象。跨到 join 阶段的是对象文件路径，设备模块尚未在运行时加载。 [lib.rs L883–903](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L903) · [lib.rs L953–961](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L961) · [lib.rs L1108–1124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1108-L1124)

**从这里可以追过来**　[`CompilationResult`](types.md#t2445)

**设计决策**　[D11 让宿主与设备共用前端](D.md#d11) · [D15 跨过 rustc 依赖边界](D.md#d15) · [D35 跨函数传播后再导出](D.md#d35)

<a id="t3126"></a>

### `DeviceCodegenArtifact`　携带实际待嵌入字节

`rustc_codegen_cuda` · [device_codegen.rs L340–344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L340-L344) · [文件研读](../walk/packages/rustc_codegen_cuda/2577-device_codegen.rs.md) · [回到本图](#d)

选中一个产物之后把它读入内存，保留文件名和格式。外层决定原样封装或经严格检查再替换为提前编译的 cubin。

**取舍**　若磁盘上有同名的旧 PTX，读回逻辑只看流水线声明的路径。这个约束有放置旧文件的专门回归测试。

- 字段 · 格式标签 → [`DeviceCodegenArtifactKind`](types.md#t3125)。kind 与字节同在。由它选择包内的 payload 类型，不用识别扩展名。 [device_codegen.rs L332–344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L332-L344) · [lib.rs L1063–1074](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1063-L1074)

**从这里可以追过来**　[`DeviceCodegenResult`](types.md#t3124) · [`CompilationResult`](types.md#t2445)

**设计决策**　[D15 跨过 rustc 依赖边界](D.md#d15) · [D35 跨函数传播后再导出](D.md#d35)

<a id="t3125"></a>

### `DeviceCodegenArtifactKind`　区分文本、中间码与成品

`rustc_codegen_cuda` · [device_codegen.rs L333–338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L333-L338) · [文件研读](../walk/packages/rustc_codegen_cuda/2577-device_codegen.rs.md) · [回到本图](#d)

四个格式标签是下游共用的词汇。这里把导入器的类别映射成插件自己的类别，再交给打包和加载协议。

**取舍**　枚举含四项并不表示每条编译路径都能直接生成四种文件。当前 run_pipeline 返回分支列出 PTX、NVVM IR 和 cubin。

**从这里可以追过来**　[`DeviceCodegenArtifact`](types.md#t3126)

**设计决策**　[D15 跨过 rustc 依赖边界](D.md#d15) · [D35 跨函数传播后再导出](D.md#d35)

<a id="e"></a>

## E　张量、特化与启动检查

**同样大小的输入会编译三次，大小不同的输入却能共用一个键？**　先从视图找真实地址，向右看特化条件。下方的缓存同时交回代码和条件。最底一排含可选的 CPU 准备流程。

[![张量、特化与启动检查](types-E.svg)](types-E.svg)

[`StorageHandle`](types.md#t4490) · [`Tensor`](types.md#t4495) · [`Partition`](types.md#t4485) · [`LaunchSite`](types.md#t4514) · [`TensorView`](types.md#t4498) · [`SpecializationBits`](types.md#t4159) · [`SiteResolution`](types.md#t4515) · [`TileLibrarySnapshot`](types.md#t4173) · [`TileFunctionKey`](types.md#t4511) · [`Validator`](types.md#t12) · [`KernelBinary`](types.md#t4516) · [`Specialization`](types.md#t4513) · [`CompiledKernel`](types.md#t13) · [`PreparedKernel`](types.md#t4534) · [`KernelCompileJob`](types.md#t4533)

<a id="t4490"></a>

### `StorageHandle`　能写之前先查底层别名

`cutile` · [tensor.rs L546–549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L546-L549) · [文件研读](../walk/packages/cutile/5346-tensor.rs.md) · [回到本图](#e)

同一个存储句柄内部有实际存储和独立的用户所有者计数。即便另一个视图有自己的形状，存储仍可能共享。

**取舍**　异步保活的内部引用也会增加一些计数。仅凭外层 Arc 剩一个持有人，无法证明当前可以独占底层分配。

**从这里可以追过来**　[`Tensor`](types.md#t4495)

**设计决策**　[A31 登记整块分配的读写](A.md#a31) · [E21 从步长算可达跨度](E.md#e21) · [E23 给分区规定覆盖权限](E.md#e23)

<a id="t4495"></a>

### `Tensor`　把数据位置和解释绑在一起

`cutile` · [tensor.rs L859–865](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865) · [文件研读](../walk/packages/cutile/5346-tensor.rs.md) · [回到本图](#e)

存储、形状、步长和特化信息同时移动。把元素个数和布局分开，使连续变形与带洞切片能有不同的准入条件。

**取舍**　长度四、步长十的 f32 在逻辑上只有 16 字节，最后一个元素的末尾却在第 124 字节。外部所有者要提供后一个范围。

- 字段 · 持有 → [`StorageHandle`](types.md#t4490)。张量把 StorageHandle 放在自己里面，内部可共享分配。再查存储是否唯一，才能交出可写分区。 [tensor.rs L536–585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L536-L585) · [tensor.rs L859–865](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865)
- 字段 · 自带提示 → [`SpecializationBits`](types.md#t4159)（补充）。自有张量也带一份 spec。带偏移的视图不能直接照搬这份记录。 [tensor.rs L859–865](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865) · [tensor.rs L1028–1060](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1028-L1060)

**从这里可以追过来**　[`Partition`](types.md#t4485) · [`TensorView`](types.md#t4498)

**设计决策**　[E21 从步长算可达跨度](E.md#e21) · [E22 偏移后重新计算对齐](E.md#e22) · [E23 给分区规定覆盖权限](E.md#e23)

<a id="t4485"></a>

### `Partition`　输出覆盖了哪些块

`cutile` · [tensor.rs L259–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L259-L269) · [文件研读](../walk/packages/cutile/5346-tensor.rs.md) · [回到本图](#e)

在原对象外面保留分区形状、分区步长和覆盖约束。普通分区提供确切网格，前缀分区只提供每轴上界。

**取舍**　部分覆盖允许保留未写区域。若把上界自动当网格，就替调用者扩大了写入范围。只有前缀约束时推断会拒绝。

- 字段 · 包住输出 → [`Tensor`](types.md#t4495)。Partition 的 object 是泛型字段。这里选取自有 Tensor 或可变借用 Tensor 的实例，不要求所有分区都拥有整张表。 [tensor.rs L259–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L259-L269) · [tensor.rs L1770–1800](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1770-L1800) · [tensor.rs L1829–1843](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1829-L1843)
- 使用 · 借取提示 → [`SpecializationBits`](types.md#t4159)。分区从内层输出借到 spec，按是否单位步长产生 1 或 −1 提示。分区向量还另有用途。 [tensor.rs L2149–2159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2149-L2159) · [tensor.rs L2209–2224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2209-L2224)

**设计决策**　[E13 从入口签名生成启动器](E.md#e13) · [E23 给分区规定覆盖权限](E.md#e23) · [E24 用视图边界约束网格](E.md#e24)

<a id="t4514"></a>

### `LaunchSite`　记住最近的一次解析

`cutile` · [tile_kernel.rs L459–461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L459-L461) · [文件研读](../walk/packages/cutile/5347-tile_kernel.rs.md) · [回到本图](#e)

每个生成的启动位置只存最近一项，读锁下比较变化的条件。相同就取函数和校验器，省去构造完整键、查询工具链和编译的成本。

**取舍**　来回切换两种特化会不断更换这一项，进程内共享缓存仍可命中。已热的启动点也不会逐次重读工具链环境。

- 字段 · 只存一项 → [`SiteResolution`](types.md#t4515)。一个读写锁包住 Option 和 Arc。读取查世代与实际条件。替换只改本站点，其他线程仍可从全局找到各自特化。 [tile_kernel.rs L459–482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L459-L482) · [tile_kernel.rs L520–553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L520-L553) · [launch_site.rs L42–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L42-L91)

**设计决策**　[E31 用实际条件确定特化](E.md#e31) · [E32 启动点和进程分层查找](E.md#e32)

<a id="t4498"></a>

### `TensorView`　从起点算对齐

`cutile` · [tensor.rs L1615–1621](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621) · [文件研读](../walk/packages/cutile/5346-tensor.rs.md) · [回到本图](#e)

视图借用基张量，拥有自己的形状、步长、累计字节偏移与特化信息。继续切片或变形后，实际传给设备的指针与产生对齐提示的指针必须相同。

**取舍**　固定 128×128 输出，输入只移一个 f32，原先 16 字节的对齐就只剩 4 字节。换到第 3 个偏移，又会与第 1 个共用一类。

- 字段 · 借用基底 → [`Tensor`](types.md#t4495)。视图借用 base。提交时保活基存储，实际地址却是基指针加本视图的累计偏移。 [tensor.rs L1615–1621](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621) · [tensor.rs L2510–2536](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2510-L2536)
- 字段 · 保存提示 → [`SpecializationBits`](types.md#t4159)。1、3、5 个 f32 的偏移都让地址只剩 4 字节对齐，视图按实际偏移重算这份记录。 [tensor.rs L1615–1621](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621) · [tensor.rs L1655–1709](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1655-L1709) · [specialization.rs L151–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L151-L171)

**设计决策**　[E21 从步长算可达跨度](E.md#e21) · [E22 偏移后重新计算对齐](E.md#e22) · [E31 用实际条件确定特化](E.md#e31)

<a id="t4159"></a>

### `SpecializationBits`　只留下代码用得到的差异

`cutile-compiler` · [specialization.rs L92–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L92-L105) · [文件研读](../walk/packages/cutile-compiler/5199-specialization.rs.md) · [回到本图](#e)

长度、步长的整除性按元素算，地址整除性按字节算。还记录哪些轴的步长为一以及元素间是否有不重叠保证。

**取舍**　对齐提示封顶为 16，能合并一批地址，却不能据此保证跨张量访问合法。视图的实际长度和入口检查仍要保留。

**从这里可以追过来**　[`TensorView`](types.md#t4498) · [`Partition`](types.md#t4485) · [`TileFunctionKey`](types.md#t4511) · [`Tensor`](types.md#t4495) · [`SiteResolution`](types.md#t4515)

**设计决策**　[E22 偏移后重新计算对齐](E.md#e22) · [E24 用视图边界约束网格](E.md#e24) · [E31 用实际条件确定特化](E.md#e31)

<a id="t4515"></a>

### `SiteResolution`　缓存命中要取回什么

`cutile` · [tile_kernel.rs L465–482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L465-L482) · [文件研读](../walk/packages/cutile/5347-tile_kernel.rs.md) · [回到本图](#e)

把同次解析所得函数和校验器放进同一份记录。另存设备、世代、特化条件、选项和库快照。一个命中就能拿到配对的两份结果。

**取舍**　缓存清理须在执行静止后进行，世代变化只会使下次查询失效。它不会阻塞正在运行的 GPU 工作。

- 字段 · 检查变化 → [`TileLibrarySnapshot`](types.md#t4173)。有链接时核对各文件与库世代，没有链接时可丢弃文件列表，只查世代。 [tile_kernel.rs L477–481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L477-L481) · [tile_kernel.rs L530–543](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L530-L543) · [tile_library.rs L428–452](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L428-L452)
- 字段 · 复用条件 → [`Validator`](types.md#t12)。启动点交回校验器。保留的是检查规则，实际判断使用此次形状和网格。 [tile_kernel.rs L479–482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L479-L482) · [tile_kernel.rs L534–543](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L534-L543) · [tile_kernel.rs L1332–1356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1332-L1356)
- 字段 · 比较提示 → [`SpecializationBits`](types.md#t4159)（补充）。按向量长度和每一项相等进行检查，步长是否为一也包含在内。 [tile_kernel.rs L465–481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L465-L481) · [tile_kernel.rs L532–540](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L532-L540)

**从这里可以追过来**　[`LaunchSite`](types.md#t4514)

**设计决策**　[E32 启动点和进程分层查找](E.md#e32) · [E35 装载成功仍要校验实参](E.md#e35)

<a id="t4173"></a>

### `TileLibrarySnapshot`　让查键与链接使用同一批库

`cutile-compiler` · [tile_library.rs L388–396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L388-L396) · [文件研读](../walk/packages/cutile-compiler/5202-tile_library.rs.md) · [回到本图](#e)

保存默认库世代和按路径解析过的依赖。内存键用摘要，真正调用外部函数时再取链接列表。编译结束还要检查文件是否发生变化。

**取舍**　检查依赖文件戳。Windows 分支拿不到 Unix 的设备号、inode 和变化时间。只对比文件戳不能证明任意两份内容相同。

- 使用 · 提供摘要 → [`TileFunctionKey`](types.md#t4511)。构键时从选项里移除原始库列表，另收归并后的摘要。相同内容的同一规范路径不会因不同写法制造两次安装。 [tile_kernel.rs L396–427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L396-L427) · [tile_library.rs L403–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L403-L418)
- 使用 · 按需链接 → [`KernelBinary`](types.md#t4516)。模块真正有外部调用才需要链接列表。所选列表进入 TileirasOptions，二进制另存是否实际链接。 [tile_kernel.rs L901–924](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L901-L924) · [tile_library.rs L324–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L346)

**从这里可以追过来**　[`SiteResolution`](types.md#t4515) · [`Specialization`](types.md#t4513) · [`PreparedKernel`](types.md#t4534)

**设计决策**　[E31 用实际条件确定特化](E.md#e31) · [E34 持久化按实际输入复用](E.md#e34)

<a id="t4511"></a>

### `TileFunctionKey`　进程内判等的完整依据

`cutile` · [tile_kernel.rs L123–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L123-L151) · [文件研读](../walk/packages/cutile/5347-tile_kernel.rs.md) · [回到本图](#e)

完整键含模块与入口、泛型、张量与标量提示、常量网格、选项、设备和工具身份。用整个结构判等。相同提示下原始尺寸能变化。

**取舍**　模块源摘要不包含任意依赖模块的内容。跨进程保存结果时还要对照实际序列化字节码、目标和链接输入。

- 字段 · 按名保存 → [`SpecializationBits`](types.md#t4159)。完整键含命名的 spec_args。另有 scalar_hints 和 stride_args。原始张量地址不作为逐次变化的身份。 [tile_kernel.rs L123–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L123-L131) · [tile_kernel.rs L412–421](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L412-L421) · [specialization.rs L91–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L91-L105)
- 使用 · 索引全局表 → [`CompiledKernel`](types.md#t13)（补充）。表按整个键定位共享槽，槽完成后才能取已安装内核。显示用短摘要不充当表的真实键。 [tile_kernel.rs L562–594](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L562-L594) · [tile_kernel.rs L708–727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L708-L727) · [tile_kernel.rs L1162–1166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1162-L1166)

**从这里可以追过来**　[`TileLibrarySnapshot`](types.md#t4173) · [`Specialization`](types.md#t4513) · [`PreparedKernel`](types.md#t4534)

**设计决策**　[E31 用实际条件确定特化](E.md#e31) · [E32 启动点和进程分层查找](E.md#e32) · [E34 持久化按实际输入复用](E.md#e34)

<a id="t12"></a>

### `Validator`　把证明留到实参到齐

`cuda-async` · [device_context.rs L83–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L83-L90) · [回到本图](#e)

参数约束和主机启动谓词一起交回。重复用同一段代码时，把本次根形状、内核可见视图和真实网格代入。

**取舍**　下方 36 对形状都使用同一个缓存键。其中 15 对没有足够的行块。上一组通过检查，不能让下一组免检。

**从这里可以追过来**　[`SiteResolution`](types.md#t4515) · [`KernelBinary`](types.md#t4516) · [`CompiledKernel`](types.md#t13)

**设计决策**　[E15 独立编译出 IR 与启动规则](E.md#e15) · [E24 用视图边界约束网格](E.md#e24) · [E25 安排剩余检查的位置](E.md#e25) · [E35 装载成功仍要校验实参](E.md#e35)

<a id="t4516"></a>

### `KernelBinary`　主机上已经有可加载字节

`cutile` · [tile_kernel.rs L789–800](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L789-L800) · [文件研读](../walk/packages/cutile/5347-tile_kernel.rs.md) · [回到本图](#e)

先保存 cubin、字节码、有效参数、目标能力、第二阶段来源和校验器。普通启动与实验性准备任务都能使用这份结构。

**取舍**　从磁盘读出的 cubin 仍可能被驱动拒绝。保留原字节码才有机会删除准确的条目并绕过读缓存再编译一次。

- 字段 · 携带条件 → [`Validator`](types.md#t12)。完成前端编译后才取校验器。部分需要主机在启动时执行的检查，直到编译具体访问时才能发现。 [tile_kernel.rs L789–800](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L789-L800) · [tile_kernel.rs L852–869](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L852-L869) · [tile_kernel.rs L913–924](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L913-L924)
- 使用 · 加载模块 → [`CompiledKernel`](types.md#t13)（补充）。根据来源选择是否重试，在正确的设备加载并查入口，交还模块、函数和原校验器。 [tile_kernel.rs L928–951](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L951) · [tile_kernel.rs L961–1007](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L961-L1007) · [tile_kernel.rs L1026–1033](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1026-L1033)

**从这里可以追过来**　[`TileLibrarySnapshot`](types.md#t4173) · [`Specialization`](types.md#t4513) · [`PreparedKernel`](types.md#t4534)

**设计决策**　[E33 序列化前协商能力](E.md#e33) · [E34 持久化按实际输入复用](E.md#e34) · [E35 装载成功仍要校验实参](E.md#e35)

<a id="t4513"></a>

### `Specialization`　先解决身份，按需恢复源码

`cutile` · [tile_kernel.rs L310–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L319) · [文件研读](../walk/packages/cutile/5347-tile_kernel.rs.md) · [回到本图](#e)

保存 L1 键、可延后调用的模块 AST 构造函数、设置和库快照。只看已有特化的 L1 键，不需要跑前端。

**取舍**　对启动器求键仍可能执行输入操作。对已有特化求 L2 键还要跑前端生成字节码。三个入口的成本要分开估算。

- 字段 · 保存键 → [`TileFunctionKey`](types.md#t4511)。读取已有的 L1 结构时完全不调用 AST 提供者。该性质有一个遇调用就 panic 的反例测试。 [tile_kernel.rs L310–330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L330) · [tile_kernel.rs L2380–2395](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L2380-L2395)
- 使用 · 未命中编译 → [`KernelBinary`](types.md#t4516)。普通流程在 OnceCell 的初始化闭包内才恢复模块并求二进制。启用实验特性后可以加入相同键的 CPU 任务。 [tile_kernel.rs L1146–1195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1146-L1195) · [tile_kernel.rs L913–924](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L913-L924)
- 字段 · 保存快照 → [`TileLibrarySnapshot`](types.md#t4173)（补充）。完整键用摘要，特化对象本身保留解析后的快照，避免编译阶段又去解析出不同结果。 [tile_kernel.rs L310–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L319) · [tile_kernel.rs L402–432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L402-L432)

**从这里可以追过来**　[`KernelCompileJob`](types.md#t4533)

**设计决策**　[E11 宏从一份模块分出两路](E.md#e11) · [E12 注册后沿依赖恢复程序](E.md#e12) · [E31 用实际条件确定特化](E.md#e31) · [E34 持久化按实际输入复用](E.md#e34)

<a id="t13"></a>

### `CompiledKernel`　把已加载模块和检查放在一起

`cuda-async` · [device_context.rs L126–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L126-L130) · [回到本图](#e)

cuda-async 定义已加载模块、函数和校验器的组合，cuTile 持有按键索引它的表。这样共享运行时无需依赖上层编译器自己的键类型。

**取舍**　装载成功只证明取得了可查询的模块和入口。每次提交前的网格、实参、保活和跨流访问仍要重新处理。

- 字段 · 同次加载 → [`Validator`](types.md#t12)。模块与函数随校验器一起缓存。把这份对象的定义与索引位置分开，避免下层依赖上游编译器类型。 [device_context.rs L120–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L120-L130) · [tile_kernel.rs L1026–1033](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1026-L1033)

**从这里可以追过来**　[`PreparedKernel`](types.md#t4534) · [`TileFunctionKey`](types.md#t4511) · [`KernelBinary`](types.md#t4516)

**设计决策**　[E32 启动点和进程分层查找](E.md#e32) · [E35 装载成功仍要校验实参](E.md#e35) · [B11 区分选流、查池与提交](B.md#b11)

<a id="t4534"></a>

### `PreparedKernel`　准备好，尚可选择何时安装

`cutile` · [preparation.rs L134–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L139) · [文件研读](../walk/packages/cutile/5349-preparation.rs.md) · [回到本图](#e)

实验特性下，准备者保留共享二进制、原键、有效选项和库快照。可以显式安装，也可以保留它直到一次普通启动接手。

**取舍**　install 返回 true 表示已有安装可复用。为 false 时恰好是本次完成安装。CPU 结果被丢弃也不代表已加载的设备模块同时卸载。

- 字段 · 共享产物 → [`KernelBinary`](types.md#t4516)。SharedBinary 是携带租约的 Artifact。主机产物在准备结果被持有时仍可由普通启动使用。 [preparation.rs L11–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L11-L23) · [preparation.rs L127–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L127-L139) · [compilation_flights.rs L85–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L85-L96)
- 使用 · 按键安装 → [`CompiledKernel`](types.md#t13)。安装前再核实环境，进入同一个全局槽。已有结果时会复用，真正安装才增加计数。 [preparation.rs L167–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L204) · [pipeline_preparation.rs L185–213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L185-L213)
- 字段 · 安装身份 → [`TileFunctionKey`](types.md#t4511)（补充）。准备与安装都按同一键。不能拿一个已准备的 cubin 去填另一种特化的槽。 [preparation.rs L134–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L144) · [preparation.rs L167–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L175)
- 字段 · 再次核对 → [`TileLibrarySnapshot`](types.md#t4173)（补充）。在耗时的准备到前台安装之间，重新构建过的库可能使结果失效。安装后还有一次校验。 [preparation.rs L134–155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L155) · [preparation.rs L185–193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L185-L193)

**从这里可以追过来**　[`KernelCompileJob`](types.md#t4533)

**设计决策**　[E32 启动点和进程分层查找](E.md#e32) · [E34 持久化按实际输入复用](E.md#e34) · [E35 装载成功仍要校验实参](E.md#e35)

<a id="t4533"></a>

### `KernelCompileJob`　将 CPU 编译交给工作线程

`cutile` · [preparation.rs L32–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L32-L36) · [文件研读](../walk/packages/cutile/5349-preparation.rs.md) · [回到本图](#e)

前台先从实际设备取得目标信息与特化。工作线程可按完整键与普通启动共享同一次 CPU 编译，不必接管 CUDA 上下文。

**取舍**　实验特性才有这条路。等待者取消不应终止负责人的工作。负责人中断时仍在等待的线程可以用自己的闭包接手。

- 字段 · 捕获输入 → [`Specialization`](types.md#t4513)。前台核对架构和汇编器身份，捕获有效选项。真正 AST 的创建留给赢得编译权的那一个线程。 [preparation.rs L25–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L25-L58)
- 使用 · 准备完成 → [`PreparedKernel`](types.md#t4534)。成功后得到一个未必已装入 GPU 的结果。测试在独立工作线程的两次上下文查询都得到空。 [preparation.rs L79–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L79-L118) · [pipeline_preparation.rs L161–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L161-L183)

**设计决策**　[E15 独立编译出 IR 与启动规则](E.md#e15) · [E32 启动点和进程分层查找](E.md#e32) · [E34 持久化按实际输入复用](E.md#e34)

<a id="f"></a>

## F　线程分工与真实访存

**线程拿到的四个格子都不相邻，为什么仍能一次搬完？**　先从左上沿线程任务走到中间的验证计划。底部两行解释地址，右边追到实际导出的指令。

[![线程分工与真实访存](types-F.svg)](types-F.svg)

[`TiledCopy`](types.md#t3191) · [`GlobalCopyTensor`](types.md#t3189) · [`GmemMatrix`](types.md#t3186) · [`ThrCopy`](types.md#t3192) · [`SharedTensor`](types.md#t3190) · [`SmemTile`](types.md#t3187) · [`CuteCopyG2SOp`](types.md#t3529) · [`CooperativeCopyPlan`](types.md#t3171) · [`CopyTranslation`](types.md#t1176) · [`IntTuple`](types.md#t3170) · [`Layout`](types.md#t3149) · [`Emitter`](types.md#t1177) · [`OffsetUnit`](types.md#t3143) · [`ComposedLayout`](types.md#t3145) · [`Swizzle`](types.md#t3169)

<a id="t3191"></a>

### `TiledCopy`　把全块分工写进类型

`cute-rs` · [tiled.rs L160–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L160-L163) · [文件研读](../walk/packages/cute-rs/2752-tiled.rs.md) · [回到本图](#f)

指令宽度、线程布局、值布局和源块布局都进入泛型。计划值不占运行时空间。目的布局留给调用时的共享张量。

**取舍**　new 没有创建一张经过验证的表。只有实际组合确定并进入编译器后，才有足够信息检查两侧物理地址。

- 使用 · 选择线程 → [`ThrCopy`](types.md#t3192)。计划被借用，给出的线程号存在返回值里。测试分别检查零大小、u32 大小和编号原样保留。 [tiled.rs L160–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L160-L192) · [tiled.rs L216–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L216-L221) · [tiled.rs L384–410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L384-L410)

**设计决策**　[F21 构造线程和值的布局](F.md#f21) · [F24 把计划写进类型](F.md#f24)

<a id="t3189"></a>

### `GlobalCopyTensor`　给源存储标出元素和角色

`cute-rs` · [tiled.rs L45–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L45-L50) · [文件研读](../walk/packages/cute-rs/2752-tiled.rs.md) · [回到本图](#f)

一个存储单元可装多个逻辑值。用独立的 Element、T 表达编码和底层位容器，再给 A 和 B 分配不同的 Role。

**取舍**　角色只在带标签的接口上能帮忙。直接使用下方的底层载体，调用者仍要核对数据含义。

- 字段 · 保存矩阵 → [`GmemMatrix`](types.md#t3186)。carrier 是一份 GmemMatrix，源端的 PhantomData 令逻辑元素和角色参与静态类型检查。 [tiled.rs L45–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L45-L60) · [cooperative.rs L67–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L67-L77)
- 使用 · 匹配角色 → [`SharedTensor`](types.md#t3190)。同一个 copy 签名要求输入输出共享 Element、T 和 Role。全局行距和共享布局仍可各自表达。 [tiled.rs L244–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L255)

**从这里可以追过来**　[`ThrCopy`](types.md#t3192)

**设计决策**　[F24 把计划写进类型](F.md#f24) · [F33 等数据就绪再执行 MMA](F.md#f33)

<a id="t3186"></a>

### `GmemMatrix`　列数与行距各管一件事

`cute-rs` · [cooperative.rs L68–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L68-L77) · [文件研读](../walk/packages/cute-rs/2750-cooperative.rs.md) · [回到本图](#f)

逻辑列数决定到哪里必须停止读取，物理行距决定下一行的起点。布局类型还能把行距的整除承诺交给编译器。

**取舍**　最后一行即使有额外分配，也不能把 padding 读作矩阵内容。实际传入的行距必须满足类型承诺。

**从这里可以追过来**　[`GlobalCopyTensor`](types.md#t3189) · [`CuteCopyG2SOp`](types.md#t3529)

**设计决策**　[F23 按实际字节验证复制单元](F.md#f23) · [F24 把计划写进类型](F.md#f24)

<a id="t3192"></a>

### `ThrCopy`　选定一个线程的任务

`cute-rs` · [tiled.rs L216–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L216-L221) · [文件研读](../walk/packages/cute-rs/2752-tiled.rs.md) · [回到本图](#f)

get_slice 留下一个 u32。copy 用同一组逻辑元素、存储类型与角色约束源和目的，再向下交出四个参数。

**取舍**　get_slice 原样记下编号。两个线程误传同一编号时，编译器对理想分工的静态证明仍可通过。

- 使用 · 写入 → [`SharedTensor`](types.md#t3190)。从目的视图借出可写的 SmemTile，向下传本线程编号。源和目的都不会被复制成额外的中间张量。 [tiled.rs L244–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263)
- 使用 · 导入操作 → [`CuteCopyG2SOp`](types.md#t3529)。依次经过 copy_g2s 的具名编译入口与 emit_copy_g2s。后者形成一个有九个操作数的方言操作，没有在这一站算完设备地址。 [tiled.rs L257–262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L257-L262) · [cooperative.rs L467–483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L467-L483) · [emit.rs L311–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L311-L331) · [emit.rs L395–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L418)
- 使用 · 读取 → [`GlobalCopyTensor`](types.md#t3189)（补充）。源视图按共享引用传入，复制调用只借出其 GmemMatrix。目标则需要可写借用。 [tiled.rs L244–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263)

**从这里可以追过来**　[`TiledCopy`](types.md#t3191)

**设计决策**　[F21 构造线程和值的布局](F.md#f21) · [F24 把计划写进类型](F.md#f24)

<a id="t3190"></a>

### `SharedTensor`　给既有共享区加上布局

`cute-rs` · [tiled.rs L84–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L84-L89) · [文件研读](../walk/packages/cute-rs/2752-tiled.rs.md) · [回到本图](#f)

把地址、容量和布局与逻辑元素及角色组合。编译器可以从 shared_tensor_overlay 识别这份视图的来源。

**取舍**　封装不会申请共享空间。重用同一段区域前，要等前一次写入和消费都结束，且没有冲突的别名。

- 字段 · 保存视图 → [`SmemTile`](types.md#t3187)。覆盖构造入口把 base 和 capacity 放在同一个 SmemTile。导入时也将这两个值从同一操作的结果取回。 [tiled.rs L84–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L84-L89) · [tiled.rs L131–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L131-L143) · [emit.rs L525–557](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs#L525-L557)
- 使用 · 给出目标图 → [`CooperativeCopyPlan`](types.md#t3171)。共享布局由目的的泛型实参提供。解码明确标为元素单位，和其他静态参数一起交给验证器。 [tiled.rs L244–263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263) · [static_config.rs L460–481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L460-L481) · [static_config.rs L492–519](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L492-L519)

**从这里可以追过来**　[`GlobalCopyTensor`](types.md#t3189) · [`ThrCopy`](types.md#t3192)

**设计决策**　[F24 把计划写进类型](F.md#f24) · [F34 最后一次读完才能释放](F.md#f34) · [F35 跨操作核对来源和顺序](F.md#f35)

<a id="t3187"></a>

### `SmemTile`　有多少位置可以用

`cute-rs` · [cooperative.rs L92–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L92-L99) · [文件研读](../walk/packages/cute-rs/2750-cooperative.rs.md) · [回到本图](#f)

基址和按元素算的容量进入运行时，布局只占类型位置。可以从环形缓冲区的槽号与布局计算当前片段，也能借出一行逐项规约。

**取舍**　复制该描述会指向同一块共享内存。容量必须足以容纳布局里的固定偏移、空洞和重排后的最后一个字节。

- 使用 · 提供目标址 → [`CopyTranslation`](types.md#t1176)。共享指针和容量分别位于第 6 与 7 号操作数。导出使用前者建指针，代码没有依据第 7 项插入运行时边界检查。 [emit.rs L375–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L375-L407) · [cooperative.rs L64–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L64-L66) · [cooperative.rs L102–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L102-L103)

**从这里可以追过来**　[`SharedTensor`](types.md#t3190)

**设计决策**　[F12 区分 size 与 cosize](F.md#f12) · [F24 把计划写进类型](F.md#f24) · [F31 槽号之外再跟踪相位](F.md#f31)

<a id="t3529"></a>

### `CuteCopyG2SOp`　固定四个实参的展开方式

`dialect-cute` · [mod.rs L68–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L68) · [文件研读](../walk/packages/dialect-cute/3016-mod.rs.md) · [回到本图](#f)

导入时展开为九个运行时操作数，另外七个属性保留静态条件。后端无需从 Rust 结构体在内存中的字节排列猜回原意。

**取舍**　这里只检查传入容量的类型，没有生成容量足够的运行时断言。commit、wait 和屏障也在操作外。

- 使用 · 复核计划 → [`CooperativeCopyPlan`](types.md#t3171)。方言先检查宽度与间距承诺，再使用共享验证器。验证结果是本次计算的局部值，操作里保留的是可重建它的属性。 [mod.rs L177–211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L177-L211) · [cooperative.rs L320–342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L342)
- 使用 · 展开源端 → [`GmemMatrix`](types.md#t3186)（补充）。base、rows、cols、leading_dim 是四个单独的值。后端无需追踪构造函数才能计算地址。 [emit.rs L350–361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L350-L361) · [emit.rs L395–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L407) · [mod.rs L37–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L37-L53)
- 使用 · 共享属性 → [`ComposedLayout`](types.md#t3145)（补充）。目标图通过 CuteComposedLayoutAttr 存在操作的属性表，文本表示中保留单位与重排。 [mod.rs L54–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L54-L68) · [mod.rs L92–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L92-L100) · [layout.rs L29–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L29-L47)

**从这里可以追过来**　[`ThrCopy`](types.md#t3192) · [`CopyTranslation`](types.md#t1176)

**设计决策**　[F23 按实际字节验证复制单元](F.md#f23) · [F24 把计划写进类型](F.md#f24) · [F35 跨操作核对来源和顺序](F.md#f35)

<a id="t3171"></a>

### `CooperativeCopyPlan`　一份分工，两份字节图

`cute-layout` · [cooperative.rs L21–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L21-L44) · [文件研读](../walk/packages/cute-layout/2738-cooperative.rs.md) · [回到本图](#f)

线程和值决定逻辑格子。源和目的再独立求物理字节。计划还要查源组不跨行、共享区各字节只有一个写者，最后给出最低容量。

**取舍**　下方可以切换 144 组实测。面板主要检验一个给定字节图上的复制。行主序与按列跳号相配的两组另做了完整计划核对。

- 字段 · 保存分工 → [`Layout`](types.md#t3149)。tv_layout 是普通 Layout。从线程号与局部序号得到格号，同一格号会进入两种不同的存储布局。 [cooperative.rs L19–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L19-L36) · [cooperative.rs L389–414](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L389-L414)
- 字段 · 双边字节图 → [`ComposedLayout`](types.md#t3145)（补充）。源图按行主序，目标图按约定重排。两份都以字节检查，只有目标还要求全部字节写者不冲突。 [cooperative.rs L25–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L25-L30) · [cooperative.rs L436–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L436-L478)

**从这里可以追过来**　[`SharedTensor`](types.md#t3190) · [`CuteCopyG2SOp`](types.md#t3529) · [`CopyTranslation`](types.md#t1176)

**设计决策**　[F21 构造线程和值的布局](F.md#f21) · [F22 逐单元核验完整覆盖](F.md#f22) · [F23 按实际字节验证复制单元](F.md#f23) · [F24 把计划写进类型](F.md#f24)

<a id="t1176"></a>

### `CopyTranslation`　把边缘读取变成字节数

`cuda-oxide-mlir-export` · [cooperative.rs L31–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L31) · [文件研读](../walk/packages/cuda-oxide-mlir-export/856-cooperative.rs.md) · [回到本图](#f)

每个 atom 仍然发出固定宽度的操作。实际能读几个字节由运行时边界决定。越界选安全源基址，零字节读取仍会填满目标。

**取舍**　该翻译路径只接受 f16 或其他两字节载体。即使 4 B 元素在主机验证通过，也不能由此宣称导出器支持它。

- 使用 · 重新求图 → [`CooperativeCopyPlan`](types.md#t3171)。重新核对源操作并取得计划。线程模式生成动态索引，值模式在导出时求值。最后用共享字节图求目的地址。 [cooperative.rs L40–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L63) · [cooperative.rs L72–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L72-L75) · [cooperative.rs L94–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L94-L103)
- 使用 · 组装指令 → [`Emitter`](types.md#t1177)。Emitter 保存源位置和操作列表。翻译器用它生成地址、运行时有效读取量与实际的 NVVM 操作。 [cooperative.rs L64–73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L64-L73) · [cooperative.rs L110–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L110-L135) · [emit.rs L38–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L38-L59)
- 使用 · 读取并翻译 → [`CuteCopyG2SOp`](types.md#t3529)（补充）。注册表把此操作映射到 CopyTranslation。整数 8、32、64 位都在这一条路径上报错。 [registry.rs L19–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs#L19-L29) · [cooperative.rs L40–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L53) · [cooperative.rs L436–468](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L436-L468)

**从这里可以追过来**　[`SmemTile`](types.md#t3187)

**设计决策**　[F23 按实际字节验证复制单元](F.md#f23) · [F24 把计划写进类型](F.md#f24) · [F35 跨操作核对来源和顺序](F.md#f35)

<a id="t3170"></a>

### `IntTuple`　保留坐标的层次

`cute-layout` · [tuple.rs L28–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L28-L33) · [文件研读](../walk/packages/cute-layout/2737-tuple.rs.md) · [回到本图](#f)

叶子是一项整数，分支按序组织子坐标。形状与步长可以复用同一棵树的结构。顶层模式数和全部叶子数可能不同。

**取舍**　flatten 去掉括号后无法知道原先哪些轴属于同一块。需要区分块内和块间的下游必须保留层次。

**从这里可以追过来**　[`Layout`](types.md#t3149)

**设计决策**　[F11 形状解码，步长寻址](F.md#f11) · [F14 分块只改变坐标层次](F.md#f14)

<a id="t3149"></a>

### `Layout`　分开编号、坐标与地址

`cute-layout` · [layout.rs L614–626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L614-L626) · [文件研读](../walk/packages/cute-layout/2729-layout.rs.md) · [回到本图](#f)

这是带两棵整数树的布局值。格号按最左轴先变拆成坐标，步幅才决定具体偏移。按行放的 2×3 矩阵中，格号 1 对应偏移 3。

**取舍**　格子互不重复和地址物理连续是两项检查。先试下方的按列跳号，再把内存布局从线性改成行主序。

- 字段 · 两棵树 → [`IntTuple`](types.md#t3170)。形状给出每层范围，步长给出每层增加一个坐标时的位移。两者需要结构对应。 [layout.rs L614–646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L614-L646) · [tuple.rs L28–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L28-L34)

**从这里可以追过来**　[`CooperativeCopyPlan`](types.md#t3171) · [`Emitter`](types.md#t1177) · [`ComposedLayout`](types.md#t3145)

**设计决策**　[F11 形状解码，步长寻址](F.md#f11) · [F12 区分 size 与 cosize](F.md#f12) · [F13 用组合串联两次映射](F.md#f13) · [F14 分块只改变坐标层次](F.md#f14) · [F21 构造线程和值的布局](F.md#f21)

<a id="t1177"></a>

### `Emitter`　把布局变成动态地址运算

`cuda-oxide-mlir-export` · [emit.rs L39–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L39-L46) · [文件研读](../walk/packages/cuda-oxide-mlir-export/857-emit.rs.md) · [回到本图](#f)

从线程号提取各位，加权求和。共享地址在局部偏移上加入常量，再重排，最后以字节作为 GEP 索引单位。

**取舍**　源指针的 GEP 按元素计，目的按字节计。顺序或尺度一错，计算可能依旧类型正确，却读写了别的位置。

- 使用 · 展开索引 → [`Layout`](types.md#t3149)。生成余数、商、乘与加，复现布局求址。最后一位直接使用剩余的商。 [emit.rs L170–197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L170-L197) · [layout.rs L47–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77)
- 使用 · 生成异或 → [`Swizzle`](types.md#t3169)。按同一套源位掩码生成按位与，随后向指定方向移动，最后和原偏移异或。 [emit.rs L228–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L228-L253) · [swizzle.rs L182–229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L182-L229)
- 使用 · 复现次序 → [`ComposedLayout`](types.md#t3145)（补充）。实际发出的算术由测试解释器执行，取到的目标地址、源地址与有效字节数再与独立预期比较。 [emit.rs L198–227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L198-L227) · [cooperative.rs L470–529](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L470-L529)

**从这里可以追过来**　[`CopyTranslation`](types.md#t1176)

**设计决策**　[F11 形状解码，步长寻址](F.md#f11) · [F15 重排使用相对偏移](F.md#f15) · [F23 按实际字节验证复制单元](F.md#f23)

<a id="t3143"></a>

### `OffsetUnit`　给位移标一个单位

`cute-layout` · [composed.rs L89–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L89-L97) · [文件研读](../walk/packages/cute-layout/2728-composed.rs.md) · [回到本图](#f)

Elements 与 Bytes 区分偏移量的解释方式。转成字节要放大普通步长和固定位移，并移动重排所使用的位域。

**取舍**　一格 4 B 时，保持低两位元素编号不变相当于保持低四位字节编号。不能只改地址而让掩码保持原状。

**从这里可以追过来**　[`ComposedLayout`](types.md#t3145)

**设计决策**　[F12 区分 size 与 cosize](F.md#f12) · [F15 重排使用相对偏移](F.md#f15) · [F23 按实际字节验证复制单元](F.md#f23)

<a id="t3145"></a>

### `ComposedLayout`　组合映射要按顺序做

`cute-layout` · [composed.rs L147–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157) · [文件研读](../walk/packages/cute-layout/2728-composed.rs.md) · [回到本图](#f)

先用外层布局求相对位置，加固定偏移和元素内字节增量，最后执行内层重排。这张图本身不带设备基址。

**取舍**　若先重排元素首地址，再假定其余字节都连续，就无法发现重排把一组字节拆开的情况。

- 字段 · 外层图 → [`Layout`](types.md#t3149)。先找普通布局的结果，在局部相对空间加入增量。整个过程没有用到绝对基址。 [composed.rs L147–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157) · [composed.rs L278–301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L301)
- 字段 · 记录单位 → [`OffsetUnit`](types.md#t3143)。已有字节单位时可直接克隆。从元素转换时，还要按元素宽度调整步长、偏移和位域。 [composed.rs L89–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L89-L101) · [composed.rs L147–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157) · [composed.rs L335–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L335-L365)
- 字段 · 内层重排 → [`Swizzle`](types.md#t3169)。组合后以 Swizzle 改变相对位置。检查逐字节连续性时，增量在重排之前就要加入。 [composed.rs L147–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157) · [composed.rs L278–301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L301) · [swizzle.rs L223–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L223-L249)

**从这里可以追过来**　[`CuteCopyG2SOp`](types.md#t3529) · [`CooperativeCopyPlan`](types.md#t3171) · [`Emitter`](types.md#t1177)

**设计决策**　[F13 用组合串联两次映射](F.md#f13) · [F15 重排使用相对偏移](F.md#f15) · [F23 按实际字节验证复制单元](F.md#f23)

<a id="t3169"></a>

### `Swizzle`　低位保留多少是有意义的

`cute-layout` · [swizzle.rs L90–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L90-L104) · [文件研读](../walk/packages/cute-layout/2735-swizzle.rs.md) · [回到本图](#f)

S〈B,M,S〉让一组源位移动后参与异或。以字节为单位时，M 指出低多少位不会变化。不同位置的重排效果可能不同。

**取舍**　比较相同的 S〈1,3,3〉加 0 和加 64。前者在样本中看不到变化，后者把 64 映成 72，宽 16 的组会失去对齐。

**从这里可以追过来**　[`ComposedLayout`](types.md#t3145) · [`Emitter`](types.md#t1177)

**设计决策**　[F15 重排使用相对偏移](F.md#f15) · [F23 按实际字节验证复制单元](F.md#f23)

<a id="g"></a>

## G　设备包、编译器与链接器

**同一个 kernel 名字，从主机文件到 GPU 要过哪些检查？**　上面两行确定输入与策略，中间按需编译和链接，下面两行核对实际加载的库与跨进程交接信息。

[![设备包、编译器与链接器](types-G.svg)](types-G.svg)

[`ArtifactBundleSpec`](types.md#t2698) · [`ArtifactBundle`](types.md#t2701) · [`OwnedArtifactBundle`](types.md#t2704) · [`ArtifactCompileOptions`](types.md#t2693) · [`FinalizationOptions`](types.md#t271) · [`ExecutionRoute`](types.md#t498) · [`NvvmCompiler`](types.md#t269) · [`Finalizer`](types.md#t264) · [`LtoLinker`](types.md#t267) · [`LoadedNvvmTool`](types.md#t268) · [`MaterializerHandshakeV1`](types.md#t277) · [`LoadedLinkerTool`](types.md#t265) · [`LibNvvm`](types.md#t2376) · [`PinnedToolProvenance`](types.md#t276) · [`LibNvJitLink`](types.md#t2677)

<a id="t2698"></a>

### `ArtifactBundleSpec`　填一份设备包清单

`oxide-artifacts` · [lib.rs L249–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L249-L255) · [文件研读](../walk/packages/oxide-artifacts/README.md) · [回到本图](#g)

记录名字和目标，分别收集载荷与可调用符号。只借用输入，便于生产者复用已有的大段 PTX 或 IR。

**取舍**　能组成清单，还要能通过格式校验、打包进主机对象、让需要它的归档成员真正被取出。

- 使用 · 编码再读 → [`ArtifactBundle`](types.md#t2701)。规格先产生按偏移组织的字节。解析器检查头、版本和总长后，才构成借用视图。 [lib.rs L445–462](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L462) · [lib.rs L547–579](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L547-L579)
- 字段 · 携带 → [`ArtifactCompileOptions`](types.md#t2693)。清单与载荷同时记录收缩和调试承诺，让后续生产和装载阶段可复原同一组策略。 [lib.rs L249–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L249-L255)

**设计决策**　[G22 用普通对象携带设备包](G.md#g22) · [G21 留下尚待解析的引用](G.md#g21)

<a id="t2701"></a>

### `ArtifactBundle`　按偏移借用原始载荷

`oxide-artifacts` · [lib.rs L299–305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L299-L305) · [文件研读](../walk/packages/oxide-artifacts/README.md) · [回到本图](#g)

解析器用长度划界，按固定宽度的记录表定位名字和字节。查询时无须为每个内核再复制一份设备代码。

**取舍**　记录向量仍需分配，底层字节由外部持有。按名字或种类查找只返回第一个匹配项。

- 使用 · 复制持有 → [`OwnedArtifactBundle`](types.md#t2704)。消费记录容器并逐条复制所借数据。新包可以离开原始主机映像的生命周期。 [lib.rs L356–381](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L356-L381)
- 字段 · 保存 → [`ArtifactCompileOptions`](types.md#t2693)（补充）。旧包使用默认策略，新包从头部第 24 字节起解码并检查标志组合。 [lib.rs L299–305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L299-L305) · [lib.rs L576–580](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L576-L580)

**从这里可以追过来**　[`ArtifactBundleSpec`](types.md#t2698)

**设计决策**　[G22 用普通对象携带设备包](G.md#g22) · [G23 先定位包再分派格式](G.md#g23)

<a id="t2704"></a>

### `OwnedArtifactBundle`　脱离原始映像保存

`oxide-artifacts` · [lib.rs L335–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L335-L341) · [文件研读](../walk/packages/oxide-artifacts/README.md) · [回到本图](#g)

把借用字符串和数据转成 String 和 Vec。即使主机文件缓冲区释放，装载器也能稍后取到目标、策略和入口目录。

**取舍**　要付出实际复制成本。同一包里先挑 cubin，再看 PTX，最后才是两个 IR 分支。独立文件发现次序另有规则。

- 使用 · 按目标选 → [`ExecutionRoute`](types.md#t498)。加载 IR 之前，读取包里原始目标，和当前设备的数字能力一起选输出。已有 cubin 或 PTX 直接装载，不走这里。 [embedded.rs L600–660](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L660) · [ltoir.rs L1319–1372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372)
- 字段 · 保存 → [`ArtifactCompileOptions`](types.md#t2693)（补充）。从借用视图变为持有版本时直接复制小型选项字段。 [lib.rs L335–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L335-L341) · [lib.rs L356–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L356-L362)

**从这里可以追过来**　[`ArtifactBundle`](types.md#t2701)

**设计决策**　[G23 先定位包再分派格式](G.md#g23) · [G25 分别查镜像结构和入口](G.md#g25)

<a id="t2693"></a>

### `ArtifactCompileOptions`　保留延迟生效的策略

`oxide-artifacts` · [lib.rs L68–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L68) · [文件研读](../walk/packages/oxide-artifacts/README.md) · [回到本图](#g)

包内用位表示是否禁止融合、是否保留行号或完整调试。文件形态把策略写到相邻的选项文件，两个版本号分别演进。

**取舍**　单独的选项文件可以使下次写出的目标附有版本标记。缺少配套的入口清单可能到下一次构建才报错。

- 使用 · 解释位值 → [`FinalizationOptions`](types.md#t271)。将记录中的布尔量和调试三选一解释出来，再附加原始架构。构建、磁盘复用与嵌入分派可以共用该转换。 [ltoir.rs L653–665](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L653-L665)

**从这里可以追过来**　[`ArtifactBundleSpec`](types.md#t2698) · [`ArtifactBundle`](types.md#t2701) · [`OwnedArtifactBundle`](types.md#t2704)

**设计决策**　[G22 用普通对象携带设备包](G.md#g22) · [G24 明确交给哪一套工具](G.md#g24)

<a id="t271"></a>

### `FinalizationOptions`　同一语义翻成多套选项

`cuda-artifact-finalizer` · [options.rs L46–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L46-L50) · [文件研读](../walk/packages/cuda-artifact-finalizer/203-options.rs.md) · [回到本图](#g)

目标、收缩、调试只有一套类型化选择，再翻成交给 libNVVM、nvJitLink 或 ptxas 的不同参数序列。

**取舍**　在这台 5070 上，普通乘加的两条 PTX 路径在禁止收缩时产生不同舍入结果。传参无误只是一层证据。

**从这里可以追过来**　[`ArtifactCompileOptions`](types.md#t2693) · [`Finalizer`](types.md#t264) · [`NvvmCompiler`](types.md#t269) · [`LtoLinker`](types.md#t267)

**设计决策**　[G24 明确交给哪一套工具](G.md#g24) · [H35 分别确认库与可执行文件](H.md#h35)

<a id="t498"></a>

### `ExecutionRoute`　保留原目标，选择输出

`cuda-host` · [ltoir.rs L1310–1316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1310-L1316) · [文件研读](../walk/packages/cuda-host/359-ltoir.rs.md) · [回到本图](#g)

把最初生成 IR 的架构与运行上下文分别取得。同号或兼容的小版本可走 cubin。部分旧目标可先生成 PTX，让驱动在新 GPU 上完成 JIT。

**取舍**　架构专属后缀、跨系列与倒退都有单独限制。下方实测区分独立文件选择与后续 IR 路线，不能按目录中是否已有 cubin 猜测。

- 使用 · 选择输出 → [`LtoLinker`](types.md#t267)。LTOIR 已经存在时，执行路线决定最后调用 nvJitLink 取 cubin 还是 PTX，无须重新发现编译前端。 [embedded.rs L641–660](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L641-L660) · [ltoir.rs L602–651](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L602-L651)

**从这里可以追过来**　[`OwnedArtifactBundle`](types.md#t2704)

**设计决策**　[G23 先定位包再分派格式](G.md#g23) · [G14 联合检查架构和 PTX](G.md#g14)

<a id="t269"></a>

### `NvvmCompiler`　在每个请求中新建程序

`cuda-artifact-finalizer` · [nvvm.rs L26–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L26-L30) · [文件研读](../walk/packages/cuda-artifact-finalizer/202-nvvm.rs.md) · [回到本图](#g)

持有已选编译库、libdevice 字节及其摘要。每轮先加 libdevice，后加用户 IR，按固定顺序编成 LTOIR。

**取舍**　单独的 verify 和 compile 接受集可能不同。先要求验证器通过，在本机 13.0 上会多拒绝两组能编译的原子读取样例。

- 字段 · 共享 → [`LoadedNvvmTool`](types.md#t268)。已加载工具只保留一份库与可选摘要。每个 NvvmCompiler 还能独立持有这次读取的 libdevice。 [nvvm.rs L16–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L30) · [nvvm.rs L204–233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L204-L233)
- 使用 · 编译选项 → [`FinalizationOptions`](types.md#t271)（补充）。库从目标生成 compute 名，加入 LTO 与 FMA，全调试时还显式改变优化策略。 [nvvm.rs L113–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L145) · [options.rs L91–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L102)
- 使用 · 交付字节 → [`LtoLinker`](types.md#t267)（补充）。编译器交出的拥有型 Vec 在调用者处保留，链接器从这段数据借用一个有名输入。 [lib.rs L221–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238)

**从这里可以追过来**　[`Finalizer`](types.md#t264)

**设计决策**　[G24 明确交给哪一套工具](G.md#g24) · [H35 分别确认库与可执行文件](H.md#h35)

<a id="t264"></a>

### `Finalizer`　跨两阶段完成一次请求

`cuda-artifact-finalizer` · [lib.rs L176–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L179) · [文件研读](../walk/packages/cuda-artifact-finalizer/README.md) · [回到本图](#g)

把前端和链接器组合成不必先打开 CUDA Driver 的接口。已有 LTOIR 时可以直接交给链接器。把期望名字传到最终的验收步骤。

**取舍**　编译、链接与镜像结构都通过，仍可能没有入口。若目标是可启动内核，要传入准确的需求清单。

- 使用 · 接收策略 → [`FinalizationOptions`](types.md#t271)。同一份选项分别传给编译与链接，生成的目标前缀和附加开关由具体阶段决定。 [lib.rs L219–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L219-L238) · [options.rs L91–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L111)
- 字段 · 持有 → [`NvvmCompiler`](types.md#t269)。组合对象拥有编译器。处理原始 IR 时通过它生成中间字节，再交给链接器。 [lib.rs L176–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L188) · [lib.rs L221–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L235)
- 字段 · 持有 → [`LtoLinker`](types.md#t267)。链接器是独立成员，可以直接链接一份或多份现成的 LTOIR。 [lib.rs L176–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L188) · [lib.rs L265–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L265-L276)
- 使用 · 生成交接 → [`MaterializerHandshakeV1`](types.md#t277)。导出时两份工具来源缺一不可。消费方先核对交接内部一致性，再交给两边各自的发现流程。 [lib.rs L190–217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L217)

**从这里可以追过来**　[`MaterializerHandshakeV1`](types.md#t277)

**设计决策**　[G21 留下尚待解析的引用](G.md#g21) · [G24 明确交给哪一套工具](G.md#g24) · [G25 分别查镜像结构和入口](G.md#g25)

<a id="t267"></a>

### `LtoLinker`　保留输入顺序，再验收

`cuda-artifact-finalizer` · [link.rs L40–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L40-L42) · [文件研读](../walk/packages/cuda-artifact-finalizer/201-link.rs.md) · [回到本图](#g)

按原序加入模块，调用完成后取回 cubin 或 PTX。只有明确请求报告且遇到不认识的选项，才移除诊断参数再试。

**取舍**　业务需要的内核清单不会成为链接参数。它决定是否接受这次结果，复用缓存也要再检查。

- 字段 · 共享 → [`LoadedLinkerTool`](types.md#t265)。LtoLinker 可以廉价克隆。Arc 指向加载状态，每个请求仍创建自己的链接会话。 [link.rs L19–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L25) · [link.rs L40–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L40-L55)
- 使用 · 链接选项 → [`FinalizationOptions`](types.md#t271)（补充）。链接通常使用 sm 名，取决于输入点是否启用 LTO。诊断选项单独附加。 [link.rs L208–244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L244) · [options.rs L104–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L104-L152)

**从这里可以追过来**　[`ExecutionRoute`](types.md#t498) · [`Finalizer`](types.md#t264) · [`NvvmCompiler`](types.md#t269)

**设计决策**　[G24 明确交给哪一套工具](G.md#g24) · [G25 分别查镜像结构和入口](G.md#g25)

<a id="t268"></a>

### `LoadedNvvmTool`　固定编译库的实际文件

`cuda-artifact-finalizer` · [nvvm.rs L16–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L19) · [文件研读](../walk/packages/cuda-artifact-finalizer/202-nvvm.rs.md) · [回到本图](#g)

进程可复用同一工具实例，摘要可缺。已知身份时，操作前后都确认保留文件仍符合预期。

**取舍**　普通发现会固定首个成功实例。另有按根目录打开的特殊分支，当前代码直接拼 Linux 库名，也没有提供缓存摘要。

- 字段 · 保留库表 → [`LibNvvm`](types.md#t2376)。通过 Arc 使持有动态库和函数指针表的对象在编译期间一直有效。 [nvvm.rs L16–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L19) · [lib.rs L164–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L164-L182)

**从这里可以追过来**　[`NvvmCompiler`](types.md#t269)

**设计决策**　[H35 分别确认库与可执行文件](H.md#h35) · [G24 明确交给哪一套工具](G.md#g24)

<a id="t277"></a>

### `MaterializerHandshakeV1`　向后端交接编译材料

`cuda-artifact-finalizer` · [provenance.rs L122–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L122-L133) · [文件研读](../walk/packages/cuda-artifact-finalizer/204-provenance.rs.md) · [回到本图](#g)

父进程交出有版本的记录，包含两份库的身份与摘要、libdevice 摘要、组合值。子进程仍要自己打开库。

**取舍**　内部一致检查只核对版本和内容摘要的组合。实际的文件证据与预期来源还得在当前进程确认。

- 字段 · 两份凭据 → [`PinnedToolProvenance`](types.md#t276)。libNVVM 和 nvJitLink 各保存一份有名字的配对记录，libdevice 则直接记录实际字节的摘要。 [provenance.rs L106–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L106-L133)
- 使用 · 辅助发现 → [`Finalizer`](types.md#t264)（补充）。交接信息是减少重复读取的提示。无法确认匹配时按实际打开文件计算，最终来源仍需调用方比对。 [lib.rs L190–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L207) · [nvvm.rs L257–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L267)

**从这里可以追过来**　[`Finalizer`](types.md#t264)

**设计决策**　[H35 分别确认库与可执行文件](H.md#h35) · [G24 明确交给哪一套工具](G.md#g24)

<a id="t265"></a>

### `LoadedLinkerTool`　共享工具，隔离链接会话

`cuda-artifact-finalizer` · [link.rs L19–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L22) · [文件研读](../walk/packages/cuda-artifact-finalizer/201-link.rs.md) · [回到本图](#g)

常驻的只有库表与可选内容摘要。每次 run_link 另建本轮 Linker，输入、选项和结果都属于这一次请求。

**取舍**　进程里先前已成功装入的库会继续被复用。仅在途中修改搜索路径不能可靠切换工具链。

- 字段 · 保留库表 → [`LibNvJitLink`](types.md#t2677)。与前端相同，装入的函数表及其文件证据一起保留。不同请求可共享库对象。 [link.rs L19–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L24) · [lib.rs L201–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L201-L226)

**从这里可以追过来**　[`LtoLinker`](types.md#t267)

**设计决策**　[G24 明确交给哪一套工具](G.md#g24) · [H35 分别确认库与可执行文件](H.md#h35)

<a id="t2376"></a>

### `LibNvvm`　让程序借用函数表

`libnvvm-sys` · [lib.rs L164–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L164-L182) · [文件研读](../walk/packages/libnvvm-sys/README.md) · [回到本图](#g)

Library 与已解析的 C 函数指针一起持有。Program 借用这个对象，析构仍能调用原表里的销毁函数。

**取舍**　版本查询函数有可选项。本机两个版本的 llvm_version 都给 None，还要以实际调用检验支持范围。

- 使用 · 提供文件 → [`PinnedToolProvenance`](types.md#t276)。库可借出已复查的原文件。外层将其身份和先前计算的内容摘要组合成交接字段。 [lib.rs L295–308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L295-L308) · [nvvm.rs L81–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L81-L88)

**从这里可以追过来**　[`LoadedNvvmTool`](types.md#t268)

**设计决策**　[G24 明确交给哪一套工具](G.md#g24) · [H35 分别确认库与可执行文件](H.md#h35)

<a id="t276"></a>

### `PinnedToolProvenance`　把摘要绑定到打开的文件

`cuda-artifact-finalizer` · [provenance.rs L109–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L109-L114) · [文件研读](../walk/packages/cuda-artifact-finalizer/204-provenance.rs.md) · [回到本图](#g)

对单份动态库记录内容与同一个文件句柄采集到的身份。跨进程可复用的依据与一般路径查找区分开。

**取舍**　Windows 本地会比卷号和文件索引。跨进程协议缺少 Unix 身份字段时仍重新读内容，不能单凭相同长度和时间复用。

**从这里可以追过来**　[`MaterializerHandshakeV1`](types.md#t277) · [`LibNvvm`](types.md#t2376) · [`LibNvJitLink`](types.md#t2677)

**设计决策**　[H35 分别确认库与可执行文件](H.md#h35) · [G24 明确交给哪一套工具](G.md#g24)

<a id="t2677"></a>

### `LibNvJitLink`　处理多代链接 API

`nvjitlink-sys` · [lib.rs L201–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L201-L226) · [文件研读](../walk/packages/nvjitlink-sys/README.md) · [回到本图](#g)

库层尝试公共函数名和两代带版本的名字。每次链接借用函数表，finish 消耗本轮状态并复制出自己的向量。

**取舍**　PTX 输出能力由两个可选函数共同提供。显式传 PTX 才会处理 C 字符串的终止符，二进制载荷必须原样保留。

- 使用 · 提供文件 → [`PinnedToolProvenance`](types.md#t276)。链接库以同样方法提供原文件。不清楚文件身份时，仍能有链接能力，但不能给上层完整复用依据。 [lib.rs L347–360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L347-L360) · [link.rs L58–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L58-L65)

**从这里可以追过来**　[`LoadedLinkerTool`](types.md#t265)

**设计决策**　[G24 明确交给哪一套工具](G.md#g24) · [G25 分别查镜像结构和入口](G.md#g25)

<a id="h"></a>

## H　PTX 改写与调度实验

**改写后写回消失，怎样区分时序问题和改写器的问题？**　从原文和控制流两边找位置，先核对插入后还剩哪些指令，再解释基线和变体的结果。

[![PTX 改写与调度实验](types-H.svg)](types-H.svg)

[`Statement`](types.md#t2831) · [`Document`](types.md#t2813) · [`ControlFlow`](types.md#t2172) · [`Instruction`](types.md#t2824) · [`ScheduleSite`](types.md#t2852) · [`BasicBlock`](types.md#t2170) · [`InjectionOptions`](types.md#t2857) · [`InjectionDecision`](types.md#t2854) · [`EditScript`](types.md#t2807) · [`Rewrite`](types.md#t2856) · [`RewriteReport`](types.md#t2855) · [`SeedResult`](types.md#t2845) · [`RunKind`](types.md#t2842) · [`RunResult`](types.md#t2844) · [`CampaignSummary`](types.md#t2849)

<a id="t2831"></a>

### `Statement`　给一条语句两个坐标

`ptx-parse` · [syntax.rs L44–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/syntax.rs#L44-L50) · [文件研读](../walk/packages/ptx-parse/1528-syntax.rs.md) · [回到本图](#h)

同一语句保留 token 区间和原文字节区间。取语法结构不必重新切行，要编辑时可以直接回到输入。

**取舍**　一行可以有两条语句。只有源码行号时，无法判断一条行注释之后还藏着哪些有效指令。

- 使用 · 投影 → [`Instruction`](types.md#t2824)。语句分类为 Instruction 后仍要识别头、谓词和配对的操作数，失败可增加诊断。 [lib.rs L1179–1205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1179-L1205) · [lib.rs L1258–1293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1258-L1293)

**从这里可以追过来**　[`Document`](types.md#t2813)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2813"></a>

### `Document`　借用原文，持有多张索引

`ptx-parse` · [lib.rs L29–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45) · [文件研读](../walk/packages/ptx-parse/README.md) · [回到本图](#h)

文档收集语句、作用域、函数、标签和指令。一次解析支持按位置、按语句和按定义范围查询。

**取舍**　能把每个字节归类也可能已经把普通写回读成了注释。两份文档都没有诊断仍须核对指令序列。

- 字段 · 持有 → [`Statement`](types.md#t2831)。每个语句占一个槽，另建按 scope 和 statement 的索引，支持反向定位。 [lib.rs L29–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45) · [lib.rs L244–280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L244-L280)
- 使用 · 恢复控制流 → [`ControlFlow`](types.md#t2172)。先验证版本。按已闭合函数体恢复局部图，有不可信分支就返回错误。 [cfg.rs L187–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L187-L221) · [version.rs L43–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs#L43-L63)
- 使用 · 查函数 → [`ScheduleSite`](types.md#t2852)。普通位置通过 body 范围寻找包含它的函数。回跳从 CFG 取得函数名。 [lib.rs L118–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L130) · [lib.rs L440–453](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L440-L453)
- 字段 · 索引指令 → [`Instruction`](types.md#t2824)（补充）。按 statement 回查和按字节窗口查询都指向同一批借用原文的指令。 [lib.rs L29–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45) · [lib.rs L443–473](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L443-L473)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H31 漏一个位置也能零报错](H.md#h31)

<a id="t2172"></a>

### `ControlFlow`　只承诺函数内的控制流

`dialect-ptx` · [cfg.rs L182–185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L182-L185) · [文件研读](../walk/packages/dialect-ptx/1037-cfg.rs.md) · [回到本图](#h)

先查 PTX 版本，再恢复每个有体定义的基本块。找不到分支目标、越过函数末尾或版本超过 9.3 时停止。

**取舍**　此处把 call 当成在本函数中继续执行。未实现跨函数到达性分析。

- 使用 · 逐函数分块 → [`BasicBlock`](types.md#t2170)。每个函数持有自己的块。第一条、标签目标和终结符后继都要切出一个新块。 [cfg.rs L155–185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L155-L185) · [cfg.rs L472–507](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L472-L507)

**从这里可以追过来**　[`Document`](types.md#t2813)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2824"></a>

### `Instruction`　保留谓词和完整指令头

`ptx-parse` · [lib.rs L159–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L159-L169) · [文件研读](../walk/packages/ptx-parse/README.md) · [回到本图](#h)

同一条指令能按完整 head 区分 red 与 redux，也能按 base_opcode 识别带修饰的跳转。操作数保留各自的原文区间。

**取舍**　span 结束在分号之后。下一条语句未必另起一行。谓词存在原指令上，插进去的延迟不会自动继承它。

- 使用 · 筛头部 → [`ScheduleSite`](types.md#t2852)。按头和限定词筛出候选，复制文本、范围与谓词，使报告可以和解析器分开保存。 [lib.rs L296–338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L296-L338) · [lib.rs L390–438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L390-L438)

**从这里可以追过来**　[`Statement`](types.md#t2831) · [`Document`](types.md#t2813)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2852"></a>

### `ScheduleSite`　让每次抽签指向原位置

`ptx-schedule` · [lib.rs L51–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L51-L60) · [文件研读](../walk/packages/ptx-schedule/README.md) · [回到本图](#h)

普通指令按操作码选出九类，按控制流再加第十类后向跳转。以字节起点合并、排序、重新编号。

**取舍**　普通 st.global 不属于有序访问候选。改写后候选总数保持不变，也可能已经丢失写回。

**从这里可以追过来**　[`Document`](types.md#t2813) · [`Instruction`](types.md#t2824) · [`BasicBlock`](types.md#t2170) · [`InjectionDecision`](types.md#t2854)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H31 漏一个位置也能零报错](H.md#h31)

<a id="t2170"></a>

### `BasicBlock`　分清顺落和分支目标

`dialect-ptx` · [cfg.rs L98–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L98-L107) · [文件研读](../walk/packages/dialect-ptx/1037-cfg.rs.md) · [回到本图](#h)

块用语句编号指回指令，保留有序跳表和按种类去重的边。调度器读取块末跳转及后继编号。

**取舍**　按源码向后跳不一定构成环。入口先跳到末尾 A，A 再跳回前面的 B 返回，也会被选为回跳。

- 使用 · 查回跳 → [`ScheduleSite`](types.md#t2852)。块尾是 bra 或 brx 且存在同号或更早的后继时增加候选位置。 [lib.rs L132–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L132-L162)

**从这里可以追过来**　[`ControlFlow`](types.md#t2172)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2857"></a>

### `InjectionOptions`　控制概率与延迟上限

`ptx-schedule` · [lib.rs L97–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L97-L102) · [文件研读](../walk/packages/ptx-schedule/README.md) · [回到本图](#h)

先固定种子，再用强度、上限和可选关键词控制选择。聚焦匹配位置时偏向在该指令之后加延迟。

**取舍**　种子决定文本抽签。样例中 512 ns 是每一侧的上限，种子 31 在两侧分别插入 512 与 349 ns。

- 使用 · 控制抽签 → [`InjectionDecision`](types.md#t2854)。聚焦命中且选中时普通位置只在后面加长延迟。回跳另走只在前方加延迟的规则。 [lib.rs L171–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L222) · [lib.rs L465–484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L484)
- 使用 · 改写 → [`Rewrite`](types.md#t2856)。所有决策从本次输入和选项计算，生成的新 PTX 自带汇总行。 [lib.rs L171–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L183) · [lib.rs L250–270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L270)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2854"></a>

### `InjectionDecision`　给每个位置保留前后值

`ptx-schedule` · [lib.rs L74–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L74-L78) · [文件研读](../walk/packages/ptx-schedule/README.md) · [回到本图](#h)

一个候选点无论命中与否都在报告中占一项。两边都为零，才能从本轮的改写列表中排除它。

**取舍**　指令后方的插入带双斜线。写回与屏障原本同行时，随机干预可能直接改掉程序。先看下方实测，再看时序。

- 字段 · 记录原点 → [`ScheduleSite`](types.md#t2852)。把原始位置一并带进报告，改写后的字节坐标不能直接套用。 [lib.rs L73–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L73-L78) · [lib.rs L239–247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L239-L247)
- 使用 · 产生插入 → [`EditScript`](types.md#t2807)。同一对数值分别驱动插入和报告构造。after 文本缺尾部换行，是本轮反例的起点。 [lib.rs L224–247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L224-L247)

**从这里可以追过来**　[`InjectionOptions`](types.md#t2857) · [`RewriteReport`](types.md#t2855)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H31 漏一个位置也能零报错](H.md#h31)

<a id="t2807"></a>

### `EditScript`　按原偏移集中改写

`ptx-parse` · [edit.rs L42–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L42-L44) · [文件研读](../walk/packages/ptx-parse/1525-edit.rs.md) · [回到本图](#h)

先排互斥的插入、删除或替换，再对照 UTF-8 边界一次粘回原文。可额外生成偏移映射。

**取舍**　两条指令被移到同一个内联汇编块边界时，两个插入会因同一点冲突而被拒绝。无冲突也不等于语义相同。

- 使用 · 生成正文 → [`Rewrite`](types.md#t2856)（补充）。申请目标容量，复制未动片段与新增内容，然后附统计头。检查 UTF-8 边界不会阻止注释改变指令含义。 [edit.rs L148–196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L148-L196) · [lib.rs L250–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L269)

**从这里可以追过来**　[`InjectionDecision`](types.md#t2854)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2856"></a>

### `Rewrite`　把新文本和报告配对

`ptx-schedule` · [lib.rs L91–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L91-L94) · [文件研读](../walk/packages/ptx-schedule/README.md) · [回到本图](#h)

一次调用给出 PTX 与报告，独立 CLI 可以分开保存。批量实验还要把它装入可执行副本。

**取舍**　零强度也会多一行统计注释。对比完整文件摘要或只看有几处延迟都无法证明其他指令保留。

- 字段 · 带报告 → [`RewriteReport`](types.md#t2855)。产物文本和改写记录由同一个返回对象交付。 [lib.rs L90–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L90-L94)
- 使用 · 运行副本 → [`SeedResult`](types.md#t2845)（补充）。实验驱动把文本写到文件，重建副本里的设备包，再运行并记录。这里的设备对照直接加载 PTX 和 cubin，单独隔离改写环节。 [campaign.rs L362–400](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L362-L400) · [campaign.rs L819–846](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L846)

**从这里可以追过来**　[`InjectionOptions`](types.md#t2857) · [`EditScript`](types.md#t2807)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2855"></a>

### `RewriteReport`　统计静态位置的改动

`ptx-schedule` · [lib.rs L81–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L81-L88) · [文件研读](../walk/packages/ptx-schedule/README.md) · [回到本图](#h)

一个位置两侧都有延迟仍只算一次。记录所有决策和各延迟之和，便于把异常追溯到一个原始跨度。

**取舍**　循环会重复走同一处，谓词可能改变执行路径，静态延迟总和不能当成实际增加的时间。

- 字段 · 收集 → [`InjectionDecision`](types.md#t2854)。decisions 与所有静态候选一一对应。零延迟也保留，便于对齐两个实验。 [lib.rs L80–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L80-L88) · [lib.rs L259–268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L259-L268)

**从这里可以追过来**　[`Rewrite`](types.md#t2856) · [`SeedResult`](types.md#t2845)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H22 分离提交与等待开销](H.md#h22)

<a id="t2845"></a>

### `SeedResult`　给每个种子保留证据

`ptx-schedule` · [campaign.rs L154–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L154-L161) · [文件研读](../walk/packages/ptx-schedule/1531-campaign.rs.md) · [回到本图](#h)

实际执行结果、注入记录、复查结果、产物目录和重放脚本放在一起。种子间都从同一原版生成。

**取舍**　确认计数只要求每次都是某类异常。复查中出现不同类别也可能 confirmed，要逐次看 outcomes。

- 字段 · 保存 → [`RewriteReport`](types.md#t2855)。每个种子带一份报告。实验工具错误另构造空统计，因此还要检查运行类别。 [campaign.rs L153–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L153-L161) · [campaign.rs L436–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L436-L443)
- 字段 · 首次结果 → [`RunResult`](types.md#t2844)（补充）。首轮进程结果完整保存。复查时额外记每次 outcome，双流日志另存。 [campaign.rs L153–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L153-L161) · [campaign.rs L393–444](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L393-L444)

**从这里可以追过来**　[`CampaignSummary`](types.md#t2849) · [`Rewrite`](types.md#t2856)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14)

<a id="t2842"></a>

### `RunKind`　同一结果要看先后阶段

`ptx-schedule` · [campaign.rs L78–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L78-L89) · [文件研读](../walk/packages/ptx-schedule/1531-campaign.rs.md) · [回到本图](#h)

基线只在 Pass 时允许继续。Skipped 表明主动退出，其他异常使基线不可用。变体超时会再跑原版检查健康。

**取舍**　HarnessError 不算调度线索，Skipped 也没有证明设备执行过。设备卡住的判断仍然只是候选。

- 使用 · 控制实验 → [`CampaignSummary`](types.md#t2849)（补充）。一个分类在基线阶段决定是否进入试验，在种子阶段则用于决定要不要复查。 [campaign.rs L118–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L128) · [campaign.rs L283–307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L283-L307)

**从这里可以追过来**　[`RunResult`](types.md#t2844)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H34 隔离 Windows 输出路径](H.md#h34)

<a id="t2844"></a>

### `RunResult`　先保存进程证据

`ptx-schedule` · [campaign.rs L145–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L145-L151) · [文件研读](../walk/packages/ptx-schedule/1531-campaign.rs.md) · [回到本图](#h)

退出码、是否超时、stdout 与 stderr 一并记录。分别读管道避免日志过多时写端阻塞，形成假超时。

**取舍**　在进程判定之后才可选地比较 stdout。带计时数字的日志一变就会被记作输出变化。

- 字段 · 分类 → [`RunKind`](types.md#t2842)。先查超时和非零退出，再找不匹配和跳过标记。检查顺序决定同时有多个信号时的结论。 [campaign.rs L144–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L144-L151) · [campaign.rs L789–807](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L789-L807)

**从这里可以追过来**　[`CampaignSummary`](types.md#t2849) · [`SeedResult`](types.md#t2845)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H22 分离提交与等待开销](H.md#h22)

<a id="t2849"></a>

### `CampaignSummary`　合并基线与种子

`ptx-schedule` · [campaign.rs L192–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L192-L200) · [文件研读](../walk/packages/ptx-schedule/1531-campaign.rs.md) · [回到本图](#h)

记录共用设置、静态位置、基线和实际种子。即使基线拒绝运行，也能查看静态位置并解释为何没有变体。

**取舍**　finding_count 统计首次出现线索的种子，不能等同已确认的竞态数。核对执行覆盖和原始指令是进一步的责任。

- 字段 · 保存基线 → [`RunResult`](types.md#t2844)。基线若不能运行，仍返回含设置和原版结果、种子列表为空的摘要。 [campaign.rs L191–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L191-L200) · [campaign.rs L280–308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L280-L308)
- 字段 · 汇总变体 → [`SeedResult`](types.md#t2845)。只统计已进入结果数组的种子。设备健康异常可能导致尚有余下种子未执行。 [campaign.rs L191–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L191-L208) · [campaign.rs L310–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L310-L350)

**从这里可以追过来**　[`RunKind`](types.md#t2842)

**设计决策**　[H14 先跑基线再扰动时序](H.md#h14) · [H31 漏一个位置也能零报错](H.md#h31)
