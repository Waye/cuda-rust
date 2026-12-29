# Native SIMT 精读｜同一行向量加法，为什么有三套参数？

打开 [vecadd 的内核与宿主程序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L36-L90)，先数三次。第 41 行的函数有 **3 个形参**，第 79 行调用同名方法时传了 **5 个实参**。继续追到驱动，内核参数表里却有 **6 个槽位**。三个数字都对。解释这件事，能把宏、类型系统、编译器和运行时串成一条可以逐行验证的路径。

本文对应提交 `b6464743`，只追踪 `cuda-oxide` 的原生逐线程编程路线。带“推断”的段落是从实现和反例归纳出的设计判断。提到的历史修复来自仓库提交记录，测试断言用来说明设计承诺，不代表本次重新执行过测试。

## 01 / 先看两个时刻，再看目录

CPU 执行 `main`，先建立上下文，取得流，准备 1024 对数字。它把两列输入送入设备缓冲区，另分配一列清零的输出。随后调用 `kernels::load`，最后把任务排进流里。GPU 上，每个线程只执行 `vecadd` 描述的局部动作。比如编号 3 的线程读取 3 和 6，写出 9。CPU 读回结果后，[另算一遍期望值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L89-L116)。

不过，去源码中搜索 `fn load` 或者 `impl LoadedModule`，在这个示例文件里都找不到。它们在编译时已经生成。读库时，把调用发生的时刻和代码生成的时刻分开，就能少走许多弯路。

| 时刻 | 输入 | 产物 | 下一层从哪里接手 |
| --- | --- | --- | --- |
| 宏展开 | 内联模块和 Rust 函数声明 | 带标记的入口、宿主方法、参数打包代码 | [模块展开器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L81-L128) |
| rustc 完成前端分析后 | 已具体化的函数实例及其 MIR | 设备入口与可达函数集合 | [收集器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1257) |
| 设备代码生成 | 类型化中间表示及目标约束 | 本例常规路线下的 PTX | [后端协调函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L274) |
| 宿主链接 | 设备载荷和符号目录 | 带 `.oxart` 数据节的宿主程序 | [目标文件封装](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1089-L1123) |
| 应用运行 | 模块、流、启动配置、设备缓冲区 | 一次驱动提交，以及之后可读回的结果 | [普通启动分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1626-L1637) |

**推断。** 从仓库目录看，编译和运行似乎互不相干。沿 `vecadd` 走一遍，会发现双方需要在三个地方严格一致。它们必须找得到同一个入口，用同样的顺序解释参数，并对哪些线程可以访问哪些数据持有相同假设。后面每一层都可以用这三个问题来检查。

## 02 / 从 3 到 5，再到 6

### 三个逻辑参数

[设备签名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L40-L47)中的 `a` 和 `b` 是只读切片，`c` 是可写的 `DisjointSlice<f32>`。切片把一段数据的起点和元素个数交给使用者。`mut c` 允许在内核里对这个视图做可变借用。只看这几个字，还无法回答不同线程是否会修改同一个位置。

### 五个宿主实参

[模块宏收集内核信息](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L631-L672)时，先取得各个参数的类型，再读取启动约束。[参数建模函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L176-L229)把只读切片改写成宿主侧的 `&DeviceBuffer<f32>`，把这里的输出改成 `&mut DeviceBuffer<f32>`。生成的[普通启动方法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L581-L627)在这三个缓冲区前面加上流和启动配置。调用方法时的接收者 `module` 持有已解析的函数句柄，不计入那五个显式实参。

流回答任务排在哪里，配置规定多少块、每块多少线程、申请多少动态共享内存。[驱动参数的实际分栏](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L48-L69)显示，这些信息有自己的传递位置，无须给每一个线程额外增加两个内核形参。

### 六个内核参数槽位

[宏按形参生成局部变量](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1339)，[宿主辅助函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L259-L308)从缓冲区取出地址和元素数，再把保存这些值的局部变量的地址依次放进表中。写成便于核对的示意图如下。

```text
宿主调用     stream   config   &a_dev       &b_dev       &mut c_dev
                                ↓            ↓            ↓
参数槽位                        0     1      2     3      4     5
槽位所指向的值                  a_ptr a_len  b_ptr b_len  c_ptr c_len
设备端视图                      a            b            c
```

