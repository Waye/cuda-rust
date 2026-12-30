# cute-layout · 哪些看似正确的布局仍应拒绝

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs) · 331 行 · 10 段 · 18 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

逻辑上覆盖了每个元素，还须确认物理字节连续、宽度和单位一致。误把字节步幅再乘一次元素大小也会破坏复制。　[L303–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L303-L331)

<details>
<summary>逐段核对原文（10 段）</summary>

## 按源码顺序

**[L1–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L1-L41)**　l 解析测试文本。canary_plan 让六个线程每人搬四个 f32，6×4 行主序、共享起点偏移 8 个元素。计划应有 24 项，但最小共享容量是 32 个元素。

**[L42–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L42-L80)**　把同一个错误的位次排列同时塞给 TV 和 Tile，二者相消，看起来仍得到 0、1、2、3。真实全局矩阵按标准行主序，计划必须单独核对 Tile 的语义。

**[L81–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L81-L107)**　1025 线程超出限定。另一个例子在仅一项的轴上放 i64::MAX 步长，运行时总乘零，不先查原始数值却可能在代数变换里引发溢出。

**[L108–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L108-L148)**　线程号任意排列都可，跳号、重复、极大枚举应分别给出不同错误。精确覆盖通过 4×2 的正常例，再用错误步长分别制造同一格两人负责和超出逻辑块。

**[L149–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L149-L175)**　实际生成的 TV 还要经过 validate_tv_layout。256 个线程每人四项，可以按 8 人每人两项拆开。改为 250 人或每人三项，对应失败的轴也必须正确。

**[L176–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L176-L201)**　连续四个 f32 可以形成 16 字节指令。第二例特意扩大范围使高位真的变化，M=4 保留低四位，硬件事务整体移动。

**[L202–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L202-L237)**　交错分配依然恰好覆盖，却不能一次向量搬完。M=3、固定偏移 64 的例子保留下八字节的连续性，却能拆散十六字节分组。可能先遇起始未对齐，也可能先遇不连续。

**[L238–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L238-L260)**　用接近 i64::MAX 的输入让期望地址加一溢出，应明确报告算术溢出。这个七字节参数用于走到算术检查，不能据此推断硬件有七字节指令。

**[L261–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L261-L302)**　不重排的 u16 最低要求 16 字节。B64 的 u8 示例要求 512 字节相位，B128 的 f16 示例要求 1024 字节。行宽和重排周期分别约束不同层次。

**[L303–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L303-L331)**　列主序、元素字节数不符、零宽和误传已转为字节的布局都应被拒绝。仅改一个数就能改变整套 TMA 所需的编码。

</details>

<details>
<summary>按函数名查定义（18 项）</summary>

## 直接查定义

[`l` L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L17-L19) · [`canary_plan` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L22-L29) · [`high_level_plan_matches_the_live_decode_canary` L33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L33-L40) · [`high_level_plan_rejects_a_digit_permuted_row_major_tile` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L44-L79) · [`high_level_plan_bounds_threads_and_hidden_raw_strides` L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L83-L106) · [`compact_threads_allow_permutation_but_reject_gaps` L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L110-L128) · [`tv_layout_must_be_an_exact_partition` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L132-L147) · [`make_layout_tv_result_passes_all_static_checks` L151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L151-L156) · [`atom_counts_must_divide` L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L160-L174) · [`contiguous_aligned_atoms_pass` L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L178-L188) · [`m_four_swizzle_moves_whole_sixteen_byte_atoms` L192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L192-L200) · [`scattered_values_are_not_one_atom` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L204-L215) · [`swizzle_must_preserve_the_whole_atom` L219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L219-L236) · [`expected_atom_address_overflow_is_a_validation_error` L240](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L240-L259) · [`tma_identity_u16_keeps_the_hardware_minimum_alignment` L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L263-L273) · [`tma_b64_u8_needs_one_complete_512_byte_phase` L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L277-L287) · [`tma_b128_f16_needs_one_complete_1024_byte_phase` L291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L291-L301) · [`tma_phase_alignment_rejects_unencodable_inputs` L305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/tests.rs#L305-L331)

</details>
