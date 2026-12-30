# cute-layout · 从逻辑编号到实际存储位置

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs) · 957 行 · 28 段 · 39 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

形状决定怎样把编号拆成坐标，步幅决定坐标落到哪里。逻辑上相邻的两个编号不一定对应相邻的物理地址。　[L1–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L1-L46)

<details>
<summary>逐段核对原文（28 段）</summary>

在 2×3 行主序布局里试一个数 1。若它表示扁平逻辑编号，先拆成 (1,0)，再算出偏移 3。若它表示行主序物理位置，解码就会得到 (0,1)。这个区别贯穿 TV、复制与分块。后面还有同名 Layout，一个是私有的封闭标记，另一个才是带 shape 和 stride 的结构。

## 按源码顺序

**[L1–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L1-L46)**　crd2idx 的文首例子把两件事分开，按形状拆解输入坐标，再按步长决定输出偏移。所有运算假设调用者已保证结构、边界和数值范围。

**[L47–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L78)**　整数配整数直接乘。三棵元组树同时递归时按对应位置乘加。若坐标是单个整数、形状是元组，就从最左轴开始取余和除法，末轴保留整个商。错误结构会 panic，debug_assert 不能代替正式边界检查。

**[L79–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L79-L102)**　`idx2crd` 沿形状递归拆扁平编号，保留嵌套，完全没有读取步长。能还原的是逻辑坐标。在稀疏或重叠布局里，任意地址未必有唯一的逻辑原像。

**[L103–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L103-L132)**　两个无分配二维解码器分别按列主序和行主序展开。轴长为零时返回 (0,0)，没有在这里建立一个可读写的有效位置。

**[L133–156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L133-L156)**　`idx2crd_grouped_2d` 编译时拒绝 GROUP_M 为零。先找分组起点，再用实际剩余的 M 重新拆组内编号。末组若不满，继续用完整组宽会产生越界坐标。调用者还要提供合法 tile 序号。

**[L157–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L157-L192)**　二维、三维列主序让第一根轴连续，返回 u32。两种行主序版本让最后一根轴连续，使用 usize。这几条直接乘加的函数适合已验证的小布局。

**[L193–217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L193-L217)**　`sm100_smem_crd2idx_with_extents` 按连续方向在行列间切换，选择 32 或 64 个 FP16 的跨度，求跨度编号、块内位置、普通偏移，再应用位重排。此版形状为实参。

**[L218–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L218-L249)**　const 泛型版在求值时核对连续轴是 32 或 64 的正倍数、外轴为 8 的正倍数。用 Swizzle 产生掩码再复用同样的寻址顺序。没有按单个坐标做边界检查。

**[L250–281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L250-L281)**　`sm1xx_scale_atom_word_offset` 把 128 行切成四组 32 行，组合组内行和组号得到字偏移。sm1xx_block_scale_crd2idx 再按批次、行块和 K 块选 512 字节的 atom，最后取字内字节。

**[L282–311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L282-L311)**　`sm100_noswizzle_burst_u64_crd2idx` 在 K 为 512 的表示里分解 32 组。区分 burst、K64 步、半步和 16 字节内的字。结果单位为 u64，不宜直接混进上一段按字节返回的接口。

**[L312–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L312-L341)**　私有 sealed_smem::Layout 限定可实现者。SmemLayout 提供形状、连续方向、跨度、重排位数、字节数与元素偏移。使用者通过关联常量取得硬件布局要求。

**[L342–394](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L342-L394)**　SharedLayout 用 const 参数表示尺寸和主方向。VALID 检查静态形状，BYTES 与 crd2idx 显式求值 VALID。后者委托上面的静态函数。实现 trait 时也转发同一组常量。

**[L395–422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L395-L422)**　RowMajor 与 Swizzle 组合的零偏移类型走 K 连续分支。编译期取得跨度与掩码，以列拆分，再用行号决定跨度内部地址。

**[L423–470](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L423-L470)**　对该组合实现封闭 trait 与 SmemLayout。数值必须能转为正 u32。列为 32 时要求两位重排，否则列为 64 的倍数并要求三位。这里记录的是 FP16 的字节占用。

**[L471–498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L471-L498)**　ColMajor 版本让行连续，按行拆跨度，列成为外部坐标。套用前一版本的同一组行列会改变结果。

**[L499–546](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L499-L546)**　编译期检查相应地改为列能被 8 整除、行符合连续宽度。关联常量暴露 MN_MAJOR 为 true。两个组合类型的约束针对这套 SM100 表示，不要推广到所有 CuTe 布局。

**[L547–583](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L547-L583)**　`checked_crd2idx` 对叶子验证非负且小于轴长，乘法有溢出检查。元组比长度后递归受检相加。扁平输入先核总范围，再对各段解码。

**[L584–593](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L584-L593)**　`checked_tuple_size` 要求每片叶子正且乘积可表示。注释提到拒绝空形状，但空 Vec 沿 try_fold 的起始值实际上会给 Some(1)。本机另测手构空树的 rank 为 0、扁平零映到 Some(0)。文本解析器直接拒绝空括号。

