# cuda-core · 谁持有显存，谁有权访问

[逐段目录](../../README.md) · [`cuda-core/src/allocation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs) · 436 行 · 21 段 · 30 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

读写登记跟随整块分配。普通执行中，另一条流仍有冲突访问时会返回 `NOT_READY`，即使两个切片的范围没有重叠。　[L43–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76)

<details>
<summary>逐段核对原文（21 段）</summary>

用三个问题分辨同一个地址。哪一份分配还活着，用户还能拿到几份视图，哪条流仍在碰这份分配？分别读 `allocation`、`views` 和 `accesses` 三个字段。[拷贝入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L181-L193)和 [完成队列](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L79-L107)解释它们何时生效。

## 按源码顺序

**[L1–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L1-L27)**　`DeviceAllocation` 给外部所有者的最小约定是指针、字节数、上下文和稳定寿命。默认 device_id 从上下文取设备序号。unsafe trait 让实现者保证底层事实，外部操作与本库操作的互斥还需调用者安排。

**[L28–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L28-L41)**　`Access` 保存登记 ID、流句柄、读写意图、录图标记和可选完成事件。`Accesses` 是一个分配上的计数器和向量，没有字节区间字段，因而无法仅凭两个子视图不重叠就放行。

**[L42–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L42-L53)**　`register` 先就地去除事件查询明确给出 Ok(true) 的项。其他线程可能已经做完同步，后台回收线程尚未来得及释放租约。查询出错或还没事件的记录继续参与判断。

**[L54–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L54-L63)**　仅当新旧双方都在普通执行、流不同、至少一方写，才返回 NOT_READY。同流的顺序由流保证，录图与真正执行是两个时间点，重放时还要走自己的保护。

**[L64–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L64-L78)**　checked_add 从第一个 ID 1 递增。溢出返回 INVALID_VALUE，避免旧记录与新记录共享 ID。先登记没有完成事件的占位，随后才能提交工作。

**[L79–93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L93)**　`Owner` 用互斥的枚举变体区别同步自有、随流自有、纯借入和由外部对象保活。`Allocation` 将上下文与访问表放到同一个共享对象，所有派生视图都要回到这里。

**[L94–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L94-L104)**　`Allocation::drop` 遇空指针、借入或外部所有者就跳过本库的驱动释放。外部 Arc 仍会按 Rust 的字段析构规则减少计数。自有分配先克隆上下文及可能存在的分配流。

**[L105–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L105-L128)**　等所有安全使用者的独立租约退出，最后一次析构把清理闭包交给工作线程。绑定失败或释放失败记录错误并忘记持有者。流序分配在原分配流上 free_async，同步分配用 free_sync。

**[L129–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L150)**　`RawDeviceBuffer` 共享两个不同的 Arc。allocation 保证物理存储，views 只统计用户字节视图。Clone 增加两个计数，不复制显存。Debug 输出当前视图地址、长度和上下文，主动保留扩展余地。

**[L151–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L151-L170)**　`new` 先拒绝末端地址溢出，再建一份全新身份、空访问表和独立视图标记。两个独立的 new 即使接收同一地址，也不会神奇地合并记录。

**[L171–198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L171-L198)**　`from_raw_parts` 接管独占同步分配。`from_raw_parts_async` 则从分配流取得上下文并保留该流，跨流使用顺序是 unsafe 调用者的义务。两个入口的区别一直延伸到 Drop。

**[L199–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L199-L226)**　`borrowed_from_raw_parts` 不接管释放，所有派生和排队工作必须落在外部有效期内。`foreign` 用外部对象承诺和长度上限建立受限视图，保留其 Arc，此时还没有发起 GPU 操作。

**[L227–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L227-L252)**　当前地址是分配基址加累计偏移。len_bytes 和 is_empty 以视图为准。context、allocation_stream、device_id 回到底层分配。`allocation_id` 给出 Arc 指向的宿主对象地址，只能在对象仍活着时用作身份。

**[L253–273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L253-L273)**　`slice_bytes` 检查相对当前视图的末端，沿用 allocation 和 views，偏移累加。`is_unique` 只观察 views 计数，唯一视图与没有在途使用这两个命题彼此独立。

**[L274–311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L274-L311)**　`acquire` 先对比上下文。`acquire_on_stream` 只用已知流句柄在互斥锁内登记，锁中毒仍取回状态。它返回保有分配和 ID 的租约，没有提交命令，不能当成裸指针可解引用的证明。

**[L312–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L312-L331)**　`into_owned_parts` 要求从零开始、覆盖全长，且 Arc 本身能唯一拆开。即使 is_unique 为真，仍可能因在途租约而 panic。成功转交时把原指针换成零，挡住随后 Drop 的第二次释放。

**[L332–351](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L351)**　`AllocationLease::drop` 以自己的 ID 找记录并 swap_remove。此前 register 可能已清理该 ID，找不到时无需再做动作。线性搜索换取简单而紧凑的活动表。

**[L352–376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L376)**　`retain_until_complete` 先在流尾记录事件，失败则忘记租约以保留互斥。成功把同一事件放入访问记录，再把租约和事件移交 [回收队列](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L102-L107)，新请求和后台线程都有机会观察完成。

**[L377–401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L377-L401)**　Debug 只暴露租约编号。测试的 metadata 构造借入的占位数值，既不调用驱动也不释放它，只测记账规则。

**[L402–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L402-L417)**　单线程反例先建一个子视图和一次克隆，再持有流 1 写租约。两个用户别名都释放后 is_unique 为真，流 2 依旧读不了。释放写租约才放行。

**[L418–436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L418-L436)**　并发回归在另一线程连续获取、丢弃只读租约，主线程检查十万次 is_unique。若直接数 allocation 的强引用数，后台短暂的持有就可能制造假阴性。

</details>

<details>
<summary>按函数名查定义（30 项）</summary>

## 直接查定义

[`DeviceAllocation::device_ptr` L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L20) · [`DeviceAllocation::len_bytes` L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L21) · [`DeviceAllocation::context` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L22) · [`DeviceAllocation::device_id` L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L23-L25) · [`Accesses::register` L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76) · [`Drop for Allocation::drop` L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126) · [`std::fmt::Debug for RawDeviceBuffer::fmt` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L142-L148) · [`RawDeviceBuffer::new` L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L152-L169) · [`RawDeviceBuffer::from_raw_parts` L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L176-L178) · [`RawDeviceBuffer::from_raw_parts_async` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L186-L197) · [`RawDeviceBuffer::borrowed_from_raw_parts` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L204-L210) · [`RawDeviceBuffer::foreign` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L214-L225) · [`RawDeviceBuffer::cu_deviceptr` L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L227-L229) · [`RawDeviceBuffer::len_bytes` L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L230-L232) · [`RawDeviceBuffer::is_empty` L233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L233-L235) · [`RawDeviceBuffer::context` L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L236-L238) · [`RawDeviceBuffer::allocation_stream` L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L239-L244) · [`RawDeviceBuffer::device_id` L245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L245-L247) · [`RawDeviceBuffer::allocation_id` L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251) · [`RawDeviceBuffer::slice_bytes` L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L254-L266) · [`RawDeviceBuffer::is_unique` L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L270-L272) · [`RawDeviceBuffer::acquire` L276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288) · [`RawDeviceBuffer::acquire_on_stream` L294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L294-L310) · [`RawDeviceBuffer::into_owned_parts` L312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L312-L329) · [`Drop for AllocationLease::drop` L340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L340-L349) · [`AllocationLease::retain_until_complete` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374) · [`std::fmt::Debug for AllocationLease::fmt` L378](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L378-L382) · [`tests::metadata` L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L390-L400) · [`tests::uniqueness_counts_byte_views_but_not_completion_leases` L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L403-L416) · [`tests::concurrent_lease_retirement_cannot_change_user_uniqueness` L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L419-L435)

</details>
