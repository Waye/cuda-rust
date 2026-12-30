<a id="f"></a>

# F　CuTe 布局

[导图总览](README.md) · [对应章节](../atlas/cute.md) · [逐段研读](../walk/README.md)

从坐标出发，依次推导元素地址、线程归属和流水线时序。这里读的是本仓库的 CuTe 预览实现。

[F1 坐标怎样变成地址？](#f1) · [F2 哪些线程搬哪些值？](#f2) · [F3 计算与搬运如何交错？](#f3)

<a id="f1"></a>

## F1　坐标怎样变成地址？

布局把逻辑坐标映到偏移。切块与组合重新组织映射，只有执行 load、store 或复制操作才真正搬数据。

按连续数组的习惯理解一切布局，会把有洞的空间分配得太小，也会把换视图误当成一次数据复制。

<a id="f11"></a>

### F11　形状解码，步长寻址

crd2idx 把各维坐标乘步长后求和。扁平编号先按最左维变化最快拆成坐标，实际地址顺序仍由步长决定。

**要留意的边界**　idx2crd 只知道形状，无法直接逆转任意物理地址。外部坐标最好先走 checked_call 检查。

**查源码**　[`crd2idx` layout.rs L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77) · [`idx2crd` layout.rs L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L86-L101) · [`Layout::call` layout.rs L688](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L688-L690) · [`Layout::checked_call` layout.rs L703](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L703-L705)

**相关记录**　[layout.rs 逐段笔记](../walk/packages/cute-layout/2729-layout.rs.md)

**类型关系**　[`IntTuple`](types.md#t3170) · [`Layout`](types.md#t3149) · [`Emitter`](types.md#t1177)

对读 [E21 从步长算可达跨度](E.md#e21)。逻辑位置转成偏移后才能判断外部存储需要多大。

<a id="f12"></a>

### F12　区分 size 与 cosize

四个位置、步长 2 对应偏移 0、2、4、6。size 是 4，非负步长下 cosize 按最大偏移加一得到 7。

**要留意的边界**　只给 4 个存储槽会漏掉最后两个地址。使用外部布局还需验证维度为正且乘积可表示。

**查源码**　[`Layout::size` layout.rs L659](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L659-L661) · [`Layout::checked_size` layout.rs L672](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L672-L674) · [`Layout::cosize` layout.rs L775](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L775-L781)

**相关记录**　[layout.rs 逐段笔记](../walk/packages/cute-layout/2729-layout.rs.md)

**类型关系**　[`SmemTile`](types.md#t3187) · [`Layout`](types.md#t3149) · [`OffsetUnit`](types.md#t3143)

对读 [E21 从步长算可达跨度](E.md#e21)。逻辑计数与物理跨度的区别同时出现在 Tensor 与 Layout。

<a id="f13"></a>

### F13　用组合串联两次映射

composition 把第二个布局的输出交给第一个。coalesce 在相邻步长关系满足时合并模式，逆布局帮助反查归属。

**要留意的边界**　可合并后的步长仍可能大于一。可求右逆也不能单独证明所有单元都被覆盖。

**查源码**　[`composition` mapping.rs L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L130-L159) · [`coalesce` mapping.rs L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L73-L88) · [`right_inverse` mapping.rs L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L402-L440) · [`left_inverse` mapping.rs L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L477-L481)

**相关记录**　[mapping.rs 逐段笔记](../walk/packages/cute-layout/2719-mapping.rs.md)

**类型关系**　[`Layout`](types.md#t3149) · [`ComposedLayout`](types.md#t3145)

对读 [E21 从步长算可达跨度](E.md#e21)。复合布局同样需要追踪实际可达偏移。

<a id="f14"></a>

### F14　分块只改变坐标层次

zipped_divide 把块内与块间坐标分别成组。local_tile 等价于先分块再固定块编号，仍是原存储上的视图。

**要留意的边界**　末块会在逻辑上补足，真实长度可能不足。完整块 load 与尾部逐项处理需要分开。

**查源码**　[`logical_divide` tiling.rs L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L46-L49) · [`zipped_divide` tiling.rs L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L102-L128) · [`Tensor<'a, T, Contiguous1D, T>::local_tile` mod.rs L983](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L983-L988) · [`Tensor<'a, T, Zipped1D<TILE>, T>::slice` mod.rs L998](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L998-L1000) · [`tests::local_tile_equals_zipped_divide_then_slice` mod.rs L1472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1472-L1503) · [`Tensor<'a, T, Tile1D<TILE>, T>::is_full` mod.rs L1015](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1015-L1017)

**相关记录**　[tiling.rs 逐段笔记](../walk/packages/cute-layout/2727-tiling.rs.md)

**类型关系**　[`IntTuple`](types.md#t3170) · [`Layout`](types.md#t3149)

对读 [C34 让尾部线程安全退出](C.md#c34)。完整块和短尾分别处理是跨模型的共同问题。

<a id="f15"></a>

### F15　重排使用相对偏移

[决策实验 10 · 共享内存转置该补一列还是换地址？](decisions.md#step-10)

[优化专题 14 · V 为什么能换个读法，省掉一次转置？](optimization.md#step-14)

Swizzle 对块内偏移做位域变换。满足源和目标位域分离时，两次作用可以撤销重排。

**要留意的边界**　先加绝对基址会引入基址位。把元素偏移与字节偏移混用，也可能得到完全不同的地址。

**查源码**　[`Swizzle::apply` swizzle.rs L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L230-L242) · [`Swizzle::is_involution` swizzle.rs L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L250-L258) · [`validate_per_thread_atom_contiguity` thread_value.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L344) · [`Emitter<'a, 'ctx>::composed` emit.rs L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L214-L227) · [`Emitter<'a, 'ctx>::swizzle` emit.rs L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L229-L253)

**相关记录**　[swizzle.rs 逐段笔记](../walk/packages/cute-layout/2735-swizzle.rs.md) · [thread_value.rs 逐段笔记](../walk/packages/cute-layout/2743-thread_value.rs.md) · [emit.rs 逐段笔记](../walk/packages/cuda-oxide-mlir-export/857-emit.rs.md)

**类型关系**　[`Emitter`](types.md#t1177) · [`OffsetUnit`](types.md#t3143) · [`ComposedLayout`](types.md#t3145) · [`Swizzle`](types.md#t3169)

对读 [E22 偏移后重新计算对齐](E.md#e22)。偏移的单位和基准点一起决定后续对齐判断。

<a id="f2"></a>

## F2　哪些线程搬哪些值？

先把线程号与线程内值编号映射到逻辑单元，再映射到内存。覆盖正确之后，还要匹配具体指令的宽度和对齐。

线程数乘每线程值数恰好等于块大小，也可能出现一个单元被拿了两次、另一个完全遗漏。

<a id="f21"></a>

### F21　构造线程和值的布局

make_layout_tv 先描述单元归谁，再用右逆和重塑改为从线程查单元。blocked 与 raked 的重复顺序影响相邻值的归属。

**要留意的边界**　布局回答了谁去搬，不能据此直接选定每条复制指令能搬多少字节。

**查源码**　[`make_layout_tv` thread_value.rs L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79) · [`blocked_product` tiling.rs L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L250-L252) · [`raked_product` tiling.rs L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L275-L277) · [`tile_to_shape` tiling.rs L289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L289-L341)

**相关记录**　[thread_value.rs 逐段笔记](../walk/packages/cute-layout/2726-thread_value.rs.md) · [tiling.rs 逐段笔记](../walk/packages/cute-layout/2727-tiling.rs.md)

**类型关系**　[`TiledCopy`](types.md#t3191) · [`ThrCopy`](types.md#t3192) · [`CooperativeCopyPlan`](types.md#t3171) · [`Layout`](types.md#t3149)

<a id="f22"></a>

### F22　逐单元核验完整覆盖

检查线程布局紧凑性、总分配数，再逐一登记逻辑单元的归属。既查重复，也查遗漏。

**要留意的边界**　只比工作量总和，重复和遗漏会抵消。枚举检查增加验证成本，换来更明确的失败位置。

**查源码**　[`validate_tv_exact_coverage` thread_value.rs L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L75-L152) · [`validate_tv_layout` thread_value.rs L161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L161-L181) · [`validate_physical_smem_map` cooperative.rs L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L216-L269) · [`tests::memory_arguments` cooperative.rs L265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L265-L340) · [`tests::attention_copy_matches_thread_layout_and_zero_fills_edge_bytes` cooperative.rs L472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L472-L529)

**相关记录**　[thread_value.rs 逐段笔记](../walk/packages/cute-layout/2743-thread_value.rs.md) · [cooperative.rs 逐段笔记](../walk/packages/cute-layout/2738-cooperative.rs.md) · [cooperative.rs 逐段笔记](../walk/packages/cuda-oxide-mlir-export/883-cooperative.rs.md)

**类型关系**　[`CooperativeCopyPlan`](types.md#t3171)

对读 [C15 为不完整的 warp 留位置](C.md#c15)。线程分组既可能重叠也可能漏项，需要按单元验证。

<a id="f23"></a>

### F23　按实际字节验证复制单元

[决策实验 20 · K 和 V 的四个寄存器能直接互换吗？](decisions.md#step-20)

[决策实验 09 · 单线程读得宽，整组就读得近吗？](decisions.md#step-09)

先核对线程轴、每线程值轴是否都能整分为 copy atom，再逐线程计算计入偏移和重排后的连续性、起点对齐。

**要留意的边界**　逻辑上每项恰好一次的交错映射，也可能无法由一次宽复制完成。

**查源码**　[`validate_atom_compatibility` thread_value.rs L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L197-L223) · [`validate_per_thread_atom_contiguity` thread_value.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L344) · [`validate_cooperative_copy_plan` cooperative.rs L320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L490) · [`plan_uniform_cp_async_source` predication.rs L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L261-L333) · [`OperationTranslation for CopyTranslation::translate` cooperative.rs L33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L33-L136) · [`tests::attention_copy_rejects_other_integer_storage_widths` cooperative.rs L438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L438-L468)

**相关记录**　[本轮实测与限制](../walk/checks.md) · [thread_value.rs 逐段笔记](../walk/packages/cute-layout/2743-thread_value.rs.md) · [cooperative.rs 逐段笔记](../walk/packages/cute-layout/2738-cooperative.rs.md) · [predication.rs 逐段笔记](../walk/packages/cute-layout/2733-predication.rs.md) · [cooperative.rs 逐段笔记](../walk/packages/cuda-oxide-mlir-export/856-cooperative.rs.md) · [cooperative.rs 逐段笔记](../walk/packages/cuda-oxide-mlir-export/883-cooperative.rs.md)

**类型关系**　[`GmemMatrix`](types.md#t3186) · [`CuteCopyG2SOp`](types.md#t3529) · [`CooperativeCopyPlan`](types.md#t3171) · [`CopyTranslation`](types.md#t1176) · [`Emitter`](types.md#t1177) · [`OffsetUnit`](types.md#t3143) · [`ComposedLayout`](types.md#t3145) · [`Swizzle`](types.md#t3169)

对读 [E22 偏移后重新计算对齐](E.md#e22)。真实起点对齐会影响是否可以做宽复制。

<a id="f24"></a>

### F24　把计划写进类型

[优化专题 04 · 改了导入名还会认出 CuTe 原语吗？](optimization.md#step-04)

TiledCopy 用类型参数携带指令单元和多个布局，运行时 get_slice 只需保留本线程编号。

**要留意的边界**　类型能说明数据角色，真实参与线程、行距、地址对齐和异步等待仍依赖执行现场。

**查源码**　[`TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::new` tiled.rs L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175) · [`TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::get_slice` tiled.rs L184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L184-L192) · [`ThrCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::copy` tiled.rs L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L264) · [`copy_g2s` cooperative.rs L469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L469-L483) · [`decode_cooperative_config` static_config.rs L486](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L486-L532) · [`emit_copy_g2s` emit.rs L299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L299-L427) · [`Verify for CuteCopyG2SOp::verify` mod.rs L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L135-L265) · [`verify_tensor_story` tensor.rs L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tensor.rs#L83-L131) · [`finish_async_copies` cooperative.rs L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L41-L49)

**相关记录**　[tiled.rs 逐段笔记](../walk/packages/cute-rs/2752-tiled.rs.md) · [cooperative.rs 逐段笔记](../walk/packages/cute-rs/2750-cooperative.rs.md) · [mod.rs 逐段笔记](../walk/packages/dialect-cute/3016-mod.rs.md)

**类型关系**　[`TiledCopy`](types.md#t3191) · [`GlobalCopyTensor`](types.md#t3189) · [`GmemMatrix`](types.md#t3186) · [`ThrCopy`](types.md#t3192) · [`SharedTensor`](types.md#t3190) · [`SmemTile`](types.md#t3187) · [`CuteCopyG2SOp`](types.md#t3529) · [`CooperativeCopyPlan`](types.md#t3171) · [`CopyTranslation`](types.md#t1176)

对读 [D31 分清胖指针与地址空间](D.md#d31)。高层布局角色在部分编译阶段可以有更紧凑的运行时表示。

<a id="f25"></a>

### F25　驻留线程块轮转领取工作

[决策实验 18 · 同样多的路由，为什么要多算几组？](decisions.md#step-18)

[优化专题 13 · 170 个线程块怎样算完 256 块输出？](optimization.md#step-13)

持久化调度器以物理网格宽度为步长推进逻辑块。实际网格受总工作量与可驻留量共同限制。

**要留意的边界**　170 个工作者处理 256 块时，第二轮只有 86 个仍有活。测试要逐块查次数，不能假定整波满载。

**查源码**　[`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::for_worker` scheduler.rs L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L169-L179) · [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::has_work` scheduler.rs L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L189-L191) · [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::advance_to_next_work` scheduler.rs L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L209-L211) · [`StaticPersistentTileScheduler<M_TILES, N_TILES, BATCHES>::get_grid_shape` scheduler.rs L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L236-L248) · [`tests::grid_stride_170_covers_the_full_16_by_16_problem_once` scheduler.rs L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L512-L535)

对读 [C31 先算足够的线程块](C.md#c31)。一个驻留线程块可承担多项工作，此时不能照搬一维网格公式。

<a id="f3"></a>

## F3　计算与搬运如何交错？

块缩放 GEMM 样例中八个 warp 做计算，第九个 warp 的 lane 0 发起搬运。多槽环形缓冲让生产者与消费者在不同阶段推进。

共享槽的地址会循环复用。没有相位、完成字节数和消费者释放协议，读到的可能是上一轮或下一轮数据。

<a id="f31"></a>

### F31　槽号之外再跟踪相位

生产者从槽 0 相位 1 开始，消费者从槽 0 相位 0 开始。游标只在回绕时翻转相位。样例三槽游标跨输出块延续。

**要留意的边界**　如果每个输出块都重置游标，等待条件就可能和上一轮遗留的屏障状态不匹配。

**查源码**　[`kernels::blockscale_gemm` main.rs L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386) · [`PipelineState<Producer, STAGES>::new` mod.rs L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L64-L66) · [`PipelineState<Consumer, STAGES>::new` mod.rs L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L80-L82) · [`PipelineState<Role, STAGES>::advance` mod.rs L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L112-L114) · [`tests::slot_wrap_flips_phase_once_per_ring` mod.rs L591](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L591-L598) · [`emit_pipeline_state_advance` sm120.rs L541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm120.rs#L541-L613)

**类型关系**　[`SmemTile`](types.md#t3187)

对读 [B23 唤醒与完成分开发布](B.md#b23)。复用通知槽都要区分新旧任务，主机标志与设备屏障各有协议。

<a id="f32"></a>

### F32　先等空槽再承诺字节

[优化专题 01 · 同一个 TMA 槽要数几次？](optimization.md#step-01)

生产者 acquire 后登记 expect_tx，各次 TMA 搬运关联同一完成屏障。验证器沿屏障使用链累计传输字节。

**要留意的边界**　承诺 8 字节却搬 16 字节时，每个调用看起来都可能合法。必须把传输与屏障放在一起查。

**查源码**　[`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::producer_acquire` mod.rs L302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L302-L304) · [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::producer_expect_tx` mod.rs L319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L319-L324) · [`size_in_bytes` mod.rs L237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L237-L245) · [`copy_tma_2d` mod.rs L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L274-L282) · [`expected_tma_transaction_bytes` pipeline.rs L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L128-L165) · [`rejects_expect_tx_when_direct_tma_bytes_do_not_match` tests.rs L906](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L906-L958)

对读 [H11 区分索引、互斥和覆盖](H.md#h11)。屏障和精确传输量还需要检查跨操作关系。

<a id="f33"></a>

### F33　等数据就绪再执行 MMA

[优化专题 02 · 十个缩放字怎样服务十六个乘加单元？](optimization.md#step-02)

每个消费 warp 先等本阶段完成，按 lane 与 warp 选 A、B 和缩放片段。样例两份 A 与八份 B 形成十六个结果片段。

**要留意的边界**　同一 K 半段、同一已完成槽及全 warp 参与缺一不可。仅有相同的数值类型仍可能拿错片段。

**查源码**　[`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::consumer_wait` mod.rs L333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L333-L335) · [`Mxf4TiledMma<SharedLayout>::get_slice` tiled.rs L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L56-L58) · [`Mxf4TiledMma<SharedLayout>::load_a_128` tiled.rs L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L150-L157) · [`Mxf4TiledMma<SharedLayout>::load_scale_atom_128` tiled.rs L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L304-L312) · [`Mxf4AccumulatorTile2x8::gemm` fragments.rs L255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L255-L263) · [`require_mma_lane` mma.rs L131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L131-L142)

**类型关系**　[`GlobalCopyTensor`](types.md#t3189)

对读 [H24 量化前先选误差度量](H.md#h24)。低精度矩阵运算应配合看缩放片段与误差量纲。

<a id="f34"></a>

### F34　最后一次读完才能释放

[决策实验 21 · 注意力内核为什么先算最后一块？](decisions.md#step-21)

[优化专题 15 · 在线 softmax 为何把历史分母乘一半？](optimization.md#step-15)

[优化专题 03 · 交还分配许可就能回收 TMEM 吗？](optimization.md#step-03)

每个消费 warp 由 lane 0 贡献一次释放通知。生产者收尾时再等待一圈，确保在途槽全部可复用。

**要留意的边界**　有人提前通知会让下一轮覆盖仍在读取的数据，少一次通知又可能导致等待不结束。

**查源码**　[`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::consumer_release` mod.rs L350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L350-L352) · [`PipelineTmaAsync<STAGES, CONSUMER_WARPS, TX_BYTES>::producer_tail` mod.rs L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L367-L369) · [`kernels::blockscale_gemm` main.rs L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386)

**类型关系**　[`SharedTensor`](types.md#t3190)

对读 [B25 忙时转交完成事件](B.md#b25)。消费未结束之前禁止复用存储，这一原则跨越两种时间尺度。

<a id="f35"></a>

### F35　跨操作核对来源和顺序

CuTe 验证器追踪游标角色、基址与容量的共同来源，并以控制流支配和可达性查生产者顺序。

**要留意的边界**　两个同类型覆盖视图仍不能互换基址和容量。验证器能查静态来源，无法替调用者确认真实指针范围和动态参与。

**查源码**　[`verify_cute_semantics` mod.rs L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344) · [`require_producer_pipeline_order` pipeline.rs L293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L293-L312) · [`verify_pipeline_story` pipeline.rs L315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L315-L623) · [`require_smem_overlay_pair` mma.rs L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L145-L173) · [`rejects_pipeline_lifecycle_state_from_the_wrong_role_root` tests.rs L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L667-L695) · [`rejects_mma_base_and_capacity_from_unrelated_same_typed_overlays` tests.rs L764](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L764-L793)

**类型关系**　[`SharedTensor`](types.md#t3190) · [`CuteCopyG2SOp`](types.md#t3529) · [`CopyTranslation`](types.md#t1176)

对读 [D33 禁止凭空造强引用](D.md#d33)。相同底层类型未必能证明值来自正确的对象。

## 这一支的主要包

按学习主题归类，具体的本地路径依赖以各自的 Cargo.toml 为准。

**`cute-layout`**　用形状和步长表达坐标到存储位置的映射，组合、切分、求逆都复用同一套代数。布局能脱离实际 GPU 测试，减少手算地址散落到内核中的机会。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs) · [依赖依据](dependencies.md#p320) · [清单研读](../walk/packages/cute-layout/Cargo.md) · [入口研读](../walk/packages/cute-layout/README.md)

**`cute-rs`**　让用户用张量视图、拷贝和 MMA 原语、操作数角色与流水线类型表达硬件计算。布局错误可以提前暴露，线程集体是否全部到达仍要单独保证。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs) · [依赖依据](dependencies.md#p321) · [清单研读](../walk/packages/cute-rs/Cargo.md) · [入口研读](../walk/packages/cute-rs/README.md)

**`cutlass-primitives`**　提供入口属性和接近指令的类型化原语，供显式控制硬件的代码使用。它与完整的 CuTe 张量抽象有不同的职责范围。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs) · [依赖依据](dependencies.md#p322) · [清单研读](../walk/packages/cutlass-primitives/Cargo.md) · [入口研读](../walk/packages/cutlass-primitives/README.md)

**`dialect-cute`**　将布局和操作数角色保留到 IR，在交付 CUTLASS 前检查整个模块，避免局部类型正确的片段拼接出不兼容的计算。 [Cargo.toml](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml) · [lib.rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs) · [依赖依据](dependencies.md#p323) · [清单研读](../walk/packages/dialect-cute/Cargo.md) · [入口研读](../walk/packages/dialect-cute/README.md)
