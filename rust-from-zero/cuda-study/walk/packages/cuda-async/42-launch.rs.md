# cuda-async · 参数地址何时才能交给驱动，显存要留到何时

[逐段目录](../../README.md) · [`cuda-async/src/launch.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs) · 976 行 · 66 段 · 42 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

先记每个实参的起始槽，提交时再取地址。4、24、8 字节的三个普通值占四个槽，驱动只收三个指针。显存要保留到设备用完。　[L200–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L200-L238)

<details>
<summary>逐段核对原文（66 段）</summary>

把 `7u32`、一个占 24 字节的 `[u64; 3]` 和一个设备地址依次压进启动器。驱动最终要三个指针，但普通值区已经用了四个 16 字节槽。保存设备地址的主机槽与地址指向的设备内存，分别要活到哪一刻？

## 按源码顺序

**[L1–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L1-L20)**　文件头先给出时间顺序。收集参数时还没选定可运行的配置，显式 `finalize_unchecked` 消费构造器后才得到可调度操作。主机参数值要活到驱动复制完毕，通常随提交返回就可放下。参数中某个地址所指的设备数据仍可能在被内核读写。

**[L21–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L21-L34)**　`CudaFunction` 和 `LaunchConfig` 表示要运行的函数及几何条件，`DeviceOp` 和 `ExecutionContext` 接上异步调度。向下跨驱动接口时只剩 `c_void` 指针。上层必须在丢失具体类型前安排值的存储、对齐和销毁方式。

**[L35–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L35-L52)**　第一条例子要求编译失败。即便生命周期写成 `'static`，`AsyncKernelLaunchBuilder` 也没有实现 `DeviceOp` 或 `IntoFuture`。把它传给要求操作类型的 `schedule` 会在类型检查时被挡住，避免半成品被直接排队。

**[L53–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L53-L62)**　第二条负例单独检查 `Send`。参数仍在组装时，类型擦除用到的裸指针不能靠一个 `'static` 标注变成跨线程承诺。只有完成组装、封闭修改入口的类型才另有手工证明。

**[L63–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L63-L80)**　构造器里有两组容易混淆的字段。`args` 保存要给驱动复制的参数值，`resources` 保存共享存储和读写标志。`configured` 可尚未填写，集群、协作和程序化依赖启动各有独立开关。`PhantomData<&'a mut ()>` 将借用期带在类型上，不持有实际分配。

**[L81–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L81-L95)**　完成后的 `AsyncKernelLaunch` 不再公开改几何或改参数的安全方法。负例试图调用 `set_launch_config`，要求报找不到方法。这样，在不安全边界确认过的一组参数不会被后续安全代码单独替换配置。

**[L96–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L96-L107)**　正例将三个带同一借用期的启动操作接成 `then`、`and_then_with_context` 和 `await`。`assert_send` 在编译期核查整个异步块可移动。这里没有运行设备代码，也没有要求借用必须达到 `'static`。

**[L108–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L108-L124)**　成品仍保有函数、资源、参数区和各项属性，几何字段已从 `Option<LaunchConfig>` 变成确定的 `cfg`。具体用哪条流要等执行上下文提供，所以构造出成品还不能证明最终的流与函数匹配。

**[L125–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L125-L133)**　`unsafe impl Send` 的论据逐项针对被擦掉的值。显式装箱的非 `Copy` 值受 `Send` 限制，复制进去的标量没有析构器，安全接口不再取回被擦除的值。函数由可共享的 `Arc` 持有，原借用期仍保留。这里没有一并实现 `Sync`。

**[L134–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L134-L139)**　`INLINE_SLOTS = 32`。按注释采用的张量传参方式，一个三维张量用一个指针、三个尺寸、三个步幅，共 7 槽。四个这样的张量共 28 槽，余下 4 槽可放四个单槽标量，也可以被两个 24 字节的值用完。

**[L140–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L140-L154)**　驱动参数数组的每个元素指向一个主机参数值。若该值是设备地址，数组元素仍须指向存放该地址的主机位置。`Mixed` 把普通值区、单独装箱的值和合并次序分开，允许前两类值按各自的布局存放。

**[L155–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L155-L163)**　`Inline` 有两套并行计数。`values_len` 数占用的槽，`args_len` 数逻辑参数。每个参数只记一个起始槽号，32 槽内用 `u8` 足够。用 `MaybeUninit<u128>` 做槽，容得下写入结构体后没有初始化的填充字节。

**[L164–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L164-L172)**　`Heap` 让两个数组各自增长，偏移扩大成 `usize`。值向量仍以 `MaybeUninit` 为元素，扩容时搬的是存储，无需把含填充的 16 字节解释为一个有效的整数。记录槽号使搬家之后仍可定位旧参数。

**[L173–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L173-L183)**　默认从空的内联区开始，值数组未初始化，偏移数组置零，两种长度均为零。只有落在已用前缀内的偏移才有意义。第一项写入前不能从那些零推断已经有参数位于槽 0。

**[L184–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L184-L199)**　`Debug` 只展示参数个数和可用的偏移，混合模式只展示总数。既不需要猜参数的真实类型，也不会为了打印读取未初始化的槽。仅凭输出中的 `len` 不能反推参数区的字节数。

**[L200–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L200-L208)**　`push<T: Copy>` 先看对齐需求。超过一个 `u128` 槽的大小就走 `Box<T>`，让类型自己的布局决定分配对齐。宽和对齐是两件事，24 字节、对齐 8 的值可以跨槽，要求 256 字节对齐的值则要另存。

**[L209–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L209-L215)**　处于 `Mixed` 时，先记下普通区的参数数目，再把新值推入普通区并追加 `Plain(index)`。这个下标指向第几个普通参数，与它占几槽无关。普通值所需槽数是 `ceil(size / 16)`，下限为 1，零大小值也有一个起点。

**[L216–227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L216-L227)**　内联写入要求整个值放得下，而且仍有一格偏移记录可写。例如已有 31 个单槽值，再压一个 24 字节值就会超过 32 槽。能放下时先把将使用的连续槽写零，随后才按真实类型写入。

**[L228–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L228-L238)**　写指针从整个数组的基址加槽号再转成 `*mut T`，使多槽写入落在同一段已预留的存储里。成功后记一个起点，槽数加 `slots`，参数数加 1。开头例子中三个起点依次为 0、1、3，第三个值不会覆盖第二个值的尾部。

**[L239–250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L239-L250)**　空间不足时把已有值的有效前缀和偏移的有效前缀分开复制，后者逐个扩宽。两只向量都按包含新值的需求预留双倍容量。迁移时保留 `MaybeUninit`，因为先前写零并不保证随后的类型化写入也会初始化结构体填充。

**[L251–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L251-L260)**　首次转堆和早已在堆上的情况汇合。`resize` 先腾出所需槽，再根据最新基址写入，最后保存的是迁移前后都有效的槽号。`unreachable!` 依赖前面已分别处理混合、内联成功和转堆三种分支。

**[L261–281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L261-L281)**　`with_param_ptrs` 把最终参数数组交给一次性闭包。混合模式先取得普通区的指针向量，再按 `order` 挑出 `Plain(i)` 或 `Boxed(i)`。即使普通区后来扩容，插在两个普通值中间的装箱参数也仍占原来的逻辑位置。

**[L282–297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L282-L297)**　内联模式此时才读取基址，栈上再准备 32 格未初始化的指针空间。迭代器只取 `offsets[..args_len]`，对每个起点写一个指针。前面用偏移推迟取址，现在就无需在每次构造器移动时修补指针。

**[L298–308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L298-L308)**　`from_raw_parts_mut` 的长度是刚写好的 `args_len`。若按槽数建切片，跨两槽的一个参数就会多暴露一格未写的指针。这个临时切片只供当前调用使用，闭包结束后不能再拿它向驱动提交。

**[L309–322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L309-L322)**　堆模式按当前 `Vec` 基址与偏移表收集指针，再调用同一个闭包。普通内联路径省掉了构造指针数组的堆分配，堆和混合路径仍要建临时向量。不能从这点推断整次启动没有其他分配。

**[L323–336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L323-L336)**　`ErasedArgument` 把 `*mut c_void` 和一个认识原类型的销毁函数配对，`Drop` 通过该函数接回所有权。`ArgumentIndex` 又用不同变体区分两张表里的索引，否则同一个数字 0 无从表示究竟取哪个参数。

**[L337–347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L337-L347)**　`param_vec` 在临时切片有效时复制指针列表，指向的值仍属于参数区。`len` 对三种表示分别取 `args_len`、偏移表长度和顺序表长度，始终回答「共几个实参」，正是混合路径给新参数编号所需的量。

**[L348–360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L348-L360)**　`push_box<T>` 内的 `drop_box<T>` 保留具体类型，之后才能用同一类型的 `Box::from_raw` 释放。首次切入混合模式时，已有参数全在普通区，先生成连续的 `Plain` 索引，再用 `mem::take` 取走之前的整块存储。

**[L361–371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L361-L371)**　现在已知处于 `Mixed`。先用旧的 `boxed.len()` 记下一项 `Boxed`，再把 `Box::into_raw` 得到的地址和 `drop_box::<T>` 一起保存。单独分配的值不随指针表重排而移动，最终也要按原来的布局和析构逻辑释放。

**[L372–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L372-L387)**　`new` 只要求一个函数句柄。参数区、资源列表都是空的，`configured` 与集群形状尚未指定，协作和程序化依赖启动默认关闭。此时既没有绑定执行流，也没有做任何设备提交。

**[L388–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L388-L398)**　`push_device_ptr` 走标量存储，压入地址的数值。其 `unsafe` 条款要求核对地址、范围、元素类型和权限，并保证所指数据活到完成。`push_arg_arc` 则交给相应的编码实现处理，单凭收到 `&Arc<T>` 不能推出它自动登记了访问。

**[L399–412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L399-L412)**　`set_launch_config` 存入可选配置，后一次设置覆盖前一次。直接走构造器的 `unsafe execute` 会先检查它，缺失则报 `Launch`，存在则转交 `finalize_unchecked(config).execute(ctx)`。两条装配路径由此共用实际提交实现。

**[L413–420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L413-L420)**　程序化依赖启动（PDL）开关只改变主机提交属性。对依赖数据的访问还需内核在设备端先等待，两者也都不能把「一定会重叠运行」作为正确性条件。仅设置布尔值无法代替这份协议。

**[L421–428](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L421-L428)**　`push_boxed_arg_unchecked` 要求 `T: Send + 'static`，允许携带需要析构的参数对象。能跨线程移动和拥有足够长的寿命没有说明布局、初始化字节或设备可解引用性，这些仍由调用者核实。这里把整个 `Box<T>` 交给前面带销毁函数的存储。

**[L429–433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L429-L433)**　`retain_buffer` 把共享字节存储和写入意图追加到 `resources`。此时还没有执行流，不能在这里完成按流的访问登记。一个条目也不会顺便压入参数地址，前面的地址操作与这里的保活操作需要配合。

**[L434–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L434-L443)**　`push_scalar_arg<T: Copy + 'a>` 直接复制进参数区，支持生成代码传入普通值、自定义结构体等。`Copy` 让普通区可以省去逐项析构，`'a` 约束值中可能有的借用。两项都不检查实际内核签名。

**[L444–467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L444-L467)**　`push_arg` 调用 `KernelArgument` 的编码方法。`Box<Rc<u32>>` 的编译失败用例说明不能直接把这类值当成实现了参数编码的类型。通用入口的界限是 `KernelArgument`，不要把显式装箱入口的 `Send + 'static` 机械地套到所有路径上。

**[L468–483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L468-L483)**　`push_args` 把一组异构参数交给 `KernelArguments`。示例按内核形参顺序列出尺寸、系数、指针与长度。编译器知道元组的每个元素有没有编码方法，但无法只靠这个元组验证某个已加载的设备函数恰好接受这串参数。

**[L484–501](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L484-L501)**　`set_cluster_dim` 保存线程块集群形状，`set_cooperative` 请求网格协作，为全网格同步表达共同驻留要求。两者可以同时启用。设置方法没有检查设备资源是否足够，也没有立即调用 `cuLaunchKernelEx`。

**[L502–526](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L502-L526)**　`finalize_unchecked` 的安全清单把输入分成几何与动态共享内存、集群与协作属性、参数 ABI、分配寿命与别名、流与函数的上下文五组。调用者只能在已经满足这些条件时接受原始配置。一般调用可对照[核心包的预验证路径](../cuda-core/88-launch.rs.md)。

**[L527–551](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L527-L551)**　负例要求直接安全调用被拒绝。实现本身只移动函数、资源、参数和标志，把本次传入的 `cfg` 写进成品。尤其要区分它与 `execute`，显式传入的配置不会拿先前的 `configured` 作比较。消费 `self` 防止再从原构造器改动这批参数。

**[L552–570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L552-L570)**　私有 `launch` 再次写明真正提交时的要求。形参指针必须指向主机端正确定型、正确对齐的值，流要属于函数的 CUDA 上下文。主机端存储的最低寿命止于驱动取走参数，设备访问的最低寿命要延长到最后一次使用。

**[L571–578](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L578)**　先从执行上下文取真实流，然后比较函数和流的底层上下文。不匹配就直接构造 `DriverError(CUDA_ERROR_INVALID_CONTEXT)`。即使外层拿到 `DeviceError::Driver`，也可能是此处主机预检查构造的，不能断言已经进过驱动启动函数。

**[L579–584](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L579-L584)**　请求 PDL 的同时若指定集群或协作，立即报 `DeviceError::Launch`。这里检查的是 `cluster_dim.is_some()`，所以显式给 `Some((1,1,1))` 仍算启用集群。通过这道检查才去绑定线程的当前上下文。

**[L585–591](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L585-L591)**　入队前先把函数的 `Arc` 登记进执行上下文，再逐条调用 [`retain_buffer`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L152-L176) 登记存储与写标志。这样模块、分配和访问约束可以跟随提交。若某条登记失败，`?` 在发出启动前退出，先前成功的登记仍归该次提交管理。

**[L592–607](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L592-L607)**　取出配置和标志后，仅 PDL 分支读取[设备架构名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L511-L526)。剥掉 `sm_` 与末尾 `a`、`f` 后按整数解析，失败按 0 处理，小于 90 则拒绝。检查发生在资源登记之后，尚未生成最终参数数组。通过架构门槛也不替设备代码插入等待。

**[L608–619](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L608-L619)**　`with_param_ptrs` 使参数存储在驱动调用期间保持有效。三元组匹配先处理 PDL，传入裸函数、流句柄与几何参数。前面的互斥检查使通配位置不会吞掉别的有效属性。[底层 PDL 路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L72-L120)找不到扩展入口时会报不支持，无法等价地改发普通启动。

**[L620–639](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L620-L639)**　同时要求集群与协作时走[组合入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L386-L407)，仅有集群时走 `launch_kernel_ex_on_stream`。两条路径都把集群形状与网格、线程块形状分别传递。只传后两组维度表达不了集群怎样组织线程块。

**[L640–660](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L640-L660)**　余下两种分别为仅协作和普通启动。连同 PDL 共五条可执行路径，最后统一把底层失败映射为 `DeviceError::Driver`。函数返回表示这次提交已有结果，主机参数区可随 `self` 销毁，设备上何时执行完毕另由[异步等待](39-device_future.rs.md)处理。

**[L661–676](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L661-L676)**　`OwnedAsyncKernelLaunch<R>` 配对一个 `'static` 的启动操作与调用者想拿回的 `R: Send`。`resources: R` 在这里是输出载体，和内层 `Vec<(RawDeviceBuffer, bool)>` 使命不同。即使组合器提前丢掉输出，GPU 需要的存储也必须已在内层登记。

**[L677–692](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L677-L692)**　`KernelArgument` 定义按值编码，`DeviceCopy` 类型统一进入普通 `push` 路径。`ArcKernelArgument` 另给共享对象一个以 `&Arc<Self>` 为接收者的扩展点。元素种类、Tile 形状等语义检查要到前端找，在这里不会自动遍历 `Validator`。

**[L693–710](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L693-L710)**　`KernelArguments` 规定整组参数依次写入。`diagnostic::on_unimplemented` 定制约束不满足时的提示，帮助定位元素类型或元组长度问题。这个 trait 和单参数 trait 分开，单个自定义参数也可以自行编码多个底层值。

**[L711–729](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L711-L729)**　宏对空元组生成空操作，对非空元组按列出的索引依次调用 `push_arg(self.$idx)`。这一顺序决定驱动看到的参数顺序。宏体和展开后产生的实现没有额外计入文件头的静态函数数目。

**[L730–763](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L730-L763)**　从 `()` 到 32 元组逐行列出实现，最后一个索引为 31，类型名从 A 延伸到 AF。元组最多 32 项是这张实现表的范围，内联普通区的 32 槽则是容量。可以分次压入更多参数，也可以在元组不到 32 项时就因宽值而转堆。

**[L764–772](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L764-L772)**　普通成品的 `DeviceOp::Output` 是 `()`，不安全的 `execute` 消费成品并调用一次 `launch`。调用者收到执行结果不代表可以立刻释放仍在飞行的资源，正常提交需要前面登记的所有者继续存在。

**[L773–784](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L773-L784)**　`IntoFuture` 在默认策略回调里直接调用 `self.schedule(policy)`。外层取策略失败和内层调度失败都转成 `DeviceFuture::failed`。与先取流再建上下文的写法相比，这里在回调尚未结束时就解析内存池，可对照[同线程嵌套查询](../../checks.md#async-pool)。

**[L785–794](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L785-L794)**　拥有输出的版本先拆出启动与 `resources`，`launch(ctx)?` 成功才返回 `R`，失败则不会交付它。此时的成功只指提交阶段。`R` 随后仍可能被投影丢弃，所以设备内存不能只靠这份返回值存活。

**[L795–809](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L795-L809)**　第二个 `IntoFuture` 保留 `R` 作为等待结果，采用同样的嵌套调度和错误转换。两个成品都显式实现了 `GraphNode`。捕获时允许登记，重放仍要重新取得对应访问，详见[图记录与重放](35-cuda_graph.rs.md)。

**[L810–825](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L810-L825)**　测试在主机上把指针转回压入时的 `T` 再 `read`，模拟驱动按形参类型取值。类型、对齐和闭包内的有效期由每个测试自己保证。这里没调用 CUDA，因而也没有验证实际设备函数的形参表。

**[L826–850](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L826-L850)**　先放入不同宽度和符号的三个标量，再加入 64 个 `u64` 迫使参数区扩容。测试既要求表示从内联变为堆，又按类型和下标核对全部 67 个值，能抓到早期参数在迁移后错位或丢失的问题。

**[L851–869](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L851-L869)**　恰好压满 32 个单槽 `u32`，此时仍要求内联，且通过临时指针数组逐个读回。追加一个 `u8` 才转为堆模式。这里用例刻意让一个参数恰占一槽，不能据此推广到所有形参。

**[L870–897](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L870-L897)**　`repr(C) Padded` 的 `u8` 和 `u32` 之间有填充。迁移 36 份这样的值后只比较两个有意义的字段，不能要求填充字节有稳定数值。注释指出 Miri 能发现把未初始化填充当整数读取的问题，普通字段断言本身无法证明所有字节都已初始化。

**[L898–922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L898-L922)**　`[u64; 3]` 占 24 字节，跨两槽，后面跟一个 `u8`。内联时先核对两项，再追加 32 个宽值并检查堆上的参数数目和两端。这样能把「跨槽写入」和「失去旧地址后重新定位」放在同一个输入里检验。

**[L923–936](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L923-L936)**　`u8` 后接 `u128`，测试对两个参数指针都查 16 字节对齐，再读回第二项。即使第一个值只写 1 字节，下一项也要从完整槽的边界开始。超过此对齐要求的情况交给下一个用例。

**[L937–960](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L937-L960)**　把 `align(256)` 的数组夹在一个 `u32` 和 64 个 `u64` 之间。普通区扩容以后，仍要求总数 66、第二个指针满足 256 字节对齐、内容完整，其后编号依次正确。它同时检查了装箱路径与 `order` 合并顺序。

**[L961–976](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L961-L976)**　最后给 `Probe` 的析构器接一个共享原子计数器。装箱后只销毁整个参数区，断言计数恰为 1，检验类型擦除后仍能用原类型回收对象。它覆盖主机存储的销毁次数，设备访问何时结束要看[提交保活](51-submission.rs.md)。

</details>

<details>
<summary>按函数名查定义（42 项）</summary>

## 直接查定义

[`Default for KernelArgStorage::default` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L174-L181) · [`Debug for KernelArgStorage::fmt` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L185-L197) · [`KernelArgStorage::push` L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L203-L259) · [`KernelArgStorage::with_param_ptrs` L265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L265-L320) · [`Drop for ErasedArgument::drop` L329](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L329-L331) · [`KernelArgStorage::param_vec` L338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L338-L340) · [`KernelArgStorage::len` L341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L341-L347) · [`KernelArgStorage::push_box` L348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L348-L369) · [`KernelArgStorage::push_box::drop_box` L349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L349-L351) · [`AsyncKernelLaunchBuilder<'a>::new` L375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L375-L386) · [`AsyncKernelLaunchBuilder<'a>::push_device_ptr` L391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L391-L393) · [`AsyncKernelLaunchBuilder<'a>::push_arg_arc` L394](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L394-L397) · [`AsyncKernelLaunchBuilder<'a>::set_launch_config` L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L399-L402) · [`AsyncKernelLaunchBuilder<'a>::execute` L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L406-L411) · [`AsyncKernelLaunchBuilder<'a>::programmatic_dependent_launch` L416](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L416-L419) · [`AsyncKernelLaunchBuilder<'a>::push_boxed_arg_unchecked` L424](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L424-L427) · [`AsyncKernelLaunchBuilder<'a>::retain_buffer` L430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L430-L432) · [`AsyncKernelLaunchBuilder<'a>::push_scalar_arg` L439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L439-L442) · [`AsyncKernelLaunchBuilder<'a>::push_arg` L463](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L463-L466) · [`AsyncKernelLaunchBuilder<'a>::push_args` L479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L479-L482) · [`AsyncKernelLaunchBuilder<'a>::set_cluster_dim` L485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L485-L488) · [`AsyncKernelLaunchBuilder<'a>::set_cooperative` L497](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L497-L500) · [`AsyncKernelLaunchBuilder<'a>::finalize_unchecked` L538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L538-L549) · [`AsyncKernelLaunch<'a>::launch` L571](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658) · [`OwnedAsyncKernelLaunch<R>::new` L672](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L672-L674) · [`KernelArgument::push_arg` L680](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L680-L680) · [`KernelArgument for T::push_arg` L685](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L685-L687) · [`ArcKernelArgument::push_arg_arc` L690](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L690-L690) · [`KernelArguments::push_args` L708](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L708-L708) · [`DeviceOp for AsyncKernelLaunch<'a>::execute` L768](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L768-L770) · [`IntoFuture for AsyncKernelLaunch<'a>::into_future` L777](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L777-L782) · [`DeviceOp for OwnedAsyncKernelLaunch<R>::execute` L788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L788-L792) · [`IntoFuture for OwnedAsyncKernelLaunch<R>::into_future` L799](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L799-L804) · [`arg_storage_tests::param` L821](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L821-L824) · [`arg_storage_tests::values_roundtrip_and_survive_arena_growth` L830](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L830-L849) · [`arg_storage_tests::common_parameter_counts_stay_inline` L854](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L854-L868) · [`arg_storage_tests::padded_values_survive_the_spill` L874](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L874-L896) · [`arg_storage_tests::multi_slot_values_roundtrip_inline_and_on_the_heap` L902](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L902-L921) · [`arg_storage_tests::slots_are_sixteen_byte_aligned` L926](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L926-L934) · [`extra_argument_tests::over_aligned_values_keep_order_across_plain_arena_growth` L941](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L941-L960) · [`extra_argument_tests::erased_arguments_drop_with_their_original_type` L962](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L962-L975) · [`extra_argument_tests::erased_arguments_drop_with_their_original_type::Drop for Probe::drop` L966](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L966-L968)

</details>
