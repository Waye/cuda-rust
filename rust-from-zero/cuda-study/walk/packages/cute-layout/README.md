# cute-layout · 先数逻辑坐标，再找物理位置

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs) · 212 行 · 14 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

以两行三列、步幅为 (3, 1) 的布局为例，扁平编号 1 先拆成坐标 (1, 0)，所以物理偏移是 3。　[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L1-L17)

**接着读**　[坐标与偏移](2729-layout.rs.md) → [分配线程](2743-thread_value.rs.md) → [检查搬运](2738-cooperative.rs.md)

<details>
<summary>逐段核对原文（14 段）</summary>

假如矩阵按行连续放，为什么 flat coordinate 1 对应偏移 3？先遮住 stride，根据 shape 解出第 1 个逻辑坐标，再把 stride 放回来计算存储偏移。两个顺序恰好不同。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L1-L17)**　`(2,3):(3,1)` 左边是两行三列，右边是行步长三、列步长一。例子用 checked_call，flat 1 解成 (1,0)，再得到 3。

**[L18–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L18-L55)**　地址映射图显示同一行内有三个相邻元素。`(row,column)` 的两部分能独立变化，因此有两个 mode。shape 与 stride 各自两个数字，并没有让维数变成四。

**[L56–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L56-L71)**　对每个 mode，shape 限定合法坐标，stride 决定坐标增一时偏移改变多少。只要保留坐标，改 stride 就可以改变存储布局。

**[L72–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L72-L80)**　`((2,4),3):((1,2),8)` 把 a、b 放在一个嵌套 mode，c 单列。顶层秩为 2，叶子有 3 个。写布局组合时不能只看叶子总数。

**[L81–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L81-L97)**　flat 解包先动最左侧位置。因此前例 flat 0 到 5 的坐标依次为 (0,0)、(1,0)、(0,1)、(1,1)、(0,2)、(1,2)，偏移是 0、3、1、4、2、5。不要拿 flat 序号直接当连续内存下标。

**[L98–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L98-L112)**　`(2,4):(1,2)` 与 `8:1` 在每个 flat 输入上都给同一偏移，原生坐标接口却不一样。判断某个变形是否保真，需要先说要保留哪一套输入。

**[L113–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L113-L116)**　偏移默认没有单位。元素布局对 f32 得到偏移 3 时，对应字节差是 12。接到已经按字节编码的接口前先确认是否已换算。

**[L117–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L117-L134)**　divide 或 product 分出重复 tile，TV 决定哪些线程的哪些值拥有每一格，再组合到地址并按需 swizzle。仅核对总元素数不能防止某格重复、另一格遗漏。

**[L135–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L135-L152)**　atom 是最小协同操作的编译期描述。`CopyG2S<16>` 约定一条 16 字节事务的形状，本身没有开始搬运。更大协同复制由许多这样的操作构成。

**[L153–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L153-L170)**　前端描述和编译器求值复用同一实现，避免两份公式漂移。但共同实现也可能一起出错，因此文档还提到用独立参考对比整张映射。

**[L171–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L171-L186)**　no_std 引入 alloc。tuple、layout、parse 负责表示，algebra、composed、static_layout 负责构造和变换，predication、validation 管边界和合法性。

**[L187–193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L187-L193)**　重导出合成布局、偏移单位、坐标互转和若干专用映射。设备侧和验证器可以直接引用这些实现，不必在每个算法里重写 swizzle。

**[L194–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L194-L209)**　尾块路径另有合法源偏移和谓词规划。验证 API 分别问原子是否兼容、每线程访问是否连续、覆盖是否精确、硬件描述符能否表示。某一个问题通过不能保证其他条件。

**[L210–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs#L210-L212)**　测试模块按 cfg(test) 编入，能在主机先验算形状、表示和解析。

</details>

<details>
<summary>同包文件与测试（26 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/alignment.rs](2718-alignment.rs.md)<br>cute-layout · 能保证多宽的静态访问 | 79 | 3 | 2 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs](2719-mapping.rs.md)<br>cute-layout · 组合、补集和逆各保留什么 | 505 | 19 | 10 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mod.rs](2720-mod.rs.md)<br>cute-layout · 布局代数的公共接口 | 150 | 7 | 3 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/alignment.rs](2721-alignment.rs.md)<br>cute-layout · 只改一根步长的影响 | 30 | 2 | 2 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs](2722-mapping.rs.md)<br>cute-layout · 如何测试一段布局代数 | 222 | 9 | 8 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mod.rs](2723-mod.rs.md)<br>cute-layout · 让定义式可穷举的公共样本 | 41 | 3 | 2 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/thread_value.rs](2724-thread_value.rs.md)<br>cute-layout · 确认六个线程各拿四项 | 27 | 2 | 1 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs](2725-tiling.rs.md)<br>cute-layout · 校验切块前后的地址守恒 | 116 | 6 | 4 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs](2726-thread_value.rs.md)<br>cute-layout · 线程编号怎样变成一个查表入口 | 79 | 4 | 1 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs](2727-tiling.rs.md)<br>cute-layout · 分块和重复为何用同一套运算 | 394 | 13 | 9 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs](2728-composed.rs.md)<br>cute-layout · 为什么先加固定偏移，再做地址重排 | 594 | 16 | 30 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs](2729-layout.rs.md)<br>cute-layout · 从逻辑编号到实际存储位置 | 957 | 28 | 39 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs](2731-markers.rs.md)<br>cute-layout · 让编译器从类型参数读到布局 | 175 | 7 | 1 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs](2732-parse.rs.md)<br>cute-layout · 布局文本为什么保留嵌套括号 | 116 | 4 | 6 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs](2733-predication.rs.md)<br>cute-layout · 边缘线程怎样安全地搬半个向量 | 475 | 14 | 9 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs](2734-static_layout.rs.md)<br>cute-layout · 如何在不分配内存时计算偏移 | 221 | 9 | 13 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs](2735-swizzle.rs.md)<br>cute-layout · 位重排能保留多大的连续块 | 422 | 11 | 19 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs](2736-tests.rs.md)<br>cute-layout · 如何用枚举检验布局接口的一致性 | 183 | 5 | 11 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs](2737-tuple.rs.md)<br>cute-layout · 形状、坐标、步长为什么共用一种树 | 126 | 4 | 6 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs](2738-cooperative.rs.md)<br>cute-layout · 一次全局到共享复制要证明哪些事 | 490 | 18 | 8 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs](2739-error.rs.md)<br>cute-layout · 让一次失败可以还原成一个反例 | 266 | 7 | 1 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/ldmatrix.rs](2740-ldmatrix.rs.md)<br>cute-layout · ldmatrix 为什么按八列一段检查 | 88 | 4 | 1 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/mod.rs](2741-mod.rs.md)<br>cute-layout · 编译器能验证复制协议的哪些部分 | 86 | 5 | 0 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs](2742-tests.rs.md)<br>cute-layout · 哪些看似正确的布局仍应拒绝 | 331 | 10 | 18 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs](2743-thread_value.rs.md)<br>cute-layout · 从覆盖所有格子到每个字节都能搬 | 366 | 12 | 8 |
| [cuda-oxide/cute-rs-preview/cute-layout/src/validation/tma.rs](2744-tma.rs.md)<br>cute-layout · TMA 能描述的布局与基址相位 | 136 | 5 | 2 |

</details>
