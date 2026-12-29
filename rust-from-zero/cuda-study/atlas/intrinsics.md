# 编译器看到的 i0001，为什么不能改名复用

在编辑器里追一条底层 GPU 指令，经常追到 `unreachable!` 就断了。先读 [cuda-intrinsics 的库入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs#L6-L15)。它只有少量手写代码，最后一行把生成文件包含进来。在这里，Rust 函数同时充当两个角色。前端拿它检查类型，后端凭它的身份决定换成什么操作。普通主机执行并不会得到一个用软件模拟的 GPU。

## 1　把一个寄存器值追到底

假设每块 256 个线程。第 0 块和第 3 块都各有一个块内编号为 5 的线程。两者读 `%tid.x` 都得到 5，算出的一维全局索引却分别是 5 和 773。这解释了为什么一个读寄存器的函数可以是安全的，同时它的裸返回值不足以支持全局唯一写入。

1. [公开名字](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L715-L723)把 `thread_idx_x` 重导出为 ABI v1 下的 `i0001` 所指的同一函数。读 [规范定义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L18759-L18769)，得到零参数、返回 u32 的签名和目录预期的 `mov.u32`。
2. [分类器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L77-L116)先问函数定义来自哪个 crate，再沿定义的父节点恢复路径。使用者给 import 起别名，规范定义仍然没变。
3. [身份检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L117-L137)区分不属于指令库的普通函数、已知条目、未知 ABI 世代和本世代未知编号。第一种可以继续按普通函数处理，后两种应尽早给出错误。若把未知指令也当普通函数，可能一路把占位代码编进设备。
4. [寄存器分派表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L719-L738)同时接受两个 cuda-device 路径与规范 ID。它检查实参数为零，发出 `ReadPtxSregTidXOp` 并带上 `v1:i0001`。从这个位置往后，追同一个 Rust 名字就不再可靠了。

[重导出单测](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L9010-L9015)的两行赋值先检查两个名字都能当作 `fn() -> u32`，然后比较地址。测试从未执行一次寄存器读取。要验证每个线程得到了什么值，需要像开篇实验一样换成真实计算、启动和回读。即便如此，回读也只检验了那一份程序和那一组输入。

## 2　相似的函数体，义务完全不同

| 规范编号 | 它表达的操作 | 仅看签名会遗漏什么 |
| --- | --- | --- |
| [i0001](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L18759-L18769) | 读块内线程编号 | 隐含的线程环境，相同函数在不同线程可返回不同值 |
| [i0070](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L12-L22) | 对两个打包的 bf16 通道分别取绝对值 | u32 是载体，不能据此把操作当成单个无符号整数的绝对值 |
| [i0343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L14122-L14137) | 分配 tensor memory 列并把结果地址写到共享内存 | 地址、生命期、整个 warp 一致参与和 CTA 组模式都有限制 |

第三条在该提交的目录中明确列出 `sm_100a / 101a / 103a / 110a`。本机运行日志是 `sm_120a`。**比较架构编号大小不足以判断一条带精确架构要求的指令可用。** [候选目标校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L681-L724)同时检查硬件约束和 PTX 下限。这里没有尝试在这台机器上发射 i0343。

目录的 1,066 条记录里，302 条被标成 safe，764 条被标成 unsafe。按执行范围计，509 条是 warp，480 条是 thread，其余落在 CTA、cluster、grid、warpgroup 等范围。两个维度表达不同问题。一个函数的安全标记指出调用者承担哪些额外义务，执行范围则告诉你应该对哪些参与者推理。

## 3　为什么 1,066 个编号只有 548 种方言操作类型

在指令索引中检索 `RegisterMmaOp` 会命中 155 条，`SparseMmaOp` 命中 134 条。同一方言类型可以承载一族变体。若只按操作类型倒查，会给一个通用处理函数强行配上某条具体指令。图谱只在操作类型唯一时把通用代码自动挂到单条记录上。其他情况保留组内查询。

**设计推断**　稳定身份适合细到每个具体操作，变换代码却适合复用一族共同约束。二者采用不同粒度，减少了新增变体时需要改写的遍数。缺点是调试时要同时保留 ABI 身份、具体属性和通用操作类型。只看最后的 PTX 助记符也不够，多个变体可能共享同一个助记符。

## 4　为什么生成器要读这么多输入

读 [resolve](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L72-L129)。它加载上游声明、项目的策略、版本化的 ABI 账本和按后端配置区分的证据。每条策略要能取到对应证据，反方向还要检查是否有证据指向不存在的 ID。接着 [统一渲染](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L140-L193)，所有派生文件从同一份目录文本和摘要出发。

想象一次错误提交。新增了一份指令策略文件，却忘了把它登记进分片清单。单纯重新生成并比较 Git 差异，仍然可能完全相同，因为生成器从来没有读到这份新文件。[递归对账](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L62-L106)额外遍历磁盘，对照清单找遗漏。反方向，删掉一条策略也可能留下旧派生文件，所以检查还会寻找已经不属于预期集合的输出。

这说明“输入集合完整”“当前派生文件一致”“旧版本 ABI 仍兼容”是三道不同的检查。第一道要看目录，第二道需要重建，第三道必须保留历史。

## 5　把一次改动放到账本上审查

[按账本补全 ID](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L48-L76)时，除了 catalog ID，还要检查操作键与原始 Rust 签名。签名由 [安全标记、参数、结果](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L197-L203)组成。[历史比较](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L215-L275)要求保留旧账本前缀，引入新编号时只能向后追加。一个操作退役以后留下墓碑，不能把旧编号重新分配给另一个含义。

试想旧的调用者仍把一个函数当安全函数调用。新版本决定它现在要求整个 warp 一致参与，虽然参数仍然一模一样，旧调用者也可能没有满足新增的前提。因此 [签名不可变测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L371-L406)单独翻转 safe 标记并要求校验失败。

本机实测包括 1,066 项别名测试、5 项账本测试，以及只读的 `cuda-intrinsics-gen check`。生成器报告派生文件与本提交一致。历史测试使用构造的账本样本，没有对任意两个发布版本做完整兼容性审计。

---

[对照本章的 31 条源码批注](../annotations/intrinsics.md) · [全部章节](README.md)
