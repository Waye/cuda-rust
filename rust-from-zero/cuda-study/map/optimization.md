<a id="top"></a>

# CuTe 高级优化与编译器核心

[系统设计导图](README.md) · [架构全景](system.md) · [重点笔记](../walk/README.md) · [交互版](index.html#opt) · [完整矢量图](optimization.svg) · [分批计数与复验](../walk/checks.md#optimization)

**从一个问题入手**　从[同一个槽的两圈屏障](#step-01)看异步复制。 每一行是一条独立的阅读路线。彩色节点可查判断依据，文件节点进入带行号的笔记。

[![优化条件与关键源码](optimization.svg)](optimization.svg)

| 入口 | 关键判断 | 对照 |
| --- | --- | --- |
| [01 · 两圈屏障](#step-01) | 生产者承诺这个槽要接收的总字节数。消费者按 warp 归还空槽。两圈屏障各自计数。 | [F32](F.md#f32) · [F31](F.md#f31) · [F34](F.md#f34) · [F35](F.md#f35) |
| [02 · 缩放值配对](#step-02) | 一个 warp 负责 2×8 个输出单元。A 的两组缩放值按行复用，B 的八组按列复用。B 每次只加载相邻两片，直到最后一对用完才能覆盖共享内存。 | [F33](F.md#f33) · [F24](F.md#f24) · [F35](F.md#f35) |

<a id="step-01"></a>

## 01　同一个 TMA 槽要数几次？

生产者承诺这个槽要接收的总字节数。消费者按 warp 归还空槽。两圈屏障各自计数。

[算字节](../walk/packages/cute-rs/2759-mod.rs.md) → [报总量](../walk/packages/cute-rs/2779-mod.rs.md) → [查来源](../walk/packages/dialect-cute/3071-tma.rs.md) → [核总量](../walk/packages/dialect-cute/3066-pipeline.rs.md) → [分两圈](../walk/packages/cuda-oxide-mlir-export/875-sm120.rs.md) → [发起复制](../walk/packages/cuda-oxide-mlir-export/861-tma.rs.md) → [读反例](../walk/packages/dialect-cute/3070-tests.rs.md)

**复制 16 字节时改一个条件会怎样？**　前两项是验证器的拒绝用例。后两项按导出规则推演，假设 8 个消费者 warp 都执行到释放点。

| 单测与推演 | 结果 | 为什么 |
| --- | --- | --- |
| 承诺 8 B | 验证失败 | 一份 1×16 的 u8 视图就需要 16 字节。少报一半，不能按这份声明等待。 |
| 换同型指针 | 验证失败 | 指针有共享地址空间，但缺少当前作用域内 expect_tx 的直接定义。 |
| 承诺 16 B | 字节检查通过 | 还要证明每一份复制都经过该屏障，且在生产者推进槽号前执行。 |
| 归还空槽 | 共 8 次到达 | 每个消费者 warp 只有 lane 0 发出 arrive。这里的 8 既不随字节数变化，也不乘 32。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 rejects_tma rejects_expect_tx rejects_pipeline_lifecycle`。3 项通过，分别覆盖屏障来源、字节总量和状态角色。没有运行 GPU 内核。

</details>

[交互推演](index.html#opt/1) · [所属层次](system.md#u3) · [F32](F.md#f32) · [F31](F.md#f31) · [F34](F.md#f34) · [F35](F.md#f35) · [回到总图](#top)

<a id="step-02"></a>

## 02　十个缩放字怎样服务十六个乘加单元？

一个 warp 负责 2×8 个输出单元。A 的两组缩放值按行复用，B 的八组按列复用。B 每次只加载相邻两片，直到最后一对用完才能覆盖共享内存。

[辨布局](../walk/packages/cute-rs/2785-layouts.rs.md) → [取十个字](../walk/packages/cute-rs/2771-__compiler.rs.md) → [延后取 B](../walk/packages/cute-rs/2773-fragments.rs.md) → [查形状](../walk/packages/dialect-cute/3028-gemm.rs.md) → [查同源](../walk/packages/dialect-cute/3064-mma.rs.md) → [展开乘加](../walk/packages/cuda-oxide-mlir-export/871-sm120.rs.md) → [验边界](../walk/packages/cute-rs/2775-tests.rs.md)

**固定一个 K64 步，改变行号或输入来源会怎样？**　前两项是同一个缩放块里的 u32 下标，最后两项分别核对单个操作和跨操作来源。

| 推演与单测 | 结果 | 为什么 |
| --- | --- | --- |
| 逻辑行 64 | 物理字 2 | 行号除以 32 得 2 余 0。余数乘 4 再加商，所以第 64 行紧跟在第 32 行之后。 |
| 逻辑行 8 | 物理字 32 | 行号除以 32 得 0 余 8。把行号直接当物理下标会读错值，仍可能在界内。 |
| 提前展开 B | 局部验证拒绝 | 传入已经取好的寄存器片段会丢失共享视图与后续分对加载所需的信息。 |
| 拼接两个分区 | 跨操作验证拒绝 | 即使标量类型都吻合，B 的地址、容量、warp N 和 K 半段也必须追到同一次分区。 |

<details>
<summary>核查范围与证据</summary>

在 `cuda-oxide` 下运行 `cargo test --offline --locked -j 1 -p cute-rs --lib -- --test-threads=1 block_scaled::tests` 和 `cargo test --offline --locked -j 1 -p dialect-cute --lib -- --test-threads=1 ops::mma::tests verify::tests::rejects_mma_`。共 10 项通过。另用整数算式枚举 128 行核对两种偏移表达式，遍历 32×4×2 种 lane 与 warp 坐标核对取值范围。枚举未计入测试数。未测量最终寄存器占用。

</details>

[交互推演](index.html#opt/2) · [所属层次](system.md#u3) · [F33](F.md#f33) · [F24](F.md#f24) · [F35](F.md#f35) · [回到总图](#top)
