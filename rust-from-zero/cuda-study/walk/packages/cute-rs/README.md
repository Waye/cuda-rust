# cute-rs · 把 tile、事务和参与者分成不同类型

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs) · 107 行 · 10 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

10 个元素按 4 个一块切分，最后一块从 8 开始，只剩 2 个有效元素。保留视图的有效范围，后续复制才能正确处理尾块。　[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L1-L18)

**接着读**　[边界信息](2750-cooperative.rs.md) → [生成复制指令](../cuda-oxide-mlir-export/856-cooperative.rs.md)

## 优化专题

[01 · 两圈屏障](../../../map/optimization.md#step-01)　[算字节](2759-mod.rs.md) → [报总量](2779-mod.rs.md)

[02 · 缩放值配对](../../../map/optimization.md#step-02)　[辨布局](2785-layouts.rs.md) → [取十个字](2771-__compiler.rs.md) → [延后取 B](2773-fragments.rs.md) → [验边界](2775-tests.rs.md)

[03 · 张量内存寿命](../../../map/optimization.md#step-03)　[看分配者](2792-tmem_allocator.rs.md)

[13 · 常驻调度](../../../map/optimization.md#step-13)　[分配块号](2791-scheduler.rs.md)

[14 · 注意力布局](../../../map/optimization.md#step-14)　[拆物理列](2761-sm100_host.rs.md) → [对齐坐标](2760-sm100.rs.md) → [保留基址](2768-shared.rs.md) → [分清输入](2766-mma.rs.md)

[15 · 在线 softmax](../../../map/optimization.md#step-15)　[区分信号](2780-sm100.rs.md) → [查等待位置](2765-copy.rs.md)

## 决策实验

[15 · 量化尺度](../../../map/decisions.md#step-15)　[分开两种布局](2788-tensor.rs.md) → [算出两路地址](2783-__compiler.rs.md) → [验证片段边界](2784-gemv.rs.md)

[20 · 片段顺序](../../../map/decisions.md#step-20)　[理解片段含义](2778-mod.rs.md)

[21 · 预填充时序](../../../map/decisions.md#step-21)　[区分等待范围](2749-arch.rs.md)

<details>
<summary>文件与研读范围（5 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [utils/blockscaled/tensor.rs](2788-tensor.rs.md) | 选读 75 / 272 行 | 3 | 14 |
| [utils/blockscaled/__compiler.rs](2783-__compiler.rs.md) | 选读 78 / 194 行 | 4 | 10 |
| [utils/blockscaled/gemv.rs](2784-gemv.rs.md) | 选读 61 / 233 行 | 3 | 8 |
| [nvgpu/warp/mod.rs](2778-mod.rs.md) | 选读 83 / 214 行 | 4 | 7 |
| [arch.rs](2749-arch.rs.md) | 选读 86 / 1,017 行 | 4 | 97 |

</details>

<details>
<summary>文件与研读范围（14 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [nvgpu/cpasync/mod.rs](2759-mod.rs.md) | 选读 61 / 326 行 | 2 | 10 |
| [pipeline/mod.rs](2779-mod.rs.md) | 选读 34 / 829 行 | 2 | 56 |
| [utils/blockscaled/layouts.rs](2785-layouts.rs.md) | 选读 41 / 229 行 | 2 | 11 |
| [nvgpu/warp/block_scaled/__compiler.rs](2771-__compiler.rs.md) | 选读 68 / 233 行 | 3 | 9 |
| [nvgpu/warp/block_scaled/fragments.rs](2773-fragments.rs.md) | 选读 74 / 311 行 | 2 | 6 |
| [nvgpu/warp/block_scaled/tests.rs](2775-tests.rs.md) | 选读 85 / 133 行 | 3 | 3 |
| [utils/tmem_allocator.rs](2792-tmem_allocator.rs.md) | 选读 52 / 193 行 | 3 | 10 |
| [utils/scheduler.rs](2791-scheduler.rs.md) | 选读 113 / 601 行 | 5 | 31 |
| [nvgpu/cpasync/sm100_host.rs](2761-sm100_host.rs.md) | 选读 44 / 116 行 | 3 | 2 |
| [nvgpu/cpasync/sm100.rs](2760-sm100.rs.md) | 选读 43 / 82 行 | 2 | 3 |
| [nvgpu/tcgen05/shared.rs](2768-shared.rs.md) | 选读 52 / 250 行 | 3 | 12 |
| [nvgpu/tcgen05/mma.rs](2766-mma.rs.md) | 选读 64 / 519 行 | 3 | 19 |
| [pipeline/sm100.rs](2780-sm100.rs.md) | 选读 74 / 945 行 | 3 | 62 |
| [nvgpu/tcgen05/copy.rs](2765-copy.rs.md) | 选读 59 / 289 行 | 4 | 12 |

</details>

<details>
<summary>逐段核对原文（10 段）</summary>

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L1-L18)**　10 个元素按 4 切，编号 2 的块基址 8、只剩 2 个元素，is_full 为假。创建视图和选分区不会自动读取四个值，尾块可据此选择逐元素路径。

**[L19–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L19-L29)**　按 CuTeDSL 的习惯分出 layout、tensor、atom、numeric、arch、nvgpu、pipeline 和 utils。看运算时先找数据如何划分，再找硬件搬运、计算和同步。

**[L30–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L30-L47)**　库是 no_std，原生 f16 需要特性，启用 host 才显式引入 alloc。重导出静态布局避免设备侧和编译器各写一份坐标公式。

**[L48–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L48-L52)**　协同搬运、分块复制、单线程切片和向量读写分别公开。`TiledCopy` 代表集体安排，`ThrCopy` 对应参与者的部分。不要从一个线程拿到的子视图推断整个 tile 已经搬完。

**[L53–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L53-L64)**　坐标互转直接来自 cute-layout。设备布局标记包括行列主序、组合、步长、swizzle 与原子选择，数值标记同时区分单值和打包形式。

**[L65–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L65-L68)**　角色 A/B 和矩阵方向由类型区分，TensorMap、TmaCopy 以及读入和写回 API 表达传输方向。这里还没有给执行完成的见证。

**[L69–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L69-L78)**　tcgen05 一组包含 collector 状态、共享或 TMEM 操作数、缩放块和 epilogue。warp 一组另有 MXF4、NVFP4 载体。根模块导出多个目标族，实际选择需看具体架构。

**[L79–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L79-L88)**　SM120 专门暴露写回布局和物理偏移映射，另有 FragmentA/B/C 与 ldmatrix 的读取入口。计算时的寄存器分布和最终写回布局需要各自描述。

**[L89–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L89-L97)**　producer、consumer、pipeline state 和多种管线把传输或计算协议分开。Tensor、TensorMut、TensorSSA、RegisterTile 又把视图、写权限和值载体分开。

**[L98–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs#L98-L107)**　最后集中导出块缩放、持久化调度和 TMEM 分配。一个负责数据格式，一个决定接下来做哪个工作块，一个控制存储寿命。它们可以被不同计算内核重复组合。

</details>

<details>
<summary>同包文件与测试（2 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs](2750-cooperative.rs.md)<br>cute-rs · 什么需要带到设备，什么必须留给调用者 | 513 | 17 | 18 |
| [cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs](2752-tiled.rs.md)<br>cute-rs · 零字节计划怎样选出每个线程的任务 | 412 | 14 | 16 |

</details>
