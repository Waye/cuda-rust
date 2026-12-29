# 从 Rust 类型反推系统设计

[系统导图](README.md) · [三条编译路径](system.md) · [逐段笔记](../walk/README.md) · [实验](../walk/checks.md)

共 2 组、27 个关键类型、45 条关系。每条关系都给出可核对的行号。实线表示字段中保存的对象、句柄、集合或可选值。虚线表示申请、转换或其他使用。图中绘出 33 条主要关系，其余列在相应类型下。图是精选关系，未画出的边不能推断为不存在。

先挑一张图。看字段时问它把哪项约束留到了下一层，再看共享、失效或失败时由谁负责。读原文时使用固定快照。图中涉及的性能取舍按设计动机理解，具体速度要看对应的实测。

| 组 | 问题 | 类型 | 关系 |
| --- | --- | ---: | ---: |
| [A 显存的身份与访问权](#a) | 为什么只剩一个视图，仍然不能写？ | 12 | 20 |
| [B 任务、通知与图重放](#b) | 放下 Future 之后，设备为何还能继续？ | 15 | 25 |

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

**设计决策**　[B11 选流与提交分开](B.md#b11) · [B13 首轮只消费一次操作](B.md#b13) · [B24 取消时只丢弃结果](B.md#b24) · [B25 忙时转交完成事件](B.md#b25)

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

**设计决策**　[B11 选流与提交分开](B.md#b11) · [B13 首轮只消费一次操作](B.md#b13) · [B14 组合器在同流串接](B.md#b14) · [B15 同步接口也要收尾](B.md#b15)

<a id="t28"></a>

### `ExecutionContext`　一次执行使用的环境

`cuda-async` · [device_operation.rs L126–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L126-L133) · [文件研读](../walk/packages/cuda-async/40-device_operation.rs.md) · [回到本图](#b)

把设备、流、可选池、录图标志和 Submission 集合在一起。复制上下文可共享一次提交，fresh_submission 则保留运行资源并重开登记。

**取舍**　若两个独立任务共享同一个可结束的提交，其中一个提前完成会撤销另一个仍需要的保活。

- 字段 · 共同保活 → [`Submission`](types.md#t96)。普通 Clone 保留 Arc，fresh_submission 会新建提交对象。 [device_operation.rs L125–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L125-L147) · [device_operation.rs L206–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L206-L212)
- 使用 · 构造描述 → [`BufferAccess`](types.md#t27)（补充）。retain_buffer 先申请，再按录图标记决定是否还需保存描述。 [device_operation.rs L163–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176)

**从这里可以追过来**　[`DeviceFuture`](types.md#t20) · [`DeviceOp`](types.md#t29) · [`GraphExecHandle`](types.md#t1) · [`Scope`](types.md#t3)

**设计决策**　[B11 选流与提交分开](B.md#b11) · [B21 先把资源交给提交对象](B.md#b21) · [B25 忙时转交完成事件](B.md#b25) · [B32 保留描述并合并权限](B.md#b32)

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
