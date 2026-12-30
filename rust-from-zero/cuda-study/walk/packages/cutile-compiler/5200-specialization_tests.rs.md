# cutile-compiler · 怎样验证元数据能代替真实地址

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/specialization_tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs) · 322 行 · 8 段 · 21 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

形状相同，行距从 8 改成 4 就可能导致行间重叠。特化时需要知道实际步幅和元素宽度。　[L170–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L170-L221)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L1-L38)**　dh 建立固定上限的期望值。二次幂从 1 走到 1024，超过 16 的结果都合并。6、12、24、48 用来查出直接取最小值的错误。

**[L39–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L39-L68)**　零和 from_value 的例子确认约定。with_max 只削减足够大的提示，已为 1 的值不受影响。Default 保守地给 1。

**[L69–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L69-L105)**　一维连续、二维行主序、奇数长度和 0x1004 四种情况，分别核对形状因子、步长因子、末轴静态标记、元素互斥与基址提示。

**[L106–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L106-L169)**　单位测试故意只换 dtype。步长按元素数记录，末轴为 1 就不会因元素是 f32 变为 4。地址按字节记录，同一地址也不会因元素是 f16 把 16 除以 2。

**[L170–221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L170-L221)**　两种宽度完整对照。连续 [4,8] 为不重叠，行步长从 8 减到 4 后第二行与第一行相交。相同 spec 在 HashSet 中应能互相找到，128 与 127 产生的提示不同。

**[L222–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L222-L255)**　meta 只把哨兵值 16 交给计算函数。高度对齐的若干模拟地址包括跨 32 位边界的值，和哨兵有相同结果。这一段没有实际分配 GPU 内存。

**[L256–288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L256-L288)**　先核对 [256,4] 的整份结构，再给两种地址加上 12 个不同偏移。哨兵与真实地址的低四位相同，因此在相同偏移下仍落入相同对齐类别。

**[L289–322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L289-L322)**　低 32 位恰为 0x80000000 的三个 u64 地址必须仍给 16，旁边的 +4 和 +1 保留精确结果。最后对 i32::MIN、−4、−3 做同类回归。

</details>

<details>
<summary>按函数名查定义（21 项）</summary>

## 直接查定义

[`tests::dh` L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L12-L14) · [`tests::max_pow2_divisor_powers_of_two` L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L17-L26) · [`tests::max_pow2_divisor_non_powers` L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L29-L37) · [`tests::max_pow2_divisor_zero` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L40-L42) · [`tests::divhint_from_value` L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L45-L50) · [`tests::divhint_with_max` L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L53-L60) · [`tests::divhint_default` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L63-L67) · [`tests::compute_spec_contiguous_aligned` L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L70-L78) · [`tests::compute_spec_2d_row_major` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L81-L88) · [`tests::compute_spec_odd_shape` L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L91-L97) · [`tests::compute_spec_unaligned_ptr` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L100-L104) · [`tests::stride_div_is_in_elements_not_bytes` L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L107-L132) · [`tests::base_ptr_div_is_in_bytes` L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L135-L168) · [`tests::units_elements_vs_bytes` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L171-L194) · [`tests::compute_spec_disjoint_detection` L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L197-L205) · [`tests::spec_equality_and_hash` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L208-L220) · [`tests::meta_sentinel_matches_real_aligned_ptr` L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L226-L254) · [`tests::meta_spec_equals_real_spec_for_same_layout` L259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L259-L268) · [`tests::sliced_meta_spec_matches_real_across_offsets` L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L275-L288) · [`tests::ptr_at_two_gib_boundary_keeps_its_alignment` L295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L295-L311) · [`tests::value_divisor_is_never_negative` L317](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L317-L321)

</details>
