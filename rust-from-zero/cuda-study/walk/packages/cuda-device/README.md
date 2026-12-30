# cuda-device · 线程能用的语言和主机看见的契约

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs) · 103 行 · 8 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

设备端用索引和视图表达线程能写哪里。主机启动时必须满足对应的网格、维度与步幅约束。　[L98–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L98-L103)

**接着读**　[线程编号](278-thread.rs.md) → [独占写](223-disjoint.rs.md)

## 优化专题

[07 · 异步累加器](../../../map/optimization.md#step-07)　[划时间段](284-wgmma.rs.md)

[08 · 合并原子加](../../../map/optimization.md#step-08)　[读接口](211-atomic.rs.md)

## 决策实验

[09 · 访存顺序](../../../map/decisions.md#step-09)　[计算地址跨度](209-access.rs.md) → [验证向量视图](281-vector.rs.md)

[10 · 共享内存](../../../map/decisions.md#step-10)　[推算冲突](276-swizzle.rs.md) → [读懂描述符](277-tcgen05.rs.md)

[20 · 片段顺序](../../../map/decisions.md#step-20)　[对照底层接口](285-wmma.rs.md)

<details>
<summary>文件与研读范围（5 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [access.rs](209-access.rs.md) | 选读 129 / 609 行 | 5 | 28 |
| [vector.rs](281-vector.rs.md) | 选读 54 / 510 行 | 3 | 13 |
| [swizzle.rs](276-swizzle.rs.md) | 选读 81 / 316 行 | 4 | 15 |
| [tcgen05.rs](277-tcgen05.rs.md) | 选读 78 / 1,758 行 | 4 | 70 |
| [wmma.rs](285-wmma.rs.md) | 选读 53 / 491 行 | 3 | 17 |

</details>

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [wgmma.rs](284-wgmma.rs.md) | 选读 41 / 404 行 | 2 | 9 |
| [atomic.rs](211-atomic.rs.md) | 选读 28 / 633 行 | 2 | 0 |

</details>

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L1-L12)**　`no_std` 配合原生 f16 特性。`extern crate self as cuda_device` 让宏在包内和用户包都能按同一绝对名展开。少一套路径分支，也少一类只在本包测试时通过的错误。

**[L13–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L13-L20)**　重导 DeviceRepr 与内核、设备函数、收敛性、内存副作用、发射约束、Tile 导出等宏。把注解写在设备代码上，读取注解的却可能是编译器或主机生成器。

**[L21–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L21-L33)**　access、异步搬运、原子、屏障、集群、协作组、常量和转换是不同原语。举例，指定传输如何发起和指定消费者何时可以读数据分属不同操作。

**[L34–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L34-L61)**　SIMD、分离写区域、数值、fence、网格、跟踪、fragment、共享存储、TMEM、TMA、线程与 warp 等并列。这里是功能目录，不能从模块可导入推断当前 GPU 能执行其中每条指令。

**[L62–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L62-L81)**　普通 barrier、token 和托管 barrier 放一起，分别导出用途与状态标记。Uninit、Ready、Invalidated 表示生命周期，MMA、TMA 表示协议种类。读调用点要分别辨认两个维度。

**[L82–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L82-L88)**　ConstantMemory、向量、DisjointSlice、fence、静态与动态共享数组对用户开放。隐藏的 DisjointSlice 发射契约类型供生成代码跨包命名，隐藏文档仍需保持符号一致。

**[L89–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L89-L97)**　TMEM 也导出未初始化、就绪、已释放等状态和守卫，另有线程函数、TMA 描述符和 Uniform 的隐藏契约。类型可以限制允许的操作次序，不能替代运行时的跨线程同步。

**[L98–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L98-L103)**　将行列、矩阵、静态及动态切片、线程步进、范围内索引等视图提升到根。选视图时先明确谁拥有写权限、形状何时已知、索引在哪个坐标系中成立。

</details>

<details>
<summary>同包文件与测试（2 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-device/src/disjoint.rs](223-disjoint.rs.md)<br>cuda-device · 每次创建独占引用前需要哪些事实 | 760 | 23 | 17 |
| [cuda-oxide/crates/cuda-device/src/thread.rs](278-thread.rs.md)<br>cuda-device · 从硬件坐标生成有作用域的写入凭据 | 1641 | 44 | 65 |

</details>
