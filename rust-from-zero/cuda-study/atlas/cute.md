# CuTe 预览版精读 · 一段 Rust 怎样变成有布局约束的矩阵指令

从 `cuda-oxide/cute-rs-preview` 进入。最值得追踪的对象是**同一批数据在不同阶段的坐标**。内核作者关心矩阵中的行列，线程要知道自己拿哪几个值，搬运引擎要知道字节落在哪里，矩阵指令还要求这些值出现在指定的寄存器里。CuTe 让这些关系可以由类型携带，再交给编译器检验。

本章依据提交 `b6464743` 静态阅读，手算结果用于核对源码，未构建或执行 GPU 程序。标为“设计推断”的段落给出作者动机的一种解释。这里讨论 CUDA Oxide 里的 CuTe 预览版，编译期经 CUTLASS 生成设备二进制。另一个工作区 `cutile-rs` 的 Tile IR JIT 有自己的编译器与运行时。

## 1　先手算六个位置

[Layout::call 与 checked_call](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L676-L705)给出布局 `(2,3):(3,1)`。前一对数表示两行三列，后一对表示行号加一前进三个元素，列号加一前进一个元素。先把扁平编号按 [idx2crd](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L79-L101) 的规则拆开，最左边的维度先变化。再按 [crd2idx](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77) 求实际偏移。

| 逻辑编号 | 坐标（行，列） | 存储偏移 | 换成步长 (1,2) 后 |
|---|---|---|---|
| 0 | (0,0) | 0 | 0 |
| 1 | (1,0) | 3 | 1 |
| 2 | (0,1) | 1 | 2 |
| 3 | (1,1) | 4 | 3 |
| 4 | (0,2) | 2 | 4 |
| 5 | (1,2) | 5 | 5 |

扁平编号 4 对应偏移 2，改步长以后对应偏移 4。两种布局访问同样六个位置，访问顺序不同。再把布局改成 `4:2`，有效位置是 0、2、4、6，逻辑大小 [size](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L654-L673) 为 4，覆盖的存储跨度 [cosize](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L767-L781) 为 7。分配空间时还要确认偏移单位是元素还是字节。

三个代数操作解释了后续代码的用意。

- [composition](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L121-L149) 表示先走内层映射，再走外层映射。线程到单元、单元到内存两步可以合成。
- [coalesce](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L59-L88) 合并变化规律相同的轴。`(2,4):(3,6)` 可以简写为 `8:3`，合并后依然每隔三个元素才取一个，不能据此使用连续向量加载。
- [zipped_divide](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L87-L112) 把坐标重新分组为“块内位置”和“选择哪块”。末块可能带着多余的逻辑位置，执行读取前仍需处理边界。

## 2　线程拥有哪个值，与它能否整组搬走这个值

[make_layout_tv](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L17-L79)给了一个 6 线程、每线程 4 个值的示例。线程呈 2×3 排列，每人的值呈 2×2 排列，合成一个 4×6 的块。线程 4 位于第二排中间，负责行 2、3 与列 2、3 的交叉区域。其局部值 3 落在坐标 (3,3)。按行号先变的扁平编号计算，得到 `3 + 4 × 3 = 15`。若这块数据实际按行优先连续存放，物理偏移则是 `3 × 6 + 3 = 21`。**归属编号 15 和物理偏移 21 同时成立。**

代码先用 [raked_product](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L254-L277) 组合出从块内单元查找所有者的方向，再用 [right_inverse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L395-L416) 和 `with_shape` 反过来，从线程与局部值查询单元。构造完仍有两道独立的验证。

| 检查对象 | 为什么需要 | 反例 |
|---|---|---|
| [每个位置恰有一个所有者](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L71-L149) | 只核对总数，发现不了一个位置重复、另一个位置没人负责。 | 两个线程分别领到 {0,1} 和 {1,3}。 |
| [传输单元的连续性与起始对齐](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L243-L286) | 即使各自独占，每次复制也要满足硬件访问形式。 | 交错分成 {0,2} 和 {1,3}，覆盖正确，却不能用一次连续 8 字节读取各自的两个 f32。 |

`Atom` 在这里描述一次基础操作对参与者及数据的要求。[TiledCopy::new 和 get_slice](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L161-L193)把复制原子、线程布局、每线程值布局和块布局放进零大小计划，再选择当前线程的任务。[ThrCopy::copy](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L226-L264)列出的安全前提仍包括全员参与、行距、地址对齐和等待复制完成。

**设计推断**　用同一套布局代数表达分配和访存，便于分别定位“分错值”和“传输方式不可行”。如果先把两类关系都折叠成内核中的指针算式，编译器要想恢复这些约束就困难得多。

## 3　小内核，1003 个数为什么只请求 251 份工作？

