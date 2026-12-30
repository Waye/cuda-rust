# cuda-core · 给一次提交补上流、集群与协作约定

[逐段目录](../../README.md) · [`cuda-core/src/launch_raw.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs) · 407 行 · 14 段 · 7 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

这层从流取出上下文并绑定当前线程。函数与该流是否属于同一上下文，须在上层检查。　[L39–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L39-L59)

<details>
<summary>逐段核对原文（14 段）</summary>

把导出的七个入口排成两列。左列使用裸驱动句柄，右列收 Function 与 Stream 并先绑定。普通版左列位于另一个文件，其余三个扩展版本都在这里。任一列都还有尺寸、地址与内核语义的前置条件。

## 按源码顺序

**[L1–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L1-L38)**　`launch_kernel_on_stream` 的注释区分了主机参数槽的存活期、配置是否合法及内核所需的额外语义。比如互不重叠的写入需要正确的索引映射，合法维度并不能推出这一点。

**[L39–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L39-L59)**　从流拿 Context，绑定当前宿主线程，再交出裸句柄。没有在此比较函数和流是否同属一个上下文。传参数组中的每一项是主机参数存放地址。若参数是设备地址，仍要先把设备地址保存到主机变量。

**[L60–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L60-L91)**　`launch_kernel_ex` 为 cluster 选择扩展提交接口。各维整除、设备支持及集群上限来自调用前约束，这个函数体本身主要做结构转换。

**[L92–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L92-L107)**　绑定将属性作为不透明记录处理。清零整条记录，0 字节处写属性编号，8、12、16 字节处依次写 x、y、z。这样避免直接依赖生成器为匿名联合体取的字段名，代价是需要守住大小、对齐和偏移假设。

**[L108–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L108-L131)**　把常规网格、线程块、动态共享区和流放进 config，再指向栈内属性，数量一。调用使用指针数组传参，备用 extra 通道为空。最后统一转换驱动状态。

**[L132–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L132-L179)**　`launch_kernel_ex_on_stream` 重用裸路径的序列化，只负责绑定并解包两类句柄。绑定失败就不提交。

**[L180–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L180-L215)**　`launch_kernel_cooperative` 为需要全网格同步的内核准备。注释还解释环境寄存器与网格工作区。要预先检查设备支持及常驻容量。读 [每 SM 的活动块](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L370-L392) 时记得区分整卡容量与单 SM 数字。

**[L216–228](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L216-L228)**　仍是同一类不透明记录，值域写入有符号整型 1。与上面三维属性重用同一偏移，解码依赖前面的属性编号。

**[L229–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L229-L252)**　一个协作属性和完整的启动配置一同传入。此处没有用共享内存参数代替协作开关，也不主动修改网格。

**[L253–289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L253-L289)**　`launch_kernel_cooperative_on_stream` 在普通流接口上提供协作版。要求调用者对所用资源与全局同步承担相同责任。

**[L290–324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L290-L324)**　`launch_kernel_ex_cooperative` 说明 cluster 与 cooperative 可组合。一个要求线程块如何组队，另一个给全网格协同设置前提，外层必须同时满足两组约束。

**[L325–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L325-L345)**　数组第一项写三个无符号维度，第二项写一个有符号开关。每次单独从对应元素的起始地址取偏移，避免把第二项当成第一项的尾部。

**[L346–369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L346-L369)**　唯一一次 cuLaunchKernelEx 指向两条属性。若把 numAttrs 沿用为 1，第二条不会被请求。数组只需覆盖提交过程，设备指针指向的内存还要活到使用结束。

**[L370–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L370-L407)**　`launch_kernel_ex_cooperative_on_stream` 是同一组合的绑定版本。三个扩展接口重复了属性布局逻辑，核对 ABI 变化时还要连同 [精确集群查询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L440-L489) 一并检查。

</details>
