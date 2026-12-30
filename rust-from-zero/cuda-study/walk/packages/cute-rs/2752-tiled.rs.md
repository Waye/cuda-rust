# cute-rs · 零字节计划怎样选出每个线程的任务

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs) · 412 行 · 14 段 · 16 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

类型记录整块怎样分工，运行时再用线程号选出当前任务。计划本身不必保存每个线程的地址表。　[L1–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L1-L44)

<details>
<summary>逐段核对原文（14 段）</summary>

从接口一直跟到指令，要跨越三道边界。这里把静态布局附着在类型上，[copy_g2s](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L442-L483) 固定设备编译器入口，[导入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L418) 才把动态参数拆开。把第一个结构体的大小拿来估算第三层的指令数会产生误解。

## 按源码顺序

**[L1–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L1-L44)**　图中四个对象分别表示源、目的地、全块分工和个人任务。源端用 Element 表示逻辑编码，T 表示物理存储，一个 16 位容器可装四个 4 位值。Role 可区分 A 与 B。

**[L45–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L45-L76)**　GlobalCopyTensor 实际保存 GmemMatrix。from_matrix 附上 PhantomData，内部 from_carrier 转调它。carrier 只借出底层载体，交给下层的函数不再需要角色名。

**[L77–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L77-L120)**　SharedTensor 与源端有相同的逻辑元素、存储、角色参数，额外携带共享布局。from_raw_parts 复用既有存储，unsafe 约定基址、容量、布局和同步。carrier 与 carrier_mut 供读写路径分别借用。

**[L121–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L121-L145)**　shared_tensor_overlay 特意保留不内联的编译入口。外层便利函数内联后，导入器依然能从 [返回的 SharedTensor 类型和两个实参](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs#L502-L557) 建立有共同来源的覆盖视图。

**[L146–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L146-L176)**　TiledCopy 用 PhantomData 记录 Atom、线程布局、值布局与源块布局。目的布局取自目的张量，因此同一逻辑分工能在调用点和不同目标组合。new 不构建运行时任务表。

**[L177–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L177-L203)**　get_slice 将 tidx 原样放入 ThrCopy。Default 回到 new。这里没有检验参加线程的实际数量，也不会自动取得硬件线程号。

**[L204–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L204-L235)**　ThrCopy 有一个 u32 字段，保留原四个泛型。tile_coord 选整块，thread_idx 选块内工作。两个选择独立，不能把线程号当成块号。

**[L236–265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L236-L265)**　copy 的同一组 Element、T、Role 同时出现在两端参数中，防止有不同标签的 A、B 互换。解开两侧 carrier 后，用具体的 SharedLayout 和自身线程号转交设备入口。

**[L266–290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L266-L290)**　copy_g2s 是直接接收 GmemMatrix 与 SmemTile 的形式。两条路最后都调用同一个底层函数，后者签名没有 Element、Role 校验。

**[L291–317](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L291-L317)**　copy_r2s 处理结果片段到共享区。ROW 只能取 0 或 1，lane 由 tidx 对 32 取余。用 FragmentC 的行列映射选位置，取两项 f32 转成一组 f16x2。

**[L318–354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L318-L354)**　copy_s2g 只在特定 16 B 复制类型上可用。静态要求线程列数乘 8 等于元素列数，布局的列步长为 1，重排不能拆开连续八个 f16。

**[L355–375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L355-L375)**　从 tid 拆出行列，超出总行数就不写。合法行读写一个 u128。对齐、额外列偏移、真实输出长度和不同线程不重叠仍靠调用者。

**[L376–404](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L376-L404)**　测试核对四种运行时大小。计划为零，线程任务与 u32 等大，两个类型化张量与各自底层视图等大。它只能说明这些值的表示成本。

**[L405–412](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L405-L412)**　第二个测试分别取 0 和 127，确认选择器不改线程编号。不能由此推断编号在任意计划下均合法。

</details>

<details>
<summary>按函数名查定义（16 项）</summary>

## 直接查定义

[`GlobalCopyTensor<Element, T, LD, Role>::from_matrix` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L56-L61) · [`GlobalCopyTensor<Element, T, LD, Role>::from_carrier` L66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L66-L68) · [`GlobalCopyTensor<Element, T, LD, Role>::carrier` L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L72-L74) · [`SharedTensor<Element, T, Layout, Role>::from_raw_parts` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L104-L106) · [`SharedTensor<Element, T, Layout, Role>::carrier` L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L110-L112) · [`SharedTensor<Element, T, Layout, Role>::carrier_mut` L116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L116-L118) · [`__compiler::shared_tensor_overlay` L131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L131-L143) · [`TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::new` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175) · [`TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::get_slice` L184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L184-L192) · [`Default for TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::default` L199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L199-L201) · [`ThrCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::copy` L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L264) · [`ThrCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::copy_g2s` L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L275-L289) · [`ThrCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::copy_r2s` L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L301-L315) · [`ThrCopy< CopyUniversal<16>, Layout<(C<THR_R>, C<THR_C>), (C<THR_C>, C<1>)>, Layout<(C<1>, C<8>), (C<8>, C<1>)>, RowMajor<TILE_R, …::copy_s2g` L339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L339-L373) · [`tests::tiled_copy_is_static_and_typed_views_preserve_carrier_size` L384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L384-L403) · [`tests::get_slice_records_the_thread_index` L407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L407-L411)

</details>
