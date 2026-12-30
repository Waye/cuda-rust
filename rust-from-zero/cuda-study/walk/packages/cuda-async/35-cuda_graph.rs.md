# cuda-async · 图捕获、更新与回放的三种生命期

[逐段目录](../../README.md) · [`cuda-async/src/cuda_graph.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs) · 705 行 · 25 段 · 15 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

图保存了要访问的资源。每次重放仍要在当次流上登记访问，否则捕获结束后新增的写入可能与重放冲突。　[L403–433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433)

<details>
<summary>逐段核对原文（25 段）</summary>

把 `CudaGraph<T>` 拆成三个问题。谁留住驱动对象，谁保住捕获时记下的地址，谁保证某一次访问的顺序。只有最后一个问题需要随每次启动重新回答。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L1-L17)**　入口组合了默认设备策略、可等待任务、记录上下文和驱动绑定。捕获采用 RELAXED 模式，模块仍在 Rust 层施加执行锁。

**[L18–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L18-L76)**　`CudaGraph<T>` 持有原流、共享执行句柄、可一次取走的输出。数据地址在捕获时被写进图。如需更新输入，应在稳定地址上改内容。拿到张量形状或指针不代表已写完数据。

**[L77–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L77-L106)**　`GraphExecHandle` 把原始图和可执行图的销毁合在一起。两只 OnceLock 固定整张图的上下文及资源集，Mutex 负责后续尚未消费的更新。Arc 令先建 launch 再丢 graph 的序列依然有所有者。此处 Send/Sync 的安全说明依赖驱动对象的相应能力和最终一次析构，不能泛化到任意裸句柄。

**[L107–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L107-L141)**　`instantiate` 先让驱动向未初始化的输出槽写 exec。失败只清理已接管的原图。成功就先构造完整所有者再 upload，故上传失败经 Drop 清理两个对象。这里能看到部分构造阶段的所有权交接。

**[L142–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L142-L167)**　`adopt_capture` 按底层存储身份建索引。同一地址第一次加入数组，后续若由读升级为写则替换，写不会降级为读。捕获中重复触碰一个缓冲区只增加一次回放租约。随后冻结列表，保留上下文里的主机端资源。

**[L168–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L168-L179)**　析构先尝试绑定上下文，按可执行图、原图的次序销毁非空对象。结果被忽略，析构路径不能承担错误报告职责。

**[L180–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L180-L209)**　`capture_on` 统一两个公共入口的捕获过程，执行锁由调用者提供。绑定捕获流的设备，开始记录，用 catch_unwind 隔离用户闭包。遇到可展开的 panic 先结束捕获、销毁可能生成的图，再传回原 panic。

**[L210–228](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L210-L228)**　普通返回也必须调用 end_capture。记录和结束都出错时保留记录错误，只有结束失败就报驱动错误。成功但返回空图也显式拒绝。仅当两边都成功才实例化。

**[L229–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L229-L242)**　同步排空的是上传工作。此刻记录的计算仍待启动。`destroy_graph` 封装失败路径上的非空判断，避免在无句柄时销毁。

**[L243–275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L243-L275)**　`capture` 接收一般的 DeviceOp，持锁构建 capture 上下文，执行一次 Rust 端逻辑后将资源移交给共享 exec。与下方受 GraphNode 约束的 `scope.record` 分开理解，两者入口的 trait bound 确实不同。

**[L276–288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L276-L288)**　`take_output` 用 Option::take 转走首个 T。原图的存储保活不随之转移。读取结果仍须安排在回放完成之后。

**[L289–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L289-L337)**　`update` 选择捕获流。下一次 `sync_on(graph.stream())` 可以用同流顺序。默认调度选到另一条流时，之前的更新没有自动生成跨流依赖。两个编译失败示例分别限制有返回值的操作和丢失 GraphNode 约束的装箱操作。

**[L338–355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L338-L355)**　持锁执行 Output 为单元的 GraphNode，随后把本次 ctx 加入 pending 再返回执行结果。普通 Err 也走保留路径，因为此前可能已经提交了部分操作。多次只更新不启动会积累上下文。

**[L356–399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L356-L399)**　`launch` 仅克隆 exec 并构造操作。`stream` 暴露捕获流供显式排序。GraphLaunch 本身没有捕获流字段，实际启动流由执行它的上下文选择。

**[L400–418](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L400-L418)**　`execute` 首先比较设备上下文、绑定线程并保留 exec，随后遍历冻结的存储清单，按当前提交重新获取访问权。任一冲突使调用在 cuGraphLaunch 之前退出。

**[L419–435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L419-L435)**　`mem::take` 把待处理更新从互斥容器移走，锁外逐个交给本次提交。保留更新的资源解决生命期问题。最终传给驱动的是当前执行流，保留资源不会让异流自动等待。

**[L436–453](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L436-L453)**　`into_future` 从默认策略取流，组装尚未执行的 DeviceFuture。策略不可用或选流失败都转成失败 Future，错误路径也服从相同的 await 接口。

**[L454–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L454-L478)**　`Scope` 让每次 record 消耗掉一次操作的 Rust 借用。先写后读同一个缓冲区可以分两次借用，执行次序留在捕获流的记录里。

**[L479–511](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L479-L511)**　注释给出记录期的前提。捕获只记录流上的工作，线程本地执行锁拦截嵌套同步执行，一次 record 返回后才允许下一次借用。`then_unchecked` 的约束由 unsafe 调用方承担。锁的作用范围是当前线程的这套 API。

**[L512–546](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L512-L546)**　GraphNode 条件旨在让录制节点使用预分配的稳定存储，避开录制期分配、尚未初始化的值和错误释放。回放期另有存储保活和租约。分清两个时期，就能解释为何仅靠借用检查器还不够。

**[L547–568](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L547-L568)**　文档列出闭包内同步或等待的重入错误。`PhantomData<*const ()>` 将 Scope 限在本线程，使它和线程本地执行锁的范围一致。

**[L569–594](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L569-L594)**　`record` 允许有 Send 输出的 GraphNode，立即用同一上下文执行记录逻辑。返回值可携带元数据。与 update 的单元约束不同，这里仍处于捕获阶段。

**[L595–644](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L595-L644)**　`CudaGraph<()>::scope` 构造受限 Scope 并将它借给 FnOnce。成功时复用 capture_on、adopt_capture，把单元结果放入图，失败及展开清理也复用共同入口。

**[L645–690](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L645-L690)**　模型示例选用固定输入、固定输出和图三个字段，构造时捕获一次。每次 forward 用更新后同流启动的顺序刷新结果。克隆输出句柄不会复制一份独立的结果快照。

**[L691–705](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L691-L705)**　`Module` 仅声明可发送的输入、输出及可变接收者上的同步 forward。Backward、Parameterized 留在展望注释里，不能当作现有导出。

</details>

<details>
<summary>按函数名查定义（15 项）</summary>

## 直接查定义

[`GraphExecHandle::instantiate` L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L112-L140) · [`GraphExecHandle::adopt_capture` L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165) · [`Drop for GraphExecHandle::drop` L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L169-L177) · [`capture_on` L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L189-L235) · [`destroy_graph` L237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L237-L241) · [`CudaGraph<T>::capture` L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L261-L274) · [`CudaGraph<T>::take_output` L285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L285-L287) · [`CudaGraph<T>::update` L338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L338-L354) · [`CudaGraph<T>::launch` L378](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L378-L382) · [`CudaGraph<T>::stream` L385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L385-L387) · [`DeviceOp for GraphLaunch::execute` L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433) · [`IntoFuture for GraphLaunch::into_future` L439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L439-L451) · [`Scope::record` L582](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L582-L592) · [`CudaGraph<()>::scope` L624](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L624-L642) · [`Module::forward` L704](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L704)

</details>
