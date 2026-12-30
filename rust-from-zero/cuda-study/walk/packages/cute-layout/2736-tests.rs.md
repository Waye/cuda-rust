# cute-layout · 如何用枚举检验布局接口的一致性

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs) · 183 行 · 5 段 · 11 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

用相同的小坐标集合对照静态和动态布局，比只检查总元素个数更容易发现行列次序写反。　[L145–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L145-L183)

<details>
<summary>逐段核对原文（5 段）</summary>

## 按源码顺序

**[L1–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L1-L38)**　t 把整数切片转成 IntTuple。8×32 的行主序上，行加一跳 32。通用扁平坐标 5 走到第 5 行第 0 列，得到 160，编号 9 才是 (1,1)。

**[L39–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L39-L71)**　三种文本来回转换要保留分组。形状和步长不匹配或缺步长都报错。检查恒等映射时，单项括号、多轴单位遍历、隔项与乘法溢出都要区分。

**[L72–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L72-L108)**　get、rank 与 modes 的输出彼此核对。嵌套模式不能意外丢括号，越界取轴应 panic。flatten 与 is_congruent 又分别核对叶序与树形。

**[L109–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L109-L144)**　用 ((1,2),5) 坐标按嵌套步长算出 197。对四种形状的每个编号，要求先拆元组再求偏移与直接传扁平编号相同。这个条件允许非恒等排列。

**[L145–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L145-L183)**　对照无分配列、行主序帮助函数。最后在 24 列、7 种行数上按 8 行分组，逐格检查没有重复、没有越界且全部访问。20 行一例覆盖了不满的最后一组。

</details>

<details>
<summary>按函数名查定义（11 项）</summary>

## 直接查定义

[`t` L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L12-L14) · [`row_major_8x32` L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L18-L26) · [`integer_coord_is_colexicographic` L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L30-L37) · [`display_and_parse_roundtrip` L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L41-L49) · [`identity_map_detection` L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L53-L70) · [`get_and_rank_follow_the_top_level_modes` L74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L74-L89) · [`get_rejects_a_mode_past_the_rank` L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L94-L97) · [`flatten_and_is_congruent_follow_the_tuple_structure` L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L101-L107) · [`nested_shape` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L111-L121) · [`idx2crd_roundtrips_with_crd2idx` L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L125-L143) · [`const_coordinate_helpers_match_layout_algebra` L147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tests.rs#L147-L183)

</details>
