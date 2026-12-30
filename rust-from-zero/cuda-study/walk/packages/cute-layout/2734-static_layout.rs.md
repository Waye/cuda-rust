# cute-layout · 如何在不分配内存时计算偏移

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs) · 221 行 · 9 段 · 13 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

编号按子布局的大小递归做商和余数，得到各轴坐标。布局已经编码在类型里，求偏移无需创建动态数组。　[L91–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L91-L130)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L1-L28)**　StaticLayout 针对有界且非负步长的静态子集。SIZE 数路径上的可能坐标，MAX_OFFSET 给最大元素偏移的上界。crd2idx 算地址之前仍需调用者核对实际编号。

**[L29–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L29-L60)**　parameter 防负数和截断。checked_offset_add 和 checked_offset_mul 同时要求 usize 与 i64 能表示。静态参数不适合后续共享代数时应尽早报错。

**[L61–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L61-L74)**　`swizzled_bound` 检查重排合法性，零位原样返回。把最高可能改动的目标位以下都置一，即使中间有洞也给出一个保守上界。负位移要额外加上距离。

**[L75–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L75-L90)**　叶子要求 N 正、S 非负，最大偏移为 (N−1)S。SIZE 显式引用 MAX_OFFSET 触发验证。运行期只把编号乘步长。

**[L91–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L91-L130)**　二元组递归用子布局大小相乘、上界相加。扁平编号对左子大小取余数给左边，商给右边。RowMajor 与 ColMajor 分别用预设步长复用同一实现。

**[L131–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L131-L146)**　组合布局的 SIZE 沿用 Outer，偏移上界先加 O 再应用保守估计。实际计算则把具体结果交给 Swizzle::apply。上界可高于样本实际最大偏移。

**[L147–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L147-L179)**　`crd2idx_2d` 从 ReifySmem2D 一次读出常量。先触发上界证明，再对具体行列乘加，按符号选择重排方向。没有检查坐标是否在实际尺寸内。

**[L180–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L180-L205)**　`idx2crd_2d` 只接受规范紧凑的行或列步长。它按这两种约定拆线性编号，没有反推任意偏移与位重排。中间使用 u32，调用者不能把任意宽 usize 都当作无损输入。

**[L206–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L206-L221)**　`max_offset_2d` 先验证非负步长和偏移、正尺寸，再把行末、列末和固定偏移相加，带入相同重排上界。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`StaticLayout::crd2idx` L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L26) · [`parameter` L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L30-L33) · [`checked_offset_add` L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L36-L46) · [`checked_offset_mul` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L49-L59) · [`swizzled_bound` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L63-L73) · [`StaticLayout for Layout<C<N>, C<S>>::crd2idx` L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L85-L88) · [`StaticLayout for Layout<(A, B), (SA, SB)>::crd2idx` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L106-L110) · [`StaticLayout for RowMajor<R, K>::crd2idx` L117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L117-L119) · [`StaticLayout for ColMajor<R, K>::crd2idx` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L126-L128) · [`StaticLayout for ComposedLayout<Swizzle<B, M, S>, O, Outer>::crd2idx` L141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L141-L144) · [`crd2idx_2d` L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L157-L178) · [`idx2crd_2d` L188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L188-L204) · [`max_offset_2d` L211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/static_layout.rs#L211-L221)

</details>
