# cute-layout · 分块和重复为何用同一套运算

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs) · 394 行 · 13 段 · 9 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

分块先区分块内位置与块号。前者由小布局给出，后者用补布局选择，再一起映回原来的存储位置。　[L1–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L1-L50)

<details>
<summary>逐段核对原文（13 段）</summary>

切块是在原布局中给格子重新命名，重复是把一份小布局按另一份布局放置。二者都需要找出剩余坐标能提供哪些偏移，所以共同依赖 complement 和 composition。

## 按源码顺序

**[L1–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L1-L50)**　`logical_divide` 用 b 描述块内走法，用 complement(b, a.size()) 选择第几块，再交给 a 计算位置。6 格按 4 格分会得到两个完整块，尾端额外两格需屏蔽。

**[L51–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L51-L92)**　zipped_divide 把每一轴的块内位置集合起来，再把每一轴的块号集合起来。4×6 按 2×3 分，(3,5) 成为 ((1,2),(1,1))，偏移仍为 23。

**[L93–129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L93-L129)**　这里的切块参数是一组长度，每个轴使用连续的块内步长。先查秩，循环做 logical_divide，要求各轴都产出块内和块号两部分，最后重新分组。

**[L130–164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L130-L164)**　logical_product 需要放置多少份由 b 的走法决定。以 a.size() × b.cosize() 为补集目标，先算重复偏移，再和 a 并排放入两组坐标。b 的步幅也能给副本留空。

**[L165–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L165-L179)**　pad_to_rank 在右侧补 1:0，增加轴数但不产生新偏移。后面的两张图就能逐轴配对。

**[L180–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L180-L209)**　zipped_product 对齐阶数，做逻辑乘积。单轴时把整个重复部分保留成一个轴，内部即使多分量也不会被误拆。多轴才按各自顶层重新分组。

**[L210–227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L210-L227)**　结构不匹配报错。根据 block_first 把块内轴放在前面或后面，再对每一对 coalesce，避免额外的索引层级。

**[L228–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L228-L253)**　blocked_product 把块内坐标放前。例中 2 格重复 3 次，顺序 0、1、2、3、4、5。多轴时这个先后关系只保证在各轴配对内部成立。

**[L254–278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L254-L278)**　raked_product 把重复坐标放前，同一例子得到 0、2、4、1、3、5。[TV 构造](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79) 正需要在取逆前写出这个交错编号。

**[L279–311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L279-L311)**　tile_to_shape 有意保留每轴的 atom 与重复两个层级，方便后续读取内部重排和外层网格。检查秩一致，目标尺寸必须为每轴 atom 大小的正倍数。

**[L312–342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L312-L342)**　按 order 指出的快慢顺序累乘重复次数得到步长，拒绝越界、重复与乘法溢出。用 logical_product 构造两组，再逐轴打包，这里省去 coalesce。

**[L343–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L343-L366)**　sm100_smem_layout 针对 FP16 的特定约定。MN 模式以行为连续轴，K 模式以列为连续轴。连续尺度允许 32 或正 64 倍数，另一轴要求正 8 倍数。

**[L367–394](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L367-L394)**　取跨度最多 64。两种模式分别采用列主序与行主序的小块，重复顺序也对换。铺好后组合元素单位 S〈2 或 3,3,3〉，具体位数取决于跨度。主机测试见 [两条求址路径互验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L52-L88)。

</details>

<details>
<summary>按函数名查定义（9 项）</summary>

## 直接查定义

[`logical_divide` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L46-L49) · [`zipped_divide` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L102-L128) · [`logical_product` L159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L159-L163) · [`pad_to_rank` L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L169-L178) · [`zipped_product` L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L196-L226) · [`blocked_product` L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L250-L252) · [`raked_product` L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L275-L277) · [`tile_to_shape` L289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L289-L341) · [`sm100_smem_layout` L351](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L351-L394)

</details>