先看 [elementwise_cute 的 add_f32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L29-L65)。每线程处理 4 个 f32，即 16 字节。`a` 用 `local_tile`，`b` 用 `zipped_divide` 再 `slice`。在 [Rust 实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L976-L1000) 与 [MIR 导入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/tensor/emit.rs#L560-L614) 中都能看到同一分解。取得视图时还没发生数据读取。

[主机](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L127-L154)先算 `ceil(1003/4) = 251`，再交给 [LaunchConfig](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L36-L51) 按 256 线程一块配置。于是编号 0 到 249 的线程处理完整块。线程 250 从下标 1000 开始，只写 1000、1001、1002。线程 251 到 255 的起点已经超出范围，标量循环执行零次。

请特别注意 `if t_a.is_full()`。它只回答 a 的长度是否足够。[整块读取](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1029-L1042)还要求地址对齐，b 与 c 也必须覆盖对应区域。示例通过相同长度的主机分配提供这些条件。对照 [add_f32_safe](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/elementwise_cute/src/main.rs#L92-L110)，它逐项核对 a、b，再交由 [write_disjoint_tile](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1120-L1156)处理输出。若 b 短一项，后者会给缺项填零，调用者仍须决定这是否符合业务定义。

另一个容易混淆的词是 [local_partition](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/partition.rs#L401-L419)。把 10 个数轮流分给 3 个线程，线程 0 得到 0、3、6、9，线程 1 得到 1、4、7，线程 2 得到 2、5、8。上面的 `local_tile::<4>` 选的是一段连续元素。读到“分块”时，先列出一个线程实际收到的下标。

## 4　大内核，三槽流水怎样支撑一次矩阵乘法？

转到 [blockscale_gemm_cute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L74-L125)。这是一个带分组缩放的 MXFP4 矩阵乘法。M 和 N 都为 2048，K 为 1024。每个逻辑块产生 128×128 个输出，共有 16×16 个工作块。CTA 是一起协作的 CUDA 线程块，样例中每个 CTA 有 288 个线程，分为 9 个各 32 线程的 warp。

先读 [pack_mxf4_view](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L441-L456)。它把连续四个四位编码装进一个 16 位容器，`f16::from_bits` 保存这些位。这里的 f16 是运输载体，参与计算的逻辑数值仍是 FP4。主机把 B 按 N×K 存放，使 A、B 的 K 方向都连续。于是同一组输入数据可以有两种一致的视图。

| 使用者 | 单个操作数在一个阶段的视图 | 容量 |
|---|---|---|
| TMA 异步搬运引擎 | 128 行 × 64 个 u8 | 8192 字节 |
| 矩阵片段读取 | 128 行 × 32 个 16 位载体 | 8192 字节 |
| 参与乘法的逻辑值 | 128 行 × 128 个 FP4 | 8192 字节 |

容量相等还不够。对照[类型声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L97-L110)，字节视图和载体视图分别用 `Swizzle<2,4,3>` 与 `Swizzle<2,3,3>`。偏移单位相差一倍，变换要对应到同一物理位置。[Swizzle::apply](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L223-L242)接收块内相对偏移，把绝对基址提前混进去会改变参与重排的地址位。

### 数据从全局内存到累加器

1. [生产者](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L313-L383)是 warp 8 的 lane 0。它等待当前槽空闲，登记本轮预期字节数，发出 A、B 和两组缩放因子的四次 TMA 复制。每组缩放占 256 个 u16。总数为 `2 × 8192 + 2 × 512 = 17408` 字节。
2. [消费者](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L210-L277)是 warp 0 至 7。等待数据就绪后，从同一槽读取 A、B 与缩放因子。每阶段 K128 拆成两次 K64，分别选对应的缩放片段。全部读完后，[每个消费 warp 由 lane 0 释放一次](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L326-L352)，合计八次。
3. [Mxf4AccumulatorTile2x8::gemm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L231-L263)让两份 A 片段与八份 B 片段配对。B 先保留为[惰性视图](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L60-L81)。[导出器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs#L912-L955)每次取一对 B 片段，四对展开为 16 个 16×8×64 的 MMA 操作。每个 warp 对应 2048 个输出位置，八个 warp 的总量正好是 128×128。这个乘积是数量核对，仍需验证空间映射。
4. [尾部写回](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L279-L312)先等上一轮 TMA 结束对共享区的读取，再让计算 warp 写入新的结果。发布写入后，线程 0 将左右两个 128×64 半块提交给 TMA。最后退出时还要排空未完成的传输。

### 为什么进入下一个输出块时不能把全部状态清零？

[持久化调度器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L159-L236)允许同一个 CTA 以物理网格宽度为步长继续处理别的输出块。假设有 170 个工作者和 256 个工作块，CTA 0 处理 0 和 170，CTA 85 处理 85 和 255，CTA 86 只有一份工作。[覆盖测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L510-L538)枚举了这个场景。

每块输出需要走 8 个 K 阶段，物理环却只有 3 个槽。[管线测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L580-L598)给出了初始相位和回绕规则。把消费者的连续状态写下来。

| 阶段 | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 下个输出块的 0 |
|---|---|---|---|---|---|---|---|---|---|
| 槽号 | 0 | 1 | 2 | 0 | 1 | 2 | 0 | 1 | 2 |
| 相位 | 0 | 0 | 0 | 1 | 1 | 1 | 0 | 0 | 0 |

因此，下一块输出的 K 坐标从 0 开始，累加器也要清零，消费者却应等槽 2。若把游标放到外层工作循环内部重新创建，可能等错屏障并卡住。源码在[循环入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L218-L233)明确说明了这个动机。

**设计推断**　三槽为隐藏搬运延迟提供余地，也占用共享内存。[静态断言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L147-L167)给出输入区 52224 字节，六个屏障再占 48 字节，对齐后输出区从 53248 字节起，最终每 CTA 使用 86016 字节。增加一个槽还要考虑每个多处理器能驻留多少 CTA，不能从槽数单独推断性能。

## 5　沿着一次 gemm 追到编译器

| 环节 | 实际函数 | 保留下来的约束 |
|---|---|---|
| 内核入口 | [cutlass-primitives](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L6-L37) | 提供入口属性和指令级基础设施。样例的[启动约定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L175-L192)还写明线程数、共享内存与对齐要求。 |
| 识别 Rust 定义 | [canonical_def_path](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L123-L161) | 读取实际定义路径，公开别名不会改变身份。移动定义即使保留重导出，也要复查导入器。 |
| MIR 转为 CuTe 操作 | [emit_tiled_gemm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs#L1081-L1122)与[构造操作](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs#L1189-L1216) | 解码累加器、MMA 计划、B 视图和缩放片段，创建 `CuteTiledGemmOp`，再写回累加器。 |
| 检查整个模块 | [verify_cute_semantics](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L318-L344) | 先逐操作检查，再跟踪管线、搬运、视图与矩阵片段之间的关系。 |
| 转成目标 MLIR | [translate_module](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L166-L204)与[emit_mxf4_mma](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs#L1149-L1205) | 校验目标，选择登记过的翻译规则，发出 `cute_nvgpu.arch.mma.SM120.block_scaled` 并编码形状与格式。 |
| 生成设备镜像 | [选择配置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1038-L1083)与[compile_to_cubin](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L155-L232) | 固定版 CUTLASS 编译器返回主机目标文件。提取 `kernels_binary`，核对目标和参数约定后才发布 cubin。 |

### 三个能检验理解的反例

- **把 8 字节屏障接到 16 字节传输。** [负例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L906-L958)要求报告两边的数字。验证器沿着[完成屏障的使用链](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L126-L165)累计实际静态字节数，并在[生命周期检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L488-L500)中比较。
- **把同类型的两个视图拆开重组。** 基址取自甲，容量取自乙。两个字段单看类型都合规，[require_smem_overlay_pair](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L144-L174)却会检查它们是否源于同一次构造。这说明为什么在类型检查后仍需检查操作图。
- **直接调用单个 `Mxf4TiledMma::gemm`。** [函数体](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L314-L347)只是一个编译器占位入口。提交 `fdf234add` 记录了过去可能被内联为陷阱指令的问题。现在[导入器明确拒绝直接调用](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L518-L531)，要求使用上文的累加器级接口。

## 6　这个版本的三条边界

**架构范围。** [预览 README](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/README.md#L1-L8)仍列四种目标，提交 `e5b567a1b` 已扩展[导出配置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L134-L144)，实际接受 `sm_100a`、`sm_103a`、`sm_107a`、`sm_120a`、`sm_121a`。某个示例还有额外条件，例如本文的 [MXFP4 样例先检查设备](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L487-L499)。

**工具链范围。** [安装规格](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L102)只列 Linux x86_64 与 aarch64。[后端版本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L19-L29)锁定为 CUTLASS 4.8.1。Windows 本机能够读码，不代表这套编译器已有可用安装包。当前路径还[拒绝部分编译选项](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L845-L873)，包括禁止融合乘加和设备调试信息。

**证明范围。** 类型能排除部分角色混用，操作图能识别错误来源和控制流顺序。实际地址是否对齐、所有 lane 是否参与、描述符是否有效，仍有运行期责任。判断一次修改是否可靠，至少分开看布局覆盖测试、编译器负例、导出 MLIR 与 GPU 数值。计时应放在确认目标硬件和正确性之后。

---

[对照本章的 100 条源码批注](../annotations/cute.md) · [全部章节](README.md)
