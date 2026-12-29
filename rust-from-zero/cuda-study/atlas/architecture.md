# 从一次写入反推整套架构

先做一个预测。两个数组相加，输出长度是 1,025，每个线程只负责一个元素，每块 256 个线程。如果只启动 4 块，Rust 会拒绝编译吗？驱动会拒绝运行吗？内存检查器能指出最后一个结果是错的吗？

在你的 Windows 机器和 RTX 5070 Laptop GPU 上，我给输出填了 `-1`，用 `a[i] = i`、`b[i] = 2i`，把这三件事分别测了一次。**程序能编译，提交成功，前 1,024 个值正确，最后一个保留 −1。** 这次内存检查仍报告零错误。第 1,025 个位置应当是 3,072。这次内核没有写入这个位置。

这是仓库旁的独立 `bounds_lab`，使用了和 [官方 vecadd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L36-L47) 一样的每线程一项写法，额外声明一维、固定块宽和两条输入长度约束。原例与这个实验的启动契约并不完全相同。以下结果来自本机回读，未测吞吐量。

| 输出长度 | grid × block | 发生了什么 | 最末元素 |
| --- | --- | --- | --- |
| 1,000 | 4 × 256 | 24 个多余线程被边界判断挡住 | 2,997 |
| 1,024 | 4 × 256 | 正好覆盖 | 3,069 |
| 1,025 | 5 × 256 | 多出的 255 个线程没有写入 | 3,072 |
| 1,025 | 4 × 256 | 只少一个线程，最后一个元素漏写 | −1 |
| 1,025，第二个输入只有 1,024 | 5 × 256 | 启动前被长度契约拒绝，整段输出不变 | −1 |

