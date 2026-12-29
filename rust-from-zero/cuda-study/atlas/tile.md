# 从一块输出反推 cuTile Rust 的系统设计

在 `vector_ops::add` 里，两个输入都写成了动态长度，只有输出带着固定块形状。**为什么是输出告诉输入该读哪一段？** 谁能写某段内存，决定了并行工作能怎样切开。沿着这个问题向下读，能把张量、宏、编译器、缓存和 CUDA 流串在一起。

本章针对学习分支提交 `b6464743`。带链接的叙述来自该版本源码、注释和测试。标为“设计推断”的段落给出一种解释，可用文末的反例检验。本章做了静态追踪，未构建或在显卡上执行。`cutile-rs` 提供 cuTile 的 Rust DSL 和 Tile IR 编译流程，`cuda-oxide/cute-rs-preview` 另有 CuTe 实现，两者的编译路径应分开读。

## 1　先把第 387 个元素算出来

打开[主机程序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L42-L59)和[加法内核](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L162-L180)。主机创建两个长度为 1024 的全 1 输入，输出初值为 0。`partition([128])` 选定每个逻辑块负责 128 个位置。在内核中只看到三行动作。

```rust
let tile_x = x.load_like(z);
let tile_y = y.load_like(z);
z.store(tile_x + tile_y);
```

第 387 个元素的零起始下标为 386。把 386 除以 128，商 3、余数 2。于是编号 3 的逻辑块读取两个输入的第 384 至 511 项（按下标），把块内偏移 2 的两个 1 相加，写回 `z[386] = 2`。对照 [SIMT 的 vecadd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L40-L47)，在那里写程序的人显式取得每个线程的全局下标。cuTile 的 8 个逻辑块只说明工作划分，不能据此推算物理线程数。两个例子的输入初始化也不同，不能直接比较打印的数字。

| 追问 | 应读的函数 | 到这一层可以确认什么 |
|---|---|---|
| 真的复制了 8 份数据吗？ | [Tensor::partition](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1788-L1800) | 消费原对象，保留形状和步长元数据。这里没有复制显存。 |
| 谁计算网格？ | [partition_launch_grid](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L911-L954) | 逐轴向上取整，先检查秩和维度。1025 个元素需要 9 个逻辑块。 |
| 输入如何找到属于自己的位置？ | [一维 load_tile_like](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L2831-L2865) | 采用输出的块形状和当前块号构造源访问，读视图使用零填充。 |
| 如何让后续访存知道发生了写入？ | [store_tile_1d](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L2522-L2547) | 按当前块号写回，把这次访问产生的令牌更新到张量上。 |

**设计推断**　如果把工作按读区域切分，卷积或注意力等共享输入的算子很难据此判定输出归属。以独占输出为起点，多个计算块可以自由重复读取输入，普通写回仍然有明确的所有者。归约和跨块协作会增加约束，因此应再看模型内核如何处理。

还可以把显式网格改成 7 来做一次纸面实验。普通 `partition` 产生 `Exact(8,1,1)`，手填 7 会被拒绝。使用 `partition_prefix` 时只得到上界，允许有意少写，但若没有其他精确绑定，必须由调用者提供网格。[网格校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1278-L1304)与[网格推导](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1420-L1458)把“必须覆盖”和“最大允许覆盖”表达成不同条件。即便网格合法，内核内部仍可能漏写，或采用错误公式。

## 2　同一块显存，三个不同的正确性问题

**有谁能改？** `Arc::try_unwrap` 只能证明这一层共享指针可以拆开，另一个张量仍可能通过共享视图指向底层存储。[try_partition](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1877-L1894)接着检查存储是否唯一。普通 `partition` 走断言，若业务需要捕获共享冲突，可观察 `try_partition` 的错误返回。[存储唯一性检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L568-L585)还区分了用户可见的所有者与内部保活引用。

**能访问多远？** 对形状 `[2,3]`、步长 `[5,1]` 的二维视图，六个元素的偏移分别为 0、1、2、5、6、7。底层至少要覆盖 8 个元素的跨度。只检查 `2 × 3 = 6` 会漏过末尾越界。[addressable_bytes](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L983-L1016)对非负步长用各轴的最大偏移求和，并检查乘加溢出。相邻的[零拷贝变形校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L956-L981)还要求原布局连续。