第一槽容易读错。驱动看到的是一块宿主存储的地址，该存储里的数值才是设备地址。[参数传输单测](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L1215-L1229)故意把设备地址设成一个易认出的数，再从参数表第一项解引用取回原值。第二槽为 1024，单位是元素。若把 4096 字节当成 4096 个元素，签名上的整数类型仍然正确，边界判断却会放行多余的下标。

接收端在另一座库中。[函数签名转换](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L471-L539)把每个切片拆成指针和 64 位长度，随后[入口序言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L963)按顺序取出这些槽位，[重新组合成切片值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1114-L1155)。这里体现的 ABI，即二进制接口约定，规定了双方怎样解释一串缺少 Rust 类型标签的数据。普通结构体在内核边界保留整体，设备内部辅助函数则可以拆字段，不能把“每个参数都摊平”推广到整套系统。

还有一个值得停留的细节。[零长度切片的处理](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L217-L246)专门把零字节分配可能返回的零地址改成非零、已对齐的哨兵，只改变启动包。它没有额外申请显存，也没有让空切片变得可解引用。这样做是为了满足 Rust 引用对地址的约束。设备侧[只把已经证明的引用属性带到物理指针槽](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L413-L452)，不能让长度、行宽也继承这些属性。

## 03 / 一个编号为什么要有两种表示

`let idx = thread::index_1d()` 后面马上接着 `let idx_raw = idx.get()`。如果两者都代表 3，保留两个名字有什么价值？

[ThreadIndex 的字段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L330)中，实际数字只有 `raw`。其余类型标记记录了作用域、索引空间以及线程间传递限制。`idx_raw` 适合普通下标运算。`c.get_mut(idx)` 则要求使用匹配的线程索引，不能随手填入 `idx_raw % 2`。假如允许这种替换，编号 1 与 3 的线程即使都没有越界，也会写到同一地址。[可写引用的形成点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500)先检查元素大小、编号有效性、输出长度，最后才进入狭小的裸指针操作。

这里的约束在哪一层生效？[导入器对 ThreadIndex 的处理](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L737-L743)直接把它翻译成 `usize`。Rust 在前面限制了能编写哪些索引操作，生成代码时无需为每个线程携带一份描述索引来源的运行时对象。算术和真实启动维度尚未证明的部分仍然有检查。

### 第一次跳转定义很可能会走错

[公开的 index_1d](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L834-L845)函数体只有 `unreachable!`。在宿主里直接调用它会失败。[宏的调用改写规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L146-L172)和[作用域注入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L444-L459)把内核里的调用引到内部实现。那里才会计算

```text
全局编号 = 块编号 × 每块线程数 + 块内线程编号
```

[内部实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L601-L657)先检查乘加能否表示。若启动形状未经证明，还要核对 Y、Z 方向。举例说，启动两行线程却只计 X，坐标 `(7,0)` 和 `(7,1)` 就会得到同一个编号。旧式未声明维度的路径会生成无效索引，后续取写位置因而失败。这个保护不能保证程序得到正确的完整输出。

换成[已经证明是一维且坐标适合 u32 的入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L771-L784)，主机先确保轴向线程总数不超过 2 的 32 次方，最大下标于是至多为 2 的 32 次方减一。设备可以用窄乘加。这是一个清楚的设计选择，改变检查发生的位置，设备端所需的指令也可能改变。实际速度仍取决于具体生成代码和测量。

### 换成每个 warp 只写一次会怎样

[warp_index](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L660-L688)没有直接用全局线程号除以 32。试着让每个块有 48 个线程。第一个块里，第二个 warp 的首线程全局编号是 32，下一个块的首线程编号是 48。两数整除 32 都得 1。实现先把每块的 warp 数向上取整，再用块号乘这个数量，加上块内 warp 号，并只给 lane 0 返回写索引。这里的关键是 **线程分组的边界由块决定**。

## 04 / 长度、覆盖、互斥是三个问题

[默认启动配置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L38-L52)取 256 个线程一块，并向上取整块数。把 `N` 改成 1025 后，5 块会发出 1280 个线程。若三列长度都为 1025，最后 255 个线程取不到 `c` 的写入位置，连两个输入也不会读取。这由 `if let` 内外的代码位置保证。

