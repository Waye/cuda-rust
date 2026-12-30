# cuda-device · 每次创建独占引用前需要哪些事实

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/disjoint.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs) · 760 行 · 23 段 · 17 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

线程索引唯一仍不足以制造独占引用。若两份写视图覆盖同一范围，各自合法的索引也可能写向同一地址。　[L338–363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L338-L363)

<details>
<summary>逐段核对原文（23 段）</summary>

用三个不同错误检验这套 API。线程 1024 超过输出长度，由范围检查挡住。两个线程合法地挑中同一个槽，靠索引空间的单射性避免。两份重叠存储被不同视图各借一次，得由构造与提交层阻止。单个 get_mut 不能包办三件事。

## 按源码顺序

**[L1–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L1-L41)**　模块提供显式索引、一步取值与不检查的出口。准备对象验证声明的启动域，原始调用和从裸地址恢复视图仍有独立的 unsafe 条件。真实索引生成可追到 [设备内部实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L640-L769)。

**[L42–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L42-L82)**　`SpaceLayout` 封闭关联类型 Data。动态行宽需要对整个目标视图固定。同一内核收到两个各自统一的宽度仍可能让不同线程选用不同的那个，若逐次传宽度就会破坏单射性。

**[L83–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L83-L126)**　普通一维、固定二维、线性分块和固定行主序分块的 Data 都是单元。Runtime2DIndex 及动态行主序块用 u32 保存按元素计的行宽。WarpIndex 的规则取决于硬件几何，无需追加字段。

**[L127–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L127-L177)**　约束的关键是 ThreadIndex 在相应启动几何下唯一。普通 get_mut 返回 Option，成功才取引用。文档中“等于两字切片”的描述要限定到静态布局，再读下方实际字段。

**[L178–189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L178-L189)**　repr(C) 结构含指针、长度与 IndexSpace::Data。一个 PhantomData 记录对存储的可变借用，另一个关联索引空间。静态布局不为单元字段额外占空间，动态布局还包含对齐填充。

**[L190–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L190-L208)**　三个编译期断言核对两种静态格式和一种动态格式。当前 64 位布局下额外占用八字节，并不意味着传入的行宽值变成 u64，相关字段仍为 u32。

**[L209–272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L209-L272)**　第一组封闭 trait 让类型检查器解析别名后验证元素与启动域。Index1D、LinearTiles 和 WarpIndex 对应 1，固定和动态行主序分块列出 2。普通 Index2D 及 Runtime2DIndex 同时列出 1 和 2。应逐项看实现表。

**[L273–307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L273-L307)**　第二组封闭 trait 核实宏选择的参数槽数。宏只看拼写，别名可能隐去动态行宽。Data 为单元匹配 false，为 u32 才匹配 true。将来若再加其他布局，必须同步扩充打包协议。

**[L308–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L308-L337)**　`from_raw_parts_with_space` 直接存入布局，没有运行时鉴别。调用者要保证该值真实描述这块数据，并且各线程看到同一份布局。

**[L338–363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L338-L363)**　`from_raw_parts` 只对静态空间存在。对齐、长度、生命期、整个字节区间的独占权及启动几何都由调用者保证。创建两份指向同一范围的视图会破坏独占权，即使线程索引公式本身正确。

**[L364–395](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L364-L395)**　`from_mut_slice` 从已有借用取地址与长度，仍需知道整次内核执行中别处不会访问它。len 与 is_empty 只读元数据，as_mut_ptr 取得裸地址，不授予任意解引用权限。

**[L396–444](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L396-L444)**　`get_unchecked_mut` 收普通 usize，剩下的只有 debug_assert 和裸指针偏移。调用者要同时保证范围和唯一性。按数据内容决定目的位置时，例如置换散写，二者都需要额外证明。示例的全局编号除以 32 对不满 warp 的块有反例，优先查 [warp_index](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L660-L689)。

**[L445–477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L445-L477)**　扁平索引版 get_mut 要求 IndexSpace 也属于 FlatIndexSpace。证明分成构造时的底层内存有效、启动域和线程编号唯一、取值点检查范围。输出保护分支里的输入仍需独立长度条件。

