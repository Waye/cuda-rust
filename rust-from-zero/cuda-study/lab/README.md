# CUDA Rust 的系统设计

从一个漏算的数字出发，跟着向量加法读懂编译、启动和显存管理。源码引用定位到学习分支的固定提交，实验链接指向对应的材料。初学 Rust 可以先读第 1、3、4、5 章，再回头看架构。

[15 周计划](../../roadmap/README.md) · [第 5 周跟一次启动](../../roadmap/README.md#week-05) · [第 7 周看回收](../../roadmap/README.md#week-07) · [第 8 周数参数](../../roadmap/README.md#week-08)

## 01 / 从漏算的一个数开始

**内存检查通过，答案却可能少一项。** 这个问题能把整个代码库串起来。打开[官方 kernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L36-L48)，先认清三件事。`a` 和 `b` 只读，`c` 要写，许多线程执行相同的函数。第 3 号线程计算 `3 + 6`，目标是把 9 写进第 4 个位置。所有下标从 0 开始。

[独立实验（L7–25）](experiment.md#kernel) 在原版基础上增加了主机长度检查，并给每个输出预填 `-1`。输入都是非负数，这个标记不可能碰巧等于正确答案。每组都从 GPU 读回结果并逐项检查。

| 输出长度 | 启动形状 | 末项实测 | 从配置推算 |
| --- | --- | --- | --- |
| 1000 | 4 块 × 256 | 2997 | 24 个线程跳过 |
| 1024 | 4 块 × 256 | 3069 | 正好覆盖 |
| 1025 | 5 块 × 256 | 3072 | 255 个线程跳过 |
| 1025 | 4 块 × 256 | **−1** | 最后一项无人负责 |
| 1025，输入 b 只有 1024 | 请求 5 块 | 全部为 −1 | 主机拒绝启动 |

[读实验代码（L35–76）](experiment.md#kernel) · [看实机日志（L1–7）](evidence.md#memcheck) · [看官方程序的内存检查（L1–12）](evidence.md#vecadd-memcheck)

### 先把正确性拆开

1. **范围**。每次读写的地址都在有效范围内吗？`c.get_mut(idx)` 只检查输出，输入还要有足够长度。
2. **互斥**。两个线程会不会同时取得同一元素的独占写权限？这里靠正确的一维启动、索引来源和存储独占共同维护。
3. **覆盖**。每个应写的位置都有线程负责吗？少一块仍然可以满足前两条。内存检查器未报告错误，最后一个数也确实没写。
4. **时序**。读结果或释放显存时，GPU 已经用完这段内存了吗？这要看流、事件与运行时。
5. **数值**。即使上面四条都成立，把 `+` 写成 `-` 仍会算错。因此要有独立的期望值。

> 读设计时，可以先写一个“仍能通过前一层检查”的反例，再找下一层代码承担了哪项责任。这里的负数标记只检测漏写，一项被重复写两次相同的值，它也看不出来。

## 02 / 为什么要有两种编程模型

CPU 负责组织数据和提交工作，GPU 负责并行计算。前者叫 host，后者叫 device。可以把 kernel 理解成会在 GPU 上启动很多次执行实例的函数。Rust 的 crate 是构建单元，workspace 把一组 crate 组织在一起。

```text
业务代码
 ├─ cuda-oxide   指定一个线程要做什么  →  本次生成 PTX
 └─ cutile-rs    指定一块数据如何变化  →  Tile IR → cubin
         ↓          共用主机侧的设备、流和存储
 cuda-async       按需组合、提交、等完成、保留资源
 cuda-core        Context / Stream / DeviceBuffer / Module
 cuda-bindings    CUDA Driver API
         ↓
 NVIDIA 驱动与 GPU
```

这是职责图。普通 `vecadd` 直接用 `cuda-core`，无需经过 `cuda-async`。编译器生成的设备指令也不会逐条穿过这些 Rust 主机库。

### 第一次读 Rust 时，先记住五种记号

| 写法 | 在这份代码中怎么读 |
| --- | --- |
| `fn vecadd(...)` | 定义函数。`pub` 表示对外可见 |
| `#[kernel]` | 属性宏。编译时处理下面的函数，标明它是设备入口 |
| `&[f32]` | 借用一段只读的 32 位浮点数，包含长度信息 |
| `&mut c_dev` | 主机端独占借用输出对象。`mut c` 则允许修改局部绑定，两者作用不同 |
| `Result<T, E>` 和 `?` | 成功时取出值，失败时让当前函数尽早返回错误 |

### 哪些东西应该共享

[根 Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml#L1-L20) 把五个共享 crate 放在一起，明确排除两个嵌套工作区。`cuda-core-derive` 生成类型相关代码。`cuda-repr` 很小，却单独存在，它在没有标准库和 CUDA Toolkit 的地方也能描述[两种元素表示可以互换的前提](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs#L4-L32)。同样大小还不够，必须兼容对齐、有效位模式和析构责任。能转换整个缓冲区的所有权，也不自动允许转换引用。

两种模型可能要管理同一张卡、同一条队列、同一块显存。把它们各做一套会怎样？[合并运行时的提交 #1603](https://github.com/NVIDIA/cuda-rust/commit/6a6372e4cc2e0f142471cf18f13b9072abe87757) 直接说明了旧问题。跨模型传数据需要自行适配裸指针，彼此无法协调生命周期和冲突的访问。后续的[提交 #1604](https://github.com/NVIDIA/cuda-rust/commit/2b59e2d81e572120d6a634be2661774f9ef47097) 又把异步操作和调度统一了。

具体看 [Tensor::from_buffer 与 into_buffer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1061-L1107)。一个连续的显存缓冲区可以加上形状，转成张量。转回来时需要连续且独占，才能避免老视图仍以另一种元素类型读取同一串字节。只想借用时还有 [as_buffer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1108-L1123)。

由此我会优先共享决定“谁拥有资源”的那层。编程模型可以不同，分配身份和访问记录一旦分裂，零拷贝就很难安全。强制共用编译器和工具链则会让只做主机工作的用户承担设备后端的依赖成本。

### 哪些决策应该留给用户

- 需要手动安排线程、warp、共享内存或不规则访问，先读 `cuda-oxide` 的原生 SIMT 路线。
- 计算能自然地写成整块张量的操作，先读 `cutile-rs`。块内部的线程映射交给编译器。
- 这是[项目给出的选型方向](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/README.md#L37-L61)。同一应用可以混用两者。这里不展开 `cuda-oxide` 内另有的 CuTe 预览路线，也没有依据这几个小数组得出性能排名。

## 03 / 三个形参、五个实参、六个参数槽

先看[设备函数的三个形参](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L40-L47)，再看[主机上的调用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L70-L90)。CPU 传了 `stream, config, a, b, c`。为什么 Rust 允许多传两个？

```rust
// 设备端，每个线程只需要数据
pub fn vecadd(a: &[f32], b: &[f32], mut c: DisjointSlice<f32>)

// 主机端，告诉驱动在哪条流、以什么形状启动
module.vecadd(&stream, config, &a_dev, &b_dev, &mut c_dev)
```

它们是两个入口。`#[cuda_module]` [解析模块与签名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L85-L127)，生成装载器和主机方法。`#[kernel]` 标识设备入口。主机方法中，流决定工作排到哪里，配置决定启动多少块、每块多少线程。设备函数本身只接收数据。

再读[参数打包](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1314-L1339)与[主机切片辅助函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L269-L308)。本例中每份切片拆成设备地址和元素个数，两项都是 64 位。三个切片对应六个参数槽。实际生成的 [PTX 入口（L5–18）](device.md#ptx) 正好列了六个。长度单位是元素，`1024` 个 `f32` 占 `4096` 字节，长度槽里依然填 `1024`。

这里的 ABI 指主机和设备对“参数顺序、大小、表示”的约定。主机再通过 [launch_kernel_on_stream](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch_raw.rs#L21-L58) 和 [cuLaunchKernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L48-L69) 提交。流和启动规模由驱动接口另外接收。

**为什么值得生成代码**。手写两套签名时，增加一个参数可能只改了一边，裸指针数组无法替你核对。让两边从同一个 Rust 声明派生，能减少这样的漂移。代价是读源码时不能只靠搜索 `fn vecadd`，还要看过程宏生成了什么。

> 有些切片需要第三个槽来传运行时行宽。过程宏看到的是类型拼写，类型别名可以藏起行宽。项目用[受限 trait 校验参数布局](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L273-L305)，由 Rust 类型检查器核实宏的判断。这是把语法分析和类型判断分开的真实例子。

## 04 / 为什么读用数字，写却要传 idx

[原始代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L40-L47) 只有几行，最有信息量的是同一个索引有两种形式。

```rust
let idx = thread::index_1d();
let idx_raw = idx.get();
if let Some(c_elem) = c.get_mut(idx) {
    *c_elem = a[idx_raw] + b[idx_raw];
}
```

`let` 给值命名。`idx_raw` 是普通整数，告诉你“第几个”。`idx` 的类型是 [ThreadIndex](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L330)，它还携带作用域和索引空间的信息，构造受限。读同一元素可以共享，但若任意线程都能把整数 0 当作独占写权限，就可能同时改写同一个位置。

`c.get_mut(idx)` 接受的是这一类索引。它的返回值 `Option<&mut T>` 表示两种可能。`Some` 里有一个可写位置，`None` 表示没拿到位置。`if let Some(...)` 只在第一种情况下进入花括号，`*c_elem = ...` 把结果写到该位置。

### 看真实实现，避开一个跳转陷阱

点进公开的 [index_1d](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L834-L845) 会看到 `unreachable!`。这是给路径解析用的占位函数。[宏重写调用点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L157-L174)，实际执行的是[内部索引函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L640-L658)。一维下标由块号乘块大小，再加块内线程号得到。块号 4 内的 0 号线程就是下标 1024。

[启动助手](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L35-L52) 选择每块 256 线程并向上取整。对 `N = 1025`，要 5 个块。`i = 1024` 能写，`i = 1025` 到 `1279` 在 [get_mut](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) 内遇到输出长度检查，拿到 `None`，连花括号里的输入都不会读。256 是这个助手的默认值，不能据此推出它对所有内核都最快。

### 再试一个容易猜错的索引

GPU 以 warp 为单位组织线程，一个 warp 最多 32 个线程。假设每块有 48 个线程，每个 warp 都让自己的第一个线程写一个归约结果。能直接用全局下标整除 32 吗？

下标 32 是第一个块里第二个 warp 的开头，下标 48 是下一个块里第一个 warp 的开头。两者整除 32 都得到 1。因为每个块的末尾可能是半满的 warp，应该先算每块有几个 warp，再加块内的 warp 编号。[warp_index 的实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L660-L690) 还只让每个 warp 的 0 号成员拿到写入索引。它复用了 `ThreadIndex` 机制，把写入单位换成了 warp。

### 假设你来设计二维索引

把二维坐标摊平成一维，地址下标是“行号 × 行宽 + 列号”。如果每个线程都能自己传行宽，下面两次写入就可能冲突。

- 线程甲选 `(1, 0)`，行宽 5，得到 5。
- 线程乙选 `(0, 5)`，行宽 100，也得到 5。

二者各自在自己的坐标系里都合法，却写到同一格。即使两种候选宽度各自在所有线程中一致，每个线程仍可以依据自己的条件选不同的宽度。

[源码直接写出了反例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L54-L75)。[修订 #653](https://github.com/NVIDIA/cuda-rust/commit/cd5ef3941d3347c7f6fcbfc78ef0fa7f4f179d87) 将运行时行宽绑定到切片，由主机在启动时给一次。静态行宽可放进类型，动态行宽要付出额外参数和封装成本。

**如果一个值必须对整块共享数据保持一致，就把它放到管理那块数据的对象上。**逐次调用时才传值，需要每个调用者都自觉维护同一条规则。

## 05 / 启动时到底检查了什么

[官方 vecadd 调用处](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L75-L90) 有 `unsafe`。它提醒你，调用者还需核实启动形状、资源与缓冲区。本例同时创建等长的 `a、b、c`，作者在调用位置知道这件事。只看 `&[f32]` 这一类型，编译器并不知道两个不同切片是否等长。

### 第一步，把能复用的检查提前

[普通启动方法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L573-L625) 接收原始配置。只要给出数字就能构造这份配置，它并不知道将要执行哪一个函数。相对地，[PreparedLaunch](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L913) 把具体函数、配置和契约类型绑定起来。准备时检查声明，并查询设备和函数的资源限制。

准备好的对象可以复用。复用时检查流的上下文和当前实参。读[生成的调用顺序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L677-L692)，你会看到 `validate_stream → requires_checks → 参数打包 → launch`。同一个五块配置可以先配一个长度 1025 的输入，下一次配一个长度 1024 的输入。把“上一次通过”当成“这一次也会通过”就会出错。

### 第二步，把本次数据的条件写出来

[实验中的声明（L11–24）](experiment.md#kernel) 加入两个条件，`a.len() >= c.len()` 和 `b.len() >= c.len()`。允许输入比输出大，因为多出来的尾部不会被读。CPU 按实际长度执行[宏生成的检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L706-L752)。输入太短时，得到有两边数值的错误，输出仍全部为初值。

再读官方 [strided_scale 的声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L170-L191) 和[负例测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L471-L510)。它需要 `input.len() >= n * stride`。如果乘法溢出，简单比较可能误放行。生成代码采用带溢出检查的运算。这台机器上，[两个错误分别出现（L6–8）](evidence.md#results)，一项是 64 小于 512，另一项是乘法本身超出了可表示范围。

### 第三步，覆盖需要额外的主张

[实验故意少给一块（L54–62）](experiment.md#kernel)，输入长度条件依然成立，因为它没有声明所有输出都必须写。项目另有 [safe_vecadd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/examples/safe_vecadd/src/main.rs#L20-L37)，把 `no_oob_idx`、`disjoint_writes`、`writes_all_elems` 分开声明。对于这个一维例子，[生成器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L753-L791) 还会在主机端判断 `c.len() <= grid.x * block.x`。

线程够多也可能因为内核逻辑跳过奇数项，所以光数线程仍不够。`safe_vecadd` 把编译期对写入逻辑的验证与启动时检查实际规模配合起来。其 Lean 4 证明是预览功能，本次只读了这条路径，独立实验没有启用它。

> 尝试把检查放到信息足够、重复成本较低的地方。类型能决定的留给编译器，硬件资源在准备时问设备，输入长度在每次提交前核对，尾块里哪个线程有效由线程自己判断。

## 06 / 从一行 Rust 追到机器指令

从[同一文件里的两个入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L36-L64)开始。把文件拆成 CPU 部分和 GPU 部分只是阅读方法。编译器实际需要知道每个设备入口最终会调用哪些具体函数，包括泛型替换成具体类型之后的版本。

```text
Rust 源码 → rustc 的中间表示 MIR
  ├─ main 与主机调用 → 宿主 LLVM 后端 → Windows 机器码
  └─ kernel 可达函数 → mir-importer → 项目内部 IR
                     → 变换与检查 → LLVM IR → PTX
主机代码与设备产物链接到同一程序
运行时加载模块 → CUDA 驱动提交 → GPU 执行
```

### 为什么不让宏直接拼 GPU 指令

宏能读语法、生成包装器，却看不到完整的类型解析结果和跨 crate 调用关系。[设备入口收集](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L646) 与 [MIR 导入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1188-L1202) 接在 Rust 前端之后，复用了类型检查和具体化的结果。[设备后端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L6-L15) 则刻意摆脱对 rustc 内部库的直接依赖。其他前端也能交给它处理，但[内存中的 IR 还要求版本匹配](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L39-L46)。

这条路线有可核对的代价。[构建配置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L426-L443) 开启 `always-encode-mir`，让设备编译能找到跨 crate 依赖中的函数体。仅供 CPU 使用的依赖也会多带元数据。

还有一个更有意思的取舍。普通编译器可能复制一小段代码来减少跳转。若那段代码有要求同组线程会合的屏障，两组线程可能走到两个不同的屏障实例。可以看[项目画出的分支对照](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L142-L167)。这也是该构建路径关闭 `JumpThreading` 的原因。**单个线程看来等价的变换，在一组线程上可能改变同步语义。**

### 没有旁边的 PTX 文件，程序还能跑吗

顺着[导出 LLVM IR](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L696-L717) 和[生成 PTX](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L741-L773) 往后找。后端把设备产物[写进目标文件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L898)，再[加入主机链接](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L983-L994)。在 Windows 上，本例生成的[加载方法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L165-L185) 让 `cuda-host` [从当前可执行文件按名字取模块](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L58-L75)。

我把 `vecadd.exe` 单独复制到一个空目录，切换到那里运行。没有把 `.ptx`、`.ll` 或源码放进去，[1024 项仍全部正确（L1–11）](evidence.md#standalone)。这验证了此构建无需旁置 PTX 文件。电脑上仍有 NVIDIA 驱动，这个实验没有验证跨机器部署。

### 在这台机器编出的文件里找加法

1. [优化后的 LLVM IR（L49–59）](device.md#llvm) 中能找到两次 `load float`、一次 `fadd` 和一次 `store float`。这是编译器中间表示。
2. [PTX 的索引计算（L31–52）](device.md#ptx) 读取 `%ctaid.x`、`%ntid.x` 和 `%tid.x`，对应块号、块大小、块内线程号。它还检查 Y、Z 维度是否符合一维假设。
3. [PTX 的读写（L59–84）](device.md#ptx) 中，两个输入各有长度比较，越界走向 `trap`。正常路径上 `shl ... 2` 把元素号换成字节偏移，因为每个 `f32` 是 4 字节。随后两次读、`add.f32`、一次写。
4. [离线反汇编 SASS（L71–85）](device.md#sass) 出现两条 `LDG`，一条 `FADD`，一条 `STG`。这份文件来自对同一 PTX 运行 `ptxas -arch=sm_120a` 并用 `cuobjdump` 反汇编。它说明这份 PTX 可以怎样落到硬件上，不能用来断言驱动即时编译出的字节完全相同。

### 契约在指令里留下什么痕迹

并排看[普通 PTX（L31–58）](device.md#ptx)和[独立实验的 PTX（L19–54）](device.md#bounds)。实验版本声明 `.reqntid 256, 1, 1`，不再逐一读取 Y、Z 维度做那组检查。可是输入长度比较和[两条 trap 路径（L46–70）](device.md#bounds)仍然存在。**主机有长度检查，并不保证设备编译器已经消除重复检查。** 要回答某项优化是否生效，直接看该版本的生成物。这里没有计时，也没有用指令数推断加速比。

## 07 / CPU 走了，谁替 GPU 保管显存

看[官方 main](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L90)，先分开三个概念。设备编号 0 选择一块物理 GPU，`Context` 是操作所依赖的 CUDA 上下文，`Stream` 是提交工作时使用的有序队列。该例用[默认流](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/context.rs#L517-L525)。同一 GPU 编号也可能有不同的上下文，仓库甚至专门写了一个[仅使用模拟句柄的测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/shared_allocation.rs#L50-L63)。

### 找四次容易忽略的等待

非空的正常路径里，两次 [from_host](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L559-L601) 各在上传后同步一次，[zeroed](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L710-L721) 清零后同步一次，[to_host_vec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L724-L757) 在回传后再同步一次。这是四个显式等待点，按源码计数，未对驱动内部做时间追踪。

为什么上传也要等？`from_host` 借用 CPU 切片。函数返回后，调用方有权立刻改写或释放原数组。如果 DMA 还在读，就会产生时间上的冲突。[另一个不等待的入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L604-L617) 把这项义务交给调用者。回传同理，返回一个普通 `Vec` 等于允许调用者立即读取。

同一条流上的前后排队足以表达某些先后关系。跨流时，[join](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L29-L48) 在生产流记录事件，让消费流等待。相比之下，[synchronize](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L840-L846) 会让当前 CPU 线程也等。只给 `module.vecadd` 外面套上计时器，可能主要测到提交开销。给整个示例计时又会纳入分配、装载和拷贝。

### 为什么引用计数还不够

`Arc` 可以让一份存储有多个持有者，但仅凭“它还活着”无法判断“另一条流此刻能写吗”。因此有两个独立问题。

- [is_unique](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L268-L288) 数的是用户可见视图。它服务于转移所有权或改变类型的判断。
- [AllocationLease](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L355) 表示一次尚需保护的访问。普通非录图路径里，[登记逻辑](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L42-L65) 会拒绝不同流之间至少一方为写的未完成冲突。它按整块分配记录，两个不重叠切片也可能受到保守限制。

看[跨流测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/shared_allocation.rs#L65-L86)。先在流 A 上排入清零并阻止它完成，流 B 试图取得读权限会失败。丢掉原缓冲区，再试仍失败。解除阻塞并同步，另一条流才读回 32 个零。本机测试通过。失败在这里是一种保护机制，应用仍需安排依赖。

### Future 被丢弃，任务会取消吗

[异步示例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/async_vecadd/src/main.rs#L92-L106) 先构造待执行的工作，最后调的是 [sync](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L547-L554)。它选流并进入 [sync_on](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L581-L595) 阻塞等待。所以看到 `async` 或 `.sync()` 成功，不能推断传输和计算发生了重叠。

改读真正的 Future 路径。第一次轮询之前，丢弃它可以让工作从未提交。进入提交之后，[运行时先登记函数与存储](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L584-L591)，然后才把工作入队，避免部分提交后发生错误而过早释放。

[Submission 析构分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L145-L178) 是本章重点。流已空闲时直接释放，仍忙时交给完成机制，无法可靠确认完成时宁可保留资源和排他状态。这是明确的取舍，异常路径可能泄漏资源，但运行时不冒险提前释放仍在用的内存。

[真实测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L192-L228) 用一个可以控制的关卡阻止任务结束，再丢弃已提交的 Future。它检查资源尚未释放，放行后再确认资源被回收。对照[首次轮询前丢弃](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L233-L249)，会看到执行次数为 0。两项都在这台机器通过。不要把这些自动保活保证照搬到普通 `vecadd` 的原始启动入口。

## 08 / Tile 把哪些决定交给编译器

[Tile 的主机代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L42-L59) 也做 1024 项相加，两个输入都是全 1。输出 `z.partition([128])` 切成 8 个逻辑块。第 3 号块负责下标 384 到 511。这里的 8 是工作分区数，无法据此推出物理线程数。

打开 [vector_ops::add](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/pointwise.rs#L160-L180)，找不到 `threadIdx`。`x.load_like(z)` 和 `y.load_like(z)` 按当前输出块取对应的输入，算完整块再存回。显式线程写法把“我是谁”作为第一步，Tile 写法先回答“我要生成哪块输出”。

### 为什么让输出决定分区

输入可以复用，输出要明确归属。[partition](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1788-L1800) 把原张量、块形状、步长一起包装起来，不会为八个块复制八份数组。它先检查[底层存储是否唯一](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1353-L1365)，防止另一个视图还在读同一片数据。分区也用于[推断和校验启动网格](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1430-L1458)。

我认为让写入的边界同时决定调度范围，可以避免分区与网格由两套输入独立维护。代价是计算必须适合这种表达方式。若每个线程都沿不同指针追踪不规则数据，直接写 SIMT 可能更清楚。

### 为什么要即时编译和缓存

主机在运行时掌握了具体参数和目标设备，能生成适合这些条件的 Tile IR，再由后端生成 cubin。[编译及验证器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L840-L862) 与[进程内缓存](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1159-L1196) 可配合阅读。[磁盘缓存](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L6-L29) 默认关闭，示例手动打开。它位于字节码序列化之后、调用 `tileiras` 之前，命中它也不意味着前面的工作全部消失。

首次编译成本、同一特化重复使用的收益、不断换形状时的缓存命中率要分别衡量。普通 SIMT 路线在构建阶段生成 PTX，驱动仍可能在加载时把 PTX 编译成机器指令。谈“提前编译”与“即时编译”时要说清具体是哪一步。

### 缓存命中为什么还得重查条件

[边界检查策略](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/bounds-check-placement.md#L3-L20) 解释了为什么编译器想把循环里的检查移出去。某些条件能直接证明，有些能移到外层，有些可以由主机在启动时根据实际尺寸验证。`deny_in_kernel_checks = true` 要求仍需在内核里检查时拒绝编译。

曾经的错误很有教学价值。编译期间才会收集启动条件，旧实现却提前取出了空的验证器。内核删掉了检查，主机也没执行检查。[回归测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L683-L701) 明确要求拒绝这次启动。现在[先编译再提取验证器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L848-L862)，[连同函数一起复用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L965-L1000)，启动前[针对本次形状执行检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1055-L1084)。

> 缓存一个依赖前提的计算结果时，也要保存使它成立的条件。下次输入是否仍满足这些条件，必须重新确认。

本章根据当前分支源码和测试定义讲解。没有在本机编译或运行 Tile，不能从本章得出 Tile 性能结论。

## 09 / 在这台电脑上复现

[本次结果摘要（L1–21）](evidence.md#results) 来自 Windows、RTX 5070 Laptop GPU、驱动 621.24、CUDA Toolkit 13.0.88。代码固定在 `Waye/cuda-rust` 的 `study/rust-from-zero` 分支，提交 `b6464743`，上一提交为 NVIDIA 源码基线 `92b68869`。教学目录 `rust-from-zero` 属于学习分支。

### 运行与验收

先按[复现说明](experiment.md)在工作区旁准备实验目录，设置好本机依赖路径，再在 PowerShell 进入该目录。下面几条可以分开运行。脚本默认只跑边界实验，第一次缺后端时先构建官方例子。

```powershell
Set-Location -LiteralPath .\cuda-rust-lab
.\Run-Lab.ps1 -Case bounds
.\Run-Lab.ps1 -Case runtime
.\Run-Lab.ps1 -Case vecadd
.\Run-Lab.ps1 -Case memcheck
.\Run-Lab.ps1 -Case all
```

- `bounds` 运行独立实验。前 3 组的末项是 2997、3069、3072。后 2 组刻意检查漏写和短输入。
- `runtime` 跑选定的 14 项运行时测试，涵盖缓冲区、共享分配和 Future。有的仅测试元数据逻辑，有的真实访问 GPU。
- `vecadd` 跑官方示例。`memcheck` 重建并检查官方示例和边界实验。`all` 包含以上测试，另外跑 `async_vecadd` 和 `cuda_module_contract`。本机已通过。后者构建时提示需要给动态共享内存配置足够字节，示例执行成功。
- `rust-from-zero` 是独立 CPU 教材，36 项参考测试、5 项模块集成测试和 1 项文档测试通过。练习文件保留原始 TODO，未代填进度。

### 本机环境和局限

[复现脚本（L1–30）](experiment.md#runner) 采用根工作区固定的 Rust 1.98.0 与 SIMT 的 Rust 1.99.1，在进程内引用已有的 CUDA、libclang 和 libffi。归档版改为从环境变量获取安装位置。没有修改系统 PATH 或默认 Rust 工具链。移到另一台电脑时要按实际路径调整。`rustup` 安装工具链后尝试自更新失败，指定的编译器及组件安装成功。

[cargo-oxide doctor 的记录（L4–21）](evidence.md#doctor) 显示首次构建前 Clang 命令行资源目录检查未通过。本机现有 `libclang.dll` 已让所选示例的绑定生成和编译成功。不要据此假设全仓库所有目标都可用。本次没有构建完整工作区、运行 Lean 证明或测 GPU 吞吐量。

### 下次读码先做这三个预测

1. 输出 513 项，每块 256 个线程，按助手默认配置会有几个线程跳过写入？
2. 假设把 `c` 预填成零，并让 `i = 0` 的线程漏写，最终只比较数值能够发现吗？
3. 把对短输入的检查只放到 `prepare`，同一个启动配置换一批新数组会漏掉什么？

**核对**。第一题启动 768 个线程，跳过 255 个。第二题这里的正确值恰好也是零，漏写可能被掩盖，负数标记更合适。第三题配置可以复用，当前缓冲区的长度没有随之固定，必须在实际参数可见时再检查。
