# cutile · 沿一次向量加法读懂公开 API

[逐段目录](../../README.md) · [`cutile-rs/cutile/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs) · 207 行 · 14 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

一次 cuTile 调用先用张量描述数据与分块，按实参选择编译结果，再由异步运行时提交。命中编译缓存后还要核对当次形状。　[L121–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L121-L138)

**接着读**　[张量与视图](5346-tensor.rs.md) → [启动](5347-tile_kernel.rs.md) → [缓存命中的反例](5450-pipeline_preparation.rs.md)

## 决策实验

[02 · 调优复测](../../../map/decisions.md#step-02)　[区分接口](5350-tune.rs.md) → [分开准备](5351-pipeline.rs.md) → [决定下一项](5352-bayesian.rs.md) → [控制误差](5354-gp.rs.md) → [确认替换](5357-confirmation.rs.md)

[03 · 张量与指针](../../../map/decisions.md#step-03)　[找初始化](5338-api.rs.md) → [构建视图](5337-_tileir.rs.md)

<details>
<summary>文件与研读范围（7 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [tune.rs](5350-tune.rs.md) | 选读 125 / 2,801 行 | 4 | 124 |
| [tune/pipeline.rs](5351-pipeline.rs.md) | 选读 142 / 1,463 行 | 4 | 54 |
| [tune/pipeline/bayesian.rs](5352-bayesian.rs.md) | 选读 100 / 373 行 | 4 | 8 |
| [tune/pipeline/bayesian/gp.rs](5354-gp.rs.md) | 选读 99 / 146 行 | 4 | 5 |
| [tune/pipeline/confirmation.rs](5357-confirmation.rs.md) | 选读 182 / 978 行 | 5 | 28 |
| [api.rs](5338-api.rs.md) | 选读 59 / 1,066 行 | 3 | 43 |
| [_tileir.rs](5337-_tileir.rs.md) | 选读 54 / 1,936 行 | 2 | 124 |

</details>

<details>
<summary>逐段核对原文（14 段）</summary>

以 `vector_add(zeros([256]).partition([64]), ones, ones)` 为简写。追踪四种对象，宿主上的待执行操作、设备内存里的张量、每个块负责的分区以及内核里的 Tile 值。

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L1-L21)**　概览把创建与类型转换留在内置 kernels，模型计算放到独立算子库。Rust 到 Tile IR 字节码再到 cubin 是这里宣称的编译链。运行端需另看异步和缓存。

**[L22–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L22-L36)**　创建示例用 await 取结果。代码块标记 ignore，不宜当成已通过编译的 doctest。创建零张量、数列和常量张量虽然接口相似，底下的实现路径要分别看。

**[L37–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L37-L57)**　输出 z 的类型携带编译期形状 `[N]`，两个只读输入用 `[-1]`。内核从 z 的当前块选取相应输入 tile，再做值运算并写回。模块宏负责让这些表达式同时能被宿主编译和 JIT 使用。

**[L58–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L58-L69)**　`partition([64])` 对 256 个位置给出四个逻辑块。`first` 选出返回值中的第一项，`unpartition` 回到完整张量，再做主机读回。这里的 64 说明每块处理的元素数，不能直接推出 64 个线程或 64 次发射。

**[L70–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L70-L88)**　矩阵乘示例分别等待两个随机张量，随后构造输出分区和显式泛型。想讨论能否重叠，先标出这两个 await 的位置，再看调度器。仅从 API 支持 async 无法推出每个输入会并行生成。

**[L89–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L89-L99)**　`core`、`tileir` 属于设备编程表面，tensor 和 tile_kernel 连接主机数据与执行，api 与 kernels 对应上层动作和背后实现。同一个 Tensor 名字要先找它从哪里导入。

**[L100–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L100-L120)**　分区映射到块，Tile 是块内参与计算的值。把 Tile 想成主机拥有的又一块长寿命分配，会混淆内核内部存储与跨 launch 的显存寿命。具体寄存器用量需看最终编译物。

**[L121–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L121-L138)**　future 组合负责依赖与传输，调优模块是可选的另一个维度。使用异步 API 不意味着程序会自动搜索最优 tile 形状。

**[L139–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L139-L147)**　安全路径需要把类型、分区、前置条件同特化结果核对。若长度改为 257、分区仍为 64，向上取整产生 5 个块，最后只有 1 个有效位置。边界检查或填充必须保护剩余 63 个位置。不要把这份承诺无条件推广到手写裸指针访问。

**[L148–166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L148-L166)**　文档列出示例和性能目标。比较时应分开测编译、首次装载、缓存命中、热执行与拷贝，不能从“编译期特化”推出初次调用免费。

**[L167–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L167-L173)**　`_core::core` 与 `_tileir::tileir` 导出为短路径。这里只改变 Rust 可见名字。

**[L174–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L174-L186)**　两个 linkme 静态项再把公开绝对路径映射到 `__module_ast_self`。JIT 根据 use 图查 [模块表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L33-L54)，无法只靠 Rust 的重导出推断另一个名字。类似问题也出现在 [旧算子入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L9-L31)。

**[L187–196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L187-L196)**　API、计时、内置内核、常用导入、张量、发射基础设施并列，只有 tune 受特性控制。

**[L197–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L197-L207)**　重导出 cuda_async、cuda_core、类型 ID、编译器、编译 API、宏和数值工具。`jit_cache` 的磁盘持久化要显式 enable，进程内已特化一次并不意味着重启后能直接取到磁盘产物。

</details>

<details>
<summary>同包文件与测试（13 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cutile-rs/cutile/src/tensor.rs](5346-tensor.rs.md)<br>cutile · 一个张量同时受哪些约束 | 3028 | 67 | 246 |
| [cutile-rs/cutile/src/tile_kernel.rs](5347-tile_kernel.rs.md)<br>cutile · 同一个启动点为什么要有三次查找 | 2396 | 56 | 93 |
| [cutile-rs/cutile/src/tile_kernel/compilation_flights.rs](5348-compilation_flights.rs.md)<br>cutile · 多个 CPU 线程怎样共享一次编译 | 405 | 13 | 17 |
| [cutile-rs/cutile/src/tile_kernel/preparation.rs](5349-preparation.rs.md)<br>cutile · 编译完成到加载成功之间还有什么 | 223 | 9 | 10 |
| [cutile-rs/cutile/tests/gpu/launch_site.rs](5412-launch_site.rs.md)<br>cuTile · 用两种变化逼启动点换掉旧结果 | 91 | 3 | 4 |
| [cutile-rs/cutile/tests/gpu/static_tilelib.rs](5419-static_tilelib.rs.md)<br>cuTile GPU 集成测试 · 外部调用的正确性跨越了哪些状态 | 1182 | 34 | 73 |
| [cutile-rs/cutile/tests/gpu/tilelib/.gitignore](5428-.gitignore.md)<br>静态测试库 · 为什么要把两份 MLIR 加回版本控制 | 2 | 1 | 0 |
| [cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir](5429-implementation.mlir.md)<br>静态测试库 · 实现目录给每条线程分配哪一片 | 64 | 5 | 0 |
| [cutile-rs/cutile/tests/gpu/tilelib/interface.mlir](5430-interface.mlir.md)<br>静态测试库 · 调用方看到的八个 Tile 声明 | 38 | 4 | 0 |
| [cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu](5431-test_lib.cu.md)<br>静态测试库 · 具体线程如何读写片段 | 45 | 4 | 0 |
| [cutile-rs/cutile/tests/launch_site_suite.rs](5440-launch_site_suite.rs.md)<br>cuTile · 为何两个测试需要独立的进程 | 19 | 2 | 0 |
| [cutile-rs/cutile/tests/pipeline_preparation.rs](5450-pipeline_preparation.rs.md)<br>cuTile · 一份已编译内核能否直接信任下一组输入 | 253 | 7 | 13 |
| [cutile-rs/cutile/tests/tensor_views.rs](5467-tensor_views.rs.md)<br>cuTile · 用真数据区分视图、共享和复制 | 407 | 11 | 23 |

</details>