| 改动 | 哪一道检查还能通过 | 会留下什么问题 |
| --- | --- | --- |
| 只发 4 块，三列长度都是 1025 | 所有已经启动的线程都能正常写 | 下标 1024 无人处理，输出仍为初值 |
| 发 5 块，`b` 只有 1024 项 | 编号 1024 能取得 `c` 的写位置 | 随后对 `b` 的索引越界，默认检查路径可能触发设备陷阱 |
| 将任意整数直接当写索引 | 数值可能始终在范围内 | 多个线程可以同时写同一格，标准 `get_mut` 正是要限制这种调用 |

[断言翻译器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L393-L430)区分边界断言与其他断言，默认路径还把[可能触发陷阱的断言和成功跳转分开](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L486-L500)，以免合并控制流时顺手删除检查。显式选用 `unchecked_indexing` 后，符合条件的边界断言会被跳过，此时真正的越界访问会导致未定义行为。不能把这个选项当成通用的无害提速开关。

对照 [strided_scale](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L176-L191)，它把块大小和长度关系写在声明上。主机先准备几何配置，再传入本轮的输入输出。第二次调用把输入换成 64 项，仍复用相同准备结果，[示例断言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L444-L498)要求 CPU 报出左右值 64 和 512。[生成的方法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L666-L692)清楚保留了次序，先验证流，再检查当前实参，最后才打包发出。

**推断。** 可以复用的事实与每次调用才知道的事实应该有不同的寿命。这里 `n=256`、`stride=2` 时实际最大读取下标只有 510，511 项已经能覆盖这些读取，示例声明却要求 512 项。契约是人写出的条件，可以刻意保守。验证一条关系成立也无法替作者证明整段内核算法正确。

## 05 / 一次真实的缺陷怎样穿过四个库

提交 `cd5ef3941`（#653）记录了一次二维写入冲突。假设行宽可由每个调用点选择，线程甲把行列 `(1,0)` 按宽度 5 展平，线程乙把 `(0,5)` 按宽度 100 展平。结果都等于 5。即使两个宽度分别来自全体线程相同的常量，线程仍可能根据自己的编号作出不同选择。一旦只保留展平后的 5，就再也无法知道它来自哪一组行列。

[现在的回归测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L709-L724)给了一个很好的阅读顺序。先看期望值，再往回翻实现。若目标宽度为 5，第二个坐标的列号已经超出本行，必须返回 `None`。若目标宽度为 100，写入位置分别为 100 和 5，不再冲突。

| 修复落点 | 必须一起改变的内容 |
| --- | --- |
| [cuda-device 生成坐标](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L724-L769) | 暂存行列，避免过早丢掉二维信息 |
| [cuda-device 取可写位置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L546-L575) | 读取被访问切片自己的宽度，先验证列号，再展平并检查总长度 |
| [cuda-host 传入新字段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L414-L443) | 原来的指针和元素数后面增加一个 u32 行宽 |
| [mir-importer 判定布局](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L710-L739) | 从 rustc 查到的 `space` 字段判断是否需要额外数据，静态索引空间仍可省略零大小字段 |
| [mir-lower 还原参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1138-L1155) | 在设备入口把额外槽位插回切片，函数体才能取得真实宽度 |

这条历史记录还提到，早期实现漏掉入口重组时，代码能编译、能运行，观察到的行宽却是零。按当前[重组函数的注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1114-L1122)，未填的字段其实处于未定义值状态，不能依赖它总是零。

[宏层还有一道补充防线](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L374-L407)。过程宏能看见写法，却无法像类型检查器那样展开所有别名。若把一个动态宽度类型藏在别名后，宏可能按两槽打包，设备却等待三槽。生成代码会额外要求一个封闭的 trait 约束，让 rustc 核对真实索引空间与打包选择。**推断。** 当一层缺少判断所需的信息，可以把自己的假设变成下一层必须验证的条件。这样就能让原本运行时才暴露的错误提前到编译期。

## 06 / 为什么在 rustc 生成 MIR 以后分流

### 宏负责标记，调用图决定设备工作量

[普通内核的宏展开](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L323-L362)给函数加保留前缀，并保留用户可见的 `vecadd` 作为设备导出名。[后端入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L647)拿到的是 rustc 已经分析过的具体函数实例。MIR 是 Rust 编译器在源码与机器指令之间使用的表示，用基本块、赋值、分支和调用描述程序。泛型函数在类型参数具体化之后可能变成多个实例，这个过程叫单态化。