**[L478–502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L478-L502)**　完整调试模式下特意不内联，便于调试器区分调用者和 helper 的 PC 范围。普通模式允许内联。访问条件依次是元素非零大小、标记有效、下标小于长度，全部成立才构造 &mut。

**[L503–526](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L503-L526)**　两个动态布局各自暴露 row_width，取的都是对象内部的 space。动态分块和单元素索引的布局来源相同，访问公式不同。

**[L527–552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L527-L552)**　动态二维 get_mut 从凭据取坐标，用此刻被写入的切片定宽。这样即使来自另一份切片，也无法携带另一套已经展平的编号改变目标布局。

**[L553–585](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L585)**　先排除零大小元素和无效标记，再拒绝 col ≥ width，因而宽度 0 也无法访问。行、列、宽各受 32 位限制，以 64 位计算 row×width+col 后还须检查 len，覆盖不满的最后一行。

**[L586–634](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L586-L634)**　`get_mut_indexed` 用一次计算将有效独占引用与对应索引一起返回，可继续用该索引读其他输入。只有从作用域本身就能推导的 IndexFormula 支持这条捷径。动态宽度版须明确选择切片。

**[L635–659](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L635-L659)**　from_scope 返回 None 就提早退出，后续只剩元素大小和长度判断。引用受本次 &mut self 的借用限制，索引另受内核作用域限制。两者虽一起返回，生命期有不同来源。

**[L660–674](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L660-L674)**　当 T 可发送时实现 Send，没有为共享引用实现 Sync。get_mut 本身还要可变接收者。不能仅凭“多个线程都能看到同一指针”就声称可以同时创建独占借用。

**[L675–708](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L675-L708)**　`resolved_flat_index` 在主机独占借用一个真实数组，为测试构造指定坐标，通过真实的 get_mut，再用返回地址与基址之差除以元素大小反推槽位。这样能检验实现，而非在测试里重写一份相同公式。

**[L709–725](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L709-L725)**　历史碰撞例的两个坐标为 (1,0) 和 (0,5)。写入宽 5 的目标时分别得到 5、None。换成宽 100 时得到 100、5。选择不同来源的凭据也不能让它们在同一目标上别名。

**[L726–760](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L726-L760)**　枚举 8×8 坐标和四种行宽，对每个成功项验证没有越列且没有重复到访。再验宽度 0 全拒绝，长度 10、宽度 4 的最后一个有效槽是 (2,1)，(3,0) 退出。

</details>

<details>
<summary>按函数名查定义（17 项）</summary>

## 直接查定义

[`DisjointSlice<'a, T, IndexSpace>::from_raw_parts_with_space` L323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L323-L335) · [`DisjointSlice<'a, T, IndexSpace>::from_raw_parts` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L354-L362) · [`DisjointSlice<'a, T, IndexSpace>::from_mut_slice` L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L372-L374) · [`DisjointSlice<'a, T, IndexSpace>::len` L380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L380-L382) · [`DisjointSlice<'a, T, IndexSpace>::is_empty` L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L386-L388) · [`DisjointSlice<'a, T, IndexSpace>::as_mut_ptr` L392](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L392-L394) · [`DisjointSlice<'a, T, IndexSpace>::get_unchecked_mut` L434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L434-L442) · [`DisjointSlice<'a, T, IndexSpace>::get_mut` L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500) · [`DisjointSlice<'a, T, RuntimeRowMajorTiles<ROWS, COLS>>::row_width` L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L512-L514) · [`DisjointSlice<'a, T, Runtime2DIndex>::row_width` L523](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L523-L525) · [`DisjointSlice<'a, T, Runtime2DIndex>::get_mut` L553](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583) · [`DisjointSlice<'a, T, IS>::get_mut_indexed` L636](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L636-L657) · [`tests::resolved_flat_index` L691](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L691-L707) · [`tests::witnesses_from_two_row_widths_cannot_alias_one_element` L710](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L710-L724) · [`tests::resolution_is_injective_per_slice` L727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L727-L744) · [`tests::zero_row_width_resolves_nothing` L747](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L747-L750) · [`tests::out_of_len_coordinates_resolve_to_none` L753](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L753-L759)

</details>