[运行五个边界用例](../lab/experiment.md) · [逐项核对输出](../lab/evidence.md#results)

### 从这份程序真正生成的 PTX 再查一遍

只读 Rust 源文件，很容易猜测“主机既然已经证明两个输入足够长，设备上的两个边界分支自然会被删掉”。我打开了本次独立实验生成的 LLVM IR 和 PTX。这一次构建里，两个输入检查都还在。

- **入口。** PTX 第 11–19 行列出六个 64 位槽位，后面是 `.reqntid 256, 1, 1`。固定的是每块的形状，四个块和五个块都可以满足。LLVM 版本的入口也保留了三对指针和 i64 长度。
- **线程编号。** PTX 第 32–38 行读 `%ctaid.x`、`%ntid.x`、`%tid.x`，用宽乘法和加法得到 64 位下标。LLVM 的三个读寄存器调用在此变成了可辨认的寄存器读取。
- **两个出口。** 第 39–45 行判断输出越界或地址为空，跳到返回路径。第 47–55 行分别比较两个输入的长度，失败会走到末尾的 `trap`。这和 Rust 里 `if let Some` 与直接索引两种写法相符。正常启动的长度契约会先拒绝短输入，这里没有故意绕过它去触发设备陷阱。
- **真正的工作。** 第 57–64 行将下标左移两位，把元素数换成字节偏移。两次读取、一次 `add.f32` 和一次写回构成这个例子的有效计算。PTX 仍然是中间产物，不能仅凭这几行推断最终机器指令条数或耗时。

对照 [Rust 内核](../lab/experiment.md#kernel)、[LLVM IR](../lab/device.md#optimized) 和 [PTX](../lab/device.md#bounds)。

## 1　为什么一个下标有两种类型

回到 [内核的五行代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L46)，把每个信息的消费者写在旁边。

```rust
let idx = thread::index_1d();             // 线程来源
let idx_raw = idx.get();                  // 只剩数值
if let Some(c_elem) = c.get_mut(idx) {    // 受约束的写入
    *c_elem = a[idx_raw] + b[idx_raw];    // 普通索引读取
}
```

把当前块号记为 b，块内编号记为 t，块宽记为 B。此例的一维全局下标是 `i = b × B + t`。若两个线程算出同一个 i，对 B 做整除与取余，就能分别还原 b 和 t。因此在块宽相同、维度满足约束且算术没有回绕的前提下，两个不同线程不可能得到同一 i。再加上 `i < c.len()`，可得每次成功的写入都在范围内。检查 [实际形成可写引用的位置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500)。

这段推理仍然缺两步。第一，输出里每一个位置都有某个线程访问吗？在本例中需要 `grid.x × B ≥ c.len()`。第二，进了分支以后，输入也至少同样长吗？这正好解释上表最后两行为什么会给出不同的结果。再把写入表达式中的加号换成减号，前面三项约束仍可成立，数值结果却会错。

**设计推断**　保留带来源的索引，可以把一部分证明附在具体操作上。普通整数适合算地址，但用户也可以手造一个常量 0 给所有线程。来源、范围、覆盖和数值语义需要不同证据。别把一个类型名理解成覆盖了这四项。对照 [safe_vecadd 的属性](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/examples/safe_vecadd/src/main.rs#L24-L56) 和 [Lean 里完整写入的定义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Contracts/Program.lean#L173-L191)，能看到更强的要求可以单独表达。

## 2　从三种参数数量看出编译边界

[用户代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L38-L89)里的内核有三个参数。主机方法除三个缓冲区外又接收流与配置。真正的内核参数表恰好有六个槽位。跟两边实现逐个对齐。

| 逻辑对象 | 主机侧 | 参数槽 | 设备侧解释 |
| --- | --- | --- | --- |
| 流与配置 | 选择执行队列、网格和动态共享内存 | 独立传给驱动 | 影响调度及线程编号 |
| a、b | 两个只读缓冲区 | 0–3 | 每个输入一对地址和元素数 |
| c | 可写缓冲区 | 4–5 | 输出地址和元素数 |

[宏展开的参数准备](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1339)调用 [cuda-host 的封装](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L259-L308)。参数表第一个格子指向一个主机局部变量，变量里才放着 GPU 地址。设备函数一侧的 [ABI 转换](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L471-L539)拆开切片，[入口序言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1114-L1155)又组装回来。对照 [驱动签名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L48-L69) 可见流和网格另有参数。

**设计推断**　两端无法直接交换 Rust 的借用事实。它们必须对齐槽位顺序、位宽、单位和有效期。比如把 1,024 个 f32 的长度传成 4,096 字节，位宽完全正确，设备边界检查却会放行原先不存在的下标。将参数处理拆到几个 crate 后，接口两侧的一致性测试就成了架构的一部分。

## 3　程序在三个时刻形成

**写 Rust 时**，过程宏知道声明中出现的语法，能够生成两端需要的包装与标记。它看不到将来每一次调用中的真实长度，也不能仅凭源码标识符枚举所有泛型实例。看 [模块展开器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L81-L128)。

**编译设备代码时**，后端拿到具体化的 Rust 程序，能从设备入口沿可达关系收集函数。翻译阶段仍能辨认特殊寄存器、元素类型和地址语义。越晚才识别这些语义，越容易只剩下无从区分的数字或普通指针。见 [收集入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1259)、[特殊寄存器分派](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L719-L738) 和 [设备流水线](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L274)。

**主机真正提交时**，才拿到本次实参、流和上下文。某个配置已经过验证，换了一块更短的输入仍会出错。因此 [受约束的启动器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L666-L692)在发出驱动调用前核对本轮实参。上表最后两行就是区分“配置成立”和“数据成立”的实验。

把这几个时刻放在一起，就能解释仓库为何同时存在宏、rustc 后端和驱动封装。**哪一层最早拿得到完整判断条件，就在哪一层建立相应约束。判断过早会缺证据，过晚可能已经丢掉了证据。** 这是从实现归纳出的设计原则，不能当作每个开发者都明确给出的动机。

## 4　异步计算给所有权加了一条时间轴

[主机代码第 87 行](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L76-L95)返回了启动结果。GPU 可以在它返回以后才读取缓冲区。此时要区分三种寿命。

1. 参数表的主机临时存储供本次驱动提交读取。
2. 表里所指的显存分配会被随后执行的工作使用，必须覆盖这段执行时间。
3. 等待结果的 Future 可能在工作完成前就被调用者丢弃。它消失时，已经入队的工作并不会自然消失。

看 [Future 的析构路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L264-L275) 与 [实际回读](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L724-L758)。后者直到复制完成才给主机向量设置已初始化的长度。若同步失败，代码宁愿保留相关资源，因为此时无法证明 GPU 已经停止写这一段内存。这个失败分支比正常路径更能解释设计优先级。

再看没有函数的 [cuda-repr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L10-L36)。它只规定何时可以给一个拥有的分配更换元素表示。即使两个类型宽度相同，位模式也未必双向有效。即使表示兼容，原子包装与普通数值的共享引用仍有不同可写能力。表示、所有权、流顺序各有独立的边界。

## 5　从 51 个包里找骨架

根工作区有 5 个包，cuda-oxide 有 37 个，独立的 rustc 后端有 1 个，cutile-rs 有 8 个。主干的 117 条普通本地 path 依赖声明中有 3 条可选，另有 11 条开发期依赖。这里只数这四个入口的成员。示例即使数量很多，也不会把它们依赖的库人为推成核心。

| 被引用者 | 普通本地声明的不同直接使用方 | 为什么值得看 |
| --- | ---: | --- |
| reserved-oxide-symbols | 9 | 标识符是宏、收集器和工具之间的协议 |
| dialect-mir | 9 | 保存高层语义，供后续多个过程复用 |
| cuda-core | 8 | 不同编程模型在主机资源层汇合 |
| ptx-parse | 7 | 输出文本也要被其他工具重新理解 |
| dialect-nvvm、llvm-export | 各 6 | 一个表达操作，一个负责输出 |
| cuda-async、cutile-compiler、cuda-artifact-finalizer、oxide-tile-export | 各 5 | 分别围绕时间、特化、设备产物和互操作 |

反过来，直接依赖数量不能衡量某个组件能否被替换。[独立后端的清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L11-L45)表明它以动态库身份被 rustc 加载，还利用补丁把 oxide-artifacts 解析为本地版本。本机 Windows 的 Cargo 解析结果里，后端和 mir-importer 都指向同一仓库目录。单看版本字符串，或者只数显式 path 边，都会遗漏这个事实。

所以读完整套系统需要三张图。Cargo 回答谁依赖谁，编译流程回答谁产生和消费哪种表示，时间顺序回答谁在某次设备工作完成前必须继续存活。**同一对库在其中一张图上没有直接连线，仍可能通过 ABI、生成文件或回调紧密耦合。**

## 6　三条路径分别把什么交给编译器

| 路径 | 程序员先指定什么 | 关键中间信息 | 要自己复核的事 |
| --- | --- | --- | --- |
| Native SIMT | 某个线程如何取数与写回 | 具体 Rust 实例、线程身份、地址与操作 | 网格覆盖、非重叠写入、集体参与 |
| cuTile | 一块输出对应哪个逻辑分区 | 形状、分区、特化值、Tile IR | 动态条件、别名、缓存键和启动约束 |
| CuTe 预览 | 坐标、线程、数据布局与硬件原语的对应 | 布局、操作数角色、流水阶段、MLIR | 目标支持、布局组合、参与线程与阶段复用 |

[cuTile 的向量加法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L162-L180)从输出分区反推输入位置，[CuTe 的 layout](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L676-L705)把坐标映射成偏移。两者都会出现 tile 这个词，真正的接口和下游工具却不同。复用点也有两类。对照 [cuda-host 清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L11-L32)和 [cutile 清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L23-L35)，可以看到共享的主机底座。另看 [Tile 库导出的 Rust 函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L45-L84)，则能看到跨模型的设备内部调用需要额外描述。

## 7　用三个改动反过来检验这张图

- **把切片改成只传一个裸指针。** 原先的长度由谁提供？哪些主机契约、参数打包、设备序言和空切片假设需要一起改？先读第三章的六槽位对照。
- **让 Future 被丢弃时立即释放所有资源。** 在未提交、已提交、已完成三个时刻分别会发生什么？找一条能让另一个流提前重用同一分配的路径，再到第二章找阻止它的所有者。
- **只换一张显卡，复用原来的编译缓存。** 哪些条件仍然相同，哪些目标能力和工具链条件发生了变化？结合第五章的指令记录、第六章的链接与第七章的缓存一起判断。

能回答这些问题，就能从一个待修改函数推出需要同时检查的模块和测试。下一章先从主机回读进入，沿一次异步操作把各个所有者找齐。