**何时能再次使用？** 主机把命令提交给 GPU 后，先前操作还可能排在流里。[Storage::retain](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L595-L636)核对设备与上下文，普通执行把访问记录交给完成机制，图录制则保留资源供重放。[register_access](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L655-L698)区分读、写、同流、异流和录制状态。用[这条测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2650-L2660)手推，先在流 1 和流 2 同时读，流 1 此时写会被拒绝。流 2 的读完成后，流 1 可以在自己的读后排入写，流 2 新的读又要等待。

**设计推断**　空间上的独占、地址可达范围和时间上的独占分别需要所有权、布局计算和提交记录。单个引用计数无法表达三个问题。实际代价可在 `register_access` 中找到，普通提交还需要跟踪在途访问、获取锁并检查冲突。

## 3　从一个函数声明生成两条执行路径

Rust 源文件中的 `#[cutile::module]` 同时给两边提供信息。先看[宏入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L131-L134)，跟进 [module_inner](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L353-L390)。

1. **构建主机程序时**，宏处理模块项目并检查入口参数。[validate_entry_point_parameters](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L106-L154)拒绝普通张量按值出现在设备签名里。主机的发起函数却可以消费一个 `Partition<Tensor<T>>`，因为[生成的启动器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L863-L898)分别计算存储实参和返回实参的类型。两套函数外形服务于不同阶段。
2. **准备 JIT 时**，[emit_ast_self_and_registry](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1227-L1278)生成重建源码语法树的函数，并把绝对路径与构造函数登记到链接期表中。[from_kernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L352-L388)从入口沿导入关系找依赖，按注册名与实际模块路径分别去重。这样同一模块经不同路径导入时仍能共享定义。
3. **编译具体特化时**，[compile_entry_function](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1168-L1215)绑定参数与来源。随后[分配表达式编号、推断类型、改写调用、生成指令](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1263-L1317)。[编译阶段说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/mod.rs#L6-L37)明确界定它处理的 Rust 子集。遇到无法解析的方法，应检查 DSL 支持、特化和模块注册，不能只检查主机端能否通过 rustc。
4. **交付 GPU 二进制时**，[OpBuilder::build](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/builder/mod.rs#L119-L149)为指令和结果分配编号。进入[序列化](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L594-L632)前，先确认值在使用处可见，再模拟字节码编号。前一项防止值越过控制流作用域，后一项防止读写器把操作数解释成不同的编号。之后[写出字节码并取得 cubin](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L896-L915)，[加载模块](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L956-L1005)，经 [cuda-async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L590) 与 [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L647-L654) 提交。

**设计推断**　宏展开时知道签名和源码，运行时才知道实际布局、设备与已安装的汇编器。推迟一部分编译可以利用这些事实，但首次启动会付出额外代价。宏与运行时之间还有隐形接口成本。[工作区的精确版本约束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L78-L94)记录了一个真实问题，旧运行时搭配较新宏，生成代码引用了旧版本没有的符号。

## 4　检查从设备消失之后，谁来兑现它？

读 [compiler/checks/mod.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L6-L42) 时，只记一个问题。沿某个轴读取块号 `i`，块长 `t`，可见长度 `e`。这个块的起点必须满足 `0 ≤ i` 且 `i × t < e`。最后一个块可以只有一部分有效元素，故不能要求其整个宽度都落在范围内。块号合法与尾块读写策略是两个问题。

[form_axis_goals](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L118-L150)先找准实际维度。索引若来自同一轴的合法迭代，或范围可以静态判定，就能提前处理。一个特别有用的规则是[块号与网格的关系](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L279)。若块号就是启动网格的某一轴，网格长度为 `g`，则只须保证 `g × t ≤ e + t − 1`。这个条件可在主机看见实际网格后验证一次。

举例令 `e = 1000`、`t = 128`，网格 8 时左边是 1024，右边是 1127，条件满足。改成 9 块，左边变成 1152，最后一块将从 1024 开始，已没有任何有效元素。这条规则针对编译器遇到的相应受检分区访问，不能假定所有算子都生成同一条检查。

| 编译器掌握的信息 | 检查落点 | 容易误读的地方 |
|---|---|---|
| 来源或静态范围足够 | 编译期解决，若已知越界可直接报错 | “没有设备检查”可能已有证明。 |
| 只差本次形状或网格 | 生成条件，由主机在启动前验证 | 缓存命中后仍需针对当前参数执行。 |
| 依赖设备计算的索引 | 普通访问保留设备检查，条件允许时可移到循环前 | 设备循环前与主机启动前是两个时刻。 |
| 入口声明 `deny_in_kernel_checks = true` | 仍需设备检查时编译失败 | 与 `unchecked_accesses` 将责任交给调用者有本质区别。 |

在[检查位置选择](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L92-L133)中，存在 `continue` 的循环会使优化更保守。设最后一次迭代本来就跳过读取，把最大下标检查放在循环前会拒绝一条原本合法的执行路径。[差分测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L601-L652)用每个访问点都执行检查的版本做参照，既关注遗漏越界，也关注提前误报和数值结果。

### 一个跨库回归，比读接口定义更有用

[launch_checks_are_enforced_at_launch](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L683-L701)要求目标过短时在内核运行前拒绝。源码注释记录了一个先后顺序错误。编译器在编译过程中累积主机需要执行的检查，旧运行时提前获取校验器，得到空列表。GPU 侧已经依据“主机会检查”删掉相应断言，这样两边都没有检查。

现在 [compile_kernel_binary](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L833-L862) 先 `compile()?`，再 `get_validator()`。[生成代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L965-L1000)把函数与校验器一起保存，在命中和未命中分支汇合后才[检查实际参数并提交](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1034-L1084)。[evaluate_launch_check](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1358-L1418)区分整张量长度、内核看到的视图范围和实际网格。读源码时留意它每个量的单位与来源。

**设计推断**　当优化把检查从 A 搬到 B，系统要同时交付可执行程序与它赖以成立的条件。只测编译器能生成条件，或只测运行时能解释手写条件，都可能放过上面这个错误。

## 5　JIT 要复用什么？用一个偏移错误来检验

### 三处复用，节省的是三段不同的工作

| 位置 | 如何复用 | 仍然要做什么 |
|---|---|---|
| [启动位置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L552) | 记住上次解析到的函数和校验器，比较设备、特化提示、选项与世代等。 | 校验本次形状和网格。两种特化轮流出现会挤掉这个单条记录。 |
| [进程级缓存](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1159-L1197) | 用完整特化键定位初始化槽，并发首次请求可共同等待一份编译结果。 | 未命中时建前端模块、生成或取得二进制并加载。 |
| [可选磁盘缓存](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L6-L29) | 默认关闭，开启后用序列化字节码及其他编译条件索引 cubin。 | 跨进程首次查找仍需得到字节码，命中可省掉后端汇编。 |

为什么磁盘键要从字节码出发？宏产生的 `_SOURCE_HASH` 只覆盖本模块。今天仅改了被调用的辅助模块，入口文本可能一字未变，但设备程序已经不同。[l2_key](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L738-L765)把字节码、格式、目标、汇编器指纹、选项及关联库摘要纳入匹配。驱动若拒绝磁盘返回的二进制，[load_kernel_binary](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L956-L1005)还会尝试重新编译。

### 真实修复 #1541，切片后的地址变了

提交 `b29169a84` 的说明记录了 CUDA 716 对齐错误。取一个 16 字节对齐的 `f32` 数组，从下标 1 开始切片。例子中首地址从 4096 变为 4100，后者只能保证 4 字节对齐。现在把 32 个元素改看成 `[4,8]`，这一步没有搬动数据，首地址仍是 4100。

旧实现计算特化信息时只取分配基址，错误宣称宽访存可以按 16 字节对齐。现在 [TensorView::view](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1655-L1673)把字节偏移加回去，[compute_spec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L151-L187)基于实际地址计算对齐信息。对照[这两个回归用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L279-L318)，第一个直接断言对齐提示仍为 4，第二个用 32×32 宽块复制再核对全部值。前者的准备代码也调用了 `arange().sync()`，不能仅凭断言对象认定它是无设备测试。

**设计推断**　“提示”一旦被编译器拿去生成有前提的指令，就承担了正确性责任。把错误提示填进更精细的缓存键仍然会选错程序。修复应发生在视图产生特化信息的地方。

## 6　用两个模型内核检验这套划分

### 注意力，同一算法如何适应不同布局？

把 [fmha](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/attention_f32.rs#L12-L43) 和 [fmha_query_grid](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/attention_f32.rs#L45-L75) 并排读。前者的输出块是 `[1,1,BM×D]`，从 `pid.2` 取查询行块编号，从 `pid.0` 取 KV 头编号。后者改为 `[BM,1,D]`，分别使用 `pid.0` 和 `pid.1`。二者都把查询块规整到 `[BM,D]`，交给同一个 `attention_rows`。

[内部循环](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/attention_f32.rs#L127-L175)每次取一个键值块，保留逐行最大分数 `m_i`、归一化分母 `l_i` 和加权和值 `acc`。若新最大值更大，必须把旧的分母和加权和都乘以 `alpha = 2^(旧最大值 − 新最大值)`，让不同块的贡献在同一尺度上相加，最后才除以分母。由此可以逐块计算，不必在这段代码里构造完整的注意力分数矩阵。

还有一处值得停下来。`D ≥ 64` 且 `N ≥ 256` 时，主体采用转置后的矩阵乘加再转回。源码注释明确指出希望改变寄存器布局，同时保持两份张量在内存中的位置。阈值来自此版本实现，不能据此断言在任何 GPU 上都更快。

### NVFP4 MoE，谁负责底层写入的正确性？

[run_pipeline](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L722-L731)把路由、量化、第一层全连接、第二层全连接和合并串起来。[run_routing](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L522-L573)按 token 数乘每个 token 的路由数，在两两比较和直方图之间切换。后者多用了计数和偏移缓冲。这里可以看到工作规模改变时，调度算法和临时存储会一起变。

[finalize_kernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L1284-L1326)从反向映射取出每个路由槽的排列位置，以移位和掩码恢复组号和组内位置。举例假设 `tile_n = 8`、排列位置 19，则组号为 2、组内位置为 3。换成非二次幂的组宽，这套位运算就无法一般性地替代商和余数。核函数以 f32 做加权累积，再把结果写回 bf16。此入口使用 `unsafe` 与 `unchecked_accesses`，并直接构造完整可写视图。此时必须联合检查[主机启动网格](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L695-L720)、索引映射、每个块的写入区域及跨阶段顺序。

[launch](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L507-L520)让同一阶段可以直接运行或录入 CUDA 图。[main](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L828-L853)先核对直接运行，再核对图重放。[time_graph](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L767-L797)在同一流上用两个事件测量预热后的多次重放。这里的合成数据和解析参考答案适合验证排布与调度，不能替代真实模型的端到端精度和延迟评估。

## 7　回看工作区中的八个库与程序包

[工作区声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L1-L39)列出了八个成员。下表以排查问题的入口组织，能从具体症状反查代码。

| 遇到的问题 | 先读哪个包 | 最小验证 |
|---|---|---|
| 用户签名怎样变成可调用对象？ | [cutile-macro](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L554) | 比较参数可变性与推断出的主机绑定。 |
| 哪些检查会交给主机？ | [cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L260-L333) | 只编译入口，观察 IR、检查计数与启动条件。该 API 无需 GPU，构建项目仍可能需要工具链。 |
| 写出的程序与目标兼容吗？ | [cutile-ir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L46-L107) | 分别验证可执行文件能接收的字节码格式和[实际架构要求](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L142-L178)。 |
| 谁把张量分区、缓存和提交连起来？ | [cutile](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1196) | 比较冷启动、同一特化再次执行和改变地址对齐后的路径。 |
| 上层分区与底层直接操作分别如何落地？ | [cutile-kernels](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L8-L21) | 对照 `cutile/` 与 `tileir/` 下的输出约束。提交 `bc04f8b42` 记录了这次目录划分。 |
| 上游结果可以直接留给下游吗？ | [cutile-examples](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L14-L32) | 跟踪两次加法，中间结果留在同一流上，最后验证每项为 `i + 2`。 |
| 测的是首次编译、提交还是等待？ | [cutile-benchmarks](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L82-L216) | 对照逐次同步、逐次等待和最后统一同步，记录计时范围。 |
| 何时涉及原生 MLIR 接口？ | [cuda-tile-rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L6-L25) | 这是独立的 C 接口绑定，构建成本较高，工作区默认成员已排除它。上面的 Rust 字节码生成过程可以单独追踪。 |

**下一次独立读码练习**　把加法的输出长度从 1024 改为 1025，再分别想象三种变化。固定网格 8 会在什么地方被拒绝？切片起点右移一个 `f32` 可能让哪份缓存失效？换到另一条流写同一存储时谁能发现冲突？先分别给出函数名，再回到 `infer_launch_grid`、`compute_spec` 和 `register_access` 核对。能够区分这三个问题，就能从一个调用点反推出调度、代码生成和资源管理三条边界。

---

[对照本章的 112 条源码批注](../annotations/tile.md) · [全部章节](README.md)
