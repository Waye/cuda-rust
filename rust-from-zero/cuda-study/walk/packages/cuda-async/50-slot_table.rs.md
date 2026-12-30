# cuda-async · 活跃位图不等于完成标志

[逐段目录](../../README.md) · [`cuda-async/src/slot_table.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs) · 658 行 · 21 段 · 20 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

活跃位告诉扫描者去哪里看。只有读到完成标志，才有依据交付该槽的结果。　[L153–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L205)

<details>
<summary>逐段核对原文（21 段）</summary>

画出三个不同的量。`active` 说明载荷可以被扫描，`flags` 说明对应工作已完成，`n_armed` 决定扫描线程能否休眠。合成一个布尔量就失去了发布顺序、设备进度和休眠条件的区分。

## 按源码顺序

**[L1–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L1-L25)**　协议从驱动调用中独立出来。多个登记者可以并发工作，某个槽从 claim 到回收的这一代只有一个写载荷者和一个扫描者。[并发原语切换](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/loom_compat.rs#L18-L49)让模型版沿用相同实现。

**[L26–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L26-L44)**　`FlagArray` 提供宿主可读取的完成位。`SlotCell` 用 UnsafeCell 存 Option，只有前述访问纪律成立时手写的 Sync 才有依据。`Probe` 把故障判定和输出向量成对传入扫描逻辑。

**[L45–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L45-L61)**　`SlotTable` 将位图、载荷、完成标志、空闲表和总数分离。常规扫描不需要锁住生产者。领槽和归还仍经过 Mutex，不能说整个组件处处无锁。

**[L62–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L62-L84)**　`new` 用向上整除分配每 64 槽一个原子字，载荷填 None，空闲序号逆序放入栈。`is_idle` 用 Acquire 读活跃计数。它回答能否停下来，并不告诉具体哪一项已经完成。

**[L85–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L85-L101)**　`lock_free` 这个名字指锁住 free 列表，内部确实会加互斥锁。`claim` 弹出或返回 None。`release` 只给已经领到但还没有发布就失败的路径使用。

**[L102–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L102-L126)**　`reset_flag` 必须先于设备写，避免主机稍晚的清零遮住新一代完成。`publish` 先写载荷，后增加活动计数，最后用 Release 设置活动位。扫描者只有观察到活动位才能回收，所以减计数不会先于加计数。

**[L127–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L127-L152)**　`scan_once` 与 `scan_probing` 共用 scan_inner，后者可以额外退役故障而无法落标志的记录。慢路径通过回调提供探测方式，槽表本身不认识 CUDA。

**[L153–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L170)**　`scan_inner` 每字用 Acquire 读位图，与发布时的 Release 配对。trailing_zeros 找最低置位，下轮前通过 bits &= bits−1 清除局部副本的一位。真实位图要等到决定退役时才清。

**[L171–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L171-L195)**　完成标志与活跃位各读一次。只有未完成项才考虑调用故障探针。确认完成和确认故障都清活跃位、拿走载荷，分别进入 woken 与 dead，故障不会冒充成功。

**[L196–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L196-L207)**　批量归还序号后再下调 n_armed，并调试断言未下溢。返回值 any_active 表示本轮曾见活跃位，即使已经收完也可以为真。是否仍有在途槽要重新问 is_idle。

**[L208–243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L208-L243)**　MockFlags 用普通原子数组模拟 GPU。loom 用例先让扫描者存在，再让模拟写入和发布并发发生，避免线程创建本身无意提供需要验证的同步。

**[L244–289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L244-L289)**　`loom_single_slot_handoff` 用一个槽、值 7 检验首次发布的唤醒请求、只交付一次、值可见、序号回池及计数回零。它覆盖该模型的交接，不对真实设备映射给出证明。

**[L290–348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L290-L348)**　普通压力用例设 256 个槽，8 个登记线程各发 500 次，Miri 规模另行缩小。用通道通知模拟 GPU 线程写完成位，扫描者按全局唯一 token 计数。

**[L349–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L349-L387)**　登记者反复尝试领槽、清零、发布再通知模拟线程。生产路径实际先把写入交到设备再发布，测试的这一种固定先后需搭配上文的竞争模型看。末尾检查 4000 个 token 各出现一次并且全部回池。

**[L388–439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L388-L439)**　三槽故障回归分别设置失败、已到、仍活跃。普通扫描只取出已到的，探测扫描对剩下两个各查一次并仅退役故障项，最后只能再领两项。

**[L440–472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L440-L472)**　四槽耗尽回归检查无重复领取，领空明确返回 None。完成一项后恰好多出一次可申请的容量。这让通知层有依据改走主机回调。

**[L473–514](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L473-L514)**　`ab_bench` 组合每次唤醒或只在空转活时唤醒、允许休眠或持续空转两个维度。这里用普通原子模拟完成位。基准保留它自己的 n_armed 供对照，与槽表内部已经维护的计数同时存在。

**[L515–570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L515-L570)**　`run` 建 1024 个槽和 8 个工作线程，每线程 15 万次。扫描者统计轮数、已完成数并递减外部活动数，按策略 park 或 spin。Idle::NeverSpin 在此分支实际执行 spin_loop，即一直不 park。

**[L571–609](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L571-L609)**　工作者为一次请求领槽、重置、发布，然后增加外部计数并立即置完成位。Always 每次调用 unpark，EmptyWake 只在旧值为零时调用。突发模式在 i 为 256 的倍数时 yield，含最初一次。

**[L610–626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L610-L626)**　所有工作线程结束后主线程继续唤醒直到排空，这段唤醒不进 unparks 计数。最后计算每秒请求数与扫描次数。开始计时位置包含工作线程创建。

**[L627–658](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L627-L658)**　`ab_reactor_variants` 对每种负载和每项配置实际调用三次 run，L641 的注释说中位数，L642–648 的大于比较却选择最高吞吐量，并连同那次的计数一起印出。比较典型负载时应另外保存每一轮原值。

</details>

<details>
<summary>按函数名查定义（20 项）</summary>

## 直接查定义

[`FlagArray::flag` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L31) · [`SlotTable<P, F>::new` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L63-L75) · [`SlotTable<P, F>::is_idle` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L81-L83) · [`SlotTable<P, F>::lock_free` L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L85-L89) · [`SlotTable<P, F>::claim` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L92-L94) · [`SlotTable<P, F>::release` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L98-L100) · [`SlotTable<P, F>::reset_flag` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L104-L106) · [`SlotTable<P, F>::publish` L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L118-L125) · [`SlotTable<P, F>::scan_once` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L132-L134) · [`SlotTable<P, F>::scan_probing` L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L144-L151) · [`SlotTable<P, F>::scan_inner` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L205) · [`tests::FlagArray for MockFlags::flag` L223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L223-L225) · [`tests::mock_flags` L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L227-L229) · [`tests::loom_single_slot_handoff` L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L244-L288) · [`tests::stress_many_producers_one_scanner` L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L296-L386) · [`tests::probing_scan_retires_dead_slots_and_keeps_live_ones` L396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L396-L438) · [`tests::claim_signals_exhaustion_and_recycle_restores_capacity` L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L445-L470) · [`ab_bench::FlagArray for Flags::flag` L493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L493-L495) · [`ab_bench::run` L515](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L515-L625) · [`ab_bench::ab_reactor_variants` L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L629-L657)

</details>