[设备收集器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1777-L1801)从入口出发，跟踪具体实例能够到达的代码。设想一个泛型辅助函数在 `if T::ENABLED` 内调用某个额外实现。当当前实例的条件恒假时，那个实现可能根本没有被实例化。若无差别遍历所有分支，就会要求一个不存在的符号。[导入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2239-L2252)继续核对并使用这份可达性信息，连指针地址空间等全函数分析都排除死块。

这也解释了同一个文件里为什么能出现 `println!` 和 GPU 内核。主机函数并不会因为和内核相邻就变成设备依赖。[依赖过滤](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2640-L2705)看定义实际来自哪个 crate，一般拒绝真正的 `std` 调用，同时给特定浮点包装和数学操作留了明确处理规则。调试输出里显示的 `std::option::Option` 可能只是 `core` 项的重导出。以文件为单位要求整个示例都写成 `no_std`，会误读这个边界。

### 复用宿主前端要承担哪些成本

- **数据模型。** [host_target_supported](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1489-L1515)明确要求 64 位小端宿主。前端已经决定 `usize`、指针宽度和字段偏移，后端不能直接把另一种布局交给设备。
- **依赖体积。** [Cargo 包装器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L426-L443)要求保留跨 crate 的 MIR，否则依赖里的某些普通函数只有调用、没有实现。当前策略也会增大纯宿主依赖的元数据。
- **同步语义。** 同一处选项关闭了 JumpThreading。[源码里的屏障示意](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L142-L166)展示了风险，分支汇合处的一次屏障可能被复制到两条路径各一次。参与线程各自都执行了一次同步，却没有抵达同一个屏障实例。[设备 API 的约定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L1140-L1149)也要求检查线程是否会合。
- **编译器版本。** [device_codegen 的转换点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1188-L1204)把 rustc 内部实例转换成 `rustc_public` 形式。后面的[独立代码生成库](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L6-L14)甚至能脱离 rustc 使用，但其[内存中间表示仍有同版要求](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L39-L46)。隔离依赖可以缩小升级影响范围，并未消除版本成本。

**推断。** 在宏阶段直接生成 PTX，需要自行解决类型、泛型实例以及跨库调用，到全部变成普通低层指令之后再找回哪些东西是切片、索引空间和启动声明，又容易丢掉关键信息。选择 MIR 这个交接点，使两边都能保留足够的结构。代价是在编译选项、依赖和数据布局上必须明确限定支持范围。

### 两种看似相同的名字问题

为不同泛型实例找入口，[compute_kernel_export_name](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L436-L452)用具体函数项类型产生后缀，[宿主端按相同规则构造名字](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L382-L400)，[首次查找后缓存函数句柄](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1412-L1461)。这里要解决的是“同一轮编译里，两个具体实例如何区分”。

另一件事是“换个构建目录，设备函数的排列次序是否稳定”。提交 `9276b04ac`（#1970）记录了编译元数据改变遍历顺序的情况。[入口排序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1308-L1325)优先使用基本名和带实参的路径，同一源码位置的闭包仍然可能显示相同路径，于是再取[结构化的实例键](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1478-L1515)。[测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L3602-L3638)改变两次构建的元数据，比较闭包所属的具体泛型参数顺序。这个测试验证的是次序稳定，并不要求所有带哈希的名字逐字不变。

## 07 / 从一次 threadIdx_x 读懂中间表示

把一次读取线程号当作探针，比通读几十个编译目录更容易。下面每行都能在上一步的输出中找到下一步的输入。

