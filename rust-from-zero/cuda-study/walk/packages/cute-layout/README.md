# cute-layout · 先数逻辑坐标，再找物理位置

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs) · 212 行 · 14 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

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