**[L594–627](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L594-L627)**　公开的 Layout 值里有两棵 IntTuple 树。数的层次决定模式分组，步长决定改变该坐标一步后地址怎样改变。布局本身没有元素字节数。

**[L628–675](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L628-L675)**　new 只断言树同构。size 直接相乘，checked_size 走受检版本。步长在这两项里都不出现，逻辑大小不能直接拿来给任意布局分配空间。

**[L676–723](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L676-L723)**　call 和 checked_call 分别调用 L47 与 L551。对于静态推导过的中间值和编译器外部文本，能信任的前提不同。contiguous(n) 只构造 n:1，没有先验 n 的正负。

**[L724–755](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L724-L755)**　`is_identity_map` 遍历所有扁平编号，每个编号的偏移恰好为本身才返回 true。能取到完整的连续区间仍可能是排列，不一定通过此项。开销随格子数增长。

**[L756–782](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L756-L782)**　`cosize` 在非负步长下用最后的扁平编号求最大可达位置，再加一。4:2 有 4 个逻辑格子，占下标 0、2、4、6，因此至少要有 7 个可寻址位置。负步长还需看最小值。

**[L783–827](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L783-L827)**　col_major_with 展平形状树，正向累计步长后按原树重组。init 可以是 4 等间距，只有 1 才是单位间距。col_major 是其快捷入口。

**[L828–852](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L828-L852)**　row_major_with 反向累计，再按原树组装。row_major 使用初始步长 1。这里改变物理偏移的排列，并不改变通用扁平编号的拆分规则。

**[L853–885](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L853-L885)**　`modes` 只拆一层。配对复制每个子树的 shape 和 stride，叶子就返回只含自身的列表。嵌套的分块没有被展平。

**[L886–931](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L886-L931)**　get 只构造请求的那个模式。按索引越界会 panic。rank 数顶层模式数。二者配合能避免为了访问一个模式而构造整个向量。

**[L932–957](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L932-L957)**　`from_modes` 多个布局组成一层。空输入特意构成 1:0，单个输入不再套括号。它不会构造前面提到的空 Vec 边界。

</details>

<details>
<summary>按函数名查定义（39 项）</summary>

## 直接查定义

[`crd2idx` L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77) · [`idx2crd` L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L86-L101) · [`idx2crd_col_major_2d` L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L110-L116) · [`idx2crd_row_major_2d` L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L125-L131) · [`idx2crd_grouped_2d` L141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L141-L155) · [`crd2idx_col_major_2d` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L162-L164) · [`crd2idx_col_major_3d` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L171-L173) · [`crd2idx_row_major_2d` L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L180-L182) · [`crd2idx_row_major_3d` L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L189-L191) · [`sm100_smem_crd2idx_with_extents` L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L197-L216) · [`sm100_smem_crd2idx` L225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L225-L248) · [`sm1xx_scale_atom_word_offset` L254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L254-L257) · [`sm1xx_block_scale_crd2idx` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L267-L280) · [`sm100_noswizzle_burst_u64_crd2idx` L295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L295-L310) · [`SmemLayout::crd2idx` L339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L339) · [`SharedLayout<R, C, MN>::crd2idx` L368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L368-L371) · [`SmemLayout for SharedLayout<R, C, MN>::crd2idx` L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L390-L392) · [`crate::markers::ComposedLayout< crate::markers::Swizzle<B, 3, 3>, 0, crate::markers::RowMajor<R, C>, >::crd2idx` L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L406-L420) · [`SmemLayout for crate::markers::ComposedLayout< crate::markers::Swizzle<B, 3, 3>, 0, crate::markers::RowMajor<R, C>, >::crd2idx` L466](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L466-L468) · [`crate::markers::ComposedLayout< crate::markers::Swizzle<B, 3, 3>, 0, crate::markers::ColMajor<R, C>, >::crd2idx` L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L482-L496) · [`SmemLayout for crate::markers::ComposedLayout< crate::markers::Swizzle<B, 3, 3>, 0, crate::markers::ColMajor<R, C>, >::crd2idx` L542](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L542-L544) · [`checked_crd2idx` L551](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L551-L582) · [`checked_tuple_size` L585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L585-L592) · [`Layout::new` L644](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L644-L650) · [`Layout::size` L659](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L659-L661) · [`Layout::checked_size` L672](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L672-L674) · [`Layout::call` L688](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L688-L690) · [`Layout::checked_call` L703](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L703-L705) · [`Layout::contiguous` L717](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L717-L722) · [`Layout::is_identity_map` L748](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L748-L754) · [`Layout::cosize` L775](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L775-L781) · [`Layout::col_major_with` L808](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L808-L818) · [`Layout::col_major` L824](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L824-L826) · [`Layout::row_major_with` L833](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L833-L843) · [`Layout::row_major` L849](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L849-L851) · [`Layout::modes` L872](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L872-L884) · [`Layout::get` L901](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L901-L919) · [`Layout::rank` L928](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L928-L930) · [`Layout::from_modes` L944](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L944-L956)

</details>