| 层 | 追踪对象 | 这一层新增或保留的信息 |
| --- | --- | --- |
| [cuda-device](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L648-L658) | `threadIdx_x()` | 当前块内的 X 编号，尚未和块号组合 |
| [rustc-codegen-cuda](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2917-L2942) | 内建函数的规范定义路径 | 用真实定义核对生成表，避免重导出改变 ABI 身份 |
| [mir-importer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L719-L735) | `v1:i0001` | 校验零参数，将兼容路径和规范身份映射到同一操作 |
| [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/generated/sreg.rs#L948-L969) | `ReadPtxSregTidXOp` | 约束操作产生一个 32 位标量 |
| [mir-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/generated_intrinsics/sreg.rs#L845-L860) | `llvm_nvvm_read_ptx_sreg_tid_x` | 将有语义的操作转成目标内建调用 |
| [LLVM 名称导出约定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/helpers.rs#L284-L302) | `llvm.nvvm.read.ptx.sreg.tid.x` | 在写 LLVM 文本时恢复工具链识别的拼法 |

`dialect-nvvm` 里的操作是项目中间表示的一部分。看到这个 crate 名，不能据此断定程序运行时一定会载入 libNVVM。要判断实际走哪条路径，得看模块里的操作和导出政策。

[run_pipeline](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L608-L645)拿到每个函数的 MIR 后交给 `translate_body`，其下的 [translate_block](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L57-L126)逐条翻译普通语句，再翻译终结指令。一个明显的设备差异是，某些以不可返回 panic 调用结束的块会被翻译成陷阱和不可达指令，无须构造仅供 CPU 报错时使用的格式化字符串。程序一旦因陷阱中止，也不能继续把那次运行的输出当成有效计算结果。

**推断。** 同一条内建操作跨越这么多文件，是为了把函数身份、返回类型、目标工具拼写分别放在能核验它们的位置。代价是维护时容易漏改一层，所以这些映射有不少来自同一套生成规则。排错时沿着 `v1:i0001` 追数据，比只搜公开函数名可靠。

## 08 / 为什么同一种优化要做两遍

[prepare_mir_module](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L124-L208)有一个很反直觉的顺序。先尝试转发编译器产生的多结果值，整理只读聚合参数，然后运行 `mem2reg`，接着又尝试了一遍结果转发。

先想象一条设备指令同时得到四个数。为了适配 Rust 的返回类型，前端暂时把它们装进一个聚合值，调用者再挑出其中一个。若调用者总取第三项，而且中途没有别的写入，后端可以直接使用第三个结果。若调用者使用 `i % 4` 选择，且 `i` 尚藏在局部存储里面，第一次分析可能看不出它只在四个位置中选择。

`mem2reg` 把适合提升的局部存储改写成有明确来源的值。常见的表达方式是静态单赋值形式，简称 SSA，每一个值都有唯一的定义点。此时取余表达式直接可见，第二次运行相同的检查可能就有了充足证据。**推断。** 比起让第一轮分析递归追踪各种内存读写，在信息更清晰时重用简单规则，更容易说清哪些变换合法。这里的提升也不保证最终一定分到物理寄存器。

读优化代码时优先找它拒绝做什么。[额外写入、易变读取和派生指针写入的反例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L1280-L1319)要求优化放弃相应的槽位。只测“优化后结果更快”很容易漏掉错误地沿用旧值的问题。

同一原则还能解释另外两处顺序。

1. [准备阶段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L218-L238)把需要原始循环结构的分析放在通用展开之前。循环一旦被复制，很难可靠还原源代码中哪个循环承载归约。
2. [降低入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L404-L435)等最后一次可能重塑循环的变换完成，才确定禁止展开的回边。它还要在逐函数转换前传播共享内存对齐。[两个内核共用一个辅助函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L40-L64)，一个承诺 32 字节，另一个要求 256 字节。[逐根传播](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L147-L176)取到达该辅助函数的最大要求。若全图共用一个“访问过就跳过”的集合，先经过的弱要求就会屏蔽后来的强要求。

## 09 / 输出 PTX 还要经过哪些选择

[后端在降低前的决策](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1125-L1177)区分两类运算。有的数学操作必然需要 `libdevice`，有的取整和符号操作只在某种后端才需要。若当前 LLVM 工具能直接链接数学库，部分原本需要延后编译的计算也能留在直接 PTX 路径。像向量加法这样的简单算术不必为这些特殊函数付出同样的依赖成本。

[LLVM 文本导出](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L576-L612)写出目标三元组和数据布局。[生成 PTX 的入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L639-L684)根据显式配置、探测到的设备和操作需求选择架构。显式指定却不满足需求时会报错，仅探测到的设备是一条提示，若不适用，后端可以采用指令需求决定的目标。这种情况下即使编译成功，也不能据此保证本机能运行。[架构选择和 PTX 指令集版本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L197-L269)是分别判断的两件事。

接下来有三道值得记住的检查。

- **工具匹配。** [llvm_tools](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/llvm_tools.rs#L6-L35)记录过一个真实例子，LLVM 22 的 `opt` 生成了 LLVM 21 的 `llc` 不能接受的新内建函数签名。所以先定负责生成 PTX 的 `llc`，再找同主版本的优化工具。
- **前后两次核对。** 优化可能删掉携带源约束的操作，也可能在链接后引入新的操作。[生成器合并原始和最终输入的要求](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L765-L777)，防止两种信息丢失。
- **成功退出后的检查。** 即使 `llc` 返回成功，[调用方还会检查遗留的内建函数外部声明等问题](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L830-L849)。这个阶段只知道 PTX 是否生成并通过这些检查，尚未验证显卡上的数值。

如果想验证库的边界是否真实存在，找一个第二调用者。[独立前端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L699-L724)同样调用 `compile_translated_module`，但要求交付 PTX，不能悄悄返回等待进一步链接的 IR。它还同时提供[克隆输入和接管输入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L606-L649)两种方式。要对同一个输入做多轮实验，可以接受复制成本，一次性编译大模块时，直接转移所有权更合适。

## 10 / 为什么编译成功却找不到内核

[设备产物的读回](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1425)跟着本轮编译声明的路径和种类走。[打包函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1063-L1108)记录目标、载荷、入口类别和适用的编译策略。[序列化器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L473)写下目录、偏移与长度，[宿主对象写入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L816-L851)把它们放到对象文件的节中。最后 [join_codegen](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L991)把这个对象加入宿主程序的链接输入。

这里出现过一个经典错误。假设内核定义在依赖库里，设备代码作为独立成员藏在 `.rlib` 中。普通链接器按尚未解决的符号引用挑选成员。若只有一段数据，没人引用其中的符号，链接器可能完全跳过这个成员。程序能启动，到 `load` 时却找不到模块。[源码记录的 #72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1108-L1122)解释了修复方案。设备对象定义锚符号，[模块宏生成对应引用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L905-L954)，这样链接器提取符号时也带上整段设备数据。

Windows 上这个非泛型示例按照[生成的装载分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L165-L204)从当前可执行文件读包。Linux 和 Android 在有锚点时还能定位到实际承载模块的共享库。[读取端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L667-L686)按 `.oxart` 节名取数据，[拆包器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L533-L580)处理连续记录、尾部填充及版本差异。到 [load_bundle](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L665)时才分辨下一步。

| 包内内容 | 后续动作 |
| --- | --- |
| cubin | 机器代码映像，直接交驱动装载 |
| PTX | 虚拟指令集，交驱动装载并由驱动为设备生成机器代码 |
| NVVM IR 或 LTOIR | 核对构建目标与执行设备，进一步编译或链接，符合条件时可以经 PTX 桥接 |

[架构兼容判断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1371)专门处理了相同能力、同代向前兼容、架构专用后缀和部分较早目标到新设备的转换。它只解释上表中的延迟处理路线，不能推导出任意旧 cubin 都能跨代使用。

还有一类问题只在并行构建中暴露。提交 `f433f134f`（#1908）记载，库与测试两个 rustc 进程可能同时写同名产物。若甲刚写完，乙覆盖，甲再读回，最终包就可能装着乙的代码。[外层持锁范围](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L792-L804)覆盖生成及读回，[锁实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L852-L910)按规范化目录和输出名分开，同一线程可以重入。这个设计直接对应故障中的竞争单位，不必把所有不同模块的编译串行化。

## 11 / 合上源码后，试着独立定位四个症状

| 观察 | 第一处该看的源码 | 先问什么 |
| --- | --- | --- |
| 最后一项仍是零，前面全部正确 | [网格计算](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L38-L52) | 实际发出的线程是否覆盖最后一个编号？只测长度为 256 的整数倍，能区分向上与向下取整吗？ |
| 普通切片正常，动态二维输出错位 | [第三槽打包](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L425-L443)和[入口重组](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1138-L1155) | 行宽能否从宿主一直传到目标切片？列号是否在展平前检查？ |
| 内核在单个示例中工作，移到库后加载失败 | [装载所需的锚符号](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L689-L700) | 最终映像有没有包？包名对不对？有包以后再查入口名。 |
| 单独构建稳定，并行构建偶发错乱 | [产物锁测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L1915-L1946) | 两个进程是否复用输出名？锁有没有覆盖写完到读回之间的间隙？ |

回到最初的三个数字。**3** 描述一个线程看到的数据，**5** 描述主机发出一次工作需要的显式实参，**6** 描述驱动怎样把三段数据的位置与长度送到设备。再把输出换成需要运行时行宽的二维视图，单就传参布局而言，最后一个数字会变成 **7**。能够指出哪一层增加这一槽、哪一层还原它，以及漏改任一层会破坏什么，就已经能从函数反推出这套系统的结构。

---

[对照本章的 107 条源码批注](../annotations/simt.md) · [全部章节](README.md)
