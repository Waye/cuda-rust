# cuda-core · 模块归属、常量更新与函数资源

[逐段目录](../../README.md) · [`cuda-core/src/module.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs) · 501 行 · 21 段 · 23 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

异步更新常量时，暂存副本让调用者可以先释放输入。流上排在复制之后的回调负责回收这份副本。　[L103–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L103-L154)

<details>
<summary>逐段核对原文（21 段）</summary>

同一个文件处理“字节怎么交给驱动”“另一次访问怎样找到这段全局内存”和“这个函数能怎样启动”。三问都靠被加载的模块确定身份。后两问单独拿一份同名 PTX 很难代答。

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L1-L16)**　重新导出 runtime 的 Function 和 Module，再从各自 impl 增加功能。handle 的真正析构规则还要回查 runtime。

**[L17–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L17-L42)**　`load_module_from_image` 先绑定当前线程，确保输入末尾有零。用 MaybeUninit 接驱动写出的模块句柄，只在状态成功之后取得值。Arc 指向的 Module 保存 Context 的强引用并标记 owned，驱动调用本身没有在这个位置收到 Rust 切片长度。

**[L43–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L43-L53)**　`Module::context` 返回对 Arc 的借用，手工互操作时可以回到正确的绑定。这里没有切换线程上下文的副作用。

**[L54–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L54-L78)**　`ConstantHandle` 只保存设备地址且可复制，类型里既没有 T 也没有尺寸、模块和借用生存期。`from_raw` 将这些前置条件留给调用者。缓存解析结果减少按名查找，前提是模块一直有效。

**[L79–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L79-L96)**　`write_async` 从流绑定后把原始字节提交到目标设备全局。只给临时值的地址无法通过此接口自动延长源的生命周期。

**[L97–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L97-L122)**　`write_async_staged` 接收已拥有的字节切片。对空写仍先绑定，随后直接成功。非空先提交从主机到设备的异步复制，排队失败会正常释放局部 Box。

**[L123–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L123-L138)**　`drop_staged_bytes` 恢复二层 Box。切片的指针需要额外长度，通过再分配一个能装胖指针的 Box，可以把单个薄指针交给 C 回调。回调排在复制之后，不需要单独轮询。

**[L139–155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L139-L155)**　若拷贝已排队但注册回调失败，先拿回所有权，再同步流。同步成功才允许释放并返回原错误。若同步本身失败就选择泄漏并返回同步错误，防止设备仍在读取的主机内存被提前复用。

**[L156–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L156-L171)**　`write_blocking` 通过提供的 Arc<Module> 走同步复制，调用线程等到复制返回。地址与模块的对应仍由使用者保证。

**[L172–211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L172-L211)**　`get_global` 先绑定，CString 构造遇内部零字节会 panic。一次驱动查询得到地址与字节数两个输出。先检查状态，再同时读取这两个槽，宏生成的调用端还要把大小与期望布局对照。

**[L212–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L212-L237)**　`copy_bytes_to_device_global_sync` 负责绑定和实际传输。已解析的目标长度、源可读区间和设备布局兼容性都是它的 unsafe 前提，不会因拿到 Arc 自动成立。

**[L238–257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L238-L257)**　`Function::attribute` 把所有查询共用的步骤集中，先从函数的模块找上下文，再调驱动。驱动返回的 int 无法转 u32 时映射为 INVALID_VALUE。`Function::context` 顺着模块取引用。

**[L258–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L258-L276)**　`max_threads_per_block` 返回该函数的上限。`static_shared_memory_bytes` 是静态每块用量。`max_dynamic_shared_memory_bytes` 读取当前允许的动态上限。不要把允许申请的最大值加进某次实际的用量。

**[L277–307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L277-L307)**　`num_registers` 从已加载代码查每线程寄存器数。`local_size_bytes` 读每线程本地尺寸。`const_size_bytes` 读用户声明的常量，不能据此反推出所有系统常量和入参字节。

**[L308–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L308-L333)**　`required_cluster_dimensions` 一次询问三个独立属性。全零折成 None，三维全正才是 Some，若部分为零就报告异常。这个查询回答有无编译时固定的形状。

**[L334–369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L334-L369)**　`set_max_dynamic_shared_memory_bytes` 接受 u32，先排除不能放进 C int 的值，再请求驱动修改函数级属性。它对同一上下文中后续使用这份函数的启动都可见。并非每次调用私有的局部字段。

**[L370–393](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L370-L393)**　`max_active_blocks_per_multiprocessor` 用线程数、动态共享内存和已加载函数询问非集群占用。输入线程数与输出块数都检查整数转换，API 成功不代表某次启动肯定达到上限。

**[L394–433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L394-L433)**　`max_potential_cluster_size` 用网格、块和共享区构造配置。这里特意没有流或属性数组，注释说明驱动在这个查询里忽略运行时的 cluster 形状。

**[L434–465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L434-L465)**　`max_active_clusters` 问给定形状可以同时有多少组。与 [启动参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L92-L119) 一样把三维值写到首项联合体，配置不带流。

**[L466–491](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L466-L491)**　counts 以一个属性的配置传入，结果还要检查能否转为无符号值。与上一查询不同，此值的单位是活动集群数，不能拿它当一组里的线程块数。

**[L492–501](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L492-L501)**　`null_terminated_image` 检查最后一个字节。有零时直接借用，其他情况含空输入都会复制并补一字节。Cow 仅处理字节末尾与所有权，不保证输入是可加载的完整模块。

</details>

<details>
<summary>按函数名查定义（23 项）</summary>

## 直接查定义

[`Context::load_module_from_image` L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L24-L41) · [`Module::context` L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L50-L52) · [`ConstantHandle::from_raw` L74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L74-L76) · [`ConstantHandle::write_async` L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L87-L95) · [`ConstantHandle::write_async_staged` L103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L103-L154) · [`ConstantHandle::write_async_staged::drop_staged_bytes` L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L123-L127) · [`ConstantHandle::write_blocking` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L162-L169) · [`Module::get_global` L192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L192-L210) · [`Module::copy_bytes_to_device_global_sync` L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L227-L235) · [`Function::attribute` L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L239-L251) · [`Function::context` L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L254-L256) · [`Function::max_threads_per_block` L259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L259-L263) · [`Function::static_shared_memory_bytes` L266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L266-L268) · [`Function::max_dynamic_shared_memory_bytes` L271](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L271-L275) · [`Function::num_registers` L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L283-L285) · [`Function::local_size_bytes` L295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L295-L297) · [`Function::const_size_bytes` L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L304-L306) · [`Function::required_cluster_dimensions` L313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L313-L332) · [`Function::set_max_dynamic_shared_memory_bytes` L356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L356-L368) · [`Function::max_active_blocks_per_multiprocessor` L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L372-L392) · [`Function::max_potential_cluster_size` L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L402-L432) · [`Function::max_active_clusters` L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L440-L489) · [`null_terminated_image` L492](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L492-L501)

</details>
