# 从 Rust 类型反推系统设计

[系统导图](README.md) · [三条编译路径](system.md) · [逐段笔记](../walk/README.md) · [实验](../walk/checks.md)

共 1 组、12 个关键类型、20 条关系。每条关系都给出可核对的行号。实线表示字段中保存的对象、句柄、集合或可选值。虚线表示申请、转换或其他使用。图中绘出 15 条主要关系，其余列在相应类型下。图是精选关系，未画出的边不能推断为不存在。

先挑一张图。看字段时问它把哪项约束留到了下一层，再看共享、失效或失败时由谁负责。读原文时使用固定快照。图中涉及的性能取舍按设计动机理解，具体速度要看对应的实测。

| 组 | 问题 | 类型 | 关系 |
| --- | --- | ---: | ---: |
| [A 显存的身份与访问权](#a) | 为什么只剩一个视图，仍然不能写？ | 12 | 20 |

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
